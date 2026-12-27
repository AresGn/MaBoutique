import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/french_number_parser.dart';

void main() {
  group('FrenchNumberParser', () {
    test('lit les nombres du PRD en toutes lettres', () {
      expect(FrenchNumberParser.last('soixante-quinze'), 75);
      expect(FrenchNumberParser.last('quatre-vingt-quinze'), 95);
      expect(FrenchNumberParser.last('mille cinq cents'), 1500);
      expect(FrenchNumberParser.last('deux cent vingt-cinq'), 225);
      expect(FrenchNumberParser.last('deux cents'), 200);
      expect(FrenchNumberParser.last('cinq cents'), 500);
      expect(FrenchNumberParser.last('deux mille'), 2000);
      expect(FrenchNumberParser.last('trois'), 3);
      expect(FrenchNumberParser.last('dix'), 10);
    });

    test('une répétition « dix, dix » reste dix, pas vingt', () {
      expect(FrenchNumberParser.parseAll('Reçu dix, dix mesures'), [10, 10]);
      expect(FrenchNumberParser.last('Reçu dix, dix mesures'), 10);
    });

    test('la dernière valeur dite gagne après une correction', () {
      expect(FrenchNumberParser.parseAll('trois non quatre'), [3, 4]);
      expect(FrenchNumberParser.last('Vendu trois… non, quatre sachets'), 4);
      expect(FrenchNumberParser.last('cent… non, cent cinquante'), 150);
    });

    test('lit aussi les chiffres arabes de Deepgram', () {
      expect(FrenchNumberParser.last('piment à 225'), 225);
      expect(FrenchNumberParser.parseAll('vendu 3 sachets à 200'), [3, 200]);
    });

    test('dix-sept, dix-huit et dix-neuf sont un seul nombre', () {
      expect(FrenchNumberParser.parseAll('dix-sept'), [17]);
      expect(FrenchNumberParser.parseAll('dix-huit francs'), [18]);
      expect(FrenchNumberParser.parseAll('deux mille dix neuf'), [2019]);
      expect(FrenchNumberParser.parseAll('dix sept mille'), [17000]);
    });
  });
}
