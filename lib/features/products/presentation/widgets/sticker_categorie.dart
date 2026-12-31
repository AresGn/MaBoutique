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

/// Palette neutre (sans rouge ni vert, réservés par le PRD §2) pour les
/// catégories non reconnues par mot-clé.
const _paletteFallback = <StickerCategorieData>[
  StickerCategorieData(icon: Icons.category_rounded, color: Color(0xFF1565C0)),
  StickerCategorieData(icon: Icons.inventory_2_rounded, color: Color(0xFF6A1B9A)),
  StickerCategorieData(icon: Icons.label_rounded, color: Color(0xFF00838F)),
  StickerCategorieData(icon: Icons.style_rounded, color: Color(0xFFEF6C00)),
  StickerCategorieData(icon: Icons.bookmark_rounded, color: Color(0xFF283593)),
  StickerCategorieData(icon: Icons.folder_rounded, color: Color(0xFF5D4037)),
];

bool _contientMot(String texte, List<String> mots) {
  final tokens = RegExp(r'[a-zàâäéèêëïîôöùûüç]+')
      .allMatches(texte.toLowerCase())
      .map((m) => m.group(0)!)
      .toSet();
  for (final mot in mots) {
    if (tokens.contains(mot) || tokens.contains('${mot}s') || tokens.contains('${mot}x')) {
      return true;
    }
  }
  return false;
}

/// Retourne un sticker reconnaissable sans lire pour une catégorie donnée.
/// N'utilise ni rouge ni vert (réservés aux alertes et validations).
StickerCategorieData stickerPourCategorie(String name, int id) {
  // Traiter les produits d'entretien avant les boissons ("Eau de Javel").
  if (_contientMot(name, ['savon', 'hygiène', 'hygiene', 'ménage', 'menage', 'javel', 'vaisselle', 'lessive'])) {
    return const StickerCategorieData(icon: Icons.cleaning_services_rounded, color: Color(0xFF6A1B9A));
  }
  if (_contientMot(name, ['piment', 'poivre', 'épice', 'epice', 'gingembre'])) {
    return const StickerCategorieData(icon: Icons.local_fire_department_rounded, color: Color(0xFFE65100));
  }
  if (_contientMot(name, ['tomate', 'légume', 'legume', 'oignon', 'ail'])) {
    return const StickerCategorieData(icon: Icons.eco_rounded, color: Color(0xFF00796B));
  }
  if (_contientMot(name, ['huile', 'sauce', 'liquide'])) {
    return const StickerCategorieData(icon: Icons.water_drop_rounded, color: Color(0xFFEF6C00));
  }
  if (_contientMot(name, ['sel', 'sucre', 'farine', 'poudre'])) {
    return const StickerCategorieData(icon: Icons.grain_rounded, color: Color(0xFF283593));
  }
  if (_contientMot(name, ['cube', 'maggi', 'bouillon', 'condiment'])) {
    return const StickerCategorieData(icon: Icons.widgets_rounded, color: Color(0xFF6D4C41));
  }
  if (_contientMot(name, ['poisson', 'viande', 'crevette', 'volaille', 'poulet'])) {
    return const StickerCategorieData(icon: Icons.set_meal_rounded, color: Color(0xFF0277BD));
  }
  if (_contientMot(name, ['riz', 'céréale', 'cereale', 'haricot', 'maïs', 'mais'])) {
    return const StickerCategorieData(icon: Icons.rice_bowl_rounded, color: Color(0xFFF57C00));
  }
  if (_contientMot(name, ['boisson', 'eau', 'jus', 'lait'])) {
    return const StickerCategorieData(icon: Icons.local_drink_rounded, color: Color(0xFF00838F));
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
