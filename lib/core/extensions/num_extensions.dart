extension PriceX on double {
  /// 12.5 -> "$12.50"
  String toPrice() => '\$${toStringAsFixed(2)}';
}
