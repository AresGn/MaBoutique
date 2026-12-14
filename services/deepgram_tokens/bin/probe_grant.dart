import 'dart:io';

import 'package:deepgram_tokens/config.dart';
import 'package:deepgram_tokens/deepgram_grant.dart';

/// Sonde `POST /v1/auth/grant` sans journaliser la clé.
Future<void> main() async {
  final dotenv = File('.env');
  final rootEnv = File('../../.env');
  final env = mergeEnv(
    dotenvFile: dotenv.existsSync()
        ? dotenv
        : (rootEnv.existsSync() ? rootEnv : null),
  );
  final key = (env['DEEPGRAM_API_KEY'] ?? '').trim();
  if (key.isEmpty) {
    stderr.writeln('DEEPGRAM_API_KEY manquante.');
    exitCode = 64;
    return;
  }
  final client = DeepgramGrantClient(apiKey: key);
  try {
    final token = await client.grant(ttlSeconds: 30);
    stdout.writeln(
      'OK expires_in=${token.expiresIn} '
      'access_token_len=${token.accessToken.length}',
    );
  } on DeepgramGrantException catch (e) {
    stdout.writeln('FAIL status=${e.statusCode}');
    stdout.writeln(e.body);
    if (e.statusCode == 403) {
      stdout.writeln(
        'Hint: créez une clé avec permission Member dans la console Deepgram.',
      );
    }
    exitCode = 1;
  } finally {
    client.close();
  }
}
