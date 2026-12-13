import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/commande_vocale.dart';
import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';
import 'package:ma_boutique/debug/voice_bench/transcription_scorer.dart';

void main() {
  late VoiceBenchCorpus corpus;
  late List<PhraseAttendue> training;

  setUpAll(() {
    corpus = VoiceBenchCorpus.load();
    training = corpus.phrases.where((p) => p.speechType != 'control').toList();
  });

  test('au moins 30 phrases hors contrôle', () {
    expect(training.length, greaterThanOrEqualTo(30));
  });

  test('au moins 10 phrases de contrôle', () {
    expect(
      corpus.phrases.where((p) => p.speechType == 'control').length,
      greaterThanOrEqualTo(10),
    );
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
    final count = training.where((p) => natural.contains(p.speechType)).length;
    expect(count / training.length, greaterThanOrEqualTo(1 / 3));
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
