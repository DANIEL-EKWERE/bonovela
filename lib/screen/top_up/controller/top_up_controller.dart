import 'package:get/get.dart';

import '../../../core/services/account_service.dart';
import '../../../core/services/store_service.dart';
import '../../../widgets/ui_kit.dart';
import '../models/coin_package.dart';

class TopUpController extends GetxController {
  final _account = Get.find<AccountService>();
  final _store = Get.find<StoreService>();

  final RxList<CoinPackage> packages = <CoinPackage>[].obs;
  final Rxn<CoinPackage> selected = Rxn<CoinPackage>();
  final RxBool isPaying = false.obs;

  RxInt get coins => _account.coins;
  RxInt get bonus => _account.bonus;
  RxBool get loading => _store.loading;

  @override
  void onInit() {
    super.onInit();
    _build();
    _store.load().then((_) => _build());
  }

  /// Server packages priced by the store; the first-purchase offer replaces
  /// its package while the account hasn't used it.
  void _build() {
    final live = _store.packages;
    final items = live.isEmpty
        ? CoinPackage.demo
        : [
            for (final p in live)
              () {
                final product = _store.productFor(p);
                final first = product == p.firstProductId && product.isNotEmpty;
                return CoinPackage(
                  id: '${p.id}',
                  coins: p.coins,
                  bonus: p.bonus + (first ? p.firstBonus : 0),
                  price: _store.price(product).isNotEmpty ? _store.price(product) : '—',
                  tag: first ? 'First purchase offer' : (p.tag.isEmpty ? null : p.tag),
                  productId: product,
                );
              }(),
          ];
    packages.assignAll(items);
    final keep = items.firstWhereOrNull((p) => p.id == selected.value?.id);
    selected.value = keep ?? (items.length > 2 ? items[2] : items.firstOrNull);
  }

  Future<void> pay() async {
    final p = selected.value;
    if (p == null || isPaying.value) return;
    isPaying.value = true;
    final error = p.productId == null
        ? await _account.buyCoins(coinAmount: p.coins, bonusAmount: p.bonus, price: p.price) // sample data
        : await _store.buy(p.productId!, consumable: true);
    isPaying.value = false;
    if (error != null) return toast("Top up didn't go through", error);
    toast('Top up successful', '+${p.total} coins · +3 vouchers');
    _build(); // a used first-purchase offer turns back into the regular package
  }
}
