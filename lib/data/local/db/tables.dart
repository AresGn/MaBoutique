import 'package:drift/drift.dart';

import '../../../core/models/app_models.dart';
import '../../../domain/entities/action_annulable.dart';

/// Tables du PRD (§7). Trois règles valent partout :
/// - les montants sont des entiers en FCFA ;
/// - le stock, le prix actuel et le reste dû ne sont jamais des colonnes :
///   ils se calculent (voir `CalculsDerives`) ;
/// - `prix`, `mouvement_stock` et `paiement` ne font qu'ajouter des lignes.

@DataClassName('Categorie')
class Categories extends Table {
  @override
  String get tableName => 'categorie';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nom => text().unique()();

  /// Dessin qui représente la catégorie (E1-S1).
  TextColumn get sticker => text().nullable()();
}

@DataClassName('Produit')
class Produits extends Table {
  @override
  String get tableName => 'produit';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nom => text()();

  /// Nom français envoyé à Deepgram quand le nom local est mal reconnu.
  TextColumn get nomADire => text().nullable()();

  /// Enregistrement du nom, rejoué par le haut-parleur.
  TextColumn get audioNom => text().nullable()();
  IntColumn get categorieId =>
      integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();

  /// tas, mesure, sachet, kilo.
  TextColumn get unite => text().withDefault(const Constant('sachet'))();

  /// En dessous ou à ce niveau, le stock est bas.
  IntColumn get seuil => integer().withDefault(const Constant(5))();
  DateTimeColumn get creeLe => dateTime().withDefault(currentDateAndTime)();

  /// Un produit ne se supprime pas : archivé, il garde son historique.
  DateTimeColumn get archiveLe => dateTime().nullable()();
}

@DataClassName('Photo')
class Photos extends Table {
  @override
  String get tableName => 'photo';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get produitId => integer().references(Produits, #id)();
  TextColumn get chemin => text()();

  /// De 1 à 3 : la plus petite position est la photo principale.
  IntColumn get position => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {produitId, position},
      ];

  @override
  List<String> get customConstraints => ['CHECK (position BETWEEN 1 AND 3)'];
}

/// Ajout seul : un changement de prix est une nouvelle ligne.
@DataClassName('PrixDate')
class Prix extends Table {
  @override
  String get tableName => 'prix';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get produitId => integer().references(Produits, #id)();
  IntColumn get montant => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (montant > 0)'];
}

/// Ajout seul. `quantite` est signée : le stock est la somme des quantités.
@DataClassName('MouvementStock')
class MouvementsStock extends Table {
  @override
  String get tableName => 'mouvement_stock';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get produitId => integer().references(Produits, #id)();
  TextColumn get type => textEnum<TypeMouvement>()();

  /// Pour une correction d'inventaire : l'écart, pas la quantité comptée.
  IntColumn get quantite => integer()();
  IntColumn get ligneVenteId => integer().nullable().references(LignesVente, #id)();

  /// Prix d'achat unitaire facultatif d'une entrée.
  IntColumn get prixAchat => integer().nullable()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  /// Une ligne de vente ne sort du stock, et n'y revient, qu'une fois.
  @override
  List<Set<Column>> get uniqueKeys => [
        {ligneVenteId, type},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK ((type = 'entree' AND quantite > 0 AND ligne_vente_id IS NULL) "
            "OR (type = 'vente' AND quantite < 0 AND ligne_vente_id IS NOT NULL) "
            "OR (type = 'annulation' AND quantite > 0 AND ligne_vente_id IS NOT NULL) "
            "OR (type = 'correction' AND quantite <> 0 AND ligne_vente_id IS NULL))",
        "CHECK (prix_achat IS NULL OR (type = 'entree' AND prix_achat > 0))",
      ];
}

/// Le total se calcule à partir des lignes de vente.
@DataClassName('Vente')
class Ventes extends Table {
  @override
  String get tableName => 'vente';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get annuleeLe => dateTime().nullable()();
}

@DataClassName('LigneVente')
class LignesVente extends Table {
  @override
  String get tableName => 'ligne_vente';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get venteId => integer().references(Ventes, #id)();
  IntColumn get produitId => integer().references(Produits, #id)();
  IntColumn get quantite => integer()();

  /// Prix du jour de la vente : un changement de prix ne le touche pas.
  IntColumn get prixUnitaire => integer()();

  @override
  List<String> get customConstraints => [
        'CHECK (quantite > 0)',
        'CHECK (prix_unitaire > 0)',
      ];
}

@DataClassName('Client')
class Clients extends Table {
  @override
  String get tableName => 'client';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nom => text()();
  TextColumn get audioNom => text().nullable()();

  /// Photo ou dessin choisi.
  TextColumn get image => text().nullable()();
  TextColumn get telephone => text().nullable()();
}

/// Créance. Elle vient d'une vente (le montant dû est alors le total de la
/// vente), ou d'un montant noté directement (« Crédit Maman Afi deux mille »).
@DataClassName('Credit')
class Credits extends Table {
  @override
  String get tableName => 'credit';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get clientId => integer().references(Clients, #id)();
  IntColumn get venteId => integer().nullable().unique().references(Ventes, #id)();

  /// Seulement pour un crédit sans vente. Ce n'est pas le reste dû.
  IntColumn get montant => integer().nullable()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dateRappel => dateTime().nullable()();

  @override
  List<String> get customConstraints => [
        'CHECK ((vente_id IS NULL AND montant IS NOT NULL AND montant > 0) '
            'OR (vente_id IS NOT NULL AND montant IS NULL))',
      ];
}

/// Ajout seul. Un paiement s'annule par une ligne négative qui le désigne.
@DataClassName('Paiement')
class Paiements extends Table {
  @override
  String get tableName => 'paiement';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get creditId => integer().references(Credits, #id)();
  IntColumn get montant => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  IntColumn get annulePaiementId => integer().nullable().unique().references(Paiements, #id)();

  @override
  List<String> get customConstraints => [
        'CHECK ((annule_paiement_id IS NULL AND montant > 0) '
            'OR (annule_paiement_id IS NOT NULL AND montant < 0))',
      ];
}

/// Journal local des commandes vocales (audio, texte compris, décision).
@DataClassName('CommandeVocaleNotee')
class CommandesVocales extends Table {
  @override
  String get tableName => 'commande_vocale';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  TextColumn get audio => text().nullable()();
  TextColumn get texte => text().nullable()();

  /// Décision prise, par exemple confirmée ou refusée (fixée par E6-S6).
  TextColumn get decision => text().nullable()();
}

/// La dernière action enregistrée, pour le bouton « retour » (une seule ligne).
/// Ce n'est pas de l'historique : celui-ci reste dans les tables d'événements.
/// Hors des tables du PRD.
@DataClassName('DerniereActionNotee')
class DernieresActions extends Table {
  @override
  String get tableName => 'derniere_action';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<TypeAction>()();

  /// JSON : ce qu'on montre avant d'annuler et l'événement inverse à écrire.
  TextColumn get donnees => text()();
}

/// Réglages de l'application (une seule ligne). Hors des tables du PRD.
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get storeName => text().withDefault(const Constant('Ma Boutique'))();
  TextColumn get storePhone => text().nullable()();

  /// Début de la période affichée par défaut dans le point.
  DateTimeColumn get lastReportReset => dateTime().nullable()();
  TextColumn get currency => text().withDefault(const Constant('FCFA'))();
  TextColumn get language => text().withDefault(const Constant('fr'))();
  BoolColumn get allowNegativeStock => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
