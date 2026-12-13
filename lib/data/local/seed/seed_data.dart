import 'package:drift/drift.dart';

import '../../local/db/app_database.dart';

/// Ne crée aucun produit, catégorie ou client de démonstration : chaque
/// installation commence vide, prête pour les vrais produits de la boutique.
class SeedData {
  const SeedData(this.db);

  final AppDatabase db;

  Future<void> ensureSeeded() async {
    await _ensureSettings();
  }

  /// Insère les réglages par défaut au tout premier lancement seulement
  /// (insertOrIgnore : ne réécrit jamais des réglages déjà modifiés).
  Future<void> _ensureSettings() async {
    await db.into(db.appSettings).insert(
          AppSettingsCompanion.insert(
            id: const Value(1),
            storeName: const Value('Ma Boutique'),
            currency: const Value('FCFA'),
            taxEnabled: const Value(false),
            language: const Value('fr'),
            allowNegativeStock: const Value(false),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
