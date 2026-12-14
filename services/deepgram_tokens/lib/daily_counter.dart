/// Compteur d'appels par jour UTC, en mémoire — pas de base de données.
class DailyCounter {
  DailyCounter({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  String? _dayKey;
  int _count = 0;

  int get count {
    _rollIfNeeded();
    return _count;
  }

  /// Incrémente et renvoie le nouveau total. Retourne `null` si le plafond est atteint.
  int? tryIncrement(int dailyLimit) {
    _rollIfNeeded();
    if (_count >= dailyLimit) return null;
    _count += 1;
    return _count;
  }

  /// Annule le dernier incrément du jour (ex. échec Deepgram).
  void undoLast() {
    _rollIfNeeded();
    if (_count > 0) _count -= 1;
  }

  void resetForTest({required String dayKey, required int count}) {
    _dayKey = dayKey;
    _count = count;
  }

  void _rollIfNeeded() {
    final key = _utcDayKey(_clock());
    if (_dayKey != key) {
      _dayKey = key;
      _count = 0;
    }
  }

  static String _utcDayKey(DateTime now) {
    final utc = now.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
