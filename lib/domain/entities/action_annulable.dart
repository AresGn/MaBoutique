import 'package:equatable/equatable.dart';

/// Gestes enregistrés que le bouton « retour » sait annuler.
/// Les noms sont enregistrés en base.
enum TypeAction { vente, nouveauProduit, fiche, entree, correction, archive }

/// Une ligne de ce qui a été fait, pour la montrer avant de l'annuler.
class LigneResume extends Equatable {
  const LigneResume({required this.nom, this.quantite, this.image});

  final String nom;
  final int? quantite;
  final String? image;

  @override
  List<Object?> get props => [nom, quantite, image];
}

/// La dernière action enregistrée, telle que le bouton « retour » la montre.
class ActionAnnulable extends Equatable {
  const ActionAnnulable({
    required this.id,
    required this.type,
    required this.lignes,
    this.montant,
    this.resteDu,
  });

  final int id;
  final TypeAction type;
  final List<LigneResume> lignes;
  final int? montant;
  final int? resteDu;

  @override
  List<Object?> get props => [id, type, lignes, montant, resteDu];
}
