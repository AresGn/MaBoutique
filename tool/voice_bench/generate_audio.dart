import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ma_boutique/debug/voice_bench/corpus_loader.dart';

import 'env.dart';

/// Génère le corpus audio avec Fish Audio.
///
/// Modèle gratuit (doc Quick Start / S3 Pro) : en-tête `model: s3-pro-free`.
/// Pas de `latency: low` (interdit sur le palier gratuit).
///
/// Clé : `FISH_AUDIO_API_KEY` ou `FISH_API_KEY` dans `.env` (jamais commitée).
Future<void> main() async {
  final env = loadDotEnv();
  final apiKey = fishApiKey(env);
  if (apiKey == null) {
    stderr.writeln(
      'FISH_AUDIO_API_KEY (ou FISH_API_KEY) absente. Copiez .env.example vers .env.',
    );
    exitCode = 1;
    return;
  }

  const model = 's3-pro-free';
  final corpus = VoiceBenchCorpus.load();
  final audioDir = Directory('tool/voice_bench/corpus/audio');
  audioDir.createSync(recursive: true);

  final client = http.Client();
  final manifest = <Map<String, Object?>>[];

  try {
    for (final phrase in corpus.phrases) {
      final voice = corpus.voices.firstWhere((v) => v.id == phrase.voice);
      final outFile = File('${audioDir.path}/${phrase.id}.mp3');
      List<int> bytes;
      if (outFile.existsSync()) {
        stderr.writeln('Déjà là → ${phrase.id}');
        bytes = outFile.readAsBytesSync();
      } else {
        stderr.writeln(
          'Fish Audio $model → ${phrase.id} (${voice.label}, speed ${voice.speed})',
        );
        bytes = await _synthesize(
          client: client,
          apiKey: apiKey,
          model: model,
          text: phrase.spoken,
          referenceId: voice.referenceId,
          speed: voice.speed,
        );
        outFile.writeAsBytesSync(bytes);
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }
      manifest.add({
        'id': phrase.id,
        'voice': voice.id,
        'reference_id': voice.referenceId,
        'speed': voice.speed,
        'model': model,
        'format': 'mp3',
        'language': 'fr',
        'audio': outFile.path.replaceAll('\\', '/'),
        'bytes': bytes.length,
      });
    }
  } finally {
    client.close();
  }

  File('tool/voice_bench/corpus/manifest.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': DateTime.now().toUtc().toIso8601String(),
      'model': model,
      'endpoint': 'https://api.fish.audio/v1/tts',
      'files': manifest,
    }),
  );
  stderr.writeln(
    'OK ${manifest.length} fichiers → tool/voice_bench/corpus/audio/',
  );
}

Future<List<int>> _synthesize({
  required http.Client client,
  required String apiKey,
  required String model,
  required String text,
  required String referenceId,
  required double speed,
}) async {
  for (var attempt = 0; attempt < 5; attempt++) {
    final response = await client.post(
      Uri.parse('https://api.fish.audio/v1/tts'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'model': model,
      },
      body: jsonEncode({
        'text': text,
        'reference_id': referenceId,
        'format': 'mp3',
        'language': 'fr',
        'normalize': true,
        'prosody': {'speed': speed, 'volume': 0, 'normalize_loudness': true},
      }),
    );
    if (response.statusCode == 200) {
      final type = response.headers['content-type'] ?? '';
      if (type.contains('json')) {
        throw StateError(
          'Fish Audio a renvoyé du JSON au lieu d’audio: ${response.body}',
        );
      }
      return response.bodyBytes;
    }
    if (response.statusCode == 429 || response.statusCode == 502) {
      await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
      continue;
    }
    throw StateError('Fish Audio ${response.statusCode}: ${response.body}');
  }
  throw StateError('Fish Audio: trop de tentatives (429).');
}
