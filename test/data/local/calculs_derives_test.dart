import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/local/db/calculs_derives.dart';

void main() {
  late AppDatabase db;
  late CalculsDerives calculs;
  late int piment;

  setUp(() async {
    db = AppDatabase(executor: NativeDatabase.memory());
    calculs = CalculsDerives(db);
    piment = await db.into(db.produits).insert(ProduitsCompanion.insert(nom: 'Piment sec'));
  });

  tearDown(() => db.close());

  Future<int> vendre(int quantite, int prix) async {
    final vente = await db.into(db.ventes).insert(VentesCompanion.insert());
    final ligne = await db.into(db.lignesVente).insert(
          LignesVenteCompanion.insert(
            venteId: vente,
            produitId: piment,
            quantite: quantite,
            prixUnitaire: prix,
          ),
        );
    await db.into(db.mouvementsStock).insert(
          MouvementsStockCompanion.insert(
            produitId: piment,
            type: TypeMouvement.vente,
            quantite: -quantite,
            ligneVenteId: Value(ligne),
          ),
        );
    return vente;
  }

  Future<void> mouvement(TypeMouvement type, int quantite) => db.into(db.mouvementsStock).insert(
        MouvementsStockCompanion.insert(produitId: piment, type: type, quantite: quantite),
      );

  Future<int> payer(int credit, int montant, {int? annule}) => db.into(db.paiements).insert(
        PaiementsCompanion.insert(
          creditId: credit,
          montant: montant,
          annulePaiementId: Value(annule),
        ),
      );

  test('stock : entrée + vente + correction d’inventaire', () async {
    expect(await calculs.stock(piment), 0);
    await mouvement(TypeMouvement.entree, 10);
    await vendre(3, 200);
    expect(await calculs.stock(piment), 7);
    await mouvement(TypeMouvement.correction, -2); // 5 comptés
    expect(await calculs.stock(piment), 5);
    await mouvement(TypeMouvement.entree, 4);
    expect(await calculs.stock(piment), 9);
    expect(await calculs.stocks(), {piment: 9});
  });

  test('prix actuel : le dernier ajouté, même si l’horloge a reculé', () async {
    expect(await calculs.prixActuel(piment), isNull);
    for (final (montant, jour) in [(200, 10), (225, 12), (250, 1)]) {
      await db.into(db.prix).insert(
            PrixCompanion.insert(
              produitId: piment,
              montant: montant,
              date: Value(DateTime(2026, 12, jour)),
            ),
          );
    }
    expect(await calculs.prixActuel(piment), 250);
    expect(await calculs.prixActuels(), {piment: 250});
    expect(await db.select(db.prix).get(), hasLength(3));
  });

  test('reste dû : crédit d’une vente + paiements partiels', () async {
    final client = await db.into(db.clients).insert(ClientsCompanion.insert(nom: 'Maman Afi'));
    final vente = await vendre(10, 200);
    final credit = await db.into(db.credits).insert(
          CreditsCompanion.insert(clientId: client, venteId: Value(vente)),
        );
    expect(await calculs.resteDu(credit), 2000);

    await payer(credit, 500);
    final second = await payer(credit, 700);
    expect(await calculs.resteDu(credit), 800);

    await payer(credit, -700, annule: second);
    expect(await calculs.resteDu(credit), 1500);
    expect(await calculs.resteDuVente(vente), 1500);

    // Un crédit noté sans vente s'ajoute à ce que doit la cliente.
    final direct = await db.into(db.credits).insert(
          CreditsCompanion.insert(clientId: client, montant: const Value(1000)),
        );
    await payer(direct, 250);
    expect(await calculs.resteDuParClient(), {client: 2250});

    await (db.update(db.ventes)..where((v) => v.id.equals(vente)))
        .write(VentesCompanion(annuleeLe: Value(DateTime.now())));
    expect(await calculs.resteDu(credit), 0);
    expect(await calculs.resteDuParClient(), {client: 750});
  });
}
