import 'dart:io';

/// Lit `.env` à la racine du dépôt. Ne journalise jamais les valeurs.
Map<String, String> loadDotEnv([File? file]) {
  final source = file ?? File('.env');
  final out = <String, String>{};
  if (!source.existsSync()) return out;
  for (final raw in source.readAsLinesSync()) {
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

String? fishApiKey(Map<String, String> env) {
  final key = env['FISH_AUDIO_API_KEY'] ?? env['FISH_API_KEY'];
  if (key == null || key.isEmpty) return null;
  return key;
}

String? deepgramApiKey(Map<String, String> env) {
  final key = env['DEEPGRAM_API_KEY'];
  if (key == null || key.isEmpty) return null;
  return key;
}
