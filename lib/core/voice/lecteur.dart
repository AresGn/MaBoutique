import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lecture à haute voix.
abstract class Lecteur {
  /// Vrai pendant la lecture.
  ValueListenable<bool> get parle;

  /// Rend `false` si le téléphone n'a pas de voix française hors ligne.
  Future<bool> lire(String texte);

  Future<void> arreter();
}

/// La voix française du téléphone, sans internet (PRD §7).
class LecteurTts implements Lecteur {
  LecteurTts([FlutterTts Function()? creer]) : _creer = creer ?? FlutterTts.new;

  final FlutterTts Function() _creer;
  final ValueNotifier<bool> _parle = ValueNotifier(false);

  /// Créé à la première lecture seulement.
  FlutterTts? _tts;
  bool _pret = false;

  @override
  ValueListenable<bool> get parle => _parle;

  FlutterTts _moteur() {
    return _tts ??= _creer()
      ..setStartHandler(() => _parle.value = true)
      ..setCompletionHandler(() => _parle.value = false)
      ..setCancelHandler(() => _parle.value = false)
      ..setErrorHandler((_) => _parle.value = false);
  }

  @override
  Future<bool> lire(String texte) async {
    try {
      final tts = _moteur();
      // Une lecture en cours ferait ignorer la nouvelle.
      await tts.stop();
      // Tant que la voix manque, on revérifie : elle a pu être installée.
      _pret = _pret || await _choisirVoix(tts);
      if (!_pret) return false;
      _parle.value = true;
      final lu = await tts.speak(texte) == 1;
      if (!lu) _parle.value = false;
      return lu;
    } catch (e) {
      debugPrint('Lecture impossible : $e');
      _parle.value = false;
      return false;
    }
  }

  /// Une voix française installée qui ne demande pas le réseau, de France de
  /// préférence.
  Future<bool> _choisirVoix(FlutterTts tts) async {
    final voix = [
      for (final v in (await tts.getVoices as List?) ?? const [])
        Map<String, String>.from(v as Map),
    ];
    // Certains moteurs ne listent pas leurs voix.
    if (voix.isEmpty) {
      if (await tts.setLanguage('fr-FR') != 1) return false;
    } else {
      final locales = voix.where(
        (v) =>
            (v['locale'] ?? '').toLowerCase().startsWith('fr') &&
            v['network_required'] != '1' &&
            !(v['features'] ?? '').contains('notInstalled'),
      );
      if (locales.isEmpty) return false;
      final choisie = locales.firstWhere(
        (v) => v['locale'] == 'fr-FR',
        orElse: () => locales.first,
      );
      if (await tts.setVoice({
            'name': choisie['name']!,
            'locale': choisie['locale']!,
          }) !=
          1) {
        return false;
      }
    }
    // Un peu plus lent que la normale (0,5 sur Android).
    await tts.setSpeechRate(0.45);
    return true;
  }

  @override
  Future<void> arreter() async {
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (e) {
      debugPrint('Arrêt de la lecture impossible : $e');
    }
    _parle.value = false;
  }
}
