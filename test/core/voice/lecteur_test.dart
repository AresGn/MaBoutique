import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/lecteur.dart';

/// Le canal Android est simulé : on vérifie le choix d'une voix hors ligne.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const canal = MethodChannel('flutter_tts');
  late List<MethodCall> appels;
  late List<Map<String, String>> voix;
  var francaisDisponible = 1;

  Map<String, String> v(
    String nom,
    String locale, {
    String reseau = '0',
    String features = '',
  }) => {
    'name': nom,
    'locale': locale,
    'network_required': reseau,
    'features': features,
  };

  setUp(() {
    appels = [];
    voix = [];
    francaisDisponible = 1;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (appel) async {
          appels.add(appel);
          return switch (appel.method) {
            'getVoices' => voix,
            'setLanguage' => francaisDisponible,
            _ => 1,
          };
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null),
  );

  Iterable<String> methodes() => appels.map((a) => a.method);

  test(
    'choisit une voix fr-FR installée et sans réseau, et arrête avant de lire',
    () async {
      voix = [
        v('anglaise', 'en-US'),
        v('reseau', 'fr-FR', reseau: '1'),
        v('absente', 'fr-FR', features: 'notInstalled'),
        v('canada', 'fr-CA'),
        v('locale', 'fr-FR'),
      ];
      expect(await LecteurTts().lire('deux cents francs.'), isTrue);
      expect(appels.firstWhere((a) => a.method == 'setVoice').arguments, {
        'name': 'locale',
        'locale': 'fr-FR',
      });
      expect(methodes().first, 'stop');
      expect(
        (appels.last.method, appels.last.arguments),
        ('speak', 'deux cents francs.'),
      );
    },
  );

  test(
    'rien n’est lu sans voix française hors ligne, puis elle est installée',
    () async {
      voix = [v('reseau', 'fr-FR', reseau: '1'), v('anglaise', 'en-US')];
      final lecteur = LecteurTts();
      expect(await lecteur.lire('bonjour'), isFalse);
      expect(methodes(), isNot(contains('speak')));

      voix = [v('locale', 'fr-FR')];
      expect(await lecteur.lire('bonjour'), isTrue);
    },
  );

  test(
    'un moteur sans liste de voix doit au moins connaître le français',
    () async {
      francaisDisponible = 0;
      expect(await LecteurTts().lire('bonjour'), isFalse);
      francaisDisponible = 1;
      expect(await LecteurTts().lire('bonjour'), isTrue);
    },
  );

  test('une lecture arrêtée pendant la préparation ne démarre pas', () async {
    voix = [v('locale', 'fr-FR')];
    final lecteur = LecteurTts();
    final lecture = lecteur.lire('bonjour');
    expect(
      lecteur.parle.value,
      isTrue,
      reason: 'un second toucher doit arrêter',
    );
    await lecteur.arreter();
    expect(await lecture, isTrue, reason: 'annulée, pas « sans voix »');
    expect(methodes(), isNot(contains('speak')));
    expect(lecteur.parle.value, isFalse);
  });

  test('un arrêt en retard ne masque pas la lecture suivante', () async {
    voix = [v('locale', 'fr-FR')];
    final lecteur = LecteurTts();
    await lecteur.lire('un');
    final arret = lecteur.arreter();
    final lecture = lecteur.lire('deux');
    await arret;
    expect(lecteur.parle.value, isTrue);
    await lecture;
  });

  test('la voix et la vitesse sont reprises à chaque lecture', () async {
    voix = [v('locale', 'fr-FR')];
    final lecteur = LecteurTts();
    await lecteur.lire('un');
    await lecteur.lire('deux');
    expect(methodes().where((m) => m == 'setVoice'), hasLength(2));
    expect(methodes().where((m) => m == 'setSpeechRate'), hasLength(2));
  });

  test('un texte trop long pour Android est coupé', () async {
    voix = [v('locale', 'fr-FR')];
    await LecteurTts().lire('a' * 5000);
    expect((appels.last.arguments as String).length, 3900);
  });

  test('arrêter avant toute lecture ne démarre pas le moteur', () async {
    await LecteurTts().arreter();
    expect(appels, isEmpty);
  });
}
