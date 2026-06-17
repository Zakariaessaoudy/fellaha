class CartSummary {
  final int count;

  CartSummary({required this.count});

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    return CartSummary(count: (json['count'] as int?) ?? 0);
  }
}
