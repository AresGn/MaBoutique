import 'dart:convert';

import 'package:deepgram_tokens/config.dart';
import 'package:deepgram_tokens/daily_counter.dart';
import 'package:deepgram_tokens/deepgram_grant.dart';
import 'package:deepgram_tokens/token_handler.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late TokenServiceConfig config;
  late DailyCounter counter;

  setUp(() {
    config = const TokenServiceConfig(
      deepgramApiKey: 'dg-server-key',
      deviceSecret: 'secret-telephone',
      dailyTokenLimit: 3,
      ttlSeconds: 30,
    );
    counter = DailyCounter(clock: () => DateTime.utc(2026, 12, 14, 12));
  });

  DeepgramGrantClient grantClient({
    int status = 200,
    String body = '{"access_token":"jwt-temporaire","expires_in":30}',
  }) {
    return DeepgramGrantClient(
      apiKey: config.deepgramApiKey,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/v1/auth/grant');
        expect(request.headers['authorization'], 'Token dg-server-key');
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['ttl_seconds'], 30);
        return http.Response(body, status);
      }),
    );
  }

  test('refuse sans secret d’appareil', () async {
    final handler = tokenServiceHandler(
      config: config,
      grantClient: grantClient(),
      counter: counter,
    );
    final res = await handler(
      Request('POST', Uri.parse('http://localhost/v1/token')),
    );
    expect(res.statusCode, 401);
    expect(counter.count, 0);
  });

  test('délivre un jeton ~30 s avec le bon secret', () async {
    final handler = tokenServiceHandler(
      config: config,
      grantClient: grantClient(),
      counter: counter,
    );
    final res = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/v1/token'),
        headers: {deviceSecretHeader: 'secret-telephone'},
      ),
    );
    expect(res.statusCode, 200);
    final json = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    expect(json['access_token'], 'jwt-temporaire');
    expect(json['expires_in'], 30);
    expect(json['calls_today'], 1);
    expect(res.headers['cache-control'], 'no-store');
  });

  test('bloque au plafond journalier', () async {
    final handler = tokenServiceHandler(
      config: config,
      grantClient: grantClient(),
      counter: counter,
    );
    for (var i = 0; i < 3; i++) {
      final ok = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/v1/token'),
          headers: {deviceSecretHeader: 'secret-telephone'},
        ),
      );
      expect(ok.statusCode, 200);
    }
    final blocked = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/v1/token'),
        headers: {deviceSecretHeader: 'secret-telephone'},
      ),
    );
    expect(blocked.statusCode, 429);
  });

  test('ne compte pas un échec Deepgram dans le plafond', () async {
    final handler = tokenServiceHandler(
      config: config,
      grantClient: grantClient(status: 403, body: '{"err":"FORBIDDEN"}'),
      counter: counter,
    );
    final res = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/v1/token'),
        headers: {deviceSecretHeader: 'secret-telephone'},
      ),
    );
    expect(res.statusCode, 502);
    expect(counter.count, 0);
    final json = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    expect(json['hint'], contains('Member'));
  });

  test('ne compte pas une panne réseau dans le plafond', () async {
    final broken = DeepgramGrantClient(
      apiKey: config.deepgramApiKey,
      httpClient: MockClient((_) async {
        throw http.ClientException('connexion coupée');
      }),
    );
    final handler = tokenServiceHandler(
      config: config,
      grantClient: broken,
      counter: counter,
    );
    final res = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/v1/token'),
        headers: {deviceSecretHeader: 'secret-telephone'},
      ),
    );
    expect(res.statusCode, 502);
    expect(counter.count, 0);
    final json = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    expect(json['error'], 'échec Deepgram grant');
  });

  test('health expose le compteur', () async {
    final handler = tokenServiceHandler(
      config: config,
      grantClient: grantClient(),
      counter: counter,
    );
    counter.tryIncrement(10);
    final res = await handler(
      Request('GET', Uri.parse('http://localhost/health')),
    );
    expect(res.statusCode, 200);
    final json = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    expect(json['calls_today'], 1);
    expect(json['daily_limit'], 3);
  });
}
