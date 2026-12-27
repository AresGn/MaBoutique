import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/app_theme.dart';
import '../utils/formatters.dart';
import '../voice/lecteur.dart';
import '../voice/phrases.dart' as voix;
import 'barre_du_bas.dart';
import 'product_image.dart';

/// Ce qu'on s'apprête à faire, reconnu à son image. [titre] n'est qu'une aide
/// pour un proche et pour le lecteur d'écran.
enum Geste {
  vente('🛍️', 'Vendre'),
  nouveauProduit('➕', 'Nouveau produit'),
  fiche('✏️', 'Modifier le produit'),
  entree('📦', 'Ajouter au stock'),
  correction('📋', 'Corriger le stock'),
  archive('🗑️', 'Archiver le produit'),
  annulationVente('❌', 'Annuler la vente'),
  retour('↩️', 'Annuler la dernière action'),

  /// En debug seulement (E8-S4).
  donneesSimulees('🧪', 'Charger les données simulées');

  const Geste(this.image, this.titre);

  final String image;
  final String titre;
}

class LigneConfirmation {
  const LigneConfirmation({
    required this.nom,
    this.image,
    this.quantite,
    this.unite,
    this.avant,
  });

  final String nom;
  final String? image;
  final int? quantite;
  final String? unite;

  /// Quand le stock change : la quantité d'avant ; [quantite] est celle d'après.
  final int? avant;
}

class DemandeConfirmation {
  const DemandeConfirmation({
    required this.geste,
    required this.lignes,
    this.montant,
    this.ancienMontant,
    this.resteDu = 0,
    this.gesteAnnule,
  });

  final Geste geste;
  final List<LigneConfirmation> lignes;
  final int? montant;

  /// Pour un changement de prix : l'ancien, montré barré avec une flèche.
  final int? ancienMontant;
  final int resteDu;

  /// Pour [Geste.retour] : ce qui va être annulé.
  final Geste? gesteAnnule;

  /// Ce que le haut-parleur lit avant qu'elle réponde.
  String get lecture => voix.phrase([
        geste.titre,
        gesteAnnule?.titre,
        for (final l in lignes.take(voix.maxElementsLus))
          [
            l.nom,
            if (l.avant != null) 'avant : ${voix.quantite(l.avant!, l.unite)}',
            if (l.quantite != null)
              '${l.avant != null ? 'après : ' : ''}${voix.quantite(l.quantite!, l.unite)}',
          ].join(', '),
        if (lignes.length > voix.maxElementsLus) 'et d’autres produits',
        if (ancienMontant != null) 'ancien prix : ${voix.francs(ancienMontant!)}',
        if (montant != null)
          '${ancienMontant != null ? 'nouveau prix : ' : ''}${voix.francs(montant!)}',
        if (resteDu > 0) 'reste à payer : ${voix.francs(resteDu)}',
        'Bouton vert pour oui, bouton rouge pour non',
      ]);
}

/// Écran de confirmation de toute action qui enregistre (PRD §2 et §6).
/// Rend `true` seulement si elle touche le bouton vert : le bouton rouge et le
/// retour du téléphone rendent `false`, et l'appelant n'écrit alors rien.
Future<bool> confirmer(BuildContext context, DemandeConfirmation demande) async {
  final lecteur = context.read<Lecteur>();
  // La lecture de l'écran d'avant ne concerne plus celui-ci.
  unawaited(lecteur.arreter());
  final oui = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => ConfirmationPage(demande: demande)),
  );
  unawaited(lecteur.arreter());
  return oui ?? false;
}

class ConfirmationPage extends StatefulWidget {
  const ConfirmationPage({super.key, required this.demande});

  final DemandeConfirmation demande;

  @override
  State<ConfirmationPage> createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage> {
  bool _repondu = false;

  /// Elle ne lit pas : l'écran se dit de lui-même (PRD §10).
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_repondu) {
        unawaited(context.read<Lecteur>().lire(widget.demande.lecture));
      }
    });
  }

  /// Un double toucher ne doit fermer que cet écran.
  void _repondre(bool oui) {
    if (_repondu) return;
    _repondu = true;
    Navigator.of(context).pop(oui);
  }

  @override
  Widget build(BuildContext context) {
    final demande = widget.demande;
    final seule = demande.lignes.length == 1;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Elle ne sait pas qu'on peut faire défiler : le produit rétrécit
            // pour tenir, et le montant et la dette restent toujours visibles.
            Expanded(
              child: LayoutBuilder(
                builder: (context, place) {
                  final produits = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        label: demande.geste.titre,
                        excludeSemantics: true,
                        child: Text(
                          demande.gesteAnnule == null
                              ? demande.geste.image
                              : '${demande.geste.image} ${demande.gesteAnnule!.image}',
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                      for (final ligne in demande.lignes) _Ligne(ligne, grande: seule),
                    ],
                  );
                  final contenu = SizedBox(
                    width: place.maxWidth - 2 * AppSpacing.lg,
                    child: produits,
                  );
                  // Au-delà de trois produits, la liste défile : la rétrécir la
                  // rendrait illisible.
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: demande.lignes.length > 3
                        ? SingleChildScrollView(child: contenu)
                        : Center(
                            child: FittedBox(fit: BoxFit.scaleDown, child: contenu),
                          ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: _Montants(demande),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: BoutonReponse(
                      label: 'Non',
                      icon: Icons.close,
                      couleur: AppColors.rouge,
                      onPressed: () => _repondre(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: BoutonReponse(
                      label: 'Oui',
                      icon: Icons.check,
                      couleur: AppColors.vert,
                      onPressed: () => _repondre(true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BarreDuBas(lecture: () => demande.lecture),
    );
  }
}

/// Ancien prix, montant et reste dû : toujours à l'écran.
class _Montants extends StatelessWidget {
  const _Montants(this.demande);

  final DemandeConfirmation demande;

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    final montant = demande.montant;
    final ancien = demande.ancienMontant;

    return Column(
      children: [
        if (ancien != null && montant != null)
          Semantics(
            label: 'Ancien prix : ${AppFormatters.money(ancien)}',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Text(
                    AppFormatters.money(ancien),
                    style: textes.titleLarge?.copyWith(decoration: TextDecoration.lineThrough),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(montant > ancien ? Icons.trending_up : Icons.trending_down, size: 32),
                ],
              ),
            ),
          ),
        if (montant != null) _TresGrand(AppFormatters.money(montant), textes.headlineLarge),
        if (demande.resteDu > 0)
          Semantics(
            label: 'Reste dû : ${AppFormatters.money(demande.resteDu)}',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  const Text('👩🏾⏳', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.warning_rounded, color: AppColors.rouge, size: 36),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    AppFormatters.money(demande.resteDu),
                    style: textes.headlineMedium?.copyWith(color: AppColors.rouge),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Photo, nom et quantité. En grand quand il n'y a qu'un produit.
class _Ligne extends StatelessWidget {
  const _Ligne(this.ligne, {required this.grande});

  final LigneConfirmation ligne;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    final photo = ProductImageWidget(imagePath: ligne.image, size: grande ? 160 : 56);
    final nom = Text(ligne.nom, textAlign: TextAlign.center, style: textes.headlineMedium);
    final quantite = ligne.quantite == null
        ? null
        : ligne.avant == null
            ? '× ${ligne.quantite}'
            : '${ligne.avant} → ${ligne.quantite}';

    if (grande) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          photo,
          const SizedBox(height: AppSpacing.sm),
          nom,
          if (quantite != null) _TresGrand(quantite, textes.headlineLarge),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          photo,
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(ligne.nom, style: textes.titleLarge)),
          if (quantite != null) Text(quantite, style: textes.headlineLarge),
        ],
      ),
    );
  }
}

class _TresGrand extends StatelessWidget {
  const _TresGrand(this.texte, this.style);

  final String texte;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(texte, style: style?.copyWith(fontSize: 56)),
    );
  }
}

/// Gros bouton vert « oui » ou rouge « non » : couleur et forme ensemble.
class BoutonReponse extends StatelessWidget {
  const BoutonReponse({
    super.key,
    required this.label,
    required this.icon,
    required this.couleur,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color couleur;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: couleur,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(112),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.xl),
        ),
        onPressed: onPressed,
        child: Icon(icon, size: 72),
      ),
    );
  }
}
