import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/models/app_models.dart';
import '../../domain/entities/action_annulable.dart';
import '../../domain/repositories/repositories.dart';
import '../local/db/app_database.dart';
import '../local/db/calculs_derives.dart';
import '../local/db/journal.dart';
import 'local_repositories.dart';

/// Annule la dernière action en ajoutant l'événement inverse. Rien n'est
/// effacé des tables `prix`, `mouvement_stock` et `paiement`.
class LocalAnnulationRepository implements AnnulationRepository {
  LocalAnnulationRepository(this._db, this._ventes)
    : _journal = Journal(_db),
      _calculs = CalculsDerives(_db);

  final AppDatabase _db;
  final SalesRepository _ventes;
  final Journal _journal;
  final CalculsDerives _calculs;

  @override
  Future<ActionAnnulable?> derniere() async => (await _journal.lire())?.action;

  @override
  Stream<void> get changements => _journal.changements;

  @override
  Future<void> annuler(int id) {
    return _db.transaction(() async {
      final entree = await _journal.lire();
      // Ce qui a été confirmé doit être ce qu'on annule.
      if (entree == null || entree.action.id != id) {
        throw AppException('Cette action ne peut plus être annulée');
      }
      final inverse = entree.inverse;
      switch (entree.action.type) {
        case TypeAction.vente:
          await _ventes.cancelSale(inverse['venteId']! as int);
        case TypeAction.nouveauProduit:
          final produitId = inverse['produitId']! as int;
          await _corriger(produitId, -await _calculs.stock(produitId));
          await _archiver(produitId, DateTime.now());
        case TypeAction.fiche:
          await _retablirFiche(inverse);
        case TypeAction.entree || TypeAction.correction:
          await _corriger(inverse['produitId']! as int, -(inverse['ecart']! as int));
        case TypeAction.archive:
          await _archiver(inverse['produitId']! as int, null);
      }
      await _journal.oublier();
    });
  }

  Future<void> _retablirFiche(Map<String, Object?> inverse) async {
    final produitId = inverse['produitId']! as int;

    // La catégorie a pu être supprimée depuis.
    var categorieId = inverse['categorieId'] as int?;
    if (categorieId != null) {
      final categorie = await (_db.select(
        _db.categories,
      )..where((t) => t.id.equals(categorieId!))).getSingleOrNull();
      categorieId = categorie?.id;
    }
    await (_db.update(_db.produits)..where((t) => t.id.equals(produitId))).write(
      ProduitsCompanion(
        nom: Value(inverse['nom']! as String),
        categorieId: Value(categorieId),
        unite: Value(inverse['unite']! as String),
        seuil: Value(inverse['seuil']! as int),
      ),
    );

    final prix = inverse['prix'] as int?;
    if (prix != null && await _calculs.prixActuel(produitId) != prix) {
      await _db.into(_db.prix).insert(PrixCompanion.insert(produitId: produitId, montant: prix));
    }
    await _corriger(produitId, -(inverse['ecart']! as int));
    await changerPhotoPrincipale(_db, produitId, inverse['photo'] as String?);
  }

  /// Ajoute l'écart inverse. Il rétablit exactement le stock d'avant, même
  /// négatif.
  Future<void> _corriger(int produitId, int ecart) async {
    if (ecart == 0) return;
    await _db
        .into(_db.mouvementsStock)
        .insert(
          MouvementsStockCompanion.insert(
            produitId: produitId,
            type: TypeMouvement.correction,
            quantite: ecart,
          ),
        );
  }

  Future<void> _archiver(int produitId, DateTime? date) async {
    await (_db.update(
      _db.produits,
    )..where((t) => t.id.equals(produitId))).write(ProduitsCompanion(archiveLe: Value(date)));
  }
}
