import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/repositories/local_repositories.dart';

const tablesPrd = [
  'categorie',
  'produit',
  'photo',
  'prix',
  'mouvement_stock',
  'vente',
  'ligne_vente',
  'client',
  'credit',
  'paiement',
  'commande_vocale',
];

Future<Set<String>> nomsDesTables(AppDatabase db) async {
  final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get();
  return rows.map((r) => r.read<String>('name')).toSet();
}

void main() {
  late AppDatabase db;

  Future<void> refuse(String sql) =>
      expectLater(db.customStatement(sql), throwsA(isA<Exception>()), reason: sql);

  tearDown(() => db.close());

  group('base neuve', () {
    setUp(() async {
      db = AppDatabase(executor: NativeDatabase.memory());
      await db.customStatement("INSERT INTO produit (id, nom) VALUES (1, 'Piment sec')");
      await db.customStatement("INSERT INTO client (id, nom) VALUES (1, 'Maman Afi')");
      await db.customStatement('INSERT INTO credit (id, client_id, montant) VALUES (1, 1, 2000)');
      await db.customStatement('INSERT INTO prix (id, produit_id, montant) VALUES (1, 1, 200)');
      await db.customStatement(
        "INSERT INTO mouvement_stock (id, produit_id, type, quantite) VALUES (1, 1, 'entree', 10)",
      );
      await db.customStatement('INSERT INTO paiement (id, credit_id, montant) VALUES (1, 1, 500)');
    });

    test('les 11 tables du PRD existent, les montants sont des entiers', () async {
      expect(await nomsDesTables(db), containsAll(tablesPrd));
      for (final (table, colonne) in [
        ('prix', 'montant'),
        ('mouvement_stock', 'prix_achat'),
        ('ligne_vente', 'prix_unitaire'),
        ('credit', 'montant'),
        ('paiement', 'montant'),
      ]) {
        final infos = await db.customSelect("PRAGMA table_info('$table')").get();
        final info = infos.singleWhere((r) => r.read<String>('name') == colonne);
        expect(info.read<String>('type'), 'INTEGER', reason: '$table.$colonne');
      }
    });

    test('prix, mouvement_stock et paiement refusent modification et suppression', () async {
      for (final (table, colonne) in [
        ('prix', 'montant'),
        ('mouvement_stock', 'quantite'),
        ('paiement', 'montant'),
      ]) {
        await refuse('UPDATE $table SET $colonne = 1');
        await refuse('DELETE FROM $table');
        final row = await db.customSelect('SELECT $colonne AS v FROM $table').getSingle();
        expect(row.read<int>('v'), isNot(1), reason: table);
      }
      // Le remplacement d'une ligne est aussi une suppression.
      await refuse('INSERT OR REPLACE INTO prix (id, produit_id, montant) VALUES (1, 1, 1)');
      await refuse('INSERT OR REPLACE INTO paiement (id, credit_id, montant) VALUES (1, 1, 1)');
      await refuse(
        "INSERT OR REPLACE INTO mouvement_stock (id, produit_id, type, quantite) VALUES (1, 1, 'entree', 1)",
      );
    });

    test('les événements incohérents sont refusés', () async {
      await refuse('INSERT INTO prix (produit_id, montant) VALUES (1, 0)');
      await refuse('INSERT INTO prix (produit_id, montant) VALUES (99, 200)');
      await refuse(
        "INSERT INTO mouvement_stock (produit_id, type, quantite) VALUES (1, 'entree', -1)",
      );
      await refuse(
        "INSERT INTO mouvement_stock (produit_id, type, quantite) VALUES (1, 'vente', -1)",
      );
      await refuse('INSERT INTO paiement (credit_id, montant) VALUES (1, -500)');
      await refuse('INSERT INTO credit (client_id) VALUES (1)');
      await refuse('DELETE FROM produit');
    });

    test('un produit a 3 photos au plus', () async {
      for (var i = 1; i <= 3; i++) {
        await db.customStatement(
          "INSERT INTO photo (produit_id, chemin, position) VALUES (1, 'p$i.jpg', $i)",
        );
      }
      await refuse("INSERT INTO photo (produit_id, chemin, position) VALUES (1, 'p4.jpg', 4)");
      await refuse("INSERT INTO photo (produit_id, chemin, position) VALUES (1, 'p4.jpg', 3)");
    });
  });

  test('une installation au schéma 1 garde ses réglages et ses anciennes tables', () async {
    db = AppDatabase(
      executor: NativeDatabase.memory(
        setup: (raw) {
          // Table app_settings telle que créée par le schéma 1.
          raw.execute('''
CREATE TABLE app_settings (
  id INTEGER NOT NULL PRIMARY KEY,
  store_name TEXT NOT NULL DEFAULT 'Ma Boutique',
  store_phone TEXT NULL,
  last_report_reset INTEGER NULL,
  currency TEXT NOT NULL DEFAULT 'FCFA',
  secondary_currency_code TEXT NOT NULL DEFAULT 'FCFA',
  exchange_rate REAL NOT NULL DEFAULT 1,
  tax_enabled INTEGER NOT NULL DEFAULT 0,
  tax_rate REAL NOT NULL DEFAULT 0,
  receipt_header TEXT NOT NULL DEFAULT '',
  receipt_footer TEXT NOT NULL DEFAULT '',
  language TEXT NOT NULL DEFAULT 'fr',
  allow_negative_stock INTEGER NOT NULL DEFAULT 0
)''');
          raw.execute(
            "INSERT INTO app_settings (id, store_name, allow_negative_stock) VALUES (1, 'Chez Maman', 1)",
          );
          raw.execute('CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT)');
          raw.execute("INSERT INTO products VALUES (1, 'Essai')");
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );

    final settings = await LocalSettingsRepository(db).getSettings();
    expect(settings.storeName, 'Chez Maman');
    expect(settings.allowNegativeStock, isTrue);
    expect(await nomsDesTables(db), containsAll([...tablesPrd, 'products']));
    expect(await db.customSelect('SELECT * FROM products').get(), hasLength(1));

    final colonnes = await db.customSelect("PRAGMA table_info('app_settings')").get();
    expect(colonnes.map((r) => r.read<String>('name')), isNot(contains('exchange_rate')));

    await db.customStatement("INSERT INTO produit (id, nom) VALUES (1, 'Piment sec')");
    await db.customStatement('INSERT INTO prix (produit_id, montant) VALUES (1, 200)');
    await refuse('UPDATE prix SET montant = 1');
  });

  test('une installation au schéma 2 gagne le journal sans perdre ses données', () async {
    final fichier = File('${Directory.systemTemp.createTempSync('mb').path}/v2.sqlite');
    addTearDown(() => fichier.parent.deleteSync(recursive: true));

    // Une base au schéma 2 : la base actuelle sans le journal.
    final ancienne = AppDatabase(executor: NativeDatabase(fichier));
    await ancienne.customStatement("INSERT INTO produit (id, nom) VALUES (1, 'Piment sec')");
    await ancienne.customStatement('INSERT INTO prix (produit_id, montant) VALUES (1, 200)');
    await ancienne.customStatement('DROP TABLE derniere_action');
    await ancienne.customStatement('PRAGMA user_version = 2');
    await ancienne.close();

    db = AppDatabase(executor: NativeDatabase(fichier));
    expect(await db.select(db.dernieresActions).get(), isEmpty);
    expect(await db.select(db.prix).get(), hasLength(1));
    await refuse('UPDATE prix SET montant = 1');
  });
}
