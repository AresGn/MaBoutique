import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/app/recovery_app.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/core/voice/lecteur.dart';
import 'package:ma_boutique/core/widgets/barre_du_bas.dart';
import 'package:ma_boutique/core/widgets/haut_parleur.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/home/presentation/pages/home_page.dart';

class FauxLecteur implements Lecteur {
  final lus = <String>[];
  var arrets = 0;
  var voix = true;

  @override
  final ValueNotifier<bool> parle = ValueNotifier(false);

  @override
  Future<bool> lire(String texte) async {
    if (!voix) return false;
    lus.add(texte);
    parle.value = true;
    return true;
  }

  @override
  Future<void> arreter() async {
    await null;
    if (parle.value) arrets++;
    parle.value = false;
  }
}

/// Le haut-parleur est au même endroit sur chaque écran et lit ce qui compte
/// (E0-S6).
void main() {
  late FauxLecteur lecteur;
  late Offset place;

  Future<void> ouvrir(
    WidgetTester tester, {
    Size taille = const Size(360, 640),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = taille;
    addTearDown(tester.view.reset);
    lecteur = FauxLecteur();
    final d = (await tester.runAsync(() async {
      final d = await AppDependencies.create(
        database: AppDatabase(executor: NativeDatabase.memory()),
        reseauCubit: ReseauCubit(
          verifier: () async => [],
          changements: const Stream.empty(),
        ),
        lecteur: lecteur,
      );
      await d.productRepository.upsertProduct(
        const ProductUpsertInput(
          name: 'Piment sec',
          price: 225,
          stockQty: 3,
          unit: 'mesure',
        ),
      );
      await d.salesRepository.checkout(
        const SaleCheckoutInput(
          items: [
            CartItem(productId: 1, name: 'Piment sec', price: 225, qty: 2),
          ],
          paid: 200,
          customerName: 'Maman Afi',
        ),
      );
      return d;
    }))!;
    await tester.pumpWidget(MaBoutiqueRoot(dependencies: d));
    await charger(tester);
    place = tester.getCenter(parleur);
  }

  Future<void> toucher(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await charger(tester);
  }

  /// Touche le haut-parleur de la barre et rend ce qui a été lu.
  Future<String> ecouter(WidgetTester tester) async {
    expect(parleur, findsOneWidget);
    expect(
      tester.getCenter(parleur),
      place,
      reason: 'toujours au même endroit',
    );
    lecteur.parle.value = false;
    await toucher(tester, parleur);
    return lecteur.lus.last;
  }

  testWidgets('chaque écran se lit, montants en toutes lettres', (
    tester,
  ) async {
    await ouvrir(tester);
    expect(
      await ecouter(tester),
      'Ma Boutique. Vendre. Produits. Crédits. Point du jour.',
    );

    Future<void> aller(String label) async {
      if (find.byType(BoutonImage).evaluate().isEmpty) {
        await toucher(tester, find.byIcon(Icons.home));
      }
      await toucher(tester, find.widgetWithText(BoutonImage, label));
    }

    await aller('Produits');
    expect(
      await ecouter(tester),
      'Produits. Piment sec, deux cent vingt-cinq francs, une mesure en stock, stock bas.',
    );

    await aller('Vendre');
    expect(
      await ecouter(tester),
      'Vendre. Piment sec : deux cent vingt-cinq francs.',
    );
    await toucher(tester, find.text('Piment sec'));
    expect(
      await ecouter(tester),
      'une mesure de Piment sec à deux cent vingt-cinq francs. Total : deux cent vingt-cinq francs.',
    );

    await aller('Crédits');
    expect(await ecouter(tester), 'Crédits. Rien pour l’instant.');

    await aller('Point du jour');
    expect(
      await ecouter(tester),
      'Point du jour. Aujourd’hui : quatre cent cinquante francs, une vente. '
      'Ce mois : quatre cent cinquante francs, une vente. Stock bas : Piment sec.',
    );

    await toucher(tester, find.byTooltip('Réglages'));
    expect(await ecouter(tester), 'Réglages. Ma Boutique.');
    await toucher(tester, find.text('Sauvegarde'));
    expect(await ecouter(tester), 'Sauvegarde.');

    await tester.binding.handlePopRoute();
    await charger(tester);
    await toucher(tester, find.text('Historique des ventes'));
    expect(
      await ecouter(tester),
      'Ventes. Vente numéro un, quatre cent cinquante francs, reste à payer deux cent cinquante francs, Maman Afi.',
    );

    await toucher(tester, find.text('Vente 1'));
    expect(
      await ecouter(tester),
      'Vente numéro un. Maman Afi. deux Piment sec à deux cent vingt-cinq francs. '
      'Total : quatre cent cinquante francs. reste à payer : deux cent cinquante francs.',
    );
  });

  testWidgets('la confirmation se lit d’elle-même, et se tait après la réponse', (
    tester,
  ) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Vendre'));
    await toucher(tester, find.text('Piment sec'));
    await toucher(tester, find.text('Encaisser').last);

    // La feuille de paiement a son haut-parleur, en haut à droite ; celui de la
    // barre du bas lit alors la feuille.
    const paiement =
        'Total : deux cent vingt-cinq francs. payé : deux cent vingt-cinq francs.';
    lecteur.parle.value = false;
    await toucher(
      tester,
      find.descendant(
        of: find.byType(EnTeteFeuille),
        matching: find.byType(BoutonHautParleur),
      ),
    );
    expect(lecteur.lus.last, paiement);
    expect(await ecouter(tester), paiement);

    lecteur.lus.clear();
    await toucher(tester, find.text('Encaisser').last);
    const confirmation =
        'Vendre. Piment sec, une mesure. deux cent vingt-cinq francs. '
        'Bouton vert pour oui, bouton rouge pour non.';
    // Lue d'elle-même, une seule fois ; le bouton la répète.
    expect(lecteur.lus, [confirmation]);
    expect(lecteur.parle.value, isTrue);
    expect(await ecouter(tester), confirmation);
    final arrets = lecteur.arrets;
    await toucher(tester, find.byIcon(Icons.close));
    expect((lecteur.parle.value, lecteur.arrets), (false, arrets + 1));
  });

  testWidgets('toucher pendant la lecture l’arrête ; quitter l’écran aussi', (
    tester,
  ) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    await toucher(tester, parleur);
    expect(find.byIcon(Icons.stop), findsOneWidget);
    await toucher(tester, parleur);
    expect((lecteur.parle.value, lecteur.lus.length), (false, 1));

    await toucher(tester, parleur);
    await toucher(tester, find.byIcon(Icons.home));
    expect(lecteur.parle.value, isFalse);
  });

  testWidgets(
    'la voix se tait quand un autre écran ou une feuille passe devant',
    (tester) async {
      await ouvrir(tester);
      // L'accueil reste monté sous l'écran suivant.
      await toucher(tester, parleur);
      await toucher(tester, find.widgetWithText(BoutonImage, 'Vendre'));
      expect(lecteur.parle.value, isFalse);

      await toucher(tester, find.text('Piment sec'));
      await toucher(tester, parleur);
      await toucher(tester, find.text('Encaisser').last);
      expect(lecteur.parle.value, isFalse);
    },
  );

  testWidgets('la voix se tait quand l’application passe en arrière-plan', (
    tester,
  ) async {
    await ouvrir(tester);
    await toucher(tester, parleur);
    for (final etat in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(etat);
    }
    await tester.pump();
    expect(lecteur.parle.value, isFalse);
    for (final etat in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(etat);
    }
  });

  testWidgets('Point du jour se relit à jour au retour des Réglages', (
    tester,
  ) async {
    await ouvrir(tester);
    await toucher(tester, find.widgetWithText(BoutonImage, 'Point du jour'));
    await toucher(tester, find.byTooltip('Réglages'));
    await toucher(tester, find.text('Historique des ventes'));
    await toucher(tester, find.text('Vente 1'));
    await toucher(tester, find.text('Annuler la vente'));
    await toucher(tester, find.byIcon(Icons.check));
    for (var i = 0; i < 3; i++) {
      await tester.binding.handlePopRoute();
      await charger(tester);
    }
    expect(
      await ecouter(tester),
      contains('Aujourd’hui : zéro franc, aucune vente'),
    );
  });

  testWidgets('sans voix française, le bouton le montre', (tester) async {
    await ouvrir(tester);
    lecteur.voix = false;
    await toucher(tester, parleur);
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    expect(find.textContaining('voix française'), findsOneWidget);
  });

  testWidgets('petit écran : haut-parleur, maison, micro et retour tiennent', (
    tester,
  ) async {
    await ouvrir(tester, taille: const Size(320, 480));
    await toucher(tester, find.widgetWithText(BoutonImage, 'Produits'));
    expect(tester.getCenter(parleur), place);
    expect(tester.getCenter(find.byType(MicroButton)).dx, 160);
    expect(find.byIcon(Icons.undo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('l’écran de secours se lit aussi, sans le détail technique', (
    tester,
  ) async {
    final lecteur = FauxLecteur();
    await tester.pumpWidget(
      RecoveryApp(error: 'SqliteException(26)', lecteur: lecteur),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BoutonHautParleur));
    await tester.pumpAndSettle();
    expect(
      lecteur.lus.single,
      'L’application ne peut pas s’ouvrir. Demandez à un proche de restaurer une sauvegarde.',
    );
  });
}

/// Le haut-parleur de la barre du bas.
final parleur = find.descendant(
  of: find.byType(BarreDuBas),
  matching: find.byType(BoutonHautParleur),
);

/// La base répond hors de l'horloge simulée.
Future<void> charger(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();
  }
}
