import 'package:drift/drift.dart';

import '../../../core/models/app_models.dart';
import '../../../domain/entities/action_annulable.dart';
import 'connection.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Produits,
    Photos,
    Prix,
    MouvementsStock,
    Ventes,
    LignesVente,
    Clients,
    Credits,
    Paiements,
    CommandesVocales,
    DernieresActions,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor}) : super(executor ?? DbFiles.openConnection());

  /// Tables où toute modification et toute suppression sont refusées.
  static const tablesAjoutSeul = ['prix', 'mouvement_stock', 'paiement'];

  /// 1 : tables de Mini-POS. 2 : tables du PRD (E0-S4).
  /// 3 : journal de la dernière action (E0-S5).
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _creerVerrous();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Les tables de Mini-POS ne sont ni reprises ni supprimées : une
            // installation d'essai ne perd rien, l'application les ignore.
            for (final table in allTables.where((t) => t != appSettings)) {
              await m.createTable(table);
            }
            await _creerVerrous();
            // ignore: experimental_member_use
            await m.alterTable(TableMigration(appSettings));
          } else if (from < 3) {
            await m.createTable(dernieresActions);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // Sans cela, INSERT OR REPLACE supprime une ligne sans déclencher
          // le verrou de suppression.
          await customStatement('PRAGMA recursive_triggers = ON');
        },
      );

  Future<void> _creerVerrous() async {
    for (final table in tablesAjoutSeul) {
      for (final action in ['UPDATE', 'DELETE']) {
        await customStatement(
          'CREATE TRIGGER ${table}_sans_${action.toLowerCase()} BEFORE $action ON $table '
          "BEGIN SELECT RAISE(ABORT, '$table : ajout seul'); END",
        );
      }
    }
  }
}
