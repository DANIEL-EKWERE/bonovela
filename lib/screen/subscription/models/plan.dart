/// A Short Story Membership plan as the screen shows it.
class SubscriptionPlan {
  final String id;
  final String name;

  /// Shown price (the store's local price in real builds).
  final String price;
  final String? oldPrice;
  final String period; // shown under the price
  final String billing;
  final int days;
  final String? badge;

  /// Store subscription to buy; null in sample-data builds (no payment).
  final String? productId;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    this.oldPrice,
    required this.period,
    required this.billing,
    required this.days,
    this.badge,
    this.productId,
  });

  /// Sample-data builds (no API): Bonovela's plans with Nigeria prices.
  static const demo = [
    SubscriptionPlan(id: 'day', name: 'Daily', price: '₦2,200', period: '/24 hours', billing: 'Renews daily', days: 1),
    SubscriptionPlan(id: 'week', name: 'Weekly', price: '₦15,500', period: '/7 days', billing: 'Renews weekly', days: 7),
    SubscriptionPlan(
      id: 'month',
      name: 'Monthly',
      price: '₦34,500',
      period: '/30 days',
      billing: 'Renews monthly',
      days: 30,
    ),
  ];
}
