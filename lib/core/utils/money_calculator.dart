import 'dart:math';

/// Calculs d'argent en entiers FCFA.
class MoneyCalculator {
  const MoneyCalculator._();

  static int lineTotal({required int unitPrice, required int qty}) => unitPrice * qty;

  static int total(Iterable<int> lineTotals) => lineTotals.fold(0, (sum, line) => sum + line);

  /// Monnaie à rendre.
  static int change({required int paid, required int total}) => max(0, paid - total);
}
