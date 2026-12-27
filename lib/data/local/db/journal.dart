import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/entities/action_annulable.dart';
import 'app_database.dart';

/// Une entrée du journal : ce qu'on montre ([action]) et ce qu'il faut pour
/// écrire l'événement inverse ([inverse]).
typedef EntreeJournal = ({ActionAnnulable action, Map<String, Object?> inverse});

/// Ne garde que la dernière action. Chaque écriture se fait dans la même
/// transaction que l'action elle-même : les deux réussissent ou aucune.
class Journal {
  const Journal(this._db);

  final AppDatabase _db;

  Future<void> noter(
    TypeAction type, {
    required Map<String, Object?> inverse,
    required List<LigneResume> lignes,
    int? montant,
    int? resteDu,
  }) async {
    await oublier();
    await _db
        .into(_db.dernieresActions)
        .insert(
          DernieresActionsCompanion.insert(
            type: type,
            donnees: jsonEncode({
              'inverse': inverse,
              'montant': montant,
              'resteDu': resteDu,
              'lignes': [
                for (final l in lignes) {'nom': l.nom, 'quantite': l.quantite, 'image': l.image},
              ],
            }),
          ),
        );
  }

  Future<void> oublier() => _db.delete(_db.dernieresActions).go();

  Future<EntreeJournal?> lire() async {
    final row = await _db.select(_db.dernieresActions).getSingleOrNull();
    if (row == null) return null;
    final donnees = jsonDecode(row.donnees) as Map<String, Object?>;
    return (
      action: ActionAnnulable(
        id: row.id,
        type: row.type,
        montant: donnees['montant'] as int?,
        resteDu: donnees['resteDu'] as int?,
        lignes: [
          for (final l in (donnees['lignes']! as List).cast<Map<String, Object?>>())
            LigneResume(
              nom: l['nom']! as String,
              quantite: l['quantite'] as int?,
              image: l['image'] as String?,
            ),
        ],
      ),
      inverse: donnees['inverse']! as Map<String, Object?>,
    );
  }

  /// Signale chaque changement du journal.
  Stream<void> get changements => _db.tableUpdates(TableUpdateQuery.onTable(_db.dernieresActions));
}
