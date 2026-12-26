/// An amount and unit read from what a donor typed, such as "6 kg".
class FoodQuantity {
  const FoodQuantity(this.amount, this.unit);

  final double amount;
  final String unit;

  static const String defaultUnit = 'units';

  factory FoodQuantity.parse(String text) {
    final match = RegExp(r'(\d+(?:\.\d+)?)\s*([a-zA-Z]+)?').firstMatch(text);
    if (match == null) return const FoodQuantity(0, defaultUnit);
    return FoodQuantity(
      double.parse(match.group(1)!),
      match.group(2)?.toLowerCase() ?? defaultUnit,
    );
  }

  /// Whole amounts are shown without a decimal point.
  @override
  String toString() {
    final number = amount == amount.roundToDouble() ? amount.toInt().toString() : amount.toString();
    return '$number $unit';
  }
}
