import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/app.dart';
import 'package:ma_boutique/app/app_dependencies.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/core/reseau/reseau_cubit.dart';
import 'package:ma_boutique/core/voice/lecteur.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/features/products/presentation/widgets/sticker_categorie.dart';

class _FauxLecteur implements Lecteur {
  final lus = <String>[];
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
    parle.value = false;
  }
}

void main() {
  group('stickerPourCategorie', () {
    test('associe une icône reconnaissable aux mots entiers', () {
      expect(
        stickerPourCategorie('Piment rouge', 1).icon,
        Icons.local_fire_department_rounded,
      );
      expect(
        stickerPourCategorie('Tomate fraîche', 2).icon,
        Icons.eco_rounded,
      );
      expect(
        stickerPourCategorie('Huile végétale', 3).icon,
        Icons.water_drop_rounded,
      );
      expect(
        stickerPourCategorie('Sel fin', 4).icon,
        Icons.grain_rounded,
      );
      expect(
        stickerPourCategorie('Eau de Javel', 5).icon,
        Icons.cleaning_services_rounded,
      );
      expect(
        stickerPourCategorie('Vaisselle', 6).icon,
        Icons.cleaning_services_rounded,
      );
      expect(
        stickerPourCategorie('Volaille', 7).icon,
        Icons.set_meal_rounded,
      );
      expect(
        stickerPourCategorie('Gâteaux', 8).icon,
        isNot(Icons.local_drink_rounded),
      );
    });

    test('n’utilise ni rouge ni vert décoratif', () {
      final samples = ['Piment', 'Tomate', 'Huile', 'Sel', 'Divers'];
      for (var i = 0; i < samples.length; i++) {
        final color = stickerPourCategorie(samples[i], i + 1).color;
        expect(color, isNot(const Color(0xFFC62828)));
        expect(color, isNot(const Color(0xFF2E7D32)));
        expect(color, isNot(const Color(0xFF00796B)));
      }
    });
  });

  group('StickerCategorie', () {
    testWidgets('affiche icône et libellé et réagit au toucher', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StickerCategorie(
              label: 'Piment',
              icon: Icons.local_fire_department_rounded,
              color: Colors.orange,
              selected: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
      expect(find.text('Piment'), findsOneWidget);
      expect(find.bySemanticsLabel('Piment'), findsOneWidget);

      await tester.tap(find.byType(StickerCategorie));
      expect(tapped, isTrue);
    });

    testWidgets('affiche la photo du produit quand imagePath est fourni', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StickerCategorie(
              label: 'Divers',
              icon: Icons.category_rounded,
              color: Colors.blue,
              imagePath: '/tmp/produit.png',
              selected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.category_rounded), findsNothing);
      expect(find.text('Divers'), findsOneWidget);
    });
  });

  group('ProductsPage stickers', () {
    testWidgets('toucher un sticker filtre les produits et lit le nom', (tester) async {
      final lecteur = _FauxLecteur();
      final d = (await tester.runAsync(() async {
        final d = await AppDependencies.create(
          database: AppDatabase(executor: NativeDatabase.memory()),
          reseauCubit: ReseauCubit(
            verifier: () async => [],
            changements: const Stream.empty(),
          ),
          lecteur: lecteur,
        );
        final catPiment = await d.productRepository.addCategory('Piment');
        final catHuile = await d.productRepository.addCategory('Huile');

        await d.productRepository.upsertProduct(
          ProductUpsertInput(
            name: 'Piment fort',
            categoryId: catPiment,
            price: 500,
            stockQty: 10,
          ),
        );
        await d.productRepository.upsertProduct(
          ProductUpsertInput(
            name: 'Huile rouge',
            categoryId: catHuile,
            price: 1000,
            stockQty: 5,
          ),
        );
        return d;
      }))!;

      await tester.pumpWidget(MaBoutiqueRoot(dependencies: d));
      await tester.pumpAndSettle();

      // Naviguer vers l'écran Produits depuis l'accueil.
      await tester.tap(find.text('Produits'));
      await tester.pumpAndSettle();

      expect(find.text('Piment fort'), findsOneWidget);
      expect(find.text('Huile rouge'), findsOneWidget);

      await tester.tap(find.widgetWithText(StickerCategorie, 'Piment'));
      await tester.pumpAndSettle();

      expect(find.text('Piment fort'), findsOneWidget);
      expect(find.text('Huile rouge'), findsNothing);
      expect(lecteur.lus, contains('Piment'));
    });
  });
}
