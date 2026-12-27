import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/annulation/recharger_apres_annulation.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/states.dart';
import '../../../invoices/presentation/invoice_status.dart';
import '../cubit/reports_cubit.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final settings = context.read<AppCubit>().state.settings;
    return BlocProvider(
      create: (_) {
        final cubit = ReportsCubit(
          reportsRepository: deps.reportsRepository,
          salesRepository: deps.salesRepository,
        );
        if (settings.lastReportReset != null) {
          cubit.applyResetSince(settings.lastReportReset!);
        } else {
          cubit.load();
        }
        return cubit;
      },
      child: Builder(
        builder: (context) => RechargerApresAnnulation(
          recharger: () => context.read<ReportsCubit>().load(),
          child: const _ReportsView(),
        ),
      ),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppCubit>().state.settings;
    final currency = settings.currency;

    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        if (state.loading && state.invoices.isEmpty) {
          return const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: LoadingSkeleton(count: 8),
            ),
          );
        }

        return LectureEcran(
          texte: () => _lecture(context.read<ReportsCubit>().state),
          child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.tr('reports')),
            actions: [
              IconButton(
                onPressed: state.loading ? null : () => context.read<ReportsCubit>().load(),
                icon: const Icon(Icons.refresh),
              ),
              // Réglages et sauvegarde : pour le proche qui l'aide. Pas sur
              // l'accueil, limité à six touches.
              IconButton(
                tooltip: l10n.tr('settings'),
                onPressed: () => _ouvrir(context, '/settings'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => context.read<ReportsCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _RangeCard(state: state),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: 230,
                      child: SummaryCard(
                        title: context.l10n.tr('todaySales'),
                        value: AppFormatters.money(
                          state.dashboard.todaySales,
                          currency: currency,
                        ),
                        subtitle: '${state.dashboard.todayInvoices} ${context.l10n.tr('invoicesWord')}',
                        icon: Icons.today,
                      ),
                    ),
                    SizedBox(
                      width: 230,
                      child: SummaryCard(
                        title: context.l10n.tr('monthSales'),
                        value: AppFormatters.money(
                          state.dashboard.monthSales,
                          currency: currency,
                        ),
                        subtitle: '${state.dashboard.monthInvoices} ${context.l10n.tr('invoicesWord')}',
                        icon: Icons.calendar_month,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: state.loading
                                ? null
                                : () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(l10n.tr('resetReports')),
                                        content: Text(l10n.tr('resetReportsConfirm')),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(ctx).pop(false),
                                            child: Text(l10n.tr('cancel')),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.of(ctx).pop(true),
                                            child: Text(l10n.tr('resetReports')),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed != true || !context.mounted) return;
                                    final now = DateTime.now();
                                    final appCubit = context.read<AppCubit>();
                                    await appCubit.updateSettings(
                                      appCubit.state.settings.copyWith(lastReportReset: now),
                                    );
                                    if (!context.mounted) return;
                                    await context.read<ReportsCubit>().applyResetSince(now);
                                  },
                            icon: const Icon(Icons.restart_alt),
                            label: Text(l10n.tr('resetReports')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _BestSellersCard(state: state),
                const SizedBox(height: AppSpacing.md),
                _SalesByProductCard(state: state, currency: currency),
                const SizedBox(height: AppSpacing.md),
                _LowStockCard(state: state),
                const SizedBox(height: AppSpacing.md),
                _InvoiceHistoryCard(state: state, currency: currency),
                if (state.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ErreurTexte(state.error!),
                ],
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}

/// Une vente a pu être annulée sur l'écran ouvert : on recharge au retour.
Future<void> _ouvrir(BuildContext context, String chemin) async {
  final cubit = context.read<ReportsCubit>();
  await context.push(chemin);
  if (!cubit.isClosed) await cubit.load();
}

String _lecture(ReportsState state) {
  // Des totaux ne sont annoncés qu'après un chargement réussi.
  if (state.loading || state.error != null) {
    return phrase(['Point du jour', state.loading ? 'Chargement en cours' : state.error]);
  }
  final d = state.dashboard;
  return phrase([
    'Point du jour',
    'Aujourd’hui : ${francs(d.todaySales)}, ${ventes(d.todayInvoices)}',
    'Ce mois : ${francs(d.monthSales)}, ${ventes(d.monthInvoices)}',
    if (state.lowStockProducts.isNotEmpty)
      'Stock bas : ${state.lowStockProducts.take(maxElementsLus).map((p) => p.name).join(', ')}',
  ]);
}

class _RangeCard extends StatelessWidget {
  const _RangeCard({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final from = state.from;
    final to = state.to;
    final label = from == null || to == null
        ? context.l10n.tr('allTime')
        : '${AppFormatters.shortDate(from)} → ${AppFormatters.shortDate(to)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ActionChip(
                  label: Text(context.l10n.tr('today')),
                  onPressed: () {
                    final now = DateTime.now();
                    context
                        .read<ReportsCubit>()
                        .setRange(DateTime(now.year, now.month, now.day), now);
                  },
                ),
                ActionChip(
                  label: Text(context.l10n.tr('thisWeek')),
                  onPressed: () {
                    final now = DateTime.now();
                    context
                        .read<ReportsCubit>()
                        .setRange(now.subtract(Duration(days: now.weekday - 1)), now);
                  },
                ),
                ActionChip(
                  label: Text(context.l10n.tr('thisMonth')),
                  onPressed: () {
                    final now = DateTime.now();
                    context.read<ReportsCubit>().setRange(DateTime(now.year, now.month, 1), now);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('${context.l10n.tr('range')}: $label'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(now.year - 2),
                      lastDate: DateTime(now.year + 1),
                      initialDateRange: from != null && to != null
                          ? DateTimeRange(start: from, end: to)
                          : DateTimeRange(
                              start: DateTime(now.year, now.month, 1),
                              end: now,
                            ),
                    );
                    if (!context.mounted) return;
                    if (range != null) {
                      await context.read<ReportsCubit>().setRange(range.start, range.end);
                    }
                  },
                  icon: const Icon(Icons.date_range_outlined),
                  label: Text(context.l10n.tr('pick')),
                ),
                TextButton(
                  onPressed: () => context.read<ReportsCubit>().setRange(null, null),
                  child: Text(context.l10n.tr('reset')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BestSellersCard extends StatelessWidget {
  const _BestSellersCard({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tr('bestSellers'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (state.dashboard.bestSellers.isEmpty)
              EmptyState(message: context.l10n.tr('noSalesYet'))
            else
              ...state.dashboard.bestSellers.map(
                (seller) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(seller.productName),
                  trailing: StatusChip(label: '${seller.qty} ${context.l10n.tr('pcs')}', color: Colors.blue),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SalesByProductCard extends StatelessWidget {
  const _SalesByProductCard({
    required this.state,
    required this.currency,
  });

  final ReportsState state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final maxTotal = state.salesByProduct.isEmpty
        ? 1
        : state.salesByProduct.first.total <= 0
            ? 1
            : state.salesByProduct.first.total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tr('salesByProduct'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (state.salesByProduct.isEmpty)
              EmptyState(message: context.l10n.tr('noProductSalesInRange'))
            else
              ...state.salesByProduct.take(8).map(
                (row) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(row.productName)),
                          Text(
                            '${row.qty} ${context.l10n.tr('pcs')} • ${AppFormatters.money(row.total, currency: currency)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(value: (row.total / maxTotal).clamp(0, 1)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tr('lowStock'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (state.lowStockProducts.isEmpty)
              EmptyState(message: context.l10n.tr('allProductsHealthy'))
            else
              ...state.lowStockProducts.take(10).map(
                (product) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(product.name),
                  trailing: EtatChip.stock(
                    bas: true,
                    label: '${product.stockQty}/${product.lowStockThreshold}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceHistoryCard extends StatelessWidget {
  const _InvoiceHistoryCard({
    required this.state,
    required this.currency,
  });

  final ReportsState state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tr('invoiceHistory'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (state.invoices.isEmpty)
              EmptyState(message: context.l10n.tr('noInvoicesInRange'))
            else
              ...state.invoices.take(25).map(
                (invoice) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(invoice.label),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppFormatters.shortDate(invoice.createdAt)),
                      const SizedBox(height: 4),
                      invoiceStatusChip(invoice),
                    ],
                  ),
                  trailing: Text(AppFormatters.money(invoice.total, currency: currency)),
                  onTap: () => _ouvrir(context, '/reports/invoice/${invoice.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
