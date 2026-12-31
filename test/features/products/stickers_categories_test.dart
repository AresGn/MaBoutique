import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/features/products/presentation/widgets/sticker_categorie.dart';

void main() {
  group('stickerPourCategorie', () {
    test('associe une icône reconnaissable aux condiments courants', () {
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
    });

    test('retourne un sticker déterministe pour une catégorie inconnue', () {
      final a = stickerPourCategorie('Divers', 7);
      final b = stickerPourCategorie('Divers', 7);
      expect(a.icon, b.icon);
      expect(a.color, b.color);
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
              color: Colors.red,
              selected: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
      expect(find.text('Piment'), findsOneWidget);

      await tester.tap(find.byType(StickerCategorie));
      expect(tapped, isTrue);
    });
  });
}
