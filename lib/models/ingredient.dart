/// Ингредиент рецепта: название, количество и единица измерения.
class Ingredient {
  const Ingredient(this.name, {this.quantity, this.unit = ''});

  /// Разбирает строку вида «Мука — 200 г», «Яйца - 2 шт» или «Соль — по вкусу».
  /// Если тире нет, вся строка считается названием.
  factory Ingredient.parse(String line) {
    final text = line.trim();
    final match = _linePattern.firstMatch(text);
    if (match == null) return Ingredient(text);

    final name = match.group(1)!.trim();
    final amount = match.group(2)!.trim();

    final numberMatch = _amountPattern.firstMatch(amount);
    if (numberMatch == null) {
      // Например, «по вкусу» — количества нет, только текст.
      return Ingredient(name, unit: amount);
    }
    final quantity = double.parse(numberMatch.group(1)!.replaceAll(',', '.'));
    return Ingredient(name, quantity: quantity, unit: numberMatch.group(2)!.trim());
  }

  static final RegExp _linePattern = RegExp(r'^(.+?)\s+[—–-]\s+(.+)$');
  static final RegExp _amountPattern = RegExp(r'^(\d+(?:[.,]\d+)?)\s*(.*)$');

  final String name;

  /// null — количество не задано (например, «по вкусу»).
  final double? quantity;
  final String unit;

  /// Количество с учётом числа порций.
  /// [factor] = новые порции / порции в рецепте.
  String amountFor(double factor) {
    final q = quantity;
    if (q == null) return unit;
    return '${formatQuantity(q * factor)} $unit'.trim();
  }

  @override
  String toString() => '$name — ${amountFor(1)}';
}

/// 2.0 → «2», 1.5 → «1,5», 0.333 → «0,3».
String formatQuantity(double value) {
  final rounded = (value * 10).round() / 10;
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  return rounded.toStringAsFixed(1).replaceAll('.', ',');
}
