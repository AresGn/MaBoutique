import 'dart:io';

import 'package:deepgram_tokens/config.dart';
import 'package:deepgram_tokens/daily_counter.dart';
import 'package:deepgram_tokens/deepgram_grant.dart';
import 'package:deepgram_tokens/token_handler.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main(List<String> args) async {
  final dotenv = File('.env');
  final rootEnv = File('../../.env');
  final env = mergeEnv(
    dotenvFile: dotenv.existsSync()
        ? dotenv
        : (rootEnv.existsSync() ? rootEnv : null),
  );

  late final TokenServiceConfig config;
  try {
    config = TokenServiceConfig.fromEnvironment(env);
  } catch (e) {
    stderr.writeln(e);
    stderr.writeln(
      'Renseignez DEEPGRAM_API_KEY et DEVICE_SECRET '
      '(voir services/deepgram_tokens/.env.example).',
    );
    exitCode = 64;
    return;
  }

  final grantClient = DeepgramGrantClient(apiKey: config.deepgramApiKey);
  final counter = DailyCounter();
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(
        tokenServiceHandler(
          config: config,
          grantClient: grantClient,
          counter: counter,
        ),
      );

  final server = await shelf_io.serve(
    handler,
    InternetAddress(config.host),
    config.port,
  );
  stdout.writeln(
    'Jetons Deepgram sur http://${server.address.host}:${server.port}/v1/token',
  );
  stdout.writeln(
    'Plafond : ${config.dailyTokenLimit} appels / jour UTC. '
    'TTL demandé : ${config.ttlSeconds}s.',
  );
}
