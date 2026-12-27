import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/annulation/annulation_cubit.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/barre_du_bas.dart';
import '../../../../core/widgets/confirmation.dart';
import '../../../../domain/entities/action_annulable.dart';

/// Cadre commun : le micro reste au centre de la barre du bas sur tous les
/// écrans, la maison ramène à l'accueil, « retour » annule la dernière action.
class AppShellPage extends StatelessWidget {
  const AppShellPage({
    super.key,
    required this.currentPath,
    required this.child,
  });

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final action = context.watch<AnnulationCubit>().state.action;
    return BlocListener<AnnulationCubit, AnnulationState>(
      listenWhen: (avant, apres) => apres.erreur != null && avant.erreur != apres.erreur,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.erreur!))),
      child: Scaffold(
        body: SafeArea(bottom: false, child: child),
        bottomNavigationBar: BarreDuBas(
          lecture: context.read<Lectures>().texte,
          accueil: currentPath == '/'
              ? null
              : BoutonBarre(
                  icon: Icons.home,
                  label: context.l10n.tr('home'),
                  onPressed: () => context.go('/'),
                ),
          retour: action == null
              ? null
              : BoutonBarre(
                  icon: Icons.undo,
                  label: context.l10n.tr('undo'),
                  onPressed: () => _retour(context, action),
                ),
        ),
      ),
    );
  }

  /// L'annulation enregistre un événement : elle se confirme aussi.
  Future<void> _retour(BuildContext context, ActionAnnulable action) async {
    final cubit = context.read<AnnulationCubit>();
    final oui = await confirmer(
      context,
      DemandeConfirmation(
        geste: Geste.retour,
        gesteAnnule: switch (action.type) {
          TypeAction.vente => Geste.vente,
          TypeAction.nouveauProduit => Geste.nouveauProduit,
          TypeAction.fiche => Geste.fiche,
          TypeAction.entree => Geste.entree,
          TypeAction.correction => Geste.correction,
          TypeAction.archive => Geste.archive,
        },
        lignes: [
          for (final l in action.lignes)
            LigneConfirmation(nom: l.nom, image: l.image, quantite: l.quantite),
        ],
        montant: action.montant,
        resteDu: action.resteDu ?? 0,
      ),
    );
    if (oui) await cubit.annuler(action.id);
  }
}
