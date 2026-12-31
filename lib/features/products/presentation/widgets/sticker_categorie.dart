import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

/// Données visuelles d'un sticker de catégorie (icône et couleur).
class StickerCategorieData {
  const StickerCategorieData({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;
}

const _paletteFallback = <StickerCategorieData>[
  StickerCategorieData(icon: Icons.shopping_basket_rounded, color: Color(0xFFD84315)),
  StickerCategorieData(icon: Icons.spa_rounded, color: Color(0xFF2E7D32)),
  StickerCategorieData(icon: Icons.kitchen_rounded, color: Color(0xFF1565C0)),
  StickerCategorieData(icon: Icons.bakery_dining_rounded, color: Color(0xFFEF6C00)),
  StickerCategorieData(icon: Icons.local_grocery_store_rounded, color: Color(0xFF6A1B9A)),
  StickerCategorieData(icon: Icons.egg_rounded, color: Color(0xFF00838F)),
];

/// Retourne un sticker reconnaissable sans lire pour une catégorie donnée.
StickerCategorieData stickerPourCategorie(String name, int id) {
  final n = name.toLowerCase();
  if (n.contains('piment') || n.contains('poivre') || n.contains('épice') || n.contains('epice') || n.contains('gingembre')) {
    return const StickerCategorieData(icon: Icons.local_fire_department_rounded, color: Color(0xFFC62828));
  }
  if (n.contains('tomate') || n.contains('légume') || n.contains('legume') || n.contains('oignon') || n.contains('ail')) {
    return const StickerCategorieData(icon: Icons.eco_rounded, color: Color(0xFF2E7D32));
  }
  if (n.contains('huile') || n.contains('sauce') || n.contains('liquide')) {
    return const StickerCategorieData(icon: Icons.water_drop_rounded, color: Color(0xFFEF6C00));
  }
  if (n.contains('sel') || n.contains('sucre') || n.contains('farine') || n.contains('poudre')) {
    return const StickerCategorieData(icon: Icons.grain_rounded, color: Color(0xFF283593));
  }
  if (n.contains('cube') || n.contains('maggi') || n.contains('bouillon') || n.contains('condiment')) {
    return const StickerCategorieData(icon: Icons.widgets_rounded, color: Color(0xFF8D6E63));
  }
  if (n.contains('poisson') || n.contains('viande') || n.contains('crevette')) {
    return const StickerCategorieData(icon: Icons.set_meal_rounded, color: Color(0xFF0277BD));
  }
  if (n.contains('riz') || n.contains('céréale') || n.contains('cereale') || n.contains('haricot')) {
    return const StickerCategorieData(icon: Icons.rice_bowl_rounded, color: Color(0xFFD84315));
  }
  if (n.contains('boisson') || n.contains('eau') || n.contains('jus')) {
    return const StickerCategorieData(icon: Icons.local_drink_rounded, color: Color(0xFF00838F));
  }
  if (n.contains('savon') || n.contains('hygiène') || n.contains('hygiene') || n.contains('ménage') || n.contains('menage')) {
    return const StickerCategorieData(icon: Icons.cleaning_services_rounded, color: Color(0xFF6A1B9A));
  }
  final index = id.abs() % _paletteFallback.length;
  return _paletteFallback[index];
}

/// Sticker tactile pour filtrer les produits par catégorie sans avoir besoin de lire.
class StickerCategorie extends StatelessWidget {
  const StickerCategorie({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = selected ? color.withValues(alpha: 0.18) : theme.colorScheme.surface;
    final borderColor = selected ? color : theme.colorScheme.outlineVariant;

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borderColor,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minWidth: 78),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? color : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
