import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../api/api_client.dart';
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

/// Google Play / App Store purchases. Every purchase is sent to Bonovela,
/// which verifies it with the store before crediting coins or membership;
/// only then is it completed with the store (an unverified purchase is
/// delivered again on the next launch and retried).
class StoreService extends GetxService {
  InAppPurchase get _iap => InAppPurchase.instance;
  final RxBool available = false.obs;
  final RxBool loading = false.obs;
  final RxList<StorePackage> packages = <StorePackage>[].obs;
  final RxList<StorePlan> plans = <StorePlan>[].obs;
  final RxMap<String, ProductDetails> products = <String, ProductDetails>{}.obs;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  Completer<String?>? _waiting;

  ApiClient? get _api => Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null;

  String get platform => defaultTargetPlatform == TargetPlatform.iOS ? 'apple' : 'google';

  StoreService init() {
    if (kIsWeb) return this;
    try {
      _sub = _iap.purchaseStream.listen(_onPurchases, onError: (_) => _finish('The store reported an error.'));
    } catch (_) {
      // No store on this device (or in tests): purchases stay unavailable.
    }
    return this;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  /// Loads the catalogue from Bonovela and the local prices from the store.
  Future<void> load() async {
    final api = _api;
    if (api == null) return;
    loading.value = true;
    try {
      final data = Map<String, dynamic>.from(await api.get('store/'));
      packages.assignAll((data['packages'] as List? ?? []).map((e) => StorePackage.fromJson(e as Map)));
      plans.assignAll((data['plans'] as List? ?? []).map((e) => StorePlan.fromJson(e as Map)));
      available.value = !kIsWeb && await _iap.isAvailable();
      if (available.value) {
        final ids = <String>{
          for (final p in packages) ...[p.productId, if (p.firstProductId.isNotEmpty) p.firstProductId],
          for (final p in plans) p.productId,
        }..remove('');
        final res = await _iap.queryProductDetails(ids);
        products.assignAll({for (final d in res.productDetails) d.id: d});
      }
    } catch (_) {
      // Shown as "not available" by the screens.
    } finally {
      loading.value = false;
    }
  }

  /// The store's local price, e.g. "₦715", or '' when the store hasn't got it.
  String price(String productId) => products[productId]?.price ?? '';

  /// The product a package is bought with now (the first-purchase offer while open).
  String productFor(StorePackage p) =>
      p.firstAvailable && p.firstProductId.isNotEmpty && products.containsKey(p.firstProductId)
      ? p.firstProductId
      : p.productId;

  /// Opens the store's payment sheet. Returns null when Bonovela credited
  /// the purchase, otherwise why not.
  Future<String?> buy(String productId, {required bool consumable}) async {
    final details = products[productId];
    if (details == null) return "This item isn't available in your store right now.";
    if (_waiting != null && !_waiting!.isCompleted) return 'A purchase is already in progress.';
    _waiting = Completer<String?>();
    final param = PurchaseParam(productDetails: details);
    final started = consumable
        ? await _iap.buyConsumable(purchaseParam: param)
        : await _iap.buyNonConsumable(purchaseParam: param);
    if (!started) _finish("The store couldn't start the payment.");
    return _waiting!.future;
  }

  /// Sends earlier store purchases (e.g. a membership bought on another
  /// install) back through verification.
  Future<void> restore() => _iap.restorePurchases();

  void _finish(String? result) {
    if (_waiting != null && !_waiting!.isCompleted) _waiting!.complete(result);
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          continue; // e.g. a bank transfer still clearing: credited when the store confirms it
        case PurchaseStatus.canceled:
          _finish('Payment cancelled.');
        case PurchaseStatus.error:
          _finish(p.error?.message ?? 'The payment did not go through.');
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final error = await _verify(p);
          if (error == null) await Get.find<AccountService>().syncAccount();
          _finish(error?.replaceFirst('retry:', ''));
          if (error != null && error.startsWith('retry:')) continue; // keep it open: retried next launch
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  /// Null when Bonovela verified and credited [p].
  Future<String?> _verify(PurchaseDetails p) async {
    final api = _api;
    if (api == null) return 'retry:Not signed in.';
    final token = platform == 'google' ? p.verificationData.serverVerificationData : (p.purchaseID ?? '');
    try {
      await api.post('wallet/purchase/', {'platform': platform, 'product_id': p.productID, 'token': token});
      return null;
    } on ApiException catch (e) {
      // The store not answering Bonovela is temporary: leave the purchase open to retry.
      return e.status >= 500 ? 'retry:${e.message}' : e.message;
    } catch (_) {
      return "retry:Couldn't reach Bonovela. Your purchase will be credited when you're back online.";
    }
  }
}
