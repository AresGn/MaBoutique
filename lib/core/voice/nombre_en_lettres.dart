/// Écrit les nombres en toutes lettres, pour la lecture à haute voix. La
/// lecture dans l'autre sens est dans `french_number_parser.dart`.
library;

const _petits = [
  'zéro',
  'un',
  'deux',
  'trois',
  'quatre',
  'cinq',
  'six',
  'sept',
  'huit',
  'neuf',
  'dix', //
  'onze',
  'douze',
  'treize',
  'quatorze',
  'quinze',
  'seize',
  'dix-sept',
  'dix-huit',
  'dix-neuf',
];

const _dizaines = {
  2: 'vingt',
  3: 'trente',
  4: 'quarante',
  5: 'cinquante',
  6: 'soixante',
};

/// [feminin] accorde le « un » final : « vingt et une mesures ».
String enLettres(int nombre, {bool feminin = false}) {
  if (nombre < 0) return 'moins ${enLettres(-nombre, feminin: feminin)}';
  if (nombre == 0) return _petits[0];

  final parties = <String>[];
  var reste = nombre;
  for (final (valeur, nom) in const [
    (1000000000, 'milliard'),
    (1000000, 'million'),
  ]) {
    final combien = reste ~/ valeur;
    if (combien == 0) continue;
    reste %= valeur;
    parties.add('${enLettres(combien)} $nom${combien > 1 ? 's' : ''}');
  }

  final milliers = reste ~/ 1000;
  reste %= 1000;
  if (milliers > 0) {
    // « mille » est invariable, et « cent » et « vingt » le restent devant lui.
    parties.add(
      milliers == 1
          ? 'mille'
          : '${_sousMille(milliers, accorder: false)} mille',
    );
  }
  if (reste > 0) parties.add(_sousMille(reste, accorder: true));

  final texte = parties.join(' ');
  if (feminin && RegExp(r'(^|[ -])un$').hasMatch(texte)) return '${texte}e';
  return texte;
}

String _sousMille(int n, {required bool accorder}) {
  final centaines = n ~/ 100;
  final reste = n % 100;
  if (centaines == 0) return _sousCent(reste, accorder: accorder);

  final cent = centaines == 1 ? 'cent' : '${_petits[centaines]} cent';
  if (reste > 0) return '$cent ${_sousCent(reste, accorder: accorder)}';
  return centaines > 1 && accorder ? '${cent}s' : cent;
}

String _sousCent(int n, {required bool accorder}) {
  if (n < 20) return _petits[n];
  var dizaine = n ~/ 10;
  var unite = n % 10;
  // Soixante-dix et quatre-vingt-dix comptent à partir de dix.
  if (dizaine == 7 || dizaine == 9) {
    dizaine -= 1;
    unite += 10;
  }
  if (dizaine == 8) {
    if (unite == 0) return accorder ? 'quatre-vingts' : 'quatre-vingt';
    return 'quatre-vingt-${_petits[unite]}';
  }
  final mot = _dizaines[dizaine]!;
  if (unite == 0) return mot;
  if (unite == 1 || unite == 11) return '$mot et ${_petits[unite]}';
  return '$mot-${_petits[unite]}';
}
