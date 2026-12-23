import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Langage visuel du PRD (§2) : la couleur et la forme vont toujours ensemble,
/// pour rester lisibles sans distinguer le vert du rouge.
enum EtatVisuel {
  /// Argent reçu ou stock suffisant.
  bon(AppColors.vert, Icons.check_circle),

  /// Dette, stock bas ou erreur.
  alerte(AppColors.rouge, Icons.warning_rounded);

  const EtatVisuel(this.couleur, this.forme);

  final Color couleur;
  final IconData forme;
}

/// Pastille verte ou rouge avec sa forme.
class EtatChip extends StatelessWidget {
  const EtatChip({super.key, required this.etat, required this.label}) : lu = null;

  const EtatChip.stock({super.key, required bool bas, required this.label})
      : etat = bas ? EtatVisuel.alerte : EtatVisuel.bon,
        lu = bas ? 'Stock bas : $label' : 'Stock : $label';

  final EtatVisuel etat;
  final String label;

  /// Ce que dit le lecteur d'écran quand le texte affiché ne suffit pas.
  final String? lu;

  @override
  Widget build(BuildContext context) {
    final pastille = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: etat.couleur.withValues(alpha: .12),
        borderRadius: AppRadii.md,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(etat.forme, color: etat.couleur, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: etat.couleur),
            ),
          ),
        ],
      ),
    );
    if (lu == null) return pastille;
    return Semantics(label: lu, excludeSemantics: true, child: pastille);
  }
}

/// Message d'erreur : rouge et triangle.
class ErreurTexte extends StatelessWidget {
  const ErreurTexte(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    const etat = EtatVisuel.alerte;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(etat.forme, color: etat.couleur),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(message, style: TextStyle(color: etat.couleur))),
      ],
    );
  }
}
