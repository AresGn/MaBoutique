import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../core/widgets/haut_parleur.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/annulation/recharger_apres_annulation.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/money_calculator.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/confirmation.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/states.dart';
import '../cubit/pos_cubit.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/product_tile.dart';

class PosPage extends StatelessWidget {
  const PosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return BlocProvider(
      create: (context) => PosCubit(
        productRepository: deps.productRepository,
        salesRepository: deps.salesRepository,
      )..load(),
      child: Builder(
        builder: (context) => RechargerApresAnnulation(
          recharger: () => context.read<PosCubit>().apresAnnulation(),
          child: const _PosView(),
        ),
      ),
    );
  }
}

class _PosView extends StatelessWidget {
  const _PosView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appState = context.watch<AppCubit>().state;

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        if (state.loading && state.products.isEmpty) {
          return const Scaffold(body: Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingSkeleton()));
        }

        return LectureEcran(
          texte: () => _lecture(context.read<PosCubit>().state),
          child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.tr('pos')),
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                AppTextField(
                  hint: l10n.tr('searchProducts'),
                  onChanged: (value) => context.read<PosCubit>().updateFilter(search: value),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {},
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        label: Text(context.l10n.tr('all')),
                        selected: state.filter.categoryId == null,
                        onSelected: (_) => context.read<PosCubit>().updateFilter(categoryId: -1),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ...state.categories.map(
                        (category) => Padding(
                          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                          child: FilterChip(
                            label: Text(category.name),
                            selected: state.filter.categoryId == category.id,
                            onSelected: (_) => context.read<PosCubit>().updateFilter(categoryId: category.id),
                          ),
                        ),
                      ),
                      FilterChip(
                        label: Text(l10n.tr('lowStock')),
                        selected: state.filter.lowStockOnly,
                        onSelected: (_) => context
                            .read<PosCubit>()
                            .updateFilter(lowStockOnly: !state.filter.lowStockOnly),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 1000;
                      if (wide) {
                        return Row(
                          children: [
                            Expanded(
                              child: _ProductsPane(
                                state: state,
                                currency: appState.settings.currency,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            SizedBox(
                              width: min(430, constraints.maxWidth * .38),
                              child: _CartPane(
                                state: state,
                                currency: appState.settings.currency,
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          Expanded(
                            child: _ProductsPane(
                              state: state,
                              currency: appState.settings.currency,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            // Jamais plus que la place restante : sur un petit
                            // écran, la hauteur voulue la dépassait.
                            height: min(
                              state.cart.isEmpty
                                  ? (constraints.maxHeight * 0.2).clamp(120.0, 170.0)
                                  : (constraints.maxHeight * 0.3).clamp(180.0, 250.0),
                              constraints.maxHeight * 0.6,
                            ),
                            child: _CartPane(
                              state: state,
                              currency: appState.settings.currency,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _CheckoutBar(
            state: state,
            currency: appState.settings.currency,
          ),
        ),
        );
      },
    );
  }
}

/// La vente annoncée, sinon le panier et son total, sinon les prix.
String _lecture(PosState state) {
  final resultat = state.lastResult;
  if (state.cart.isEmpty && resultat != null) {
    return phrase([
      'Vente enregistrée',
      francs(resultat.total),
      if (resultat.resteDu > 0) 'reste à payer : ${francs(resultat.resteDu)}',
      if (resultat.change > 0) 'monnaie à rendre : ${francs(resultat.change)}',
    ]);
  }
  if (state.cart.isNotEmpty) {
    final unites = {for (final p in state.products) p.id: p.unit};
    return phrase([
      for (final item in state.cart.take(maxElementsLus))
        '${quantite(item.qty, unites[item.productId])} de ${item.name} à ${francs(item.price)}',
      if (state.cart.length > maxElementsLus) 'et d’autres produits',
      'Total : ${francs(state.total)}',
      state.error,
    ]);
  }
  if (state.products.isEmpty && state.error != null) {
    return phrase(['Vendre', state.error]);
  }
  return phrase([
    'Vendre',
    for (final p in state.filteredProducts.take(maxElementsLus)) '${p.name} : ${francs(p.price)}',
    if (state.filteredProducts.isEmpty) 'Rien pour l’instant',
    state.error,
  ]);
}

class _ProductsPane extends StatelessWidget {
  const _ProductsPane({required this.state, required this.currency});

  final PosState state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (state.filteredProducts.isEmpty) {
      return EmptyState(message: context.l10n.tr('empty'));
    }

    return ListView.separated(
      itemCount: state.filteredProducts.length,
      separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final product = state.filteredProducts[index];
        return ProductTile(
          product: product,
          currency: currency,
          onTap: () => context.read<PosCubit>().addProductToCart(product),
        );
      },
    );
  }
}

class _CartPane extends StatelessWidget {
  const _CartPane({
    required this.state,
    required this.currency,
  });

  final PosState state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (state.cart.isEmpty) {
      return Card(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              context.l10n.tr('cartEmpty'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: state.cart.length,
            separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final item = state.cart[index];
              return CartItemTile(
                item: item,
                currency: currency,
                onIncrease: () =>
                    context.read<PosCubit>().updateItemQty(item.productId, item.qty + 1),
                onDecrease: () =>
                    context.read<PosCubit>().updateItemQty(item.productId, item.qty - 1),
                onRemove: () => context.read<PosCubit>().removeFromCart(item.productId),
                onPriceEdit: (value) => context.read<PosCubit>().setItemPrice(item.productId, value),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CheckoutBar extends StatefulWidget {
  const _CheckoutBar({required this.state, required this.currency});

  final PosState state;
  final String currency;

  @override
  State<_CheckoutBar> createState() => _CheckoutBarState();
}

class _CheckoutBarState extends State<_CheckoutBar> {
  Future<void> _openCheckoutSheet(BuildContext context, PosState state) async {
    final cubit = context.read<PosCubit>();
    final customerNameController = TextEditingController();
    final paidController = TextEditingController(text: '${state.total}');
    int paid() => int.tryParse(paidController.text.trim()) ?? 0;
    var propose = state.total;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // La feuille reste affichée pendant qu'elle se ferme : les champs ne
      // sont libérés qu'avec elle.
      builder: (sheetContext) => _Liberer(
        controleurs: [customerNameController, paidController],
        // « Retour » reste touchable sous la feuille : elle suit le panier.
        child: BlocConsumer<PosCubit, PosState>(
          bloc: cubit,
          listenWhen: (_, apres) => apres.cart.isNotEmpty,
          listener: (_, apres) {
            // Le montant proposé suit le total, pas un montant saisi.
            if (paidController.text == '$propose') paidController.text = '${apres.total}';
            propose = apres.total;
          },
          builder: (_, state) => StatefulBuilder(
            builder: (sheetContext, setSheetState) {
              return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EnTeteFeuille(
                      titre: sheetContext.l10n.tr('paymentDetails'),
                      texte: () => phrase([
                        'Total : ${francs(state.total)}',
                        'payé : ${francs(paid())}',
                        if (paid() < state.total) 'reste : ${francs(state.total - paid())}',
                        if (paid() > state.total)
                          'monnaie à rendre : ${francs(paid() - state.total)}',
                      ]),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: customerNameController,
                      label: sheetContext.l10n.tr('customerName'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AmountField(
                      controller: paidController,
                      label: sheetContext.l10n.tr('paid'),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: sheetContext.l10n.tr('total'),
                            value: AppFormatters.money(state.total, currency: widget.currency),
                            icon: Icons.payments_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: SummaryCard(
                            title: sheetContext.l10n.tr('change'),
                            value: AppFormatters.money(
                              MoneyCalculator.change(paid: paid(), total: state.total),
                              currency: widget.currency,
                            ),
                            icon: Icons.currency_exchange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: sheetContext.l10n.tr('checkout'),
                      icon: Icons.check_circle_outline,
                      minHeight: 52,
                      onPressed: state.cart.isEmpty || state.loading
                          ? null
                          : () async {
                        final paye = paid();
                        final client = customerNameController.text;
                        final reste = max(0, state.total - paye);
                        // Saisie refusée d'avance : le Cubit l'explique, sans
                        // demander de confirmer ce qui ne s'enregistrera pas.
                        final complete = paye >= 0 && (reste == 0 || client.trim().isNotEmpty);
                        if (complete) {
                          final produits = {for (final p in state.products) p.id: p};
                          final oui = await confirmer(
                            sheetContext,
                            DemandeConfirmation(
                              geste: Geste.vente,
                              lignes: [
                                for (final item in state.cart)
                                  LigneConfirmation(
                                    nom: item.name,
                                    image: produits[item.productId]?.imagePath,
                                    unite: produits[item.productId]?.unit,
                                    quantite: item.qty,
                                  ),
                              ],
                              montant: state.total,
                              resteDu: reste,
                            ),
                          );
                          if (!oui) return;
                        }
                        await cubit.checkout(paid: paye, customerName: client);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 720;

            final checkoutButton = PrimaryButton(
              label: context.l10n.tr('checkout'),
              icon: Icons.check_circle_outline,
              minHeight: 52,
              onPressed: state.cart.isEmpty || state.loading
                  ? null
                  : () => _openCheckoutSheet(context, state),
            );

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCompact) ...[
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: context.l10n.tr('total'),
                          value: AppFormatters.money(state.total, currency: widget.currency),
                          icon: Icons.payments_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  checkoutButton,
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: context.l10n.tr('total'),
                          value: AppFormatters.money(state.total, currency: widget.currency),
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(flex: 2, child: checkoutButton),
                    ],
                  ),
                if (state.lastResult != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withValues(alpha: 0.35),
                      borderRadius: AppRadii.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vente enregistrée',
                          style: TextStyle(color: Theme.of(context).colorScheme.primary),
                        ),
                        if (state.lastResult!.resteDu > 0) ...[
                          const SizedBox(height: AppSpacing.xs),
                          EtatChip(
                            etat: EtatVisuel.alerte,
                            label: 'Reste dû : ${AppFormatters.money(state.lastResult!.resteDu, currency: widget.currency)}',
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => context.read<PosCubit>().newSale(),
                              icon: const Icon(Icons.add_shopping_cart),
                              label: Text(context.l10n.tr('newSale')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (state.error != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ErreurTexte(state.error!),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Liberer extends StatefulWidget {
  const _Liberer({required this.controleurs, required this.child});

  final List<TextEditingController> controleurs;
  final Widget child;

  @override
  State<_Liberer> createState() => _LibererState();
}

class _LibererState extends State<_Liberer> {
  @override
  void dispose() {
    for (final controleur in widget.controleurs) {
      controleur.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
