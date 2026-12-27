import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../voice/lecteur.dart';
import '../voice/lecture_ecran.dart';

/// Lit [texte] à haute voix ; touché pendant la lecture, il l'arrête.
class BoutonHautParleur extends StatefulWidget {
  const BoutonHautParleur({super.key, required this.texte, this.lecteur});

  final String Function() texte;

  /// Par défaut, celui de l'application.
  final Lecteur? lecteur;

  @override
  State<BoutonHautParleur> createState() => _BoutonHautParleurState();
}

class _BoutonHautParleurState extends State<BoutonHautParleur> {
  bool _sansVoix = false;

  Future<void> _toucher(Lecteur lecteur) async {
    if (lecteur.parle.value) {
      await lecteur.arreter();
      return;
    }
    final message = context.l10n.tr('noVoice');
    final messager = ScaffoldMessenger.maybeOf(context);
    final lu = await lecteur.lire(widget.texte());
    if (!mounted) return;
    setState(() => _sansVoix = !lu);
    if (!lu) {
      messager
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lecteur = widget.lecteur ?? context.read<Lecteur>();
    return ValueListenableBuilder<bool>(
      valueListenable: lecteur.parle,
      builder: (context, parle, _) => IconButton.filledTonal(
        tooltip: context.l10n.tr(parle ? 'stopReading' : 'speak'),
        iconSize: 36,
        padding: const EdgeInsets.all(AppSpacing.md),
        onPressed: () => _toucher(lecteur),
        icon: Icon(
          parle
              ? Icons.stop
              : _sansVoix
              ? Icons.volume_off
              : Icons.volume_up,
        ),
      ),
    );
  }
}

/// Titre d'une feuille de saisie, avec le haut-parleur toujours en haut à droite.
/// Tant que la feuille est ouverte, celui de la barre du bas lit la même chose.
class EnTeteFeuille extends StatelessWidget {
  const EnTeteFeuille({super.key, required this.titre, required this.texte});

  final String titre;
  final String Function() texte;

  @override
  Widget build(BuildContext context) {
    return LectureEcran(
      texte: texte,
      child: Row(
        children: [
          Expanded(
            child: Text(titre, style: Theme.of(context).textTheme.titleLarge),
          ),
          BoutonHautParleur(texte: texte),
        ],
      ),
    );
  }
}
