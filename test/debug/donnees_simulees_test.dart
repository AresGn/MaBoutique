import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/local/db/calculs_derives.dart';
import 'package:ma_boutique/debug/donnees_simulees/chargeur.dart';
import 'package:ma_boutique/debug/donnees_simulees/donnees.dart';

void main() {
  late AppDatabase db;
  final maintenant = DateTime(2026, 1, 15, 18);

  setUp(() => db = AppDatabase(executor: NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<bool> charger() => chargerDonneesSimulees(
    db,
    photo: (p) async => '/photos/${p.nomADire}.png',
    maintenant: maintenant,
  );

  test('mêmes noms et clients que le corpus voix', () {
    final corpus =
        jsonDecode(
              File('tool/voice_bench/corpus/phrases.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    expect([for (final p in produitsSimules) p.nomADire], corpus['produits']);
    expect(clientsSimules, corpus['clients']);
  });

  test(
    'stock, prix actuel et reste dû découlent des événements chargés',
    () async {
      expect(await charger(), isTrue);
      final calculs = CalculsDerives(db);
      final produits = await db.select(db.produits).get();
      final ids = {for (final p in produits) p.nom: p.id};

      for (final p in produitsSimules) {
        final vendu = ventesSimulees.fold(
          0,
          (s, v) => s + (v.lignes[p.nom] ?? 0),
        );
        expect(
          await calculs.stock(ids[p.nom]!),
          p.stock - vendu,
          reason: p.nom,
        );
        expect(p.stock - vendu, greaterThanOrEqualTo(0), reason: p.nom);
        expect(await calculs.prixActuel(ids[p.nom]!), p.prix, reason: p.nom);
      }
      // Au moins un produit en stock bas, pour voir l'alerte.
      expect(await calculs.stock(ids['Poivre']!), lessThanOrEqualTo(5));

      final restes = await calculs.resteDuParClient();
      expect(restes.values.toList()..sort(), [500, 700, 800]);
      expect((await db.select(db.photos).get()).length, produitsSimules.length);
    },
  );

  test('refusé, sans rien écrire, si la base n’est pas vide', () async {
    await db.into(db.produits).insert(ProduitsCompanion.insert(nom: 'Déjà là'));
    expect(await charger(), isFalse);
    expect(await db.select(db.produits).get(), hasLength(1));
    expect(await db.select(db.clients).get(), isEmpty);
  });

  test('un second chargement ne double rien', () async {
    await charger();
    expect(await charger(), isFalse);
    expect(
      await db.select(db.produits).get(),
      hasLength(produitsSimules.length),
    );
  });
}
