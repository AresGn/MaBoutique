import 'package:deepgram_tokens/daily_counter.dart';
import 'package:test/test.dart';

void main() {
  test('bloque au plafond journalier', () {
    final counter = DailyCounter(clock: () => DateTime.utc(2026, 12, 14, 10));
    expect(counter.tryIncrement(2), 1);
    expect(counter.tryIncrement(2), 2);
    expect(counter.tryIncrement(2), isNull);
    expect(counter.count, 2);
  });

  test('repart à zéro le jour UTC suivant', () {
    var now = DateTime.utc(2026, 12, 14, 23, 59);
    final counter = DailyCounter(clock: () => now);
    expect(counter.tryIncrement(5), 1);
    now = DateTime.utc(2026, 12, 15, 0, 1);
    expect(counter.tryIncrement(5), 1);
  });

  test('undoLast annule le dernier appel', () {
    final counter = DailyCounter(clock: () => DateTime.utc(2026, 12, 14));
    counter.tryIncrement(10);
    counter.tryIncrement(10);
    counter.undoLast();
    expect(counter.count, 1);
  });
}
