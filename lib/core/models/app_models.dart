import 'package:equatable/equatable.dart';

/// Tous les montants sont des entiers en FCFA.

/// Origine d'un mouvement de stock. Les noms sont enregistrés en base.
enum TypeMouvement { entree, vente, annulation, correction }

enum SaleStatus { completed, cancelled }

class AppSettingsModel extends Equatable {
  const AppSettingsModel({
    required this.storeName,
    this.storePhone,
    required this.currency,
    required this.language,
    required this.allowNegativeStock,
    this.lastReportReset,
  });

  final String storeName;
  final String? storePhone;
  final String currency;
  final String language;
  final bool allowNegativeStock;
  final DateTime? lastReportReset;

  AppSettingsModel copyWith({
    String? storeName,
    String? storePhone,
    bool clearStorePhone = false,
    String? currency,
    String? language,
    bool? allowNegativeStock,
    DateTime? lastReportReset,
  }) {
    return AppSettingsModel(
      storeName: storeName ?? this.storeName,
      storePhone: clearStorePhone ? null : (storePhone ?? this.storePhone),
      currency: currency ?? this.currency,
      language: language ?? this.language,
      allowNegativeStock: allowNegativeStock ?? this.allowNegativeStock,
      lastReportReset: lastReportReset ?? this.lastReportReset,
    );
  }

  static const fallback = AppSettingsModel(
    storeName: 'Ma Boutique',
    currency: 'FCFA',
    language: 'fr',
    allowNegativeStock: false,
  );

  @override
  List<Object?> get props =>
      [storeName, storePhone, currency, language, allowNegativeStock, lastReportReset];
}

/// Saisie de la fiche produit. [price] et [stockQty] ne sont pas enregistrés
/// sur le produit : un écart ajoute une ligne de prix ou un mouvement.
class ProductUpsertInput extends Equatable {
  const ProductUpsertInput({
    this.id,
    required this.name,
    this.categoryId,
    required this.price,
    required this.stockQty,
    this.lowStockThreshold = 5,
    this.unit = 'sachet',
    this.imagePath,
  });

  final int? id;
  final String name;
  final int? categoryId;
  final int price;
  final int stockQty;
  final int lowStockThreshold;
  final String unit;
  final String? imagePath;

  @override
  List<Object?> get props =>
      [id, name, categoryId, price, stockQty, lowStockThreshold, unit, imagePath];
}

/// Entrée de stock, ou correction d'inventaire.
class StockMovementInput extends Equatable {
  const StockMovementInput.entree({
    required this.productId,
    required this.quantite,
    this.prixAchat,
  }) : type = TypeMouvement.entree;

  /// [quantite] est la quantité comptée ; l'écart est calculé.
  const StockMovementInput.correction({required this.productId, required this.quantite})
      : type = TypeMouvement.correction,
        prixAchat = null;

  final int productId;
  final TypeMouvement type;
  final int quantite;
  final int? prixAchat;

  @override
  List<Object?> get props => [productId, type, quantite, prixAchat];
}

class ProductFilter extends Equatable {
  const ProductFilter({
    this.search = '',
    this.categoryId,
    this.lowStockOnly = false,
  });

  final String search;
  final int? categoryId;
  final bool lowStockOnly;

  ProductFilter copyWith({
    String? search,
    int? categoryId,
    bool? lowStockOnly,
    bool clearCategory = false,
  }) {
    return ProductFilter(
      search: search ?? this.search,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      lowStockOnly: lowStockOnly ?? this.lowStockOnly,
    );
  }

  @override
  List<Object?> get props => [search, categoryId, lowStockOnly];
}

class CategoryModel extends Equatable {
  const CategoryModel({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class CustomerModel extends Equatable {
  const CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    required this.balance,
  });

  final int id;
  final String name;
  final String? phone;

  /// Reste dû sur tous ses crédits, calculé.
  final int balance;

  @override
  List<Object?> get props => [id, name, phone, balance];
}

class InvoiceFilter extends Equatable {
  const InvoiceFilter({this.from, this.to, this.search});

  final DateTime? from;
  final DateTime? to;

  /// Texte cherché dans le numéro de vente et le nom du client.
  final String? search;

  @override
  List<Object?> get props => [from, to, search];
}

class SaleSummary extends Equatable {
  const SaleSummary({
    required this.id,
    required this.createdAt,
    required this.total,
    required this.status,
    this.customerName,
    this.resteDu = 0,
  });

  final int id;
  final DateTime createdAt;
  final int total;
  final SaleStatus status;
  final String? customerName;

  /// Ce que la cliente doit encore sur cette vente, calculé.
  final int resteDu;

  String get label => 'Vente $id';

  @override
  List<Object?> get props => [id, createdAt, total, status, customerName, resteDu];
}

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
    this.prixManuel = false,
  });

  final int productId;
  final String name;
  final int price;
  final int qty;

  /// Prix changé à la main pour cette vente : il ne suit plus la fiche.
  final bool prixManuel;

  CartItem copyWith({String? name, int? qty, int? price, bool? prixManuel}) {
    return CartItem(
      productId: productId,
      name: name ?? this.name,
      price: price ?? this.price,
      qty: qty ?? this.qty,
      prixManuel: prixManuel ?? this.prixManuel,
    );
  }

  @override
  List<Object?> get props => [productId, name, price, qty, prixManuel];
}

class DashboardMetrics extends Equatable {
  const DashboardMetrics({
    required this.todaySales,
    required this.todayInvoices,
    required this.monthSales,
    required this.monthInvoices,
    required this.bestSellers,
  });

  final int todaySales;
  final int todayInvoices;
  final int monthSales;
  final int monthInvoices;
  final List<BestSellerMetric> bestSellers;

  static const empty = DashboardMetrics(
    todaySales: 0,
    todayInvoices: 0,
    monthSales: 0,
    monthInvoices: 0,
    bestSellers: [],
  );

  @override
  List<Object?> get props =>
      [todaySales, todayInvoices, monthSales, monthInvoices, bestSellers];
}

class BestSellerMetric extends Equatable {
  const BestSellerMetric({required this.productName, required this.qty});

  final String productName;
  final int qty;

  @override
  List<Object?> get props => [productName, qty];
}

class SalesByProductMetric extends Equatable {
  const SalesByProductMetric({
    required this.productId,
    required this.productName,
    required this.qty,
    required this.total,
  });

  final int productId;
  final String productName;
  final int qty;
  final int total;

  @override
  List<Object?> get props => [productId, productName, qty, total];
}

/// Si [paid] est inférieur au total, le reste devient un crédit au nom de
/// [customerName], obligatoire dans ce cas.
class SaleCheckoutInput extends Equatable {
  const SaleCheckoutInput({required this.items, required this.paid, this.customerName});

  final List<CartItem> items;
  final int paid;
  final String? customerName;

  @override
  List<Object?> get props => [items, paid, customerName];
}
