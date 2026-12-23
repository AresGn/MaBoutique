import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StreamController<List<ConnectivityResult>> changements;
  setUp(() => changements = StreamController(sync: true));
  tearDown(() => changements.close());

  ReseauCubit creer(Future<List<ConnectivityResult>> Function() verifier) {
    final cubit = ReseauCubit(verifier: verifier, changements: changements.stream);
    addTearDown(cubit.close);
    return cubit;
  }

  test('hors ligne tant que l’état est inconnu, puis suit le réseau', () async {
    final cubit = creer(() async => [ConnectivityResult.wifi]);
    expect(cubit.state, isFalse);
    await pumpEventQueue();
    expect(cubit.state, isTrue);

    changements.add([ConnectivityResult.none]);
    expect(cubit.state, isFalse);
    changements.add([ConnectivityResult.mobile]);
    expect(cubit.state, isTrue);
    changements.add([ConnectivityResult.bluetooth]);
    expect(cubit.state, isFalse);
  });

  test('une vérification lente n’écrase pas un changement plus récent', () async {
    final verification = Completer<List<ConnectivityResult>>();
    final cubit = creer(() => verification.future);
    changements.add([ConnectivityResult.none]);
    verification.complete([ConnectivityResult.wifi]);
    await pumpEventQueue();
    expect(cubit.state, isFalse);
  });

  test('une vérification en erreur laisse le micro grisé', () async {
    final cubit = creer(() async => throw Exception('indisponible'));
    await pumpEventQueue();
    expect(cubit.state, isFalse);
  });

  test('revérifie au retour dans l’application', () async {
    var resultat = [ConnectivityResult.none];
    final cubit = creer(() async => resultat);
    await pumpEventQueue();
    resultat = [ConnectivityResult.wifi];
    cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await pumpEventQueue();
    expect(cubit.state, isTrue);
  });

  test('une ancienne vérification ne remplace pas la plus récente', () async {
    final demandes = <Completer<List<ConnectivityResult>>>[];
    final cubit = creer(() => (demandes..add(Completer())).last.future);
    cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
    demandes[0].complete([ConnectivityResult.wifi]);
    await pumpEventQueue();
    demandes[1].complete([ConnectivityResult.none]);
    await pumpEventQueue();
    expect(cubit.state, isFalse);
  });

  test('une liaison satellite compte comme un réseau', () async {
    final cubit = creer(() async => [ConnectivityResult.satellite]);
    await pumpEventQueue();
    expect(cubit.state, isTrue);
  });
}
