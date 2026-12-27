import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'annulation_cubit.dart';

/// Appelle [recharger] quand le bouton « retour » vient d'annuler une action.
class RechargerApresAnnulation extends StatelessWidget {
  const RechargerApresAnnulation({super.key, required this.recharger, required this.child});

  final VoidCallback recharger;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnnulationCubit, AnnulationState>(
      listenWhen: (avant, apres) => avant.annulations != apres.annulations,
      listener: (_, _) => recharger(),
      child: child,
    );
  }
}
