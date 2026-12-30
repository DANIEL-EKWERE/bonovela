import 'package:get/get.dart';

import '../../../config/routes.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/account_service.dart';
import '../../../core/services/store_service.dart';
import '../../../widgets/ui_kit.dart';
import '../models/plan.dart';

/// Short Story Membership: Daily / Weekly / Monthly (auto-renewing store
/// subscriptions). It covers Short Stories only; novels are still unlocked
/// with coins. (The free 24-hour trial was switched off in Dec 2026.)
class SubscriptionController extends GetxController {
  final _account = Get.find<AccountService>();
  final _store = Get.find<StoreService>();

  final RxList<SubscriptionPlan> plans = <SubscriptionPlan>[].obs;
  final Rxn<SubscriptionPlan> selected = Rxn<SubscriptionPlan>();
  final RxBool isPaying = false.obs;
  final RxBool autoRenewing = false.obs;
  final RxString activePlan = ''.obs;

  Rxn<UserModel> get user => _account.user;
  Rxn<DateTime> get plusUntil => _account.plusUntil;
  bool get isPlus => _account.isPlus;

  ApiClient? get _api => Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null;

  @override
  void onInit() {
    super.onInit();
    _build();
    _store.load().then((_) => _build());
    _loadStatus();
  }

  void _build() {
    final live = _store.plans;
    final items = live.isEmpty
        ? SubscriptionPlan.demo
        : [
            for (final p in live)
              SubscriptionPlan(
                id: '${p.id}',
                name: p.name,
                price: _store.price(p.productId).isNotEmpty ? _store.price(p.productId) : '—',
                period: p.days == 1 ? '/24 hours' : '/${p.days} days',
                billing: 'Renews automatically',
                days: p.days,
                productId: p.productId,
              ),
          ];
    plans.assignAll(items);
    selected.value =
        items.firstWhereOrNull((p) => p.id == selected.value?.id) ?? (items.length > 1 ? items[1] : items.firstOrNull);
  }

  Future<void> _loadStatus() async {
    final api = _api;
    if (api == null || !_account.isLoggedIn) return;
    try {
      final s = Map<String, dynamic>.from(await api.get('wallet/membership/'));
      autoRenewing.value = s['auto_renewing'] == true;
      activePlan.value = s['plan']?.toString() ?? '';
    } catch (_) {}
  }

  Future<void> subscribe() async {
    if (!_account.isLoggedIn) {
      Get.toNamed(AppRoutes.login);
      return;
    }
    final p = selected.value;
    if (p == null || isPaying.value) return;
    isPaying.value = true;
    final error = p.productId == null
        ? await _account.buyPlus(plan: p.name, price: p.price, days: p.days) // sample data
        : await _store.buy(p.productId!, consumable: false);
    isPaying.value = false;
    if (error != null) return toast("Membership didn't start", error);
    await _loadStatus();
    toast('Welcome to Short Story Membership 💗', 'All short stories are now unlimited.');
  }

  Future<void> restore() async {
    await _store.restore();
    await _account.syncAccount();
    await _loadStatus();
    toast('Restore purchases', isPlus ? 'Your membership is active.' : 'No active membership found.');
  }
}
