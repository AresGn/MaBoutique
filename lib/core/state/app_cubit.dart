import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/app_models.dart';
import '../../domain/repositories/repositories.dart';

/// État global : seulement les réglages de la boutique. Pas de comptes ni de
/// session : l'application a une seule utilisatrice.
class AppState extends Equatable {
  const AppState({
    required this.settings,
    this.loading = false,
    this.error,
  });

  final AppSettingsModel settings;
  final bool loading;
  final String? error;

  AppState copyWith({
    AppSettingsModel? settings,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return AppState(
      settings: settings ?? this.settings,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
    );
  }

  static const initial = AppState(settings: AppSettingsModel.fallback);

  @override
  List<Object?> get props => [settings, loading, error];
}

class AppCubit extends Cubit<AppState> {
  AppCubit({required SettingsRepository settingsRepository})
      : _settingsRepository = settingsRepository,
        super(AppState.initial);

  final SettingsRepository _settingsRepository;

  Future<void> initialize() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final settings = await _settingsRepository.getSettings();
      emit(state.copyWith(settings: settings, loading: false));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> updateSettings(AppSettingsModel settings) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await _settingsRepository.updateSettings(settings);
      final saved = await _settingsRepository.getSettings();
      emit(state.copyWith(loading: false, settings: saved));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> refreshSettings() async {
    final settings = await _settingsRepository.getSettings();
    emit(state.copyWith(settings: settings));
  }
}
