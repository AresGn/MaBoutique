import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/home/presentation/pages/home_page.dart';

/// Réglages → charger les données SIMULÉES : rien n'est écrit sans « oui ».
void main() {
  testWidgets('confirmation, puis chargement avec des photos dessinées', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    final docs = Directory.systemTemp.createTempSync('mb_simule');
    addTearDown(() => docs.deleteSync(recursive: true));
    const canal = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      canal,
      (_) async => docs.path,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        canal,
        null,
      ),
    );

    final d = (await tester.runAsync(
      () => AppDependencies.create(
        database: AppDatabase(executor: NativeDatabase.memory()),
        reseauCubit: ReseauCubit(
          verifier: () async => [],
          changements: const Stream.empty(),
        ),
      ),
    ))!;
    await tester.pumpWidget(MaBoutiqueRoot(dependencies: d));

    Future<void> charger() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pumpAndSettle();
      }
    }

    Future<void> toucher(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await charger();
    }

    Future<int> produits() async => (await tester.runAsync(
      () => d.database.select(d.database.produits).get(),
    ))!.length;

    await charger();
    await toucher(find.widgetWithText(BoutonImage, 'Point du jour'));
    await toucher(find.byTooltip('Réglages'));
    final bouton = find.text('Charger les données simulées');
    await tester.scrollUntilVisible(
      bouton,
      100,
      scrollable: find.byType(Scrollable).first,
    );

    await toucher(bouton);
    await toucher(find.byIcon(Icons.close));
    expect(await produits(), 0);

    await toucher(bouton);
    await toucher(find.byIcon(Icons.check));
    // Neuf photos à dessiner et écrire : autant d'allers-retours hors de
    // l'horloge simulée.
    final message = find.text('Données simulées chargées');
    for (var i = 0; i < 10 && message.evaluate().isEmpty; i++) {
      await charger();
    }
    expect(find.text('Données simulées chargées'), findsOneWidget);
    expect(await produits(), 9);
    final photo = File('${docs.path}/photos_simulees/piment.png');
    expect(photo.readAsBytesSync().take(4), [0x89, 0x50, 0x4E, 0x47]);

    // Les écrans montrent les données, stock dérivé compris.
    await toucher(find.byIcon(Icons.home));
    await toucher(find.widgetWithText(BoutonImage, 'Produits'));
    expect(find.text('Ail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
