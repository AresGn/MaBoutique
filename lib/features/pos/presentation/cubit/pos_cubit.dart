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
    this.popularProducts = const [],
    this.cart = const [],
    this.categories = const [],
    this.customers = const [],
    this.filter = const ProductFilter(),
    this.selectedCustomerId,
    this.customerName,
    this.paymentMethod = PaymentMethod.cash,
    this.orderDiscount = 0,
    this.taxEnabled = false,
    this.taxRate = 0.11,
    this.paid = 0,
    this.lastResult,
    this.receiptProcessing = false,
    this.infoMessage,
  });

  final bool loading;
  final String? error;
  final List<ProductView> products;
  final List<ProductView> filteredProducts;
  final List<ProductView> popularProducts;
  final List<CartItem> cart;
  final List<CategoryModel> categories;
  final List<CustomerModel> customers;
  final ProductFilter filter;
  final int? selectedCustomerId;
  final String? customerName;
  final PaymentMethod paymentMethod;
  final double orderDiscount;
  final bool taxEnabled;
  final double taxRate;
  final double paid;
  final SaleCheckoutResult? lastResult;
  final bool receiptProcessing;
  final String? infoMessage;

  double get subtotal {
    final totals = cart
        .map((item) => MoneyCalculator.lineTotal(
              unitPrice: item.price,
              qty: item.qty,
              itemDiscount: item.discount,
            ))
        .toList();
    return MoneyCalculator.subtotal(totals);
  }

  double get taxableSubtotal {
    final totals = cart
        .where((item) => item.taxable)
        .map((item) => MoneyCalculator.lineTotal(
              unitPrice: item.price,
              qty: item.qty,
              itemDiscount: item.discount,
            ))
        .toList();
    return MoneyCalculator.subtotal(totals);
  }

  double get tax => MoneyCalculator.tax(
        taxableAmount: taxableSubtotal,
        taxEnabled: true,
        taxRate: taxRate,
      );

  double get total =>
      MoneyCalculator.orderTotal(subtotal: subtotal, orderDiscount: orderDiscount, tax: tax);

  double get change => MoneyCalculator.round2(max(0, paid - total));

  PosState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    List<ProductView>? products,
    List<ProductView>? filteredProducts,
    List<ProductView>? popularProducts,
    List<CartItem>? cart,
    List<CategoryModel>? categories,
    List<CustomerModel>? customers,
    ProductFilter? filter,
    int? selectedCustomerId,
    bool clearCustomer = false,
    String? customerName,
    bool clearCustomerName = false,
    PaymentMethod? paymentMethod,
    double? orderDiscount,
    bool? taxEnabled,
    double? taxRate,
    double? paid,
    SaleCheckoutResult? lastResult,
    bool clearLastResult = false,
    bool? receiptProcessing,
    String? infoMessage,
    bool clearInfoMessage = false,
  }) {
    return PosState(
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      popularProducts: popularProducts ?? this.popularProducts,
      cart: cart ?? this.cart,
      categories: categories ?? this.categories,
      customers: customers ?? this.customers,
      filter: filter ?? this.filter,
      selectedCustomerId: clearCustomer ? null : selectedCustomerId ?? this.selectedCustomerId,
      customerName: clearCustomerName ? null : customerName ?? this.customerName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      orderDiscount: orderDiscount ?? this.orderDiscount,
      taxEnabled: taxEnabled ?? this.taxEnabled,
      taxRate: taxRate ?? this.taxRate,
      paid: paid ?? this.paid,
      lastResult: clearLastResult ? null : lastResult ?? this.lastResult,
      receiptProcessing: receiptProcessing ?? this.receiptProcessing,
      infoMessage: clearInfoMessage ? null : infoMessage ?? this.infoMessage,
    );
  }

  @override
  List<Object?> get props => [
        loading,
        error,
        products,
        filteredProducts,
        popularProducts,
        cart,
        categories,
        customers,
        filter,
        selectedCustomerId,
        customerName,
        paymentMethod,
        orderDiscount,
        taxEnabled,
        taxRate,
        paid,
        lastResult,
        receiptProcessing,
        infoMessage,
      ];
}

class PosCubit extends Cubit<PosState> {
  PosCubit({
    required ProductRepository productRepository,
    required SalesRepository salesRepository,
    required SettingsRepository settingsRepository,
    required PartyRepository partyRepository,
    String? Function()? currentUserName,
  })  : _currentUserName = currentUserName,
        _productRepository = productRepository,
        _salesRepository = salesRepository,
        _settingsRepository = settingsRepository,
        _partyRepository = partyRepository,
        super(const PosState());

  final String? Function()? _currentUserName;
  final ProductRepository _productRepository;
  final SalesRepository _salesRepository;
  final SettingsRepository _settingsRepository;
  final PartyRepository _partyRepository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final settings = await _settingsRepository.getSettings();
      final categories = await _productRepository.getCategories();
      final products = await _productRepository.getProducts();
      final popular = await _productRepository.getPopularProducts();
      final customers = await _partyRepository.getCustomers();

      emit(
        state.copyWith(
          loading: false,
          categories: categories,
          products: products,
          filteredProducts: products,
          popularProducts: popular,
          customers: customers,
          taxEnabled: settings.taxEnabled,
          taxRate: settings.taxRate,
          paid: state.total,
          selectedCustomerId: customers.isNotEmpty ? customers.first.id : null,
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
    final searchLower = filter.search.trim().toLowerCase();
    final filtered = state.products.where((p) {
      final matchSearch = searchLower.isEmpty ||
          p.name.toLowerCase().contains(searchLower) ||
          p.sku.toLowerCase().contains(searchLower) ||
          (p.barcode?.contains(searchLower) ?? false);
      final matchCategory = filter.categoryId == null || p.categoryId == filter.categoryId;
      final matchLow = !filter.lowStockOnly || p.isLowStock;
      return matchSearch && matchCategory && matchLow;
    }).toList();

    emit(state.copyWith(filter: filter, filteredProducts: filtered));
  }

  void addProductToCart(ProductView product) {
    final existingIndex =
        state.cart.indexWhere((item) => item.productId == product.id && !item.isFree);
    final updated = [...state.cart];

    if (existingIndex == -1) {
      updated.add(
        CartItem(
          productId: product.id,
          name: product.name,
          sku: product.sku,
          barcode: product.barcode,
          cost: product.cost,
          price: product.price,
          qty: 1,
          taxable: product.taxable,
        ),
      );
    } else {
      final item = updated[existingIndex];
      updated[existingIndex] = item.copyWith(qty: item.qty + 1);
    }

    emit(state.copyWith(cart: updated, paid: state.total, clearError: true, clearLastResult: true));
  }

  /// "F": adds one unit of the product as free goods, on its own line right
  /// under the paid line. Its quantity is then changed with + and -.
  void addFreeUnit(int productId) {
    final updated = [...state.cart];
    final paidIndex = updated.indexWhere((item) => item.productId == productId && !item.isFree);
    final freeIndex = updated.indexWhere((item) => item.productId == productId && item.isFree);
    if (freeIndex != -1) {
      updated[freeIndex] = updated[freeIndex].copyWith(qty: updated[freeIndex].qty + 1);
    } else if (paidIndex != -1) {
      final base = updated[paidIndex];
      updated.insert(
        paidIndex + 1,
        CartItem(
          productId: base.productId,
          name: base.name,
          sku: base.sku,
          barcode: base.barcode,
          cost: base.cost,
          price: 0,
          qty: 1,
          isFree: true,
        ),
      );
    } else {
      return;
    }
    emit(state.copyWith(cart: updated, paid: state.total, clearError: true, clearLastResult: true));
  }

  void updateItemQty(int productId, int qty, {bool free = false}) {
    final updated = [...state.cart];
    final index = updated.indexWhere((item) => item.productId == productId && item.isFree == free);
    if (index == -1) return;

    if (qty <= 0) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(qty: qty);
    }
    emit(state.copyWith(cart: updated, paid: state.total));
  }

  void removeFromCart(int productId, {bool free = false}) {
    final updated =
        state.cart.where((item) => !(item.productId == productId && item.isFree == free)).toList();
    emit(state.copyWith(cart: updated, paid: state.total));
  }

  void setItemDiscount(int productId, double discount) {
    final updated = [...state.cart];
    final index = updated.indexWhere((item) => item.productId == productId && !item.isFree);
    if (index == -1) return;
    final item = updated[index];
    updated[index] = item.copyWith(discount: max(0, discount));
    emit(state.copyWith(cart: updated));
  }

  void setItemPrice(int productId, double price) {
    final updated = [...state.cart];
    final index = updated.indexWhere((item) => item.productId == productId && !item.isFree);
    if (index == -1) return;
    final item = updated[index];
    updated[index] = item.copyWith(price: max(0, price));
    emit(state.copyWith(cart: updated));
  }

  void setOrderDiscount(double value) => emit(state.copyWith(orderDiscount: max(0, value)));

  void setPaymentMethod(PaymentMethod method) => emit(state.copyWith(paymentMethod: method));

  void setPaid(double value) => emit(state.copyWith(paid: max(0, value)));

  void selectCustomer(int? id) => emit(state.copyWith(selectedCustomerId: id, clearCustomer: id == null));

  void setCustomerName(String value) =>
      emit(state.copyWith(customerName: value, clearCustomerName: value.trim().isEmpty));

  Future<void> checkout() async {
    if (state.cart.isEmpty) {
      emit(state.copyWith(error: 'Cart is empty'));
      return;
    }
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final result = await _salesRepository.checkout(
        SaleCheckoutInput(
          items: state.cart,
          orderDiscount: state.orderDiscount,
          taxEnabled: state.taxEnabled,
          taxRate: state.taxRate,
          paid: state.paid,
          paymentMethod: state.paymentMethod,
          customerId: state.selectedCustomerId,
          customerName: state.customerName,
          cashierName: _currentUserName?.call(),
        ),
      );

      emit(
        state.copyWith(
          loading: false,
          lastResult: result,
          cart: const [],
          orderDiscount: 0,
          paid: 0,
          clearCustomerName: true,
          infoMessage: 'Sale completed: ${result.invoiceNo}',
        ),
      );

      await load();
    } on AppException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void newSale() {
    emit(
      state.copyWith(
        cart: const [],
        orderDiscount: 0,
        paid: 0,
        clearLastResult: true,
        clearError: true,
        clearInfoMessage: true,
      ),
    );
  }
}
