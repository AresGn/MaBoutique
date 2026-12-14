import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Appelle Deepgram `POST /v1/auth/grant` avec la clé serveur.
class DeepgramGrantClient {
  DeepgramGrantClient({
    required this.apiKey,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
  }) : _http = httpClient ?? http.Client();

  final String apiKey;
  final http.Client _http;
  final Duration timeout;

  static final Uri grantUri = Uri.parse(
    'https://api.deepgram.com/v1/auth/grant',
  );

  Future<GrantedToken> grant({int ttlSeconds = 30}) async {
    final response = await _http
        .post(
          grantUri,
          headers: {
            'Authorization': 'Token $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'ttl_seconds': ttlSeconds}),
        )
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DeepgramGrantException(
        statusCode: response.statusCode,
        body: response.body,
      );
    }
    final json = jsonDecode(response.body);
    if (json is! Map<String, dynamic>) {
      throw DeepgramGrantException(
        statusCode: response.statusCode,
        body: 'réponse JSON inattendue',
      );
    }
    final token = json['access_token'];
    if (token is! String || token.isEmpty) {
      throw DeepgramGrantException(
        statusCode: response.statusCode,
        body: 'access_token manquant',
      );
    }
    final expires = json['expires_in'];
    final expiresIn = expires is num ? expires.toInt() : ttlSeconds;
    return GrantedToken(accessToken: token, expiresIn: expiresIn);
  }

  void close() => _http.close();
}

class GrantedToken {
  const GrantedToken({required this.accessToken, required this.expiresIn});

  final String accessToken;
  final int expiresIn;
}

class DeepgramGrantException implements Exception {
  DeepgramGrantException({required this.statusCode, required this.body});

  final int statusCode;
  final String body;

  @override
  String toString() => 'DeepgramGrantException($statusCode): $body';
}
