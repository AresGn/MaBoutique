import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/models/app_models.dart';
import '../../../../domain/entities/app_entities.dart';
import '../../../../domain/repositories/repositories.dart';

class InvoiceDetailState extends Equatable {
  const InvoiceDetailState({
    this.loading = false,
    this.working = false,
    this.error,
    this.detail,
  });

  final bool loading;

  /// Vrai pendant l'annulation de la vente.
  final bool working;
  final String? error;
  final SaleDetailView? detail;

  bool get isCancellable => detail?.sale.status == SaleStatus.completed;

  InvoiceDetailState copyWith({
    bool? loading,
    bool? working,
    String? error,
    bool clearError = false,
    SaleDetailView? detail,
  }) {
    return InvoiceDetailState(
      loading: loading ?? this.loading,
      working: working ?? this.working,
      error: clearError ? null : error ?? this.error,
      detail: detail ?? this.detail,
    );
  }

  @override
  List<Object?> get props => [loading, working, error, detail];
}

class InvoiceDetailCubit extends Cubit<InvoiceDetailState> {
  InvoiceDetailCubit(this._salesRepository) : super(const InvoiceDetailState());

  final SalesRepository _salesRepository;

  Future<void> load(int saleId) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final detail = await _salesRepository.getInvoiceDetail(saleId);
      if (detail == null) {
        emit(state.copyWith(loading: false, error: 'Vente introuvable'));
        return;
      }
      emit(state.copyWith(loading: false, detail: detail));
    } on AppException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  /// Annule la vente et remet ses articles en stock.
  Future<void> cancelInvoice() async {
    final detail = state.detail;
    if (detail == null || !state.isCancellable) return;

    emit(state.copyWith(working: true, clearError: true));
    try {
      await _salesRepository.cancelSale(detail.sale.id);
      await load(detail.sale.id);
      emit(state.copyWith(working: false));
    } on AppException catch (e) {
      emit(state.copyWith(working: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(working: false, error: e.toString()));
    }
  }
}
