import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/errors/app_exception.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/local/seed/seed_data.dart';
import 'package:ma_boutique/data/repositories/local_repositories.dart';
import 'package:ma_boutique/features/pos/presentation/cubit/pos_cubit.dart';

/// Parcours de bout en bout sur une base vide : catalogue, vente, crédit,
/// annulation et point.
void main() {
  late AppDatabase db;
  late LocalProductRepository products;
  late LocalSalesRepository sales;

  setUp(() async {
    db = AppDatabase(executor: NativeDatabase.memory());
    products = LocalProductRepository(db);
    sales = LocalSalesRepository(db);
    await SeedData(db).ensureSeeded();
  });

  tearDown(() => db.close());

  Future<int> creerPiment() => products.upsertProduct(
        const ProductUpsertInput(name: 'Piment sec', price: 200, stockQty: 10),
      );

  Future<int> vendre(int id, {required int qty, required int paid, String? client}) async {
    final result = await sales.checkout(
      SaleCheckoutInput(
        items: [CartItem(productId: id, name: 'Piment sec', price: 200, qty: qty)],
        paid: paid,
        customerName: client,
      ),
    );
    return result.saleId;
  }

  test('une installation neuve est en français, en FCFA, sans produit', () async {
    final settings = await LocalSettingsRepository(db).getSettings();
    expect(settings.storeName, 'Ma Boutique');
    expect(settings.currency, 'FCFA');
    expect(settings.language, 'fr');
    expect(await products.getProducts(), isEmpty);
  });

  test('le démarrage répété ne réécrit pas les réglages modifiés', () async {
    final repo = LocalSettingsRepository(db);
    final settings = await repo.getSettings();
    await repo.updateSettings(settings.copyWith(storeName: 'Chez Maman'));
    await SeedData(db).ensureSeeded();
    expect((await repo.getSettings()).storeName, 'Chez Maman');
  });

  test('modifier la fiche ajoute un prix et un écart de stock, sans rien écraser', () async {
    final id = await creerPiment();
    await products.upsertProduct(
      ProductUpsertInput(id: id, name: 'Piment', price: 225, stockQty: 8, imagePath: 'a.jpg'),
    );
    // Même saisie : aucun nouvel événement.
    await products.upsertProduct(
      ProductUpsertInput(id: id, name: 'Piment', price: 225, stockQty: 8, imagePath: 'b.jpg'),
    );

    final product = await products.getProduct(id);
    expect((product!.name, product.price, product.stockQty), ('Piment', 225, 8));
    expect(product.imagePath, 'b.jpg');
    expect((await db.select(db.prix).get()).map((p) => p.montant), [200, 225]);
    expect((await db.select(db.mouvementsStock).get()).map((m) => m.quantite), [10, -2]);
  });

  test('entrée puis correction : la correction enregistre l’écart', () async {
    final id = await creerPiment();
    await products.addStockMovement(
      StockMovementInput.entree(productId: id, quantite: 5, prixAchat: 150),
    );
    await products.addStockMovement(StockMovementInput.correction(productId: id, quantite: 12));
    expect((await products.getProduct(id))!.stockQty, 12);
    expect((await db.select(db.mouvementsStock).get()).last.quantite, -3);
  });

  test('une vente payée diminue le stock et ne crée aucun crédit', () async {
    final id = await creerPiment();
    final result = await sales.checkout(
      SaleCheckoutInput(
        items: [CartItem(productId: id, name: 'Piment sec', price: 200, qty: 3)],
        paid: 1000,
      ),
    );
    expect((result.total, result.change, result.resteDu), (600, 400, 0));
    expect((await products.getProduct(id))!.stockQty, 7);
    expect(await db.select(db.credits).get(), isEmpty);
  });

  test('une vente payée en partie crée un crédit, même client retrouvé', () async {
    final id = await creerPiment();
    final vente = await vendre(id, qty: 3, paid: 250, client: 'Maman Afi');
    await vendre(id, qty: 1, paid: 0, client: ' maman afi ');

    expect((await sales.getInvoiceDetail(vente))!.resteDu, 350);
    final clients = await LocalPartyRepository(db).getCustomers();
    expect(clients.single.balance, 550);
  });

  test('une vente refusée n’enregistre rien', () async {
    final id = await creerPiment();
    await expectLater(vendre(id, qty: 3, paid: 100), throwsA(isA<AppException>()));
    await expectLater(vendre(id, qty: 11, paid: 2200), throwsA(isA<AppException>()));
    expect(await db.select(db.ventes).get(), isEmpty);
    expect((await products.getProduct(id))!.stockQty, 10);
  });

  test('annuler une vente remet le stock, efface la dette et la sort du point', () async {
    final id = await creerPiment();
    final reports = LocalReportsRepository(db, products);
    final vente = await vendre(id, qty: 3, paid: 250, client: 'Maman Afi');
    await vendre(id, qty: 2, paid: 400);
    expect((await reports.getDashboardMetrics()).todaySales, 1000);

    await sales.cancelSale(vente);

    expect((await products.getProduct(id))!.stockQty, 8);
    expect((await LocalPartyRepository(db).getCustomers()).single.balance, 0);
    final point = await reports.getDashboardMetrics();
    expect((point.todaySales, point.todayInvoices), (400, 1));
    expect((await reports.salesByProduct()).single.qty, 2);
    await expectLater(sales.cancelSale(vente), throwsA(isA<AppException>()));
    expect((await products.getProduct(id))!.stockQty, 8);
  });

  test('un produit archivé disparaît des listes, son historique reste', () async {
    final id = await creerPiment();
    final vente = await vendre(id, qty: 1, paid: 200);
    await products.archiveProduct(id);
    expect(await products.getProducts(), isEmpty);
    expect((await sales.getInvoiceDetail(vente))!.items.single.name, 'Piment sec');
    await expectLater(vendre(id, qty: 1, paid: 200), throwsA(isA<AppException>()));
  });

  test('l’écran de vente encaisse le panier et recharge le stock', () async {
    await creerPiment();
    final cubit = PosCubit(productRepository: products, salesRepository: sales);
    addTearDown(cubit.close);
    await cubit.load();
    cubit
      ..addProductToCart(cubit.state.products.single)
      ..addProductToCart(cubit.state.products.single)
      ..setItemPrice(cubit.state.products.single.id, 175);
    expect(cubit.state.total, 350);

    await cubit.checkout(paid: 350);
    expect(cubit.state.error, isNull);
    expect(cubit.state.cart, isEmpty);
    expect(cubit.state.products.single.stockQty, 8);
  });

  test('après « retour », le panier reprend les prix actuels et oublie les disparus', () async {
    final piment = await creerPiment();
    final ail = await products.upsertProduct(
      const ProductUpsertInput(name: 'Ail', price: 100, stockQty: 10),
    );
    final sel = await products.upsertProduct(
      const ProductUpsertInput(name: 'Sel', price: 50, stockQty: 10),
    );
    final cubit = PosCubit(productRepository: products, salesRepository: sales);
    addTearDown(cubit.close);
    await cubit.load();
    for (final produit in cubit.state.products) {
      cubit.addProductToCart(produit);
    }
    // Ail a un prix saisi à la main : il le garde.
    cubit.setItemPrice(ail, 90);

    for (final (id, nom, prix) in [(piment, 'Piment sec', 225), (ail, 'Ail', 150)]) {
      await products.upsertProduct(
        ProductUpsertInput(id: id, name: nom, price: prix, stockQty: 10),
      );
    }
    await products.archiveProduct(sel);
    await cubit.apresAnnulation();

    expect(
      {for (final ligne in cubit.state.cart) ligne.productId: ligne.price},
      {piment: 225, ail: 90},
    );
  });
}
