import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'config.dart';
import 'daily_counter.dart';
import 'deepgram_grant.dart';

const deviceSecretHeader = 'x-device-secret';

/// Construit le handler HTTP du service de jetons.
Handler tokenServiceHandler({
  required TokenServiceConfig config,
  required DeepgramGrantClient grantClient,
  required DailyCounter counter,
}) {
  return (Request request) async {
    if (request.method == 'GET' && request.url.path == 'health') {
      return Response.ok(
        jsonEncode({
          'ok': true,
          'calls_today': counter.count,
          'daily_limit': config.dailyTokenLimit,
        }),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (request.method != 'POST' || request.url.path != 'v1/token') {
      return Response.notFound(
        jsonEncode({'error': 'introuvable'}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    final secret = request.headers[deviceSecretHeader];
    if (secret == null || secret != config.deviceSecret) {
      return Response(
        401,
        body: jsonEncode({'error': 'appareil non autorisé'}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    final used = counter.tryIncrement(config.dailyTokenLimit);
    if (used == null) {
      return Response(
        429,
        body: jsonEncode({
          'error': 'plafond journalier atteint',
          'daily_limit': config.dailyTokenLimit,
        }),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    try {
      final granted = await grantClient.grant(ttlSeconds: config.ttlSeconds);
      return Response.ok(
        jsonEncode({
          'access_token': granted.accessToken,
          'expires_in': granted.expiresIn,
          'calls_today': used,
          'daily_limit': config.dailyTokenLimit,
        }),
        headers: {
          'content-type': 'application/json; charset=utf-8',
          'cache-control': 'no-store',
        },
      );
    } on DeepgramGrantException catch (e) {
      // Ne brûle pas le quota journalier sur une panne amont.
      counter.undoLast();
      final hint = e.statusCode == 403
          ? 'La clé serveur doit avoir au moins la permission Member '
                '(console Deepgram → API Keys → Advanced).'
          : null;
      return Response(
        502,
        body: jsonEncode({
          'error': 'échec Deepgram grant',
          'upstream_status': e.statusCode,
          'hint': ?hint,
        }),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    } on Object {
      // Réseau, timeout, JSON invalide, etc. : même politique que ci-dessus.
      counter.undoLast();
      return Response(
        502,
        body: jsonEncode({'error': 'échec Deepgram grant'}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
  };
}
