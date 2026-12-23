import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Vrai quand le téléphone a un réseau. Sert seulement à griser le micro :
/// tout le reste marche hors ligne.
///
/// Faux tant que l'état n'est pas connu, pour ne jamais proposer la voix à tort.
/// Un réseau sans internet (forfait épuisé) compte comme un réseau : c'est
/// l'appel à Deepgram qui le découvrira.
class ReseauCubit extends Cubit<bool> with WidgetsBindingObserver {
  ReseauCubit({
    Future<List<ConnectivityResult>> Function()? verifier,
    Stream<List<ConnectivityResult>>? changements,
  })  : _verifier = verifier ?? Connectivity().checkConnectivity,
        super(false) {
    WidgetsBinding.instance.addObserver(this);
    _abonnement = (changements ?? Connectivity().onConnectivityChanged).listen(
      _recevoir,
      onError: (Object _) => _recevoir(const []),
    );
    actualiser();
  }

  final Future<List<ConnectivityResult>> Function() _verifier;
  late final StreamSubscription<List<ConnectivityResult>> _abonnement;

  /// Numéro de la dernière information demandée ou reçue.
  int _version = 0;

  static const _avecReseau = {
    ConnectivityResult.mobile,
    ConnectivityResult.wifi,
    ConnectivityResult.ethernet,
    ConnectivityResult.vpn,
    ConnectivityResult.satellite,
    ConnectivityResult.other,
  };

  Future<void> actualiser() async {
    final version = ++_version;
    List<ConnectivityResult> resultats;
    try {
      resultats = await _verifier();
    } catch (_) {
      resultats = const [];
    }
    // Un changement ou une vérification plus récente l'emporte.
    if (version == _version) _appliquer(resultats);
  }

  void _recevoir(List<ConnectivityResult> resultats) {
    _version++;
    _appliquer(resultats);
  }

  void _appliquer(List<ConnectivityResult> resultats) {
    if (isClosed) return;
    emit(resultats.any(_avecReseau.contains));
  }

  /// Android n'annonce pas les changements de réseau à une application en
  /// arrière-plan : on revérifie au retour.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) actualiser();
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    await _abonnement.cancel();
    return super.close();
  }
}
