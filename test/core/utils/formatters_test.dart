import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/utils/formatters.dart';

void main() {
  test('les montants en FCFA s’affichent sans centimes, monnaie après', () {
    expect(AppFormatters.money(600, currency: 'FCFA'), '600 FCFA');
    // Séparateur de milliers français (espace insécable étroite).
    expect(
      AppFormatters.money(1500, currency: 'FCFA').replaceAll(RegExp(r'\s'), ' '),
      '1 500 FCFA',
    );
  });
}
