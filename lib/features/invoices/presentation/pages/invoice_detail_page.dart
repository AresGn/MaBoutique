import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/voice/nombre_en_lettres.dart';
import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/annulation/recharger_apres_annulation.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/confirmation.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/states.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../invoice_status.dart';

class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.saleId});

  final int saleId;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return BlocProvider(
      create: (_) => InvoiceDetailCubit(
        deps.salesRepository,
      )..load(saleId),
      child: Builder(
        builder: (context) => RechargerApresAnnulation(
          recharger: () => context.read<InvoiceDetailCubit>().load(saleId),
          child: const _InvoiceDetailView(),
        ),
      ),
    );
  }
}

class _InvoiceDetailView extends StatelessWidget {
  const _InvoiceDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appState = context.watch<AppCubit>().state;
    final settings = appState.settings;

    return BlocBuilder<InvoiceDetailCubit, InvoiceDetailState>(
      builder: (context, state) {
        if (state.loading && state.detail == null) {
          return const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: LoadingSkeleton(count: 6),
            ),
          );
        }

        final detail = state.detail;
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.tr('invoiceDetails'))),
            body: EmptyState(message: state.error ?? l10n.tr('invoiceNotFound')),
          );
        }

        final sale = detail.sale;
        final customerLabel = (sale.customerName == null || sale.customerName!.trim().isEmpty)
            ? l10n.tr('noName')
            : sale.customerName!.trim();
        final itemCount = detail.items.fold<int>(0, (sum, item) => sum + item.qty);
        final cubit = context.read<InvoiceDetailCubit>();

        return LectureEcran(
          texte: () => phrase([
            'Vente numéro ${enLettres(sale.id)}',
            if (sale.status == SaleStatus.cancelled) 'annulée',
            sale.customerName,
            for (final item in detail.items.take(maxElementsLus))
              '${quantite(item.qty)} ${item.name} à ${francs(item.price)}',
            if (detail.items.length > maxElementsLus) 'et d’autres produits',
            'Total : ${francs(sale.total)}',
            if (detail.resteDu > 0) 'reste à payer : ${francs(detail.resteDu)}',
            state.error,
          ]),
          child: Scaffold(
          appBar: AppBar(title: Text(sale.label)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      settings.storeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  invoiceStatusChip(sale),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(AppFormatters.shortDate(sale.createdAt),
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Text('${l10n.tr('customerName')}: $customerLabel'),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(l10n.tr('item'), style: Theme.of(context).textTheme.labelLarge),
                          ),
                          Expanded(
                            child: Text(l10n.tr('qty'),
                                style: Theme.of(context).textTheme.labelLarge, textAlign: TextAlign.center),
                          ),
                          Expanded(
                            child: Text(l10n.tr('price'),
                                style: Theme.of(context).textTheme.labelLarge, textAlign: TextAlign.end),
                          ),
                          Expanded(
                            child: Text(l10n.tr('total'),
                                style: Theme.of(context).textTheme.labelLarge, textAlign: TextAlign.end),
                          ),
                        ],
                      ),
                      const Divider(),
                      ...detail.items.map(
                        (item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(item.name),
                                    ),
                                    Expanded(
                                      child: Text('${item.qty}', textAlign: TextAlign.center),
                                    ),
                                    Expanded(
                                      child: Text('${item.price}',
                                          textAlign: TextAlign.end),
                                    ),
                                    Expanded(
                                      child: Text('${item.lineTotal}',
                                          textAlign: TextAlign.end),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      _totalLine(
                        context,
                        l10n.tr('total'),
                        AppFormatters.money(sale.total, currency: settings.currency),
                        bold: true,
                      ),
                      if (detail.resteDu > 0)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: EtatChip(
                            etat: EtatVisuel.alerte,
                            label: 'Reste dû : ${AppFormatters.money(detail.resteDu, currency: settings.currency)}',
                          ),
                        ),
                      _totalLine(context, l10n.tr('itemCount'), '$itemCount'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (state.working) ...[
                const SizedBox(height: AppSpacing.sm),
                const LinearProgressIndicator(),
              ],

              if (state.isCancellable) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: state.working
                      ? null
                      : () async {
                          final ok = await confirmer(
                            context,
                            DemandeConfirmation(
                              geste: Geste.annulationVente,
                              lignes: [
                                for (final item in detail.items)
                                  LigneConfirmation(
                                    nom: item.name,
                                    image: item.imagePath,
                                    quantite: item.qty,
                                  ),
                              ],
                              montant: sale.total,
                            ),
                          );
                          if (ok) await cubit.cancelInvoice();
                        },
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text('Annuler la vente'),
                ),
              ],
              if (sale.status == SaleStatus.cancelled) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Vente annulée, stock remis.',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary),
                ),
              ],
              if (state.error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ErreurTexte(state.error!),
              ],
            ],
          ),
        ),
        );
      },
    );
  }

  Widget _totalLine(BuildContext context, String label, String value, {bool bold = false}) {
    final textStyle = TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text('$label:', style: textStyle)),
          Text(value, style: textStyle),
        ],
      ),
    );
  }
}
