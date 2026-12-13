import 'dart:math';

import 'package:drift/drift.dart';

import 'connection.dart';

part 'app_database.g.dart';

/// Random 128-bit id (hex). Rows that travel between devices (products,
/// sales, sale items, stock movements) carry one so a sync can recognise
/// them without clashing on local auto-increment ids.
String newUuid() {
  final random = Random.secure();
  final buffer = StringBuffer();
  for (var i = 0; i < 16; i++) {
    buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get sku => text().unique()();

  TextColumn get barcode => text().nullable().unique()();

  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();

  RealColumn get cost => real()();

  RealColumn get price => real()();

  IntColumn get stockQty => integer()();

  IntColumn get lowStockThreshold => integer().withDefault(const Constant(5))();

  TextColumn get unit => text().withDefault(const Constant('piece'))();

  TextColumn get notes => text().nullable()();

  TextColumn get imagePath => text().nullable()();

  /// Whether TVA applies to this product. Set per-product when adding/editing
  /// it; only taxable items contribute to the invoice's tax total.
  BoolColumn get taxable => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// Sync identity of this product (same on every device).
  TextColumn get uuid => text().nullable().clientDefault(newUuid)();

  /// Last time the product's catalog data (name, price…) was edited. Stock
  /// movements do not touch it, so a sync can tell who edited the price last.
  DateTimeColumn get catalogUpdatedAt => dateTime().nullable()();

  /// Local clock: when this row last changed on THIS phone (by a sale, an
  /// edit or an incoming sync). Lets a sync send only what is new.
  DateTimeColumn get changedAt => dateTime().nullable().clientDefault(DateTime.now)();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().unique()();
}

class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();

  TextColumn get type => text()();

  IntColumn get qtyChange => integer()();

  TextColumn get reason => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  TextColumn get uuid => text().nullable().clientDefault(newUuid)();

  DateTimeColumn get changedAt => dateTime().nullable().clientDefault(DateTime.now)();
}

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get phone => text().nullable()();

  TextColumn get notes => text().nullable()();

  RealColumn get balance => real().withDefault(const Constant(0))();
}

class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get invoiceNo => text().unique()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  IntColumn get customerId =>
      integer().nullable().references(Customers, #id, onDelete: KeyAction.setNull)();

  RealColumn get subtotal => real()();

  RealColumn get discountTotal => real()();

  RealColumn get taxTotal => real()();

  RealColumn get total => real()();

  RealColumn get paid => real()();

  RealColumn get changeAmount => real()();

  TextColumn get paymentMethod => text()();

  TextColumn get status => text()();

  /// Snapshot of the store's secondary/display currency at the moment of
  /// sale (see AppSettings.secondaryCurrencyCode) — subtotal/total/etc.
  /// above stay expressed in the main currency; this is only used to also
  /// print the converted amount on the receipt.
  TextColumn get secondaryCurrencyCode =>
      text().withDefault(const Constant('LBP'))();

  /// Units of `secondaryCurrencyCode` equal to 1 unit of the sale's main
  /// currency, snapshotted at checkout time so old receipts stay correct
  /// even if the rate is changed later in Settings.
  RealColumn get exchangeRateAtSale => real().withDefault(const Constant(89000))();

  /// Free-text customer/client name typed at checkout, shown on the invoice.
  /// Independent of [customerId] (which is only used for the credit/balance
  /// ledger) — most walk-in sales will leave this blank.
  TextColumn get customerName => text().nullable()();

  /// For return documents (RET-…): the id of the original sale being
  /// returned. Null for ordinary sales.
  IntColumn get originalSaleId => integer().nullable()();

  /// Name of the user (cashier/admin) who made the sale.
  TextColumn get cashierName => text().nullable()();

  TextColumn get uuid => text().nullable().clientDefault(newUuid)();

  DateTimeColumn get changedAt => dateTime().nullable().clientDefault(DateTime.now)();
}

class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get saleId => integer().references(Sales, #id, onDelete: KeyAction.cascade)();

  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.restrict)();

  TextColumn get nameSnapshot => text()();

  RealColumn get costSnapshot => real()();

  RealColumn get priceSnapshot => real()();

  IntColumn get qty => integer()();

  RealColumn get discount => real().withDefault(const Constant(0))();

  RealColumn get lineTotal => real()();

  /// Snapshot of whether TVA applied to this item at the time of sale.
  BoolColumn get taxable => boolean().withDefault(const Constant(false))();

  /// For rows of a return document: the sale item being returned. Used to
  /// know how much of each original line was already returned.
  IntColumn get originalItemId => integer().nullable()();

  /// Free goods (bonus): the line costs the customer nothing but still leaves
  /// the stock, and its cost counts against the profit.
  BoolColumn get isFree => boolean().withDefault(const Constant(false))();

  TextColumn get uuid => text().nullable().clientDefault(newUuid)();
}

class AppSettings extends Table {
  IntColumn get id => integer()();

  TextColumn get storeName => text().withDefault(const Constant('Ma Boutique'))();

  /// Shown under the store name (settings + receipt).
  TextColumn get storePhone => text().nullable()();

  /// When the store owner last "closed out" the reports/invoice log (a
  /// Z-report style reset). Reports and the invoice list default to
  /// showing only sales from this point forward until changed again.
  DateTimeColumn get lastReportReset => dateTime().nullable()();

  /// The main currency products are priced in and sold with (e.g. 'USD').
  TextColumn get currency => text().withDefault(const Constant('FCFA'))();

  /// The second currency shown alongside `currency` on receipts (e.g. 'LBP').
  TextColumn get secondaryCurrencyCode =>
      text().withDefault(const Constant('LBP'))();

  /// Units of `secondaryCurrencyCode` equal to 1 unit of `currency`.
  /// e.g. if currency=USD, secondaryCurrencyCode=LBP, and exchangeRate=89000,
  /// then 1 USD = 89,000 LBP. Stays fixed until manually changed in Settings.
  RealColumn get exchangeRate => real().withDefault(const Constant(89000))();

  BoolColumn get taxEnabled => boolean().withDefault(const Constant(false))();

  RealColumn get taxRate => real().withDefault(const Constant(0.11))();

  TextColumn get receiptHeader => text().withDefault(const Constant('Thank you!'))();

  TextColumn get receiptFooter =>
      text().withDefault(const Constant('Visit us again'))();

  TextColumn get language => text().withDefault(const Constant('fr'))();

  BoolColumn get allowNegativeStock => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Products,
    Categories,
    StockMovements,
    Customers,
    Sales,
    SaleItems,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor}) : super(executor ?? DbFiles.openConnection());

  // Nouvelle application : on repart du schéma 1, sans migration héritée.
  // Le schéma du PRD remplacera ces tables (E0-S4).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
      );
}
