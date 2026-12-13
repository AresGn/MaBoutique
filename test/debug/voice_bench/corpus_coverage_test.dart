import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/commande_vocale.dart';
import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';

void main() {
  late VoiceBenchCorpus corpus;

  setUpAll(() {
    corpus = VoiceBenchCorpus.load();
  });

  test('au moins 30 phrases', () {
    expect(corpus.phrases.length, greaterThanOrEqualTo(30));
  });

  test('toutes les commandes du PRD §5 sont couvertes', () {
    final actions = corpus.phrases.map((p) => p.expected.action).toSet();
    expect(actions, containsAll(ActionVocale.values));
  });

  test('au moins un tiers avec parole naturelle', () {
    const natural = {
      'hesitation',
      'filler',
      'repetition',
      'correction',
      'long_pause',
      'incomplete',
      'hard_numbers',
    };
    final count = corpus.phrases
        .where((p) => natural.contains(p.speechType))
        .length;
    expect(count / corpus.phrases.length, greaterThanOrEqualTo(1 / 3));
  });

  test('au moins 3 voix, femmes et hommes', () {
    expect(corpus.voices.length, greaterThanOrEqualTo(3));
    expect(
      corpus.voices.map((v) => v.gender).toSet(),
      containsAll(['femme', 'homme']),
    );
    final used = corpus.phrases.map((p) => p.voice).toSet();
    expect(used.length, greaterThanOrEqualTo(3));
  });

  test('chaque phrase a un résultat attendu avec une action', () {
    for (final phrase in corpus.phrases) {
      expect(phrase.expected.action, isNotNull, reason: phrase.id);
      expect(phrase.spoken, isNotEmpty);
    }
  });
}
