/// Lit les nombres français (lettres ou chiffres) dans une phrase.
///
/// Quand plusieurs nombres apparaissent, le dernier nombre complet gagne
/// (règle « trois… non, quatre » du banc d'essai E8-S1).
class FrenchNumberParser {
  FrenchNumberParser._();

  static const _units = <String, int>{
    'zero': 0,
    'zéro': 0,
    'un': 1,
    'une': 1,
    'deux': 2,
    'trois': 3,
    'quatre': 4,
    'cinq': 5,
    'six': 6,
    'sept': 7,
    'huit': 8,
    'neuf': 9,
    'dix': 10,
    'onze': 11,
    'douze': 12,
    'treize': 13,
    'quatorze': 14,
    'quinze': 15,
    'seize': 16,
  };

  static const _tens = <String, int>{
    'vingt': 20,
    'trente': 30,
    'quarante': 40,
    'cinquante': 50,
    'soixante': 60,
  };

  static final _digit = RegExp(r'^\d+$');
  static final _splitter = RegExp(r"[^\p{L}\p{N}]+", unicode: true);

  /// Tous les nombres, dans l'ordre d'apparition.
  static List<int> parseAll(String text) {
    final tokens = _tokenize(text);
    if (tokens.isEmpty) return const [];

    final numbers = <int>[];
    var i = 0;
    while (i < tokens.length) {
      final parsed = _parseAt(tokens, i);
      if (parsed == null) {
        i += 1;
        continue;
      }
      numbers.add(parsed.value);
      i = parsed.nextIndex;
    }
    return numbers;
  }

  /// Dernier nombre complet, ou `null`.
  static int? last(String text) {
    final all = parseAll(text);
    return all.isEmpty ? null : all.last;
  }

  static List<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll('œ', 'oe')
        .split(_splitter)
        .where((token) => token.isNotEmpty)
        .toList();
  }

  static _Parsed? _parseAt(List<String> tokens, int start) {
    if (start >= tokens.length) return null;
    if (_digit.hasMatch(tokens[start])) {
      return _Parsed(int.parse(tokens[start]), start + 1);
    }
    if (!_isNumberWord(tokens[start])) return null;

    var total = 0;
    var current = 0;
    var i = start;
    var consumed = false;
    var lastWasTen = false;

    while (i < tokens.length) {
      final token = tokens[i];

      if (_digit.hasMatch(token)) {
        if (consumed) break;
        return _Parsed(int.parse(token), i + 1);
      }

      if (token == 'et') {
        i += 1;
        continue;
      }

      if (token == 'mille') {
        total += (current == 0 ? 1 : current) * 1000;
        current = 0;
        consumed = true;
        lastWasTen = false;
        i += 1;
        continue;
      }

      if (token == 'cent' || token == 'cents') {
        current = (current == 0 ? 1 : current) * 100;
        consumed = true;
        lastWasTen = false;
        i += 1;
        continue;
      }

      if (token == 'quatre' &&
          i + 1 < tokens.length &&
          (tokens[i + 1] == 'vingt' || tokens[i + 1] == 'vingts')) {
        current += 80;
        consumed = true;
        lastWasTen = true;
        i += 2;
        continue;
      }

      final ten = _tens[token];
      if (ten != null) {
        if (consumed && lastWasTen) break;
        var value = ten;
        if (token == 'soixante' && i + 1 < tokens.length) {
          final next = tokens[i + 1];
          if (next == 'dix') {
            value = 70;
            i += 1;
          } else if (_units.containsKey(next) &&
              (_units[next]! >= 11 && _units[next]! <= 16)) {
            value = 60 + _units[next]!;
            i += 1;
          }
        }
        current += value;
        consumed = true;
        lastWasTen = true;
        i += 1;
        continue;
      }

      if (token == 'vingt' && current % 100 == 80) {
        i += 1;
        continue;
      }

      final unit = _units[token];
      if (unit != null) {
        // « dix-sept », « dix-huit », « dix-neuf » : un seul nombre.
        final dixEt = i > start && tokens[i - 1] == 'dix' && unit >= 7 && unit <= 9;
        if (consumed && current >= 1 && current <= 16 && !lastWasTen && !dixEt) {
          break;
        }
        if (current % 100 == 80 && unit == 10) {
          current += 10;
        } else if (current % 100 == 80 && unit >= 11 && unit <= 16) {
          current += unit;
        } else {
          current += unit;
        }
        consumed = true;
        lastWasTen = false;
        i += 1;
        continue;
      }

      break;
    }

    if (!consumed) return null;
    return _Parsed(total + current, i);
  }

  static bool _isNumberWord(String token) {
    return _units.containsKey(token) ||
        _tens.containsKey(token) ||
        token == 'cent' ||
        token == 'cents' ||
        token == 'mille' ||
        token == 'vingt' ||
        token == 'vingts';
  }
}

class _Parsed {
  const _Parsed(this.value, this.nextIndex);

  final int value;
  final int nextIndex;
}
