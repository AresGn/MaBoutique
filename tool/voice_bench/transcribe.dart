import 'dart:convert';
import 'dart:io';

import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';
import 'package:ma_boutique/debug/voice_bench/deepgram_client.dart';
import 'package:ma_boutique/debug/voice_bench/transcription_scorer.dart';

import 'env.dart';

/// Transcrit le corpus avec Deepgram Nova-3 et écrit docs/voice_bench/rapport.md.
Future<void> main() async {
  final env = loadDotEnv();
  final apiKey = deepgramApiKey(env);
  if (apiKey == null) {
    stderr.writeln('DEEPGRAM_API_KEY absente dans .env');
    exitCode = 1;
    return;
  }

  final corpus = VoiceBenchCorpus.load();
  final scorer = TranscriptionScorer(corpus.parser());
  final deepgram = DeepgramClient(apiKey: apiKey);
  final scores = <PhraseScore>[];

  try {
    for (final phrase in corpus.phrases) {
      final audio = File('tool/voice_bench/corpus/audio/${phrase.id}.mp3');
      if (!audio.existsSync()) {
        stderr.writeln(
          'Audio manquant: ${audio.path} — lancez generate_audio.dart',
        );
        exitCode = 1;
        return;
      }
      stderr.writeln('Deepgram ← ${phrase.id}');
      final transcript = await deepgram.transcribe(
        audio.readAsBytesSync(),
        keyterms: corpus.keyterms,
      );
      scores.add(scorer.score(phrase: phrase, transcript: transcript));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  } finally {
    deepgram.close();
  }

  final report = scorer.report(scores);
  writeMarkdown(report);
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

void writeMarkdown(BenchReport report) {
  final buf = StringBuffer()
    ..writeln('# Rapport du banc d’essai de transcription')
    ..writeln()
    ..writeln('Généré le ${DateTime.now().toUtc().toIso8601String()}.')
    ..writeln()
    ..writeln(
      'Voix : Fish Audio `s3-pro-free`. Transcription : Deepgram Nova-3 (`language=fr`, `numerals=true`, keyterms).',
    )
    ..writeln()
    ..writeln(
      'Ce score mesure Deepgram + mots-clés + lecteur de nombres, **pas** la voix réelle de l’utilisatrice (voir #50). Les phrases `control` n’ont pas servi à régler le parseur.',
    )
    ..writeln()
    ..writeln('## Score global')
    ..writeln()
    ..writeln('| | |')
    ..writeln('| --- | --- |')
    ..writeln('| Phrases d’entraînement | ${report.trainingScores.length} |')
    ..writeln(
      '| Compris du premier coup | **${(report.understoodFirstTry * 100).toStringAsFixed(0)} %** (${report.trainingScores.where((s) => s.understood).length}/${report.trainingScores.length}) |',
    );
  if (report.understoodControl != null) {
    buf.writeln('| Phrases de contrôle | ${report.controlScores.length} |');
    buf.writeln(
      '| Contrôle (jamais utilisées pour régler le parseur) | **${(report.understoodControl! * 100).toStringAsFixed(0)} %** (${report.controlScores.where((s) => s.understood).length}/${report.controlScores.length}) |',
    );
  }
  buf
    ..writeln()
    ..writeln('## Par type d’hésitation')
    ..writeln()
    ..writeln('| Type | Score |')
    ..writeln('| --- | --- |');
  final types = report.bySpeechType.keys.toList()..sort();
  for (final type in types) {
    final pct = (report.bySpeechType[type]! * 100).toStringAsFixed(0);
    buf.writeln('| $type | $pct % |');
  }
  buf
    ..writeln()
    ..writeln('## Phrases mal comprises')
    ..writeln();
  final failures = report.failures;
  if (failures.isEmpty) {
    buf.writeln('Aucune.');
  } else {
    buf.writeln('| Id | Type | Prononcé | Compris | Écarts |');
    buf.writeln('| --- | --- | --- | --- | --- |');
    for (final s in failures) {
      buf.writeln(
        '| ${s.phrase.id} | ${s.phrase.speechType} | ${s.phrase.spoken} | ${s.transcript} | ${s.mismatches.join(', ')} |',
      );
    }
  }
  buf
    ..writeln()
    ..writeln('## Détail')
    ..writeln()
    ..writeln('| Id | Type | Prononcé | Compris | OK |')
    ..writeln('| --- | --- | --- | --- | --- |');
  for (final s in report.scores) {
    buf.writeln(
      '| ${s.phrase.id} | ${s.phrase.speechType} | ${s.phrase.spoken} | ${s.transcript} | ${s.understood ? 'oui' : 'non'} |',
    );
  }
  Directory('docs/voice_bench').createSync(recursive: true);
  File('docs/voice_bench/rapport.md').writeAsStringSync(buf.toString());
}
