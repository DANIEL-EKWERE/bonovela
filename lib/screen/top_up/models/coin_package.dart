/// A coin package as the Top Up screen shows it.
class CoinPackage {
  final String id;
  final int coins;
  final int bonus;

  /// Shown price (the store's local price in real builds).
  final String price;
  final String? tag; // e.g. "First purchase offer"

  /// Store product to buy; null in sample-data builds (no payment).
  final String? productId;

  const CoinPackage({
    required this.id,
    required this.coins,
    required this.bonus,
    required this.price,
    this.tag,
    this.productId,
  });

  int get total => coins + bonus;

  /// Sample-data builds (no API): Bonovela's packages with Nigeria prices.
  static const demo = [
    CoinPackage(id: 'c50', coins: 50, bonus: 100, price: '₦660', tag: 'First purchase offer'),
    CoinPackage(id: 'c100', coins: 100, bonus: 0, price: '₦1,510'),
    CoinPackage(id: 'c400', coins: 400, bonus: 40, price: '₦6,174'),
    CoinPackage(id: 'c1000', coins: 1000, bonus: 200, price: '₦15,450'),
    CoinPackage(id: 'c2000', coins: 2000, bonus: 600, price: '₦29,990', tag: 'First purchase offer'),
    CoinPackage(id: 'c5000', coins: 5000, bonus: 2000, price: '₦77,950'),
  ];
}
