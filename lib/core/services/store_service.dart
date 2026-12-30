import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

import '../api/api_client.dart';
import '../constants/app_constants.dart';
import 'account_service.dart';

/// A coin package from Bonovela's server. The price shown and charged is the
/// store's local price for [productId] (or [firstProductId] while the
/// first-purchase offer is open).
class StorePackage {
  final int id;
  final int coins;
  final int bonus;
  final String productId;
  final String firstProductId;
  final int firstBonus;
  final bool firstAvailable;
  final String tag;

  const StorePackage({
    required this.id,
    required this.coins,
    required this.bonus,
    required this.productId,
    this.firstProductId = '',
    this.firstBonus = 0,
    this.firstAvailable = false,
    this.tag = '',
  });

  int get total => coins + bonus;

  factory StorePackage.fromJson(Map j) => StorePackage(
    id: (j['id'] as num).toInt(),
    coins: (j['coins'] as num?)?.toInt() ?? 0,
    bonus: (j['bonus'] as num?)?.toInt() ?? 0,
    productId: j['product_id']?.toString() ?? '',
    firstProductId: j['first_purchase_product_id']?.toString() ?? '',
    firstBonus: (j['first_purchase_bonus'] as num?)?.toInt() ?? 0,
    firstAvailable: j['first_purchase_available'] == true,
    tag: j['tag']?.toString() ?? '',
  );
}

/// A Short Story Membership plan (auto-renewing store subscription).
class StorePlan {
  final int id;
  final String name;
  final int days;
  final String productId;
  final String badge;

  const StorePlan({required this.id, required this.name, required this.days, required this.productId, this.badge = ''});

  factory StorePlan.fromJson(Map j) => StorePlan(
    id: (j['id'] as num).toInt(),
    name: j['name']?.toString() ?? '',
    days: (j['days'] as num?)?.toInt() ?? 0,
    productId: j['product_id']?.toString() ?? '',
    badge: j['badge']?.toString() ?? '',
  );
}

/// In-app purchases through RevenueCat (Google Play / App Store), set up
/// like NoveluX:
///
/// * RevenueCat shows the native store sheet and checks the receipt.
/// * The app is logged in to RevenueCat with the Bonovela user ID
///   ([logIn] / [logOut]), so purchases follow the account across devices.
/// * After a purchase Bonovela confirms it with RevenueCat's API for the
///   signed-in account (`/api/wallet/purchase/`) and credits coins or
///   membership once. RevenueCat's webhook is the backup channel (app closed
///   right after paying, renewals, refunds).
///
/// RevenueCat dashboard: add the Play Store app (com.reina.bonovela) and the
/// App Store app, import every product ID set on the coin packages and
/// membership plans in Bonovela's admin, and point the webhook at
/// https://bonovela.com/api/wallet/revenuecat-webhook/.
class StoreService extends GetxService {
  final RxBool available = false.obs;
  final RxBool loading = false.obs;
  final RxBool buying = false.obs;
  final RxList<StorePackage> packages = <StorePackage>[].obs;
  final RxList<StorePlan> plans = <StorePlan>[].obs;
  final RxMap<String, rc.StoreProduct> products = <String, rc.StoreProduct>{}.obs;

  /// Store product of the membership currently active ('' when none), used
  /// to switch plans on Google Play instead of running two at once.
  final RxString activeMembership = ''.obs;

  bool _configured = false;
  Future<void>? _configuring;

  ApiClient? get _api => Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null;

  static bool get _supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static String get _apiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? AppConstants.revenueCatAppleKey
      : AppConstants.revenueCatGoogleKey;

  /// RevenueCat reports Google subscriptions as "productId:basePlanId".
  static String _baseId(String id) => id.split(':').first;

  StoreService init() {
    _configuring = _configure();
    return this;
  }

  Future<void> _configure() async {
    if (!_supported || _apiKey.isEmpty) return; // purchases stay unavailable
    try {
      await rc.Purchases.setLogLevel(kDebugMode ? rc.LogLevel.debug : rc.LogLevel.info);
      await rc.Purchases.configure(rc.PurchasesConfiguration(_apiKey));
      rc.Purchases.addCustomerInfoUpdateListener(_applyCustomerInfo);
      _configured = true;
      final userId = Get.isRegistered<AccountService>() ? Get.find<AccountService>().user.value?.id : null;
      if (userId != null && _api?.signedIn == true) await logIn(userId);
    } catch (e) {
      debugPrint('[Store] RevenueCat configure failed: $e');
    }
  }

  Future<bool> _ready() async {
    await _configuring;
    return _configured;
  }

  @override
  void onClose() {
    if (_configured) rc.Purchases.removeCustomerInfoUpdateListener(_applyCustomerInfo);
    super.onClose();
  }

  // ── Account linking (called by AccountService on sign-in / sign-out) ───────
  Future<void> logIn(String userId) async {
    if (userId.isEmpty || !await _ready()) return;
    try {
      _applyCustomerInfo((await rc.Purchases.logIn(userId)).customerInfo);
    } catch (e) {
      debugPrint('[Store] RevenueCat logIn failed: $e');
    }
  }

  Future<void> logOut() async {
    if (!await _ready()) return;
    try {
      if (!await rc.Purchases.isAnonymous) _applyCustomerInfo(await rc.Purchases.logOut());
    } catch (e) {
      debugPrint('[Store] RevenueCat logOut failed: $e');
    }
  }

  void _applyCustomerInfo(rc.CustomerInfo info) {
    final ids = {for (final p in plans) p.productId};
    activeMembership.value = info.activeSubscriptions.map(_baseId).firstWhere(ids.contains, orElse: () => '');
  }

  // ── Catalogue ──────────────────────────────────────────────────────────────
  /// Loads the catalogue from Bonovela and the local prices from the store.
  Future<void> load() async {
    final api = _api;
    if (api == null) return;
    loading.value = true;
    try {
      final data = Map<String, dynamic>.from(await api.get('store/'));
      packages.assignAll((data['packages'] as List? ?? []).map((e) => StorePackage.fromJson(e as Map)));
      plans.assignAll((data['plans'] as List? ?? []).map((e) => StorePlan.fromJson(e as Map)));
      available.value = await _ready();
      if (available.value) {
        final coinIds = <String>{
          for (final p in packages) ...[p.productId, if (p.firstProductId.isNotEmpty) p.firstProductId],
        }..remove('');
        final subIds = <String>{for (final p in plans) p.productId}..remove('');
        final found = <String, rc.StoreProduct>{};
        if (coinIds.isNotEmpty) {
          for (final p in await rc.Purchases.getProducts(
            coinIds.toList(),
            productCategory: rc.ProductCategory.nonSubscription,
          )) {
            found[_baseId(p.identifier)] = p;
          }
        }
        if (subIds.isNotEmpty) {
          for (final p in await rc.Purchases.getProducts(
            subIds.toList(),
            productCategory: rc.ProductCategory.subscription,
          )) {
            found.putIfAbsent(_baseId(p.identifier), () => p);
          }
        }
        products.assignAll(found);
        _applyCustomerInfo(await rc.Purchases.getCustomerInfo());
      }
    } catch (e) {
      debugPrint('[Store] load failed: $e'); // shown as "not available" by the screens
    } finally {
      loading.value = false;
    }
  }

  /// The store's local price, e.g. "₦715", or '' when the store hasn't got it.
  String price(String productId) => products[productId]?.priceString ?? '';

  /// The product a package is bought with now (the first-purchase offer while open).
  String productFor(StorePackage p) =>
      p.firstAvailable && p.firstProductId.isNotEmpty && products.containsKey(p.firstProductId)
      ? p.firstProductId
      : p.productId;

  // ── Buying ─────────────────────────────────────────────────────────────────
  /// Opens the store's payment sheet. Returns null when Bonovela credited
  /// the purchase, otherwise why not.
  Future<String?> buy(String productId, {required bool consumable}) async {
    if (buying.value) return 'A purchase is already in progress.';
    if (!await _ready()) return "Purchases aren't available on this device.";
    if (_api?.signedIn != true) return 'Sign in first so your purchase is saved to your account.';
    final product = products[productId];
    if (product == null) return "This item isn't available in your store right now.";
    buying.value = true;
    try {
      // Google Play: switching membership plans replaces the current one.
      rc.StoreProductChangeInfo? change;
      if (!consumable &&
          defaultTargetPlatform == TargetPlatform.android &&
          activeMembership.value.isNotEmpty &&
          activeMembership.value != productId) {
        change = rc.StoreProductChangeInfo(
          activeMembership.value,
          replacementMode: rc.StoreReplacementMode.withTimeProration,
        );
      }
      final result = await rc.Purchases.purchase(rc.PurchaseParams.storeProduct(product, productChangeInfo: change));
      _applyCustomerInfo(result.customerInfo);
      final error = await _confirm(productId);
      if (error == null) await Get.find<AccountService>().syncAccount();
      return error;
    } on PlatformException catch (e) {
      final code = rc.PurchasesErrorHelper.getErrorCode(e);
      if (code == rc.PurchasesErrorCode.purchaseCancelledError) return 'Payment cancelled.';
      if (code == rc.PurchasesErrorCode.paymentPendingError) {
        return "Your payment is pending. We'll add it to your account as soon as the store confirms it.";
      }
      return e.message ?? 'The payment did not go through.';
    } catch (_) {
      return 'The payment did not go through.';
    } finally {
      buying.value = false;
    }
  }

  /// Asks Bonovela to confirm the purchase with RevenueCat and credit it.
  /// Null when credited. If Bonovela can't be reached, the RevenueCat webhook
  /// still credits it, so the message says so.
  Future<String?> _confirm(String productId) async {
    final api = _api;
    if (api == null) return null;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await api.post('wallet/purchase/', {'platform': 'revenuecat', 'product_id': productId});
        return null;
      } on ApiException catch (e) {
        if (e.status < 500 && e.code != 'not_confirmed') return e.message;
      } catch (_) {}
      await Future.delayed(Duration(seconds: 2 * (attempt + 1))); // RevenueCat may need a moment
    }
    return "Payment received. It can take a few minutes to show in your account.";
  }

  /// Re-syncs purchases from the store account (e.g. a membership bought on
  /// another phone), then asks Bonovela to credit anything new.
  Future<void> restore() async {
    if (!await _ready()) return;
    try {
      final info = await rc.Purchases.restorePurchases();
      _applyCustomerInfo(info);
      if (activeMembership.value.isNotEmpty) await _confirm(activeMembership.value);
    } catch (e) {
      debugPrint('[Store] restore failed: $e');
    }
  }
}
