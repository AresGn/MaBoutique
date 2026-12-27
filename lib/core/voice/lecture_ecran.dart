import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lecteur.dart';

/// Les écrans ouverts et ce que chacun fait lire. Le haut-parleur de la barre du
/// bas lit celui qui est affiché.
class Lectures {
  final List<_LectureEcranState> _ecrans = [];

  String texte() {
    for (final ecran in _ecrans.reversed) {
      // Les écrans recouverts restent montés : seul celui du dessus compte.
      if (ModalRoute.of(ecran.context)?.isCurrent ?? true) {
        return ecran.widget.texte();
      }
    }
    return '';
  }
}

/// Déclare ce que le haut-parleur lit sur cet écran. [texte] est appelé au
/// moment de la lecture, pour lire l'état à jour.
class LectureEcran extends StatefulWidget {
  const LectureEcran({super.key, required this.texte, required this.child});

  final String Function() texte;
  final Widget child;

  @override
  State<LectureEcran> createState() => _LectureEcranState();
}

class _LectureEcranState extends State<LectureEcran> {
  late final Lectures _lectures;
  late final Lecteur _lecteur;

  @override
  void initState() {
    super.initState();
    _lectures = context.read<Lectures>().._ecrans.add(this);
    _lecteur = context.read<Lecteur>();
  }

  @override
  void dispose() {
    _lectures._ecrans.remove(this);
    // Quitter l'écran coupe sa lecture.
    _lecteur.arreter();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
