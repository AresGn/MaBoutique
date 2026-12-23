import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/reseau/reseau_cubit.dart';

/// Cadre commun : le micro reste au centre de la barre du bas sur tous les
/// écrans, la maison ramène à l'accueil.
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
    return Scaffold(
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (currentPath != '/')
                  PositionedDirectional(
                    start: AppSpacing.lg,
                    child: IconButton.filledTonal(
                      tooltip: context.l10n.tr('home'),
                      iconSize: 36,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.home),
                    ),
                  ),
                const MicroButton(),
              ],
            ),
          ),
        ),
      ),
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
