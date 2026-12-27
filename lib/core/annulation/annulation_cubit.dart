import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/action_annulable.dart';
import '../../domain/repositories/repositories.dart';
import '../errors/app_exception.dart';

class AnnulationState extends Equatable {
  const AnnulationState({this.action, this.annulations = 0, this.erreur});

  /// Ce que le bouton « retour » annulerait.
  final ActionAnnulable? action;

  /// Augmente à chaque annulation : les écrans ouverts se rechargent.
  final int annulations;
  final String? erreur;

  @override
  List<Object?> get props => [action, annulations, erreur];
}

class AnnulationCubit extends Cubit<AnnulationState> {
  AnnulationCubit(this._repository) : super(const AnnulationState()) {
    _abonnement = _repository.changements.listen((_) => actualiser());
    actualiser();
  }

  final AnnulationRepository _repository;
  late final StreamSubscription<void> _abonnement;

  Future<void> actualiser() async {
    final action = await _repository.derniere();
    if (isClosed) return;
    emit(AnnulationState(action: action, annulations: state.annulations));
  }

  /// À n'appeler qu'après confirmation.
  Future<void> annuler(int id) async {
    try {
      await _repository.annuler(id);
      final action = await _repository.derniere();
      if (isClosed) return;
      emit(AnnulationState(action: action, annulations: state.annulations + 1));
    } catch (e) {
      if (isClosed) return;
      emit(
        AnnulationState(
          action: state.action,
          annulations: state.annulations,
          erreur: e is AppException ? e.message : e.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _abonnement.cancel();
    return super.close();
  }
}
