import 'package:drift/drift.dart';

import 'app_database.dart';

/// Stock, prix actuel, reste dû et totaux, calculés à partir des événements.
/// C'est le seul endroit où ces règles s'écrivent.
class CalculsDerives {
  const CalculsDerives(this._db);

  final AppDatabase _db;

  /// Stock de chaque produit qui a au moins un mouvement.
  Future<Map<int, int>> stocks() => _parId(
        'SELECT produit_id AS id, SUM(quantite) AS valeur FROM mouvement_stock GROUP BY produit_id',
      );

  Future<int> stock(int produitId) async =>
      await _valeur(
        'SELECT SUM(quantite) AS valeur FROM mouvement_stock WHERE produit_id = ?',
        produitId,
      ) ??
      0;

  /// Le prix actuel est la dernière ligne ajoutée. On suit l'ordre d'ajout et
  /// non la date : l'horloge du téléphone peut reculer.
  Future<Map<int, int>> prixActuels() => _parId(
        'SELECT produit_id AS id, montant AS valeur FROM prix '
        'WHERE id IN (SELECT MAX(id) FROM prix GROUP BY produit_id)',
      );

  /// `null` si le produit n'a pas encore de prix.
  Future<int?> prixActuel(int produitId) => _valeur(
        'SELECT montant AS valeur FROM prix WHERE produit_id = ? ORDER BY id DESC LIMIT 1',
        produitId,
      );

  Future<Map<int, int>> totauxVentes() => _parId(
        'SELECT vente_id AS id, SUM(quantite * prix_unitaire) AS valeur '
        'FROM ligne_vente GROUP BY vente_id',
      );

  /// Montant dû moins paiements. Une vente annulée ne laisse aucune dette.
  /// Le reste est négatif si la cliente a payé plus que son dû.
  static const _resteParCredit = '''
SELECT c.id AS credit_id, c.client_id AS client_id, c.vente_id AS vente_id,
  CASE WHEN v.annulee_le IS NOT NULL THEN 0 ELSE
    COALESCE(
      c.montant,
      (SELECT SUM(l.quantite * l.prix_unitaire) FROM ligne_vente l WHERE l.vente_id = c.vente_id),
      0
    ) - COALESCE((SELECT SUM(p.montant) FROM paiement p WHERE p.credit_id = c.id), 0)
  END AS reste
FROM credit c LEFT JOIN vente v ON v.id = c.vente_id''';

  Future<int> resteDu(int creditId) async =>
      await _valeur(
        'SELECT reste AS valeur FROM ($_resteParCredit) WHERE credit_id = ?',
        creditId,
      ) ??
      0;

  /// Reste dû sur une vente : 0 si elle a été payée tout de suite.
  Future<int> resteDuVente(int venteId) async =>
      await _valeur(
        'SELECT reste AS valeur FROM ($_resteParCredit) WHERE vente_id = ?',
        venteId,
      ) ??
      0;

  /// Reste dû des ventes à crédit. Les ventes payées tout de suite sont absentes.
  Future<Map<int, int>> restesDusVentes() => _parId(
        'SELECT vente_id AS id, reste AS valeur FROM ($_resteParCredit) '
        'WHERE vente_id IS NOT NULL',
      );

  Future<Map<int, int>> resteDuParClient() => _parId(
        'SELECT client_id AS id, SUM(reste) AS valeur FROM ($_resteParCredit) GROUP BY client_id',
      );

  Future<Map<int, int>> _parId(String sql) async {
    final rows = await _db.customSelect(sql).get();
    return {for (final row in rows) row.read<int>('id'): row.read<int>('valeur')};
  }

  Future<int?> _valeur(String sql, int id) async {
    final row = await _db.customSelect(sql, variables: [Variable.withInt(id)]).getSingleOrNull();
    return row?.readNullable<int>('valeur');
  }
}
