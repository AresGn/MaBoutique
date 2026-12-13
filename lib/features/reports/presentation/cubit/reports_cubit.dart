import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/models/app_models.dart';
import '../../../../domain/entities/app_entities.dart';
import '../../../../domain/repositories/repositories.dart';

class ReportsState extends Equatable {
  const ReportsState({
    this.loading = false,
    this.error,
    this.dashboard = DashboardMetrics.empty,
    this.invoices = const [],
    this.salesByProduct = const [],
    this.lowStockProducts = const [],
    this.freeGoods = const [],
    this.from,
    this.to,
    this.resetSince,
    this.lastExport,
  });

  final bool loading;
  final String? error;
  final DashboardMetrics dashboard;
  final List<SaleSummary> invoices;
  final List<SalesByProductMetric> salesByProduct;
  final List<ProductView> lowStockProducts;
  final List<FreeGoodsRow> freeGoods;
  final DateTime? from;
  final DateTime? to;
  final DateTime? resetSince;
  final File? lastExport;

  ReportsState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    DashboardMetrics? dashboard,
    List<SaleSummary>? invoices,
    List<SalesByProductMetric>? salesByProduct,
    List<ProductView>? lowStockProducts,
    List<FreeGoodsRow>? freeGoods,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
    DateTime? resetSince,
    File? lastExport,
  }) {
    return ReportsState(
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      dashboard: dashboard ?? this.dashboard,
      invoices: invoices ?? this.invoices,
      salesByProduct: salesByProduct ?? this.salesByProduct,
      lowStockProducts: lowStockProducts ?? this.lowStockProducts,
      freeGoods: freeGoods ?? this.freeGoods,
      from: clearDates ? null : from ?? this.from,
      to: clearDates ? null : to ?? this.to,
      resetSince: resetSince ?? this.resetSince,
      lastExport: lastExport ?? this.lastExport,
    );
  }

  @override
  List<Object?> get props => [
        loading,
        error,
        dashboard,
        invoices,
        salesByProduct,
        lowStockProducts,
        freeGoods,
        from,
        to,
        resetSince,
        lastExport,
      ];
}

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({
    required ReportsRepository reportsRepository,
    required SalesRepository salesRepository,
  })  : _reportsRepository = reportsRepository,
        _salesRepository = salesRepository,
        super(const ReportsState());

  final ReportsRepository _reportsRepository;
  final SalesRepository _salesRepository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final dashboard = await _reportsRepository.getDashboardMetrics(since: state.resetSince);
      final salesByProduct =
          await _reportsRepository.salesByProduct(from: state.from, to: state.to);
      final lowStock = await _reportsRepository.lowStockProducts();
      final freeGoods = await _reportsRepository.freeGoods(from: state.from, to: state.to);
      final invoices = await _salesRepository.getInvoices(
        filter: InvoiceFilter(from: state.from, to: state.to),
      );

      emit(
        state.copyWith(
          loading: false,
          dashboard: dashboard,
          invoices: invoices,
          salesByProduct: salesByProduct,
          lowStockProducts: lowStock,
          freeGoods: freeGoods,
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> setRange(DateTime? from, DateTime? to) async {
    emit(state.copyWith(from: from, to: to));
    await load();
  }

  /// Applies the "reports reset" point (a Z-report style close-out): the
  /// dashboard's today/month figures, the invoice log, and reports all
  /// start counting fresh from this moment on.
  Future<void> applyResetSince(DateTime resetSince) async {
    emit(state.copyWith(resetSince: resetSince, from: resetSince, to: DateTime.now()));
    await load();
  }
}
