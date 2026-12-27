import 'package:drift/drift.dart';

import '../../core/models/app_models.dart';
import '../../data/local/db/app_database.dart';
import 'donnees.dart';

/// Écrit les données SIMULÉES dans une base **vide**, avec des dates passées,
/// par les mêmes événements que l'application. Rend `false` sans rien écrire si
/// la base contient déjà quelque chose.
Future<bool> chargerDonneesSimulees(
  AppDatabase db, {
  required Future<String> Function(ProduitSimule produit) photo,
  DateTime? maintenant,
}) async {
  Future<bool> vide() async =>
      (await db.select(db.produits).get()).isEmpty &&
      (await db.select(db.ventes).get()).isEmpty &&
      (await db.select(db.clients).get()).isEmpty;

  if (!await vide()) return false;
  // Les fichiers sont écrits avant la transaction, qui reste courte.
  final photos = {for (final p in produitsSimules) p.nom: await photo(p)};
  final present = maintenant ?? DateTime.now();
  DateTime ilYa(int jours) => present.subtract(Duration(days: jours));

  return db.transaction(() async {
    if (!await vide()) return false;

    final ids = <String, int>{};
    for (final p in produitsSimules) {
      final id = ids[p.nom] = await db
          .into(db.produits)
          .insert(
            ProduitsCompanion.insert(
              nom: p.nom,
              nomADire: Value(p.nomADire),
              unite: Value(p.unite),
              seuil: Value(p.seuil),
              creeLe: Value(ilYa(30)),
            ),
          );
      await db
          .into(db.photos)
          .insert(
            PhotosCompanion.insert(
              produitId: id,
              chemin: photos[p.nom]!,
              position: 1,
            ),
          );
      // Le prix actuel est la dernière ligne ajoutée : l'ancien d'abord.
      for (final (montant, jours) in [
        if (p.ancienPrix != null) (p.ancienPrix!, 30),
        (p.prix, p.ancienPrix == null ? 30 : 10),
      ]) {
        await db
            .into(db.prix)
            .insert(
              PrixCompanion.insert(
                produitId: id,
                montant: montant,
                date: Value(ilYa(jours)),
              ),
            );
      }
      await db
          .into(db.mouvementsStock)
          .insert(
            MouvementsStockCompanion.insert(
              produitId: id,
              type: TypeMouvement.entree,
              quantite: p.stock,
              date: Value(ilYa(8)),
            ),
          );
    }

    final clients = {
      for (final nom in clientsSimules)
        nom: await db
            .into(db.clients)
            .insert(ClientsCompanion.insert(nom: nom)),
    };

    final prix = {for (final p in produitsSimules) p.nom: p.prix};
    for (final v in ventesSimulees) {
      final date = ilYa(v.ilYaJours);
      final venteId = await db
          .into(db.ventes)
          .insert(VentesCompanion.insert(date: Value(date)));
      for (final MapEntry(key: nom, value: quantite) in v.lignes.entries) {
        final ligneId = await db
            .into(db.lignesVente)
            .insert(
              LignesVenteCompanion.insert(
                venteId: venteId,
                produitId: ids[nom]!,
                quantite: quantite,
                prixUnitaire: prix[nom]!,
              ),
            );
        await db
            .into(db.mouvementsStock)
            .insert(
              MouvementsStockCompanion.insert(
                produitId: ids[nom]!,
                type: TypeMouvement.vente,
                quantite: -quantite,
                ligneVenteId: Value(ligneId),
                date: Value(date),
              ),
            );
      }
      if (v.client == null) continue;
      final creditId = await db
          .into(db.credits)
          .insert(
            CreditsCompanion.insert(
              clientId: clients[v.client]!,
              venteId: Value(venteId),
              date: Value(date),
              dateRappel: Value(
                present.add(Duration(days: v.rappelDansJours ?? 7)),
              ),
            ),
          );
      if ((v.paye ?? 0) > 0) {
        await db
            .into(db.paiements)
            .insert(
              PaiementsCompanion.insert(
                creditId: creditId,
                montant: v.paye!,
                date: Value(date),
              ),
            );
      }
    }

    // « Retour » ne doit pas défaire un geste d'avant le chargement.
    await db.delete(db.dernieresActions).go();
    return true;
  });
}
