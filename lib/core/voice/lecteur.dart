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

  /// Change à chaque lecture ou arrêt : une lecture qui n'a plus le dernier
  /// numéro ne démarre pas.
  int _demande = 0;

  /// Android refuse environ 4 000 caractères, et flutter_tts ne répond alors
  /// jamais.
  static const _longueurMax = 3900;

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
    final demande = ++_demande;
    bool annulee() => demande != _demande;
    try {
      final tts = _moteur();
      // Dès maintenant : un second toucher arrête au lieu de relancer.
      _parle.value = true;
      // Une lecture en cours ferait ignorer la nouvelle.
      await tts.stop();
      // Choisie à chaque fois : le moteur relancé par Android l'oublie.
      final voix = await _choisirVoix(tts);
      if (annulee()) return true;
      if (!voix) {
        _parle.value = false;
        return false;
      }
      _parle.value = true;
      final lu =
          await tts.speak(
            texte.length > _longueurMax
                ? texte.substring(0, _longueurMax)
                : texte,
          ) ==
          1;
      if (!lu && !annulee()) _parle.value = false;
      return lu || annulee();
    } catch (e) {
      debugPrint('Lecture impossible : $e');
      if (!annulee()) _parle.value = false;
      return annulee();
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
    final demande = ++_demande;
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (e) {
      debugPrint('Arrêt de la lecture impossible : $e');
    }
    // Une lecture demandée entre-temps garde son bouton « arrêter ».
    if (demande == _demande) _parle.value = false;
  }
}
