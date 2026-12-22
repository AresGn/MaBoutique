import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/core/widgets/etat_visuel.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/credits/presentation/pages/credits_page.dart';
import 'package:ma_boutique/features/home/presentation/pages/home_page.dart';
import 'package:ma_boutique/features/pos/presentation/pages/pos_page.dart';
import 'package:ma_boutique/features/products/presentation/pages/products_page.dart';
import 'package:ma_boutique/features/reports/presentation/pages/reports_page.dart';
import 'package:ma_boutique/features/shell/presentation/pages/app_shell_page.dart';

void main() {
  late StreamController<List<ConnectivityResult>> reseau;

  Future<void> ouvrir(WidgetTester tester, {Size taille = const Size(360, 640)}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = taille;
    addTearDown(tester.view.reset);
    reseau = StreamController();
    addTearDown(reseau.close);
    final dependances = (await tester.runAsync(
      () => AppDependencies.create(
        database: AppDatabase(executor: NativeDatabase.memory()),
        reseauCubit: ReseauCubit(
          verifier: () async => [ConnectivityResult.none],
          changements: reseau.stream,
        ),
      ),
    ))!;
    await tester.pumpWidget(MaBoutiqueRoot(dependencies: dependances));
    await tester.pumpAndSettle();
  }

  /// Le cubit est créé hors de l'horloge simulée : l'événement doit y passer aussi.
  Future<void> changerReseau(WidgetTester tester, List<ConnectivityResult> resultats) async {
    await tester.runAsync(() async {
      reseau.add(resultats);
      await pumpEventQueue();
    });
    await tester.pumpAndSettle();
  }

  IconButton micro(WidgetTester tester) => tester.widget<IconButton>(
        find.descendant(of: find.byType(MicroButton), matching: find.byType(IconButton)),
      );

  Finder bouton(String label) => find.widgetWithText(BoutonImage, label);

  testWidgets('quatre gros boutons, six touches au plus, même sur un petit écran', (tester) async {
    await ouvrir(tester, taille: const Size(320, 480));
    expect(find.byType(BoutonImage), findsNWidgets(4));
    expect(find.byType(InkWell).evaluate().length, lessThanOrEqualTo(6));
    for (final element in find.byType(BoutonImage).evaluate()) {
      expect(element.size!.shortestSide, greaterThan(110));
    }
  });

  testWidgets('chaque bouton ouvre son écran, le micro ne bouge pas, le retour ramène', (tester) async {
    await ouvrir(tester);
    final centre = tester.getCenter(find.byType(MicroButton));
    expect(centre.dx, 180);

    for (final (label, page) in [
      ('Vendre', PosPage),
      ('Produits', ProductsPage),
      ('Crédits', CreditsPage),
      ('Point du jour', ReportsPage),
    ]) {
      await tester.tap(bouton(label));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget);
      expect(tester.getCenter(find.byType(MicroButton)), centre);

      // Retour du téléphone, puis la maison.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(page), findsNothing);
      await tester.tap(bouton(label));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsNothing);
      expect(find.byType(BoutonImage), findsNWidgets(4));
    }
  });

  testWidgets('le micro est grisé et barré sans réseau, actif avec', (tester) async {
    await ouvrir(tester);
    expect(micro(tester).onPressed, isNull);
    expect(find.byIcon(Icons.mic_off), findsOneWidget);

    await changerReseau(tester, [ConnectivityResult.mobile]);
    expect(micro(tester).onPressed, isNotNull);
    expect(find.byIcon(Icons.mic), findsOneWidget);

    await changerReseau(tester, [ConnectivityResult.none]);
    expect(micro(tester).onPressed, isNull);
  });

  testWidgets('le vert et le rouge ont chacun leur forme', (tester) async {
    expect(EtatVisuel.bon.forme, isNot(EtatVisuel.alerte.forme));
    for (final etat in EtatVisuel.values) {
      await tester.pumpWidget(MaterialApp(home: EtatChip(etat: etat, label: '3')));
      expect(tester.widget<Icon>(find.byType(Icon)).icon, etat.forme);
      expect(tester.widget<Icon>(find.byType(Icon)).color, etat.couleur);
    }
  });
}
