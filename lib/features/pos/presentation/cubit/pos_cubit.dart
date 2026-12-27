import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/utils/money_calculator.dart';
import '../../../../domain/entities/app_entities.dart';
import '../../../../domain/repositories/repositories.dart';

class PosState extends Equatable {
  const PosState({
    this.loading = false,
    this.error,
    this.products = const [],
    this.filteredProducts = const [],
    this.cart = const [],
    this.categories = const [],
    this.filter = const ProductFilter(),
    this.lastResult,
  });

  final bool loading;
  final String? error;
  final List<ProductView> products;
  final List<ProductView> filteredProducts;
  final List<CartItem> cart;
  final List<CategoryModel> categories;
  final ProductFilter filter;
  final SaleCheckoutResult? lastResult;

  int get total => MoneyCalculator.total(
        cart.map((item) => MoneyCalculator.lineTotal(unitPrice: item.price, qty: item.qty)),
      );

  PosState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    List<ProductView>? products,
    List<ProductView>? filteredProducts,
    List<CartItem>? cart,
    List<CategoryModel>? categories,
    ProductFilter? filter,
    SaleCheckoutResult? lastResult,
    bool clearLastResult = false,
  }) {
    return PosState(
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      cart: cart ?? this.cart,
      categories: categories ?? this.categories,
      filter: filter ?? this.filter,
      lastResult: clearLastResult ? null : lastResult ?? this.lastResult,
    );
  }

  @override
  List<Object?> get props =>
      [loading, error, products, filteredProducts, cart, categories, filter, lastResult];
}

class PosCubit extends Cubit<PosState> {
  PosCubit({
    required ProductRepository productRepository,
    required SalesRepository salesRepository,
  })  : _productRepository = productRepository,
        _salesRepository = salesRepository,
        super(const PosState());

  final ProductRepository _productRepository;
  final SalesRepository _salesRepository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final categories = await _productRepository.getCategories();
      final products = await _productRepository.getProducts();

      emit(
        state.copyWith(
          loading: false,
          categories: categories,
          products: products,
          filteredProducts: _filtrer(products, state.filter),
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void updateFilter({String? search, int? categoryId, bool? lowStockOnly}) {
    final filter = state.filter.copyWith(
      search: search,
      categoryId: categoryId,
      lowStockOnly: lowStockOnly,
      clearCategory: categoryId == -1,
    );
    emit(state.copyWith(filter: filter, filteredProducts: _filtrer(state.products, filter)));
  }

  static List<ProductView> _filtrer(List<ProductView> products, ProductFilter filter) {
    final search = filter.search.trim().toLowerCase();
    return products.where((p) {
      final matchSearch = search.isEmpty || p.name.toLowerCase().contains(search);
      final matchCategory = filter.categoryId == null || p.categoryId == filter.categoryId;
      final matchLow = !filter.lowStockOnly || p.isLowStock;
      return matchSearch && matchCategory && matchLow;
    }).toList();
  }

  void addProductToCart(ProductView product) {
    final index = state.cart.indexWhere((item) => item.productId == product.id);
    final updated = [...state.cart];

    if (index == -1) {
      updated.add(
        CartItem(productId: product.id, name: product.name, price: product.price, qty: 1),
      );
    } else {
      updated[index] = updated[index].copyWith(qty: updated[index].qty + 1);
    }

    emit(state.copyWith(cart: updated, clearError: true, clearLastResult: true));
  }

  void updateItemQty(int productId, int qty) {
    if (qty <= 0) {
      removeFromCart(productId);
      return;
    }
    emit(state.copyWith(cart: _remplacer(productId, (item) => item.copyWith(qty: qty))));
  }

  void removeFromCart(int productId) {
    emit(
      state.copyWith(cart: state.cart.where((item) => item.productId != productId).toList()),
    );
  }

  void setItemPrice(int productId, int price) {
    emit(
      state.copyWith(
        cart: _remplacer(
          productId,
          (item) => item.copyWith(price: max(0, price), prixManuel: true),
        ),
      ),
    );
  }

  List<CartItem> _remplacer(int productId, CartItem Function(CartItem) change) =>
      [for (final item in state.cart) item.productId == productId ? change(item) : item];

  Future<void> checkout({required int paid, String? customerName}) async {
    if (state.cart.isEmpty) {
      emit(state.copyWith(error: 'Le panier est vide'));
      return;
    }
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final result = await _salesRepository.checkout(
        SaleCheckoutInput(items: state.cart, paid: paid, customerName: customerName),
      );
      emit(state.copyWith(loading: false, lastResult: result, cart: const []));
      await load();
    } on AppException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  /// Après le bouton « retour » : le stock a changé et la vente annoncée
  /// n'existe plus. Le panier en cours est gardé, remis à jour.
  Future<void> apresAnnulation() async {
    emit(state.copyWith(clearLastResult: true));
    await load();
    if (state.error == null) _actualiserPanier();
  }

  /// « Retour » a pu changer un prix ou un nom, ou retirer un produit : le
  /// panier les reprend, sauf les prix saisis à la main.
  void _actualiserPanier() {
    final produits = {for (final p in state.products) p.id: p};
    emit(
      state.copyWith(
        cart: [
          for (final item in state.cart)
            if (produits[item.productId] case final produit?)
              item.copyWith(
                name: produit.name,
                price: item.prixManuel ? item.price : produit.price,
              ),
        ],
      ),
    );
  }

  void newSale() {
    emit(state.copyWith(cart: const [], clearLastResult: true, clearError: true));
  }
}
