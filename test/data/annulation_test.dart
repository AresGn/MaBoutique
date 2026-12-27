import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/errors/app_exception.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/local/db/calculs_derives.dart';
import 'package:ma_boutique/data/repositories/local_annulation_repository.dart';
import 'package:ma_boutique/data/repositories/local_repositories.dart';
import 'package:ma_boutique/domain/entities/action_annulable.dart';

/// « Une action annulée ne change ni le stock, ni le prix actuel, ni le reste
/// dû » (E0-S5), pour chaque action enregistrée.
void main() {
  late AppDatabase db;
  late LocalProductRepository produits;
  late LocalSalesRepository ventes;
  late LocalAnnulationRepository annulation;
  late CalculsDerives calculs;
  late int piment;

  ProductUpsertInput fiche({
    int? id,
    String nom = 'Piment sec',
    int prix = 200,
    int stock = 10,
    int? categorie,
    String? photo = 'piment.jpg',
  }) => ProductUpsertInput(
    id: id,
    name: nom,
    price: prix,
    stockQty: stock,
    categoryId: categorie,
    imagePath: photo,
  );

  Future<void> vendre({int qty = 3, int paid = 100, String? client = 'Maman Afi'}) =>
      ventes.checkout(
        SaleCheckoutInput(
          items: [CartItem(productId: piment, name: 'Piment sec', price: 200, qty: qty)],
          paid: paid,
          customerName: client,
        ),
      );

  setUp(() async {
    db = AppDatabase(executor: NativeDatabase.memory());
    produits = LocalProductRepository(db);
    ventes = LocalSalesRepository(db);
    annulation = LocalAnnulationRepository(db, ventes);
    calculs = CalculsDerives(db);
    piment = await produits.upsertProduct(fiche());
    // Une dette déjà là, que les annulations ne doivent pas toucher.
    await vendre(qty: 1, paid: 0, client: 'Tante Koffi');
  });

  tearDown(() => db.close());

  Future<Object> etat() async => [
    await calculs.stock(piment),
    await calculs.prixActuel(piment),
    (await LocalPartyRepository(
      db,
    ).getCustomers()).where((c) => c.balance != 0).map((c) => '${c.name} ${c.balance}').toList(),
  ];

  Future<List<int>> historique() async => [
    (await db.select(db.prix).get()).length,
    (await db.select(db.mouvementsStock).get()).length,
    (await db.select(db.paiements).get()).length,
  ];

  /// Fait l'action, l'annule, puis vérifie que les trois valeurs calculées sont
  /// revenues et qu'aucune ligne d'historique n'a disparu.
  Future<ActionAnnulable> faireEtAnnuler(TypeAction type, Future<void> Function() action) async {
    final avant = await etat();
    await action();
    final pendant = await historique();

    final derniere = (await annulation.derniere())!;
    expect(derniere.type, type);
    await annulation.annuler(derniere.id);

    expect(await etat(), avant);
    final apres = await historique();
    for (var i = 0; i < apres.length; i++) {
      expect(apres[i], greaterThanOrEqualTo(pendant[i]));
    }
    expect(await annulation.derniere(), isNull, reason: 'une seule annulation');
    return derniere;
  }

  test('vente à crédit payée en partie', () async {
    final action = await faireEtAnnuler(TypeAction.vente, vendre);
    expect((action.montant, action.resteDu), (600, 500));
    expect(
      action.lignes.single,
      const LigneResume(nom: 'Piment sec', quantite: 3, image: 'piment.jpg'),
    );
  });

  test('entrée de stock', () async {
    await faireEtAnnuler(
      TypeAction.entree,
      () => produits.addStockMovement(StockMovementInput.entree(productId: piment, quantite: 5)),
    );
  });

  test('correction d’inventaire, en plus et en moins', () async {
    for (final compte in [2, 30]) {
      await faireEtAnnuler(
        TypeAction.correction,
        () => produits.addStockMovement(
          StockMovementInput.correction(productId: piment, quantite: compte),
        ),
      );
    }
  });

  test('fiche : prix, stock, nom et photo reviennent', () async {
    await faireEtAnnuler(
      TypeAction.fiche,
      () =>
          produits.upsertProduct(fiche(id: piment, nom: 'Autre', prix: 250, stock: 4, photo: null)),
    );
    final produit = (await produits.getProduct(piment))!;
    expect((produit.name, produit.imagePath), ('Piment sec', 'piment.jpg'));
    // L'ancien prix revient par une nouvelle ligne, rien n'est effacé.
    expect((await db.select(db.prix).get()).map((p) => p.montant), [200, 250, 200]);
  });

  test('fiche : la catégorie d’avant a été supprimée depuis', () async {
    final categorie = await produits.addCategory('Épices');
    await produits.upsertProduct(fiche(id: piment, categorie: categorie));
    await produits.upsertProduct(fiche(id: piment));
    await produits.deleteCategory(categorie);

    await annulation.annuler((await annulation.derniere())!.id);
    expect((await produits.getProduct(piment))!.categoryId, isNull);
  });

  test('nouveau produit : il sort des listes sans stock', () async {
    final id = await produits.upsertProduct(fiche(nom: 'Gingembre', stock: 7));
    await annulation.annuler((await annulation.derniere())!.id);
    expect((await produits.getProducts()).map((p) => p.id), [piment]);
    expect(await calculs.stock(id), 0);
  });

  test('archivage : le produit revient', () async {
    await faireEtAnnuler(TypeAction.archive, () => produits.archiveProduct(piment));
    expect(await produits.getProducts(), hasLength(1));
  });

  test('un enregistrement sans changement ne remplace pas la dernière action', () async {
    await produits.addStockMovement(StockMovementInput.entree(productId: piment, quantite: 5));
    final avant = await annulation.derniere();
    await produits.upsertProduct(fiche(id: piment, stock: 14));
    await produits.addStockMovement(StockMovementInput.correction(productId: piment, quantite: 14));
    expect(await annulation.derniere(), avant);
  });

  test('une action refusée ne remplace pas la dernière action', () async {
    final avant = await annulation.derniere();
    await expectLater(vendre(qty: 99), throwsA(isA<AppException>()));
    expect(await annulation.derniere(), avant);
  });

  test('annuler une ancienne vente n’ouvre pas l’annulation d’une action plus vieille', () async {
    await produits.addStockMovement(StockMovementInput.entree(productId: piment, quantite: 5));
    await ventes.cancelSale(1);
    expect(await annulation.derniere(), isNull);
  });

  test('on n’annule que l’action confirmée, et un échec n’écrit rien', () async {
    final confirmee = (await annulation.derniere())!;
    await produits.addStockMovement(StockMovementInput.entree(productId: piment, quantite: 5));
    final avant = (await etat(), await historique());

    await expectLater(annulation.annuler(confirmee.id), throwsA(isA<AppException>()));
    expect(((await etat()), await historique()).toString(), avant.toString());
    expect((await annulation.derniere())!.type, TypeAction.entree);
  });
}
