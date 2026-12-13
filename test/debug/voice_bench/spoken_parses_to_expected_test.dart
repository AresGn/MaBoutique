import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';
import 'package:ma_boutique/debug/voice_bench/transcription_scorer.dart';

void main() {
  test('le texte prononcé, lu parfaitement, donne le résultat attendu', () {
    final corpus = VoiceBenchCorpus.load();
    final scorer = TranscriptionScorer(corpus.parser());
    final failures = <String>[];
    for (final phrase in corpus.phrases) {
      final score = scorer.score(phrase: phrase, transcript: phrase.spoken);
      if (!score.understood) {
        failures.add(
          '${phrase.id}: ${score.mismatches} ← « ${phrase.spoken} »',
        );
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
