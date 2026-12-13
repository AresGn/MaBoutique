import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/debug/voice_bench/deepgram_client.dart';

void main() {
  test(
    'l’URL Deepgram fixe Nova-3, le français, les chiffres et les keyterms',
    () {
      final client = DeepgramClient(apiKey: 'test-key');
      final uri = client.requestUri(keyterms: ['piment', 'Maman Afi']);
      expect(uri.host, 'api.deepgram.com');
      expect(uri.path, '/v1/listen');
      expect(uri.queryParameters['model'], 'nova-3');
      expect(uri.queryParameters['language'], 'fr');
      expect(uri.queryParameters['numerals'], 'true');
      expect(uri.queryParametersAll['keyterm'], ['piment', 'Maman Afi']);
    },
  );

  test('extrait le transcript du JSON Deepgram', () {
    const body =
        '{"results":{"channels":[{"alternatives":[{"transcript":"vendu 3 sachets"}]}]}}';
    expect(DeepgramClient.transcriptFromBody(body), 'vendu 3 sachets');
  });
}
