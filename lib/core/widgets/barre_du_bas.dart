import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../reseau/reseau_cubit.dart';

/// Barre commune à tous les écrans : le micro est toujours au centre, les
/// boutons de [debut] à sa gauche, ceux de [fin] à sa droite.
class BarreDuBas extends StatelessWidget {
  const BarreDuBas({super.key, this.debut = const [], this.fin = const []});

  final List<Widget> debut;
  final List<Widget> fin;

  Widget _cote(List<Widget> boutons) => Expanded(
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: boutons),
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 88,
          child: Row(children: [_cote(debut), const MicroButton(), _cote(fin)]),
        ),
      ),
    );
  }
}

/// Bouton rond d'un côté du micro.
class BoutonBarre extends StatelessWidget {
  const BoutonBarre({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: label,
      iconSize: 36,
      padding: const EdgeInsets.all(AppSpacing.md),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

/// Micro central. Grisé et barré sans réseau : la forme change avec la couleur.
class MicroButton extends StatelessWidget {
  const MicroButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enLigne = context.watch<ReseauCubit>().state;
    return IconButton.filled(
      tooltip: l10n.tr(enLigne ? 'mic' : 'micOffline'),
      iconSize: 44,
      padding: const EdgeInsets.all(AppSpacing.lg),
      // L'enregistrement de la commande vocale arrive avec E6-S1.
      onPressed: enLigne
          ? () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.tr('micSoon'))))
          : null,
      icon: Icon(enLigne ? Icons.mic : Icons.mic_off),
    );
  }
}
