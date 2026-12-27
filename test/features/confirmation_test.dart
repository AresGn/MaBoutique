import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/core/widgets/barre_du_bas.dart';
import 'package:ma_boutique/core/widgets/confirmation.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/home/presentation/pages/home_page.dart';

/// Chaque geste qui enregistre passe par l'écran de confirmation : « non » et
/// le retour du téléphone n'écrivent rien (E0-S5).
void main() {
  late AppDependencies d;

  Future<void> ouvrir(
    WidgetTester tester, {
    Size taille = const Size(360, 640),
    double echelle = 1,
    int produits = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = taille;
    tester.platformDispatcher.textScaleFactorTestValue = echelle;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    d = (await tester.runAsync(() async {
      final d = await AppDependencies.create(
        database: AppDatabase(executor: NativeDatabase.memory()),
        reseauCubit: ReseauCubit(verifier: () async => [], changements: const Stream.empty()),
      );
      for (var i = 0; i < produits; i++) {
        await d.productRepository.upsertProduct(
          ProductUpsertInput(name: i == 0 ? 'Piment sec' : 'Produit $i', price: 200, stockQty: 10),
        );
      }
      // Comme à un démarrage sans action à annuler.
      await d.database.delete(d.database.dernieresActions).go();
      return d;
    }))!;
    await tester.pumpWidget(MaBoutiqueRoot(dependencies: d));
    await charger(tester);
  }

  /// Ce qui ne doit pas bouger quand elle répond « non ».
  Future<String> base(WidgetTester tester) async => (await tester.runAsync(() async {
    final db = d.database;
    return [
      await db.select(db.produits).get(),
      await db.select(db.prix).get(),
      await db.select(db.mouvementsStock).get(),
      await db.select(db.ventes).get(),
      await db.select(db.paiements).get(),
      await db.select(db.dernieresActions).get(),
    ].toString();
  }))!;

  Future<void> toucher(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await charger(tester);
  }

  Finder reponse(String label) =>
      find.byWidgetPredicate((w) => w is BoutonReponse && w.label == label);
  final oui = find.byIcon(Icons.check);
  final non = find.byIcon(Icons.close);
  final retour = find.byTooltip('Retour : annuler la dernière action');

  /// Répond « non » au bouton rouge puis au retour du téléphone, en vérifiant
  /// que rien n'est écrit, puis répond « oui ».
  Future<void> troisReponses(WidgetTester tester, Future<void> Function() demander) async {
    final avant = await base(tester);

    await demander();
    expect(find.byType(ConfirmationPage), findsOneWidget);
    await toucher(tester, non);
    expect(find.byType(ConfirmationPage), findsNothing);
    expect(await base(tester), avant);

    await demander();
    await tester.binding.handlePopRoute();
    await charger(tester);
    expect(find.byType(ConfirmationPage), findsNothing);
    expect(await base(tester), avant);

    await demander();
    await toucher(tester, oui);
    expect(find.byType(ConfirmationPage), findsNothing);
    expect(await base(tester), isNot(avant));
  }

  Future<int> stock(WidgetTester tester) async =>
      (await tester.runAsync(() => d.productRepository.getProduct(1)))!.stockQty;

  testWidgets('vente : confirmation, puis le bouton retour l’annule', (tester) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Vendre'));
    await toucher(tester, find.text('Piment sec'));
    expect(retour, findsNothing);

    await toucher(tester, find.text('Encaisser').last);
    await troisReponses(tester, () => toucher(tester, find.text('Encaisser').last));
    expect(await stock(tester), 9);

    // Le retour se confirme lui aussi.
    await troisReponses(tester, () => toucher(tester, retour));
    expect(await stock(tester), 10);
    expect(retour, findsNothing);
    expect(find.text('Vente enregistrée'), findsNothing);
  });

  testWidgets('mouvement de stock : confirmation avec l’avant et l’après', (tester) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));

    await troisReponses(tester, () async {
      if (find.text('Quantité').evaluate().isEmpty) {
        await tester.longPress(find.text('Piment sec'));
        await charger(tester);
      }
      await toucher(tester, find.text('Enregistrer'));
      expect(find.text('10 → 11'), findsOneWidget);
    });
    expect(await stock(tester), 11);
    expect(find.widgetWithText(ListTile, '11'), findsOneWidget);

    await toucher(tester, retour);
    await toucher(tester, oui);
    expect(await stock(tester), 10);
    // L'écran ouvert s'est rechargé.
    expect(find.widgetWithText(ListTile, '10'), findsOneWidget);
  });

  testWidgets('nouveau produit et changement de prix', (tester) async {
    await ouvrir(tester, produits: 0);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    Future<void> saisir(String label, String texte) =>
        tester.enterText(find.widgetWithText(TextField, label), texte);

    await toucher(tester, find.text('Ajouter un produit'));
    await saisir('Nom', 'Ail');
    await saisir('Prix de vente (FCFA)', '100');
    await troisReponses(tester, () => toucher(tester, find.text('Enregistrer')));
    expect(find.text('Ail'), findsOneWidget);

    await toucher(tester, find.text('Ail'));
    await saisir('Prix de vente (FCFA)', '125');
    await troisReponses(tester, () async {
      await toucher(tester, find.text('Enregistrer'));
      expect(find.text('125 FCFA'), findsOneWidget);
      expect(find.text('100 FCFA'), findsWidgets);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
    });

    // Fiche inchangée : pas de confirmation, rien d'écrit.
    final avant = await base(tester);
    await toucher(tester, find.text('Ail'));
    await toucher(tester, find.text('Enregistrer'));
    expect(find.byType(ConfirmationPage), findsNothing);
    expect(await base(tester), avant);
  });

  testWidgets('stock négatif inchangé : la fiche se confirme quand même', (tester) async {
    await ouvrir(tester);
    await tester.runAsync(() async {
      final reglages = await d.settingsRepository.getSettings();
      await d.settingsRepository.updateSettings(reglages.copyWith(allowNegativeStock: true));
      await d.salesRepository.checkout(
        const SaleCheckoutInput(
          items: [CartItem(productId: 1, name: 'Piment sec', price: 200, qty: 12)],
          paid: 2400,
        ),
      );
    });
    expect(await stock(tester), -2);

    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    await toucher(tester, find.text('Piment sec'));
    await tester.enterText(find.widgetWithText(TextField, 'Prix de vente (FCFA)'), '2000');
    await troisReponses(tester, () => toucher(tester, find.text('Enregistrer')));
  });

  testWidgets('« retour » sur un prix : le panier et le paiement ouvert le reprennent', (
    tester,
  ) async {
    await ouvrir(tester);
    await tester.runAsync(
      () => d.productRepository.upsertProduct(
        const ProductUpsertInput(id: 1, name: 'Piment sec', price: 2000, stockQty: 10),
      ),
    );
    await toucher(tester, find.widgetWithText(BoutonImage, 'Vendre'));
    await toucher(tester, find.text('Piment sec'));
    await toucher(tester, find.text('Encaisser').last);

    // La barre reste touchable pendant que la feuille de paiement est ouverte.
    await toucher(tester, retour);
    await toucher(tester, oui);

    await toucher(tester, find.text('Encaisser').last);
    final demande = tester.widget<ConfirmationPage>(find.byType(ConfirmationPage)).demande;
    expect(demande.montant, 200);
    // Le montant payé proposé suit le total.
    expect(demande.resteDu, 0);
    await toucher(tester, oui);
    final vente = (await tester.runAsync(() => d.salesRepository.getInvoices()))!.single;
    expect(vente.total, 200);
  });

  testWidgets('archiver un produit', (tester) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    await troisReponses(tester, () async {
      await tester.drag(find.text('Piment sec'), const Offset(-320, 0));
      await charger(tester);
    });
    expect(find.text('Piment sec'), findsNothing);
    await toucher(tester, retour);
    await toucher(tester, oui);
    expect(find.text('Piment sec'), findsOneWidget);
  });

  testWidgets('annuler une vente depuis l’historique', (tester) async {
    await ouvrir(tester);
    await tester.runAsync(
      () => d.salesRepository.checkout(
        const SaleCheckoutInput(
          items: [CartItem(productId: 1, name: 'Piment sec', price: 200, qty: 2)],
          paid: 400,
        ),
      ),
    );
    await toucher(tester, find.widgetWithText(BoutonImage, 'Point du jour'));
    await toucher(tester, find.byTooltip('Réglages'));
    await toucher(tester, find.text('Historique des ventes'));
    await toucher(tester, find.text('Vente 1'));
    await troisReponses(tester, () => toucher(tester, find.text('Annuler la vente')));
    expect(await stock(tester), 10);
    expect(retour, findsNothing);
  });

  testWidgets('petit écran, grande police, plusieurs produits : les deux boutons restent', (
    tester,
  ) async {
    await ouvrir(tester, taille: const Size(320, 480), echelle: 1.3);
    final context = tester.element(find.byType(HomePage));
    confirmer(
      context,
      const DemandeConfirmation(
        geste: Geste.vente,
        lignes: [
          LigneConfirmation(nom: 'Piment sec très rouge du marché', quantite: 12),
          LigneConfirmation(nom: 'Gingembre', quantite: 3),
          LigneConfirmation(nom: 'Ail', quantite: 1),
        ],
        montant: 1250000,
        resteDu: 1000000,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in ['Non', 'Oui']) {
      expect(tester.getSize(reponse(label)).height, greaterThanOrEqualTo(112));
      expect(tester.getRect(reponse(label)).bottom, lessThanOrEqualTo(480 - 88));
    }
    // Rouge à gauche, vert à droite, micro au même endroit.
    expect(tester.getCenter(reponse('Non')).dx, lessThan(tester.getCenter(reponse('Oui')).dx));
    expect(tester.getCenter(find.byType(MicroButton)).dx, 160);
  });

  for (final (taille, echelle) in [(const Size(360, 640), 1.0), (const Size(320, 480), 1.3)]) {
    testWidgets('montant et reste dû visibles sans défiler, $taille × $echelle', (tester) async {
      await ouvrir(tester, taille: taille, echelle: echelle);
      confirmer(
        tester.element(find.byType(HomePage)),
        const DemandeConfirmation(
          geste: Geste.vente,
          lignes: [LigneConfirmation(nom: 'Piment sec', quantite: 3)],
          montant: 600,
          resteDu: 500,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final haut = tester.getRect(reponse('Oui')).top;
      for (final texte in ['Piment sec', '× 3', '600 FCFA', '500 FCFA']) {
        final rect = tester.getRect(find.text(texte));
        expect(rect.top, greaterThanOrEqualTo(0), reason: texte);
        expect(rect.bottom, lessThanOrEqualTo(haut), reason: texte);
      }
      // Rien ne défile quand il n'y a qu'un produit.
      expect(find.byType(Scrollable).hitTestable(), findsNothing);
    });
  }

  testWidgets('la barre tient sur un petit écran avec la maison et le retour', (tester) async {
    await ouvrir(tester, taille: const Size(320, 480));
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    await tester.runAsync(
      () => d.productRepository.addStockMovement(
        const StockMovementInput.entree(productId: 1, quantite: 1),
      ),
    );
    await charger(tester);
    expect(retour, findsOneWidget);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(tester.getCenter(find.byType(MicroButton)).dx, 160);
    expect(tester.takeException(), isNull);
  });
}

/// La base répond hors de l'horloge simulée.
Future<void> charger(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pumpAndSettle();
  }
}
