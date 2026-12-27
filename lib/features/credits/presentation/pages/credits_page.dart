import 'package:flutter/material.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/states.dart';

/// Vide pour l'instant : les clients et leurs crédits arrivent avec l'epic E5.
class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LectureEcran(
      texte: () => phrase([context.l10n.tr('credits'), context.l10n.tr('empty')]),
      child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.tr('credits'))),
      body: EmptyState(
        message: context.l10n.tr('empty'),
        icon: Icons.people_outline,
      ),
    ),
    );
  }
}
