import 'dart:convert';
import 'dart:io';

import 'package:deepgram_tokens/config.dart';
import 'package:http/http.dart' as http;

/// Vérifie le critère d'acceptation : jeton délivré → POST /v1/listen OK.
///
/// Usage (service déjà démarré) :
///   dart run bin/verify_listen.dart [--audio chemin.mp3]
Future<void> main(List<String> args) async {
  final dotenv = File('.env');
  final rootEnv = File('../../.env');
  final env = mergeEnv(
    dotenvFile: dotenv.existsSync()
        ? dotenv
        : (rootEnv.existsSync() ? rootEnv : null),
  );

  final secret = (env['DEVICE_SECRET'] ?? '').trim();
  if (secret.isEmpty) {
    stderr.writeln('DEVICE_SECRET manquant.');
    exitCode = 64;
    return;
  }

  final base = (env['TOKEN_SERVICE_URL'] ?? 'http://127.0.0.1:8787').replaceAll(
    RegExp(r'/$'),
    '',
  );

  String? audioPath;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--audio' && i + 1 < args.length) {
      audioPath = args[i + 1];
    }
  }
  audioPath ??= _defaultAudio();
  if (audioPath == null || !File(audioPath).existsSync()) {
    stderr.writeln(
      'Fichier audio introuvable. Passez --audio chemin.mp3 '
      '(ex. corpus voice_bench).',
    );
    exitCode = 66;
    return;
  }

  final client = http.Client();
  try {
    final tokenRes = await client.post(
      Uri.parse('$base/v1/token'),
      headers: {'x-device-secret': secret},
    );
    if (tokenRes.statusCode != 200) {
      stderr.writeln('Échec jeton ${tokenRes.statusCode}: ${tokenRes.body}');
      exitCode = 1;
      return;
    }
    final tokenJson = jsonDecode(tokenRes.body) as Map<String, dynamic>;
    final accessToken = tokenJson['access_token'] as String;
    final expiresIn = tokenJson['expires_in'];
    stdout.writeln('Jeton reçu (expires_in=$expiresIn).');

    final audio = File(audioPath).readAsBytesSync();
    final listenUri = Uri.https('api.deepgram.com', '/v1/listen', {
      'model': 'nova-3',
      'language': 'fr',
      'numerals': 'true',
    });
    final listenRes = await client.post(
      listenUri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': _contentType(audioPath),
      },
      body: audio,
    );
    if (listenRes.statusCode < 200 || listenRes.statusCode >= 300) {
      stderr.writeln(
        'Échec /v1/listen ${listenRes.statusCode}: ${listenRes.body}',
      );
      exitCode = 1;
      return;
    }
    final transcript = _transcript(listenRes.body);
    stdout.writeln('POST /v1/listen OK. Transcript: "$transcript"');
  } finally {
    client.close();
  }
}

String? _defaultAudio() {
  final candidates = [
    '../../tool/voice_bench/corpus/audio/p01.mp3',
    'tool/voice_bench/corpus/audio/p01.mp3',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }
  return null;
}

String _contentType(String path) {
  if (path.endsWith('.wav')) return 'audio/wav';
  if (path.endsWith('.ogg')) return 'audio/ogg';
  return 'audio/mpeg';
}

String _transcript(String body) {
  final json = jsonDecode(body);
  if (json is! Map) return '';
  final results = json['results'];
  if (results is! Map) return '';
  final channels = results['channels'];
  if (channels is! List || channels.isEmpty) return '';
  final channel = channels.first;
  if (channel is! Map) return '';
  final alternatives = channel['alternatives'];
  if (alternatives is! List || alternatives.isEmpty) return '';
  final alternative = alternatives.first;
  if (alternative is! Map) return '';
  return (alternative['transcript'] as String?)?.trim() ?? '';
}
