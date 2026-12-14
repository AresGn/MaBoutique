import 'dart:async';

import 'package:deepgram_tokens/deepgram_grant.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('applique un délai maximal sur /auth/grant', () async {
    final client = DeepgramGrantClient(
      apiKey: 'dg-key',
      timeout: const Duration(milliseconds: 50),
      httpClient: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{"access_token":"late"}', 200);
      }),
    );

    await expectLater(client.grant(), throwsA(isA<TimeoutException>()));
  });
}
