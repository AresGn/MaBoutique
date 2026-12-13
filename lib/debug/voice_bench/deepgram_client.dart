import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Construit et exécute l'appel Deepgram Nova-3 (fr, numerals, keyterms).
class DeepgramClient {
  DeepgramClient({required this.apiKey, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final String apiKey;
  final http.Client _http;

  static const host = 'api.deepgram.com';
  static const path = '/v1/listen';

  Uri requestUri({required List<String> keyterms}) {
    return Uri(
      scheme: 'https',
      host: host,
      path: path,
      queryParameters: <String, List<String>>{
        'model': const ['nova-3'],
        'language': const ['fr'],
        'numerals': const ['true'],
        if (keyterms.isNotEmpty) 'keyterm': keyterms.take(50).toList(),
      },
    );
  }

  Future<String> transcribe(
    Uint8List audio, {
    required List<String> keyterms,
    String contentType = 'audio/mpeg',
  }) async {
    if (apiKey.isEmpty) {
      throw StateError('DEEPGRAM_API_KEY manquante (--dart-define).');
    }
    final response = await _http.post(
      requestUri(keyterms: keyterms),
      headers: {'Authorization': 'Token $apiKey', 'Content-Type': contentType},
      body: audio,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Deepgram ${response.statusCode}: ${response.body}');
    }
    return transcriptFromBody(response.body);
  }

  static String transcriptFromBody(String body) {
    final match = RegExp(
      r'"transcript"\s*:\s*"((?:\\.|[^"\\])*)"',
    ).firstMatch(body);
    if (match == null) return '';
    return match.group(1)!.replaceAll(r'\"', '"').replaceAll(r'\n', ' ');
  }

  void close() => _http.close();
}
