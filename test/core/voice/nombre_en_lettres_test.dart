import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/french_number_parser.dart';
import 'package:ma_boutique/core/voice/nombre_en_lettres.dart';
import 'package:ma_boutique/core/voice/phrases.dart';

void main() {
  test('les pièges du français', () {
    const attendus = {
      0: 'zéro',
      1: 'un',
      17: 'dix-sept',
      21: 'vingt et un',
      70: 'soixante-dix',
      71: 'soixante et onze',
      77: 'soixante-dix-sept',
      80: 'quatre-vingts',
      81: 'quatre-vingt-un',
      91: 'quatre-vingt-onze',
      99: 'quatre-vingt-dix-neuf',
      100: 'cent',
      101: 'cent un',
      200: 'deux cents',
      225: 'deux cent vingt-cinq',
      280: 'deux cent quatre-vingts',
      1000: 'mille',
      1500: 'mille cinq cents',
      2000: 'deux mille',
      80000: 'quatre-vingt mille',
      200000: 'deux cent mille',
      1000000: 'un million',
      200000000: 'deux cents millions',
      -5: 'moins cinq',
    };
    for (final MapEntry(:key, :value) in attendus.entries) {
      expect(enLettres(key), value, reason: '$key');
    }
  });

  test('de 0 à 100 000, le lecteur de nombres relit ce qui est écrit', () {
    final faux = [
      for (var n = 0; n <= 100000; n++)
        if (FrenchNumberParser.last(enLettres(n)) != n)
          '$n « ${enLettres(n)} »',
    ];
    expect(faux, isEmpty);
  });

  test('les montants se disent avec « francs »', () {
    expect(francs(0), 'zéro franc');
    expect(francs(1), 'un franc');
    expect(francs(600), 'six cents francs');
    expect(francs(1000000), 'un million de francs');
    expect(francs(1000200), 'un million deux cents francs');
  });

  test('les quantités s’accordent avec l’unité', () {
    expect(quantite(1, 'mesure'), 'une mesure');
    expect(quantite(21, 'mesure'), 'vingt et une mesures');
    expect(quantite(3, 'sachet'), 'trois sachets');
    expect(quantite(2, 'tas'), 'deux tas');
    expect(quantite(1, 'kilo'), 'un kilo');
    expect(quantite(4), 'quatre');
    expect(ventes(0), 'aucune vente');
    expect(ventes(21), 'vingt et une ventes');
  });

  test('les bouts de phrase sont séparés par des pauses', () {
    expect(
      phrase(['Vendre.', null, ' ', 'Total : six cents francs']),
      'Vendre. Total : six cents francs.',
    );
    expect(phrase([]), '');
  });
}
