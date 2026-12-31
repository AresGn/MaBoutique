import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/voice/lecteur.dart';
import '../../../../core/voice/lecture_ecran.dart';
import '../widgets/sticker_categorie.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../core/widgets/haut_parleur.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/annulation/recharger_apres_annulation.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/confirmation.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/states.dart';
import '../../../../domain/entities/app_entities.dart';
import '../cubit/products_cubit.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return BlocProvider(
      create: (_) => ProductsCubit(deps.productRepository)..load(),
      child: Builder(
        builder: (context) => RechargerApresAnnulation(
          recharger: () => context.read<ProductsCubit>().load(),
          child: const _ProductsView(),
        ),
      ),
    );
  }
}

class _ProductsView extends StatelessWidget {
  const _ProductsView();

  /// Special dropdown value that means "open the add-category prompt"
  /// instead of actually selecting a category. Kept far from real ids
  /// (which start at 1) so it can never collide with one.
  static const _addCategorySentinel = -999;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appState = context.watch<AppCubit>().state;

    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        return LectureEcran(
          texte: () => _lecture(context.read<ProductsCubit>().state),
          child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.tr('products')),
            actions: [
              IconButton(
                  tooltip: 'Catégories',
                  onPressed: () => _showCategoryManager(context),
                  icon: const Icon(Icons.category_outlined),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showProductEditor(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.tr('addProduct')),
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                AppTextField(
                  hint: l10n.tr('searchProducts'),
                  onChanged: (value) => context.read<ProductsCubit>().applyFilter(search: value),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 76,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      StickerCategorie(
                        label: 'Tout',
                        icon: Icons.grid_view_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        selected: state.filter.categoryId == null,
                        onTap: () {
                          context.read<ProductsCubit>().applyFilter(categoryId: -1);
                          _lireLibelle(context, 'Tout');
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ...state.categories.map(
                        (c) {
                          final reconnu = stickerReconnuPourCategorie(c.name);
                          final sticker = reconnu ?? stickerPourCategorie(c.name, c.id);
                          final imagePath = reconnu == null ? state.categoryImages[c.id] : null;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                            child: StickerCategorie(
                              label: c.name,
                              icon: sticker.icon,
                              color: sticker.color,
                              imagePath: imagePath,
                              selected: state.filter.categoryId == c.id,
                              onTap: () {
                                context.read<ProductsCubit>().applyFilter(categoryId: c.id);
                                _lireLibelle(context, c.name);
                              },
                            ),
                          );
                        },
                      ),
                      StickerCategorie(
                        label: l10n.tr('lowStock'),
                        icon: Icons.warning_amber_rounded,
                        color: Theme.of(context).colorScheme.error,
                        selected: state.filter.lowStockOnly,
                        onTap: () {
                          final next = !state.filter.lowStockOnly;
                          context.read<ProductsCubit>().applyFilter(lowStockOnly: next);
                          if (next) {
                            _lireLibelle(context, l10n.tr('lowStock'));
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.loading && state.products.isEmpty)
                  const Expanded(child: LoadingSkeleton())
                else if (state.filteredProducts.isEmpty)
                  Expanded(child: EmptyState(message: l10n.tr('empty')))
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: state.filteredProducts.length,
                      separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final product = state.filteredProducts[index];
                        final tile = _ProductListTile(
                          product: product,
                          currency: appState.settings.currency,
                          onEdit: () => _showProductEditor(context, existing: product),
                          onStockAction: () => _showStockActionSheet(context, product),
                        );
                        return Dismissible(
                          key: ValueKey('product_${product.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.errorContainer,
                              borderRadius: AppRadii.md,
                            ),
                            child: Icon(Icons.archive_outlined, color: Theme.of(context).colorScheme.error),
                          ),
                          // La liste se recharge sans le produit : le
                          // Dismissible ne le retire pas lui-même.
                          confirmDismiss: (_) async {
                            final cubit = context.read<ProductsCubit>();
                            final oui = await confirmer(
                              context,
                              DemandeConfirmation(
                                geste: Geste.archive,
                                lignes: [
                                  LigneConfirmation(nom: product.name, image: product.imagePath),
                                ],
                              ),
                            );
                            if (oui) await cubit.archiveProduct(product.id);
                            return false;
                          },
                          child: tile,
                        );
                      },
                    ),
                  ),
                if (state.error != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: ErreurTexte(state.error!),
                    ),
                  ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  Future<void> _showCategoryManager(BuildContext context) async {
    final cubit = context.read<ProductsCubit>();
    final newCategoryController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
          ),
          child: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (blocContext, state) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EnTeteFeuille(
                        titre: 'Catégories',
                        texte: () => phrase([
                          'Catégories',
                          for (final c in cubit.state.categories) c.name,
                          if (cubit.state.categories.isEmpty) 'Aucune catégorie',
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (state.categories.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Text('Aucune catégorie'),
                        )
                      else
                        ...state.categories.map(
                          (c) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(c.name),
                            trailing: IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: Theme.of(blocContext).colorScheme.error,
                              ),
                              onPressed: () async {
                                final confirmed = await showDialog<bool>(
                                  context: blocContext,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Supprimer la catégorie'),
                                    content: Text('Supprimer « ${c.name} » ?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(ctx).pop(false),
                                        child: const Text('Annuler'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.of(ctx).pop(true),
                                        child: const Text('Supprimer'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed != true) return;
                                final error = await cubit.deleteCategory(c.id);
                                if (blocContext.mounted && error != null) {
                                  ScaffoldMessenger.of(blocContext).showSnackBar(
                                    SnackBar(content: Text(error)),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: newCategoryController,
                              label: 'Nouvelle catégorie',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton(
                            onPressed: () async {
                              await cubit.saveCategory(newCategoryController.text);
                              newCategoryController.clear();
                            },
                            child: const Text('Ajouter'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Shows a small dialog to type a brand-new category name, creates it,
  /// and returns its (id, name) — or null if the user cancelled.
  Future<(int, String)?> _promptAddCategory(BuildContext context, ProductsCubit cubit) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: AppTextField(controller: controller, label: 'Nom de la catégorie'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return null;
    final id = await cubit.saveCategory(name);
    if (id == null) return null;
    return (id, name);
  }

  Future<void> _showProductEditor(BuildContext context, {ProductView? existing}) async {
    final cubit = context.read<ProductsCubit>();
    final state = cubit.state;
    final appState = context.read<AppCubit>().state;
    final currency = appState.settings.currency;

    // Montants entiers en FCFA (pas de centimes).
    final name = TextEditingController(text: existing?.name ?? '');
    final price = TextEditingController(text: existing == null ? '' : '${existing.price}');
    final stock = TextEditingController(text: '${existing?.stockQty ?? 0}');
    final low = TextEditingController(text: '${existing?.lowStockThreshold ?? 5}');
    final unit = TextEditingController(text: existing?.unit ?? 'sachet');
    int? categoryId = existing?.categoryId;
    var categories = List<CategoryModel>.of(state.categories);
    String? pickedImagePath = existing?.imagePath;

    final picker = ImagePicker();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              Future<void> pickImage(ImageSource source) async {
                final picked = await picker.pickImage(
                  source: source,
                  maxWidth: 600,
                  maxHeight: 600,
                  imageQuality: 85,
                );
                if (picked != null) {
                  setState(() => pickedImagePath = picked.path);
                }
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EnTeteFeuille(
                      titre: existing == null ? 'Ajouter un produit' : 'Modifier le produit',
                      texte: () {
                        final montant = int.tryParse(price.text.trim());
                        final compte = int.tryParse(stock.text.trim());
                        return phrase([
                          name.text,
                          if (montant != null) francs(montant),
                          if (compte != null) '${quantite(compte, unit.text)} en stock',
                        ]);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // ── Image section ─────────────────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preview + pick button
                        Column(
                          children: [
                            GestureDetector(
                              onTap: () => showModalBottomSheet<void>(
                                context: context,
                                builder: (ctx) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.photo_library_outlined),
                                        title: const Text('Choisir dans la galerie'),
                                        onTap: () {
                                          Navigator.of(ctx).pop();
                                          pickImage(ImageSource.gallery);
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.camera_alt_outlined),
                                        title: const Text('Prendre une photo'),
                                        onTap: () {
                                          Navigator.of(ctx).pop();
                                          pickImage(ImageSource.camera);
                                        },
                                      ),
                                      if (pickedImagePath != null)
                                        ListTile(
                                          leading: const Icon(Icons.delete_outline),
                                          title: const Text('Retirer la photo'),
                                          onTap: () {
                                            Navigator.of(ctx).pop();
                                            setState(() {
                                              pickedImagePath = null;
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              child: pickedImagePath != null
                                  ? ClipRRect(
                                      borderRadius: AppRadii.lg,
                                      child: ProductImageWidget(
                                        imagePath: pickedImagePath,
                                        size: 100,
                                      ),
                                    )
                                  : _ImagePickerPlaceholder(
                                      colorScheme: Theme.of(context).colorScheme,
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Toucher pour choisir',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppTextField(controller: name, label: 'Nom'),
                    const SizedBox(height: AppSpacing.sm),
                    AppDropdown<int?>(
                      label: context.l10n.tr('fieldCategory'),
                      value: categoryId,
                      items: [
                        DropdownMenuItem<int?>(value: null, child: Text(context.l10n.tr('noCategory'))),
                        ...categories
                            .map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))),
                        DropdownMenuItem<int?>(
                          value: _addCategorySentinel,
                          child: Text('+ ${context.l10n.tr('newCategoryName')}'),
                        ),
                      ],
                      onChanged: (value) async {
                        if (value == _addCategorySentinel) {
                          final result = await _promptAddCategory(context, cubit);
                          if (result != null) {
                            setState(() {
                              categories = [...categories, CategoryModel(id: result.$1, name: result.$2)];
                              categoryId = result.$1;
                            });
                          }
                          return;
                        }
                        setState(() => categoryId = value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: price,
                      label: 'Prix de vente ($currency)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(child: AppTextField(controller: stock, label: 'Stock', keyboardType: TextInputType.number)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppTextField(
                            controller: low,
                            label: 'Seuil de stock bas',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(controller: unit, label: 'Unité (tas, mesure, sachet, kilo)'),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: context.l10n.tr('save'),
                      onPressed: () async {
                        final input = ProductUpsertInput(
                          id: existing?.id,
                          name: name.text.trim(),
                          categoryId: categoryId,
                          price: int.tryParse(price.text.trim()) ?? 0,
                          stockQty: int.tryParse(stock.text.trim()) ?? existing?.stockQty ?? 0,
                          lowStockThreshold: int.tryParse(low.text.trim()) ?? 5,
                          unit: unit.text.trim().isEmpty ? 'sachet' : unit.text.trim(),
                          imagePath: pickedImagePath,
                        );
                        final demande = _demandeFiche(existing, input);
                        // Fiche inchangée : rien à enregistrer.
                        if (existing != null && demande == null) {
                          Navigator.of(context).pop();
                          return;
                        }
                        // Saisie refusée d'avance : l'erreur s'affiche sans
                        // demander de confirmer. Un stock déjà négatif et
                        // laissé tel quel s'enregistre : on confirme.
                        final stockAccepte =
                            input.stockQty >= 0 || input.stockQty == existing?.stockQty;
                        if (input.price > 0 && stockAccepte) {
                          if (!await confirmer(context, demande!)) return;
                        }
                        await cubit.saveProduct(input);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  static String _lectureProduit(ProductView p) => [
        p.name,
        francs(p.price),
        '${quantite(p.stockQty, p.unit)} en stock',
        if (p.isLowStock) 'stock bas',
      ].join(', ');

  static Future<void> _lireLibelle(BuildContext context, String libelle) async {
    final lecteur = context.read<Lecteur>();
    final message = context.l10n.tr('noVoice');
    final messager = ScaffoldMessenger.maybeOf(context);
    final lu = await lecteur.lire(libelle);
    if (!lu) {
      messager
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  static String _lecture(ProductsState state) {
    if (state.products.isEmpty && (state.loading || state.error != null)) {
      return phrase(['Produits', state.loading ? 'Chargement en cours' : state.error]);
    }
    final categorieActive = state.filter.categoryId == null
        ? null
        : state.categories
            .where((c) => c.id == state.filter.categoryId)
            .map((c) => c.name)
            .firstOrNull;
    return phrase([
        'Produits',
        if (categorieActive != null) 'Catégorie $categorieActive',
        if (state.filter.lowStockOnly) 'Stock bas',
        for (final p in state.filteredProducts.take(maxElementsLus)) _lectureProduit(p),
        if (state.filteredProducts.length > maxElementsLus) 'et d’autres produits',
        if (state.filteredProducts.isEmpty) 'Rien pour l’instant',
        state.error,
      ]);
  }

  /// `null` si la fiche n'a pas changé.
  DemandeConfirmation? _demandeFiche(ProductView? avant, ProductUpsertInput apres) {
    if (avant != null &&
        avant.name == apres.name &&
        avant.categoryId == apres.categoryId &&
        avant.price == apres.price &&
        avant.stockQty == apres.stockQty &&
        avant.lowStockThreshold == apres.lowStockThreshold &&
        avant.unit == apres.unit &&
        avant.imagePath == apres.imagePath) {
      return null;
    }
    return DemandeConfirmation(
      geste: avant == null ? Geste.nouveauProduit : Geste.fiche,
      lignes: [
        LigneConfirmation(
          nom: apres.name,
          image: apres.imagePath,
          quantite: apres.stockQty,
          unite: apres.unit,
          avant: avant == null || avant.stockQty == apres.stockQty ? null : avant.stockQty,
        ),
      ],
      montant: apres.price,
      ancienMontant: avant == null || avant.price == apres.price ? null : avant.price,
    );
  }

  Future<void> _showStockActionSheet(BuildContext context, ProductView product) async {
    // La feuille s'ouvre sur le navigateur racine, qui ne connaît pas le Cubit.
    final cubit = context.read<ProductsCubit>();
    final qty = TextEditingController(text: '1');
    var type = TypeMouvement.entree;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EnTeteFeuille(
                    titre: 'Mouvement de stock • ${product.name}',
                    texte: () {
                      final saisie = int.tryParse(qty.text.trim());
                      final action = type == TypeMouvement.entree ? 'à ajouter' : 'compté';
                      return phrase([
                        _lectureProduit(product),
                        if (saisie != null) '$action : ${quantite(saisie, product.unit)}',
                      ]);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppDropdown<TypeMouvement>(
                    label: 'Action',
                    value: type,
                    items: const [
                      DropdownMenuItem(value: TypeMouvement.entree, child: Text('Entrée')),
                      DropdownMenuItem(
                        value: TypeMouvement.correction,
                        child: Text('Correction (quantité comptée)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => type = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(controller: qty, label: 'Quantité', keyboardType: TextInputType.number),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: context.l10n.tr('save'),
                    onPressed: () async {
                      // Une saisie vide ou illisible ne doit pas mettre le stock à zéro.
                      final quantite = int.tryParse(qty.text.trim());
                      if (quantite == null) return;
                      final correction = type == TypeMouvement.correction;
                      // Comptage identique : rien à enregistrer.
                      if (correction && quantite == product.stockQty) {
                        Navigator.of(context).pop();
                        return;
                      }
                      if (correction ? quantite >= 0 : quantite > 0) {
                        final apres = correction ? quantite : product.stockQty + quantite;
                        final oui = await confirmer(
                          context,
                          DemandeConfirmation(
                            geste: correction ? Geste.correction : Geste.entree,
                            lignes: [
                              LigneConfirmation(
                                nom: product.name,
                                image: product.imagePath,
                                unite: product.unit,
                                avant: product.stockQty,
                                quantite: apres,
                              ),
                            ],
                          ),
                        );
                        if (!oui) return;
                      }
                      await cubit.applyStockMovement(
                            correction
                                ? StockMovementInput.correction(
                                    productId: product.id,
                                    quantite: quantite,
                                  )
                                : StockMovementInput.entree(
                                    productId: product.id,
                                    quantite: quantite,
                                  ),
                          );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ImagePickerPlaceholder extends StatelessWidget {
  const _ImagePickerPlaceholder({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: AppRadii.lg,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, color: colorScheme.primary, size: 32),
          const SizedBox(height: 4),
          Text(
            'Ajouter une photo',
            style: TextStyle(color: colorScheme.primary, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({
    required this.product,
    required this.currency,
    required this.onEdit,
    required this.onStockAction,
  });

  final ProductView product;
  final String currency;
  final VoidCallback onEdit;
  final VoidCallback onStockAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.categoryName ?? '-'),
            const SizedBox(height: 4),
            EtatChip.stock(bas: product.isLowStock, label: '${product.stockQty}'),
          ],
        ),
        trailing: Text(AppFormatters.money(product.price, currency: currency)),
        onTap: onEdit,
        onLongPress: onStockAction,
      ),
    );
  }
}
