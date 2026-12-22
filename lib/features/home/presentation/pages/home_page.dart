import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';

/// Accueil du PRD (§6) : quatre gros boutons à images. Le micro est dans la
/// barre du bas, commune à tous les écrans.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // Réglages et sauvegarde : pour le proche qui l'aide.
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: l10n.tr('settings'),
                iconSize: 28,
                onPressed: () => context.go('/settings'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _Rangee(
                BoutonImage(
                  image: '🛍️',
                  badge: '💵',
                  label: l10n.tr('pos'),
                  fond: AppColors.fondVendre,
                  onTap: () => context.go('/pos'),
                ),
                BoutonImage(
                  image: '🌶️',
                  badge: '🍅',
                  label: l10n.tr('products'),
                  fond: AppColors.fondProduits,
                  onTap: () => context.go('/products'),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: _Rangee(
                BoutonImage(
                  image: '👩🏾',
                  badge: '⏳',
                  label: l10n.tr('credits'),
                  fond: AppColors.fondCredits,
                  onTap: () => context.go('/credits'),
                ),
                BoutonImage(
                  image: '💰',
                  badge: '🌙',
                  label: l10n.tr('reports'),
                  fond: AppColors.fondPoint,
                  onTap: () => context.go('/reports'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rangee extends StatelessWidget {
  const _Rangee(this.gauche, this.droite);

  final Widget gauche;
  final Widget droite;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: gauche),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: droite),
      ],
    );
  }
}

/// Gros bouton reconnu à son image. Le mot dessous n'est qu'une aide pour un
/// proche et pour le lecteur d'écran.
class BoutonImage extends StatelessWidget {
  const BoutonImage({
    super.key,
    required this.image,
    required this.badge,
    required this.label,
    required this.fond,
    required this.onTap,
  });

  final String image;
  final String badge;
  final String label;
  final Color fond;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fond,
        borderRadius: AppRadii.xl,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Expanded(
                  child: FittedBox(
                    child: SizedBox.square(
                      dimension: 120,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.topLeft,
                            child: _Sticker(image, taille: 96),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: _Sticker(badge, taille: 52),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: Theme.of(context).textTheme.titleLarge),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Émoji du téléphone affiché comme une image, à taille fixe.
class _Sticker extends StatelessWidget {
  const _Sticker(this.emoji, {required this.taille});

  final String emoji;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: taille,
      child: FittedBox(
        child: Text(emoji, style: const TextStyle(fontSize: 64)),
      ),
    );
  }
}
