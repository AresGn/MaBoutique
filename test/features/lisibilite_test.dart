import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/core/widgets/etat_visuel.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/home/presentation/pages/home_page.dart';
import 'package:ma_boutique/features/invoices/presentation/pages/invoice_detail_page.dart';

/// Une vente à crédit sur une base en mémoire, vue à travers l'application,
/// avec la police du téléphone agrandie sur un petit écran.
void main() {
  Future<AppDependencies> ouvrir(WidgetTester tester, {double echelle = 1}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = echelle;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final dependances = (await tester.runAsync(() async {
      final d = await AppDependencies.create(
        database: AppDatabase(executor: NativeDatabase.memory()),
        reseauCubit: ReseauCubit(
          verifier: () async => [ConnectivityResult.none],
          changements: const Stream.empty(),
        ),
      );
      final id = await d.productRepository.upsertProduct(
        const ProductUpsertInput(name: 'Piment sec', price: 200, stockQty: 3),
      );
      await d.salesRepository.checkout(
        SaleCheckoutInput(
          items: [CartItem(productId: id, name: 'Piment sec', price: 200, qty: 1)],
          paid: 0,
          customerName: 'Cliente',
        ),
      );
      return d;
    }))!;
    await tester.pumpWidget(MaBoutiqueRoot(dependencies: dependances));
    await charger(tester);
    return dependances;
  }

  Finder pastille(String label) => find.widgetWithText(EtatChip, label);

  testWidgets('une vente à crédit est en alerte dans les listes et le détail', (tester) async {
    await ouvrir(tester);
    await tester.tap(find.widgetWithText(BoutonImage, 'Point du jour'));
    await charger(tester);
    await tester.scrollUntilVisible(find.text('Vente 1'), 200, scrollable: find.byType(Scrollable).first);
    expect(tester.widget<EtatChip>(pastille('Crédit')).etat, EtatVisuel.alerte);

    await tester.ensureVisible(find.text('Vente 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vente 1'));
    await charger(tester);
    expect(tester.widget<EtatChip>(pastille('Crédit')).etat, EtatVisuel.alerte);
    await tester.scrollUntilVisible(
      find.textContaining('Reste dû'),
      100,
      scrollable: find.descendant(
        of: find.byType(InvoiceDetailPage),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(tester.widget<EtatChip>(find.ancestor(
      of: find.textContaining('Reste dû'),
      matching: find.byType(EtatChip),
    )).etat, EtatVisuel.alerte);
  });

  testWidgets('les listes tiennent avec une grande police', (tester) async {
    await ouvrir(tester, echelle: 1.3);
    await tester.tap(find.widgetWithText(BoutonImage, 'Produits'));
    await charger(tester);
    expect(find.text('Piment sec'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.home));
    await charger(tester);
    await tester.tap(find.widgetWithText(BoutonImage, 'Point du jour'));
    await charger(tester);
    await tester.tap(find.byTooltip('Réglages'));
    await charger(tester);
    await tester.tap(find.text('Historique des ventes'));
    await charger(tester);
    expect(find.text('Vente 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('le lecteur d’écran dit quand le stock est bas', (tester) async {
    final poignee = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EtatChip.stock(bas: true, label: '3'))),
    );
    expect(find.bySemanticsLabel('Stock bas : 3'), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EtatChip.stock(bas: false, label: '30'))),
    );
    expect(find.bySemanticsLabel('Stock : 30'), findsOneWidget);
    poignee.dispose();
  });
}

/// La base répond hors de l'horloge simulée.
Future<void> charger(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }
}
