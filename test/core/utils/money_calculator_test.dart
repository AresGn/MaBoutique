import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/utils/money_calculator.dart';

void main() {
  test('le total additionne quantité × prix de chaque ligne', () {
    expect(
      MoneyCalculator.total([
        MoneyCalculator.lineTotal(unitPrice: 200, qty: 3),
        MoneyCalculator.lineTotal(unitPrice: 225, qty: 1),
      ]),
      825,
    );
    expect(MoneyCalculator.total([]), 0);
  });

  test('la monnaie à rendre n’est jamais négative', () {
    expect(MoneyCalculator.change(paid: 1000, total: 825), 175);
    expect(MoneyCalculator.change(paid: 500, total: 825), 0);
  });
}
