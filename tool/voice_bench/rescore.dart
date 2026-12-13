import 'dart:convert';
import 'dart:io';

import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';
import 'package:ma_boutique/debug/voice_bench/transcription_scorer.dart';

import 'transcribe.dart' as transcribe;

/// Recalcule le rapport à partir de last_run.json, sans rappeler Deepgram.
void main() {
  final corpus = VoiceBenchCorpus.load();
  final scorer = TranscriptionScorer(corpus.parser());
  final raw =
      jsonDecode(
            File('tool/voice_bench/corpus/last_run.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final byId = {for (final phrase in corpus.phrases) phrase.id: phrase};
  final scores = <PhraseScore>[];
  for (final row in (raw['results'] as List).cast<Map<String, dynamic>>()) {
    final phrase = byId[row['id'] as String];
    if (phrase == null) continue;
    scores.add(
      scorer.score(phrase: phrase, transcript: row['transcript'] as String),
    );
  }
  final report = scorer.report(scores);
  transcribe.writeMarkdown(report);
  File('tool/voice_bench/corpus/last_run.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'understood_first_try': report.understoodFirstTry,
      'by_speech_type': report.bySpeechType,
      'results': [
        for (final s in scores)
          {
            'id': s.phrase.id,
            'speech_type': s.phrase.speechType,
            'spoken': s.phrase.spoken,
            'transcript': s.transcript,
            'understood': s.understood,
            'mismatches': s.mismatches,
          },
      ],
    }),
  );
  stderr.writeln(
    'Score ${(report.understoodFirstTry * 100).toStringAsFixed(0)} % — docs/voice_bench/rapport.md',
  );
}
