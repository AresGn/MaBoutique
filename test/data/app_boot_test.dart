import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/models/app_models.dart';
import 'package:ma_boutique/data/local/db/app_database.dart';
import 'package:ma_boutique/data/local/seed/seed_data.dart';
import 'package:ma_boutique/data/repositories/local_repositories.dart';

/// Vérifie que le code importé de Mini-POS, une fois nettoyé (E0-S1),
/// démarre sur une base vide et enregistre une vente de bout en bout.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(executor: NativeDatabase.memory());
    await SeedData(db).ensureSeeded();
  });

  tearDown(() => db.close());

  test('une installation neuve est en français, en FCFA, sans produit', () async {
    final settings = await LocalSettingsRepository(db).getSettings();
    expect(settings.storeName, 'Ma Boutique');
    expect(settings.currency, 'FCFA');
    expect(settings.language, 'fr');
    expect(settings.taxEnabled, isFalse);
    expect(await LocalProductRepository(db).getProducts(), isEmpty);
  });

  test('le démarrage répété ne réécrit pas les réglages modifiés', () async {
    final repo = LocalSettingsRepository(db);
    final settings = await repo.getSettings();
    await repo.updateSettings(settings.copyWith(storeName: 'Chez Maman'));
    await SeedData(db).ensureSeeded();
    expect((await repo.getSettings()).storeName, 'Chez Maman');
  });

  test('une vente diminue le stock du produit vendu', () async {
    final products = LocalProductRepository(db);
    final id = await products.upsertProduct(
      const ProductUpsertInput(
        name: 'Piment sec',
        sku: 'PIMENT',
        cost: 150,
        price: 200,
        stockQty: 10,
        unit: 'sachet',
      ),
    );

    await LocalSalesRepository(db).checkout(
      SaleCheckoutInput(
        items: [
          CartItem(
            productId: id,
            name: 'Piment sec',
            sku: 'PIMENT',
            barcode: null,
            cost: 150,
            price: 200,
            qty: 3,
          ),
        ],
        orderDiscount: 0,
        taxEnabled: false,
        taxRate: 0,
        paid: 600,
        paymentMethod: PaymentMethod.cash,
      ),
    );

    final product = await products.getProduct(id);
    expect(product!.stockQty, 7);
  });

  test('aucune TVA n’est ajoutée, même sur un produit marqué taxable', () async {
    final id = await LocalProductRepository(db).upsertProduct(
      const ProductUpsertInput(
        name: 'Huile',
        sku: 'HUILE',
        cost: 800,
        price: 1000,
        stockQty: 5,
        taxable: true,
      ),
    );

    final result = await LocalSalesRepository(db).checkout(
      SaleCheckoutInput(
        items: [
          CartItem(
            productId: id,
            name: 'Huile',
            sku: 'HUILE',
            barcode: null,
            cost: 800,
            price: 1000,
            qty: 2,
            taxable: true,
          ),
        ],
        orderDiscount: 0,
        taxEnabled: true,
        taxRate: 0.18,
        paid: 2000,
        paymentMethod: PaymentMethod.cash,
      ),
    );

    expect(result.total, 2000);
  });
}
