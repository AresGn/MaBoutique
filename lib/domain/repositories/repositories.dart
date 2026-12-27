import '../../core/models/app_models.dart';
import '../entities/action_annulable.dart';
import '../entities/app_entities.dart';

class SaleCheckoutResult {
  const SaleCheckoutResult({
    required this.saleId,
    required this.total,
    required this.change,
    required this.resteDu,
  });

  final int saleId;
  final int total;
  final int change;
  final int resteDu;
}

abstract class SettingsRepository {
  Future<AppSettingsModel> getSettings();

  Future<void> updateSettings(AppSettingsModel settings);
}

abstract class ProductRepository {
  Future<List<ProductView>> getProducts({ProductFilter filter = const ProductFilter()});

  Future<ProductView?> getProduct(int id);

  Future<int> upsertProduct(ProductUpsertInput input);

  /// Retire le produit des listes sans perdre son historique.
  Future<void> archiveProduct(int id);

  Future<List<CategoryModel>> getCategories();

  Future<int> addCategory(String name);

  Future<void> deleteCategory(int id);

  Future<void> addStockMovement(StockMovementInput input);
}

abstract class SalesRepository {
  Future<SaleCheckoutResult> checkout(SaleCheckoutInput input);

  Future<List<SaleSummary>> getInvoices({InvoiceFilter filter = const InvoiceFilter()});

  Future<SaleDetailView?> getInvoiceDetail(int saleId);

  /// Annule une vente : le stock revient et elle ne compte plus dans le point.
  Future<void> cancelSale(int saleId);
}

abstract class ReportsRepository {
  Future<DashboardMetrics> getDashboardMetrics({DateTime? since});

  Future<List<SalesByProductMetric>> salesByProduct({DateTime? from, DateTime? to});

  Future<List<ProductView>> lowStockProducts();
}

abstract class AnnulationRepository {
  /// La dernière action enregistrée, ou `null` si rien n'est à annuler.
  Future<ActionAnnulable?> derniere();

  /// Signale chaque changement de [derniere].
  Stream<void> get changements;

  /// Annule l'action [id] par l'événement inverse.
  Future<void> annuler(int id);
}

abstract class PartyRepository {
  Future<List<CustomerModel>> getCustomers();
}
