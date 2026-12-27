import 'package:equatable/equatable.dart';

import '../../core/models/app_models.dart';

/// Produit tel qu'affiché : [price] et [stockQty] sont calculés.
class ProductView extends Equatable {
  const ProductView({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.price,
    required this.stockQty,
    required this.lowStockThreshold,
    required this.unit,
    this.imagePath,
  });

  final int id;
  final String name;
  final int? categoryId;
  final String? categoryName;
  final int price;
  final int stockQty;
  final int lowStockThreshold;
  final String unit;
  final String? imagePath;

  bool get isLowStock => stockQty <= lowStockThreshold;

  @override
  List<Object?> get props => [
        id,
        name,
        categoryId,
        categoryName,
        price,
        stockQty,
        lowStockThreshold,
        unit,
        imagePath,
      ];
}

class SaleItemView extends Equatable {
  const SaleItemView({
    required this.id,
    required this.name,
    required this.price,
    required this.qty,
    this.imagePath,
  });

  final int id;
  final String name;
  final int price;
  final int qty;
  final String? imagePath;

  int get lineTotal => price * qty;

  @override
  List<Object?> get props => [id, name, price, qty, imagePath];
}

class SaleDetailView extends Equatable {
  const SaleDetailView({required this.sale, required this.items, required this.resteDu});

  final SaleSummary sale;
  final List<SaleItemView> items;
  final int resteDu;

  @override
  List<Object?> get props => [sale, items, resteDu];
}
