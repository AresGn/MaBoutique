import 'dart:io';

/// Configuration lue depuis l'environnement (jamais depuis l'APK).
class TokenServiceConfig {
  const TokenServiceConfig({
    required this.deepgramApiKey,
    required this.deviceSecret,
    this.dailyTokenLimit = 200,
    this.host = '127.0.0.1',
    this.port = 8787,
    this.ttlSeconds = 30,
  });

  final String deepgramApiKey;
  final String deviceSecret;
  final int dailyTokenLimit;
  final String host;
  final int port;
  final int ttlSeconds;

  /// Charge la config depuis [Platform.environment], après fusion éventuelle d'un `.env`.
  factory TokenServiceConfig.fromEnvironment(Map<String, String> env) {
    final key = (env['DEEPGRAM_API_KEY'] ?? '').trim();
    final secret = (env['DEVICE_SECRET'] ?? '').trim();
    if (key.isEmpty) {
      throw StateError('DEEPGRAM_API_KEY manquante.');
    }
    if (secret.isEmpty) {
      throw StateError('DEVICE_SECRET manquant.');
    }
    return TokenServiceConfig(
      deepgramApiKey: key,
      deviceSecret: secret,
      dailyTokenLimit: _positiveInt(env['DAILY_TOKEN_LIMIT'], 200),
      host: (env['HOST'] ?? '127.0.0.1').trim(),
      port: _positiveInt(env['PORT'], 8787),
      ttlSeconds: _clampTtl(_positiveInt(env['TTL_SECONDS'], 30)),
    );
  }

  static int _positiveInt(String? raw, int fallback) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final n = int.tryParse(raw.trim());
    if (n == null || n <= 0) return fallback;
    return n;
  }

  static int _clampTtl(int seconds) {
    if (seconds < 1) return 1;
    if (seconds > 3600) return 3600;
    return seconds;
  }
}

/// Lit un fichier `.env` simple `CLE=valeur` (pas d'interpolation).
Map<String, String> loadDotEnv(File file) {
  final out = <String, String>{};
  if (!file.existsSync()) return out;
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final eq = line.indexOf('=');
    if (eq <= 0) continue;
    final key = line.substring(0, eq).trim();
    var value = line.substring(eq + 1).trim();
    if (value.length >= 2) {
      final quote = value[0];
      if ((quote == '"' || quote == "'") && value.endsWith(quote)) {
        value = value.substring(1, value.length - 1);
      }
    }
    out[key] = value;
  }
  return out;
}

/// Fusionne `.env` puis les variables d'environnement du processus (priorité au process).
Map<String, String> mergeEnv({File? dotenvFile}) {
  final merged = <String, String>{};
  if (dotenvFile != null) {
    merged.addAll(loadDotEnv(dotenvFile));
  }
  merged.addAll(Platform.environment);
  return merged;
}
