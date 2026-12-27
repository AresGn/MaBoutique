import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/money_calculator.dart';
import '../../data/local/db/app_database.dart';
import '../../data/local/db/calculs_derives.dart';
import '../../data/local/db/journal.dart';
import '../../domain/entities/action_annulable.dart';
import '../../domain/entities/app_entities.dart';
import '../../domain/repositories/repositories.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettingsModel> getSettings() async {
    final row = await (_db.select(_db.appSettings)..where((tbl) => tbl.id.equals(1)))
        .getSingleOrNull();
    if (row == null) {
      return AppSettingsModel.fallback;
    }

    return AppSettingsModel(
      storeName: row.storeName,
      storePhone: row.storePhone,
      currency: row.currency,
      language: row.language,
      allowNegativeStock: row.allowNegativeStock,
      lastReportReset: row.lastReportReset,
    );
  }

  @override
  Future<void> updateSettings(AppSettingsModel settings) async {
    await _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(1),
            storeName: Value(settings.storeName),
            storePhone: Value(settings.storePhone),
            currency: Value(settings.currency),
            language: Value(settings.language),
            allowNegativeStock: Value(settings.allowNegativeStock),
            lastReportReset: Value(settings.lastReportReset),
          ),
        );
  }
}

class LocalProductRepository implements ProductRepository {
  LocalProductRepository(this._db)
      : _calculs = CalculsDerives(_db),
        _journal = Journal(_db);

  final AppDatabase _db;
  final CalculsDerives _calculs;
  final Journal _journal;

  @override
  Future<int> addCategory(String name) {
    return _db.into(_db.categories).insert(CategoriesCompanion.insert(nom: name.trim()));
  }

  @override
  Future<void> deleteCategory(int id) async {
    await (_db.delete(_db.categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final rows = await (_db.select(_db.categories)..orderBy([(t) => OrderingTerm.asc(t.nom)])).get();
    return rows.map((e) => CategoryModel(id: e.id, name: e.nom)).toList();
  }

  @override
  Future<void> addStockMovement(StockMovementInput input) {
    return _db.transaction(() async {
      final produit = await _produit(input.productId);
      if (produit == null) {
        throw AppException('Produit introuvable');
      }

      if (input.type == TypeMouvement.correction) {
        final ecart = await _corrigerStock(produit.id, input.quantite);
        if (ecart != 0) {
          await _noterStock(TypeAction.correction, produit, ecart, input.quantite);
        }
        return;
      }
      if (input.quantite <= 0) {
        throw AppException('La quantité doit être supérieure à zéro');
      }
      await _db.into(_db.mouvementsStock).insert(
            MouvementsStockCompanion.insert(
              produitId: produit.id,
              type: input.type,
              quantite: input.quantite,
              prixAchat: Value(input.prixAchat),
            ),
          );
      await _noterStock(TypeAction.entree, produit, input.quantite, input.quantite);
    });
  }

  Future<void> _noterStock(TypeAction type, Produit produit, int ecart, int quantite) async {
    await _journal.noter(
      type,
      inverse: {'produitId': produit.id, 'ecart': ecart},
      lignes: [
        LigneResume(
          nom: produit.nom,
          quantite: quantite,
          image: (await photosPrincipales(_db))[produit.id],
        ),
      ],
    );
  }

  @override
  Future<void> archiveProduct(int id) {
    return _db.transaction(() async {
      final produit = await _produit(id);
      if (produit == null || produit.archiveLe != null) return;
      await (_db.update(_db.produits)..where((tbl) => tbl.id.equals(id))).write(
        ProduitsCompanion(archiveLe: Value(DateTime.now())),
      );
      await _journal.noter(
        TypeAction.archive,
        inverse: {'produitId': id},
        lignes: [
          LigneResume(nom: produit.nom, image: (await photosPrincipales(_db))[id]),
        ],
      );
    });
  }

  @override
  Future<ProductView?> getProduct(int id) async {
    final row = await _produit(id);
    return row == null ? null : (await _toViews([row])).single;
  }

  @override
  Future<List<ProductView>> getProducts({ProductFilter filter = const ProductFilter()}) async {
    final rows = await (_db.select(_db.produits)
          ..where((t) => t.archiveLe.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
        .get();
    final search = filter.search.trim().toLowerCase();

    return (await _toViews(rows)).where((p) {
      final matchesSearch = search.isEmpty || p.name.toLowerCase().contains(search);
      final matchesCategory = filter.categoryId == null || p.categoryId == filter.categoryId;
      final matchesLowStock = !filter.lowStockOnly || p.isLowStock;
      return matchesSearch && matchesCategory && matchesLowStock;
    }).toList();
  }

  @override
  Future<int> upsertProduct(ProductUpsertInput input) {
    if (input.price <= 0) {
      throw AppException('Le prix doit être supérieur à zéro');
    }

    return _db.transaction(() async {
      final fiche = ProduitsCompanion(
        nom: Value(input.name.trim()),
        categorieId: Value(input.categoryId),
        seuil: Value(input.lowStockThreshold),
        unite: Value(input.unit),
      );

      // L'état d'avant, pour le bouton « retour ».
      final avant = input.id == null ? null : await _produit(input.id!);
      final prixAvant = avant == null ? null : await _calculs.prixActuel(avant.id);
      final photoAvant = avant == null ? null : (await photosPrincipales(_db))[avant.id];

      final int id;
      if (input.id == null) {
        id = await _db.into(_db.produits).insert(fiche);
      } else {
        id = input.id!;
        final updated =
            await (_db.update(_db.produits)..where((tbl) => tbl.id.equals(id))).write(fiche);
        if (updated == 0) {
          throw AppException('Produit introuvable');
        }
      }

      if (await _calculs.prixActuel(id) != input.price) {
        await _db.into(_db.prix).insert(
              PrixCompanion.insert(produitId: id, montant: input.price),
            );
      }
      final ecart = await _corrigerStock(id, input.stockQty);
      await changerPhotoPrincipale(_db, id, input.imagePath);

      final lignes = [
        LigneResume(nom: input.name.trim(), quantite: input.stockQty, image: input.imagePath),
      ];
      if (avant == null) {
        await _journal.noter(
          TypeAction.nouveauProduit,
          inverse: {'produitId': id},
          lignes: lignes,
          montant: input.price,
        );
      } else if (ecart != 0 ||
          prixAvant != input.price ||
          photoAvant != input.imagePath ||
          avant.nom != input.name.trim() ||
          avant.categorieId != input.categoryId ||
          avant.seuil != input.lowStockThreshold ||
          avant.unite != input.unit) {
        // Une fiche enregistrée sans changement n'efface pas l'action d'avant.
        await _journal.noter(
          TypeAction.fiche,
          inverse: {
            'produitId': id,
            'nom': avant.nom,
            'categorieId': avant.categorieId,
            'seuil': avant.seuil,
            'unite': avant.unite,
            'prix': prixAvant,
            'ecart': ecart,
            'photo': photoAvant,
          },
          lignes: lignes,
          montant: input.price,
        );
      }
      return id;
    });
  }

  /// Ajoute l'écart entre la quantité comptée et le stock calculé, et le rend.
  Future<int> _corrigerStock(int produitId, int compte) async {
    final ecart = compte - await _calculs.stock(produitId);
    if (ecart == 0) return 0;
    if (compte < 0) {
      throw AppException('Le stock ne peut pas être négatif');
    }
    await _db.into(_db.mouvementsStock).insert(
          MouvementsStockCompanion.insert(
            produitId: produitId,
            type: TypeMouvement.correction,
            quantite: ecart,
          ),
        );
    return ecart;
  }

  Future<Produit?> _produit(int id) =>
      (_db.select(_db.produits)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  Future<List<ProductView>> _toViews(List<Produit> rows) async {
    final categories = {for (final c in await getCategories()) c.id: c.name};
    final prix = await _calculs.prixActuels();
    final stocks = await _calculs.stocks();
    final photos = await photosPrincipales(_db);

    return [
      for (final row in rows)
        ProductView(
          id: row.id,
          name: row.nom,
          categoryId: row.categorieId,
          categoryName: categories[row.categorieId],
          price: prix[row.id] ?? 0,
          stockQty: stocks[row.id] ?? 0,
          lowStockThreshold: row.seuil,
          unit: row.unite,
          imagePath: photos[row.id],
        ),
    ];
  }
}

/// La photo principale de chaque produit qui en a une.
Future<Map<int, String>> photosPrincipales(AppDatabase db) async {
  // Lues de la dernière à la première : la photo principale l'emporte.
  final rows =
      await (db.select(db.photos)..orderBy([(t) => OrderingTerm.desc(t.position)])).get();
  return {for (final photo in rows) photo.produitId: photo.chemin};
}

/// Remplace, ajoute ou retire (`null`) la photo principale d'un produit.
Future<void> changerPhotoPrincipale(AppDatabase db, int produitId, String? chemin) async {
  final actuelle = await (db.select(db.photos)
        ..where((t) => t.produitId.equals(produitId))
        ..orderBy([(t) => OrderingTerm.asc(t.position)])
        ..limit(1))
      .getSingleOrNull();
  if (actuelle?.chemin == chemin) return;

  if (actuelle == null) {
    await db.into(db.photos).insert(
          PhotosCompanion.insert(produitId: produitId, chemin: chemin!, position: 1),
        );
  } else if (chemin == null) {
    await (db.delete(db.photos)..where((t) => t.id.equals(actuelle.id))).go();
  } else {
    await (db.update(db.photos)..where((t) => t.id.equals(actuelle.id)))
        .write(PhotosCompanion(chemin: Value(chemin)));
  }
}

class LocalSalesRepository implements SalesRepository {
  LocalSalesRepository(this._db)
      : _calculs = CalculsDerives(_db),
        _journal = Journal(_db);

  final AppDatabase _db;
  final CalculsDerives _calculs;
  final Journal _journal;

  @override
  Future<SaleCheckoutResult> checkout(SaleCheckoutInput input) async {
    if (input.items.isEmpty) {
      throw AppException('Le panier est vide');
    }
    if (input.paid < 0) {
      throw AppException('Le montant payé ne peut pas être négatif');
    }

    return _db.transaction(() async {
      await _verifierPanier(input.items);

      final total = MoneyCalculator.total(
        input.items.map((e) => MoneyCalculator.lineTotal(unitPrice: e.price, qty: e.qty)),
      );
      final now = DateTime.now();
      final venteId = await _db.into(_db.ventes).insert(VentesCompanion.insert(date: Value(now)));

      for (final item in input.items) {
        final ligneId = await _db.into(_db.lignesVente).insert(
              LignesVenteCompanion.insert(
                venteId: venteId,
                produitId: item.productId,
                quantite: item.qty,
                prixUnitaire: item.price,
              ),
            );
        await _db.into(_db.mouvementsStock).insert(
              MouvementsStockCompanion.insert(
                produitId: item.productId,
                type: TypeMouvement.vente,
                quantite: -item.qty,
                ligneVenteId: Value(ligneId),
                date: Value(now),
              ),
            );
      }

      if (input.paid < total) {
        await _noterCredit(venteId, input, now);
      }

      final resteDu = await _calculs.resteDuVente(venteId);
      final photos = await photosPrincipales(_db);
      await _journal.noter(
        TypeAction.vente,
        inverse: {'venteId': venteId},
        lignes: [
          for (final item in input.items)
            LigneResume(nom: item.name, quantite: item.qty, image: photos[item.productId]),
        ],
        montant: total,
        resteDu: resteDu,
      );

      return SaleCheckoutResult(
        saleId: venteId,
        total: total,
        change: MoneyCalculator.change(paid: input.paid, total: total),
        resteDu: resteDu,
      );
    });
  }

  Future<void> _verifierPanier(List<CartItem> items) async {
    final settings = await LocalSettingsRepository(_db).getSettings();
    final stocks = await _calculs.stocks();
    final produits = await (_db.select(_db.produits)
          ..where((t) => t.id.isIn(items.map((e) => e.productId)) & t.archiveLe.isNull()))
        .get();
    final connus = produits.map((p) => p.id).toSet();

    // Un produit peut être sur deux lignes : le stock doit couvrir les deux.
    final demande = <int, int>{};
    for (final item in items) {
      if (!connus.contains(item.productId)) {
        throw AppException('Le produit ${item.name} n’existe plus');
      }
      if (item.qty <= 0 || item.price <= 0) {
        throw AppException('Quantité ou prix invalide pour ${item.name}');
      }
      final voulu = (demande[item.productId] ?? 0) + item.qty;
      demande[item.productId] = voulu;
      if (!settings.allowNegativeStock && (stocks[item.productId] ?? 0) < voulu) {
        throw AppException('Stock insuffisant pour ${item.name}');
      }
    }
  }

  Future<void> _noterCredit(int venteId, SaleCheckoutInput input, DateTime now) async {
    final nom = input.customerName?.trim() ?? '';
    if (nom.isEmpty) {
      throw AppException('Indiquez le client pour vendre à crédit');
    }
    final clients = await _db.select(_db.clients).get();
    final connus = clients.where((c) => c.nom.toLowerCase() == nom.toLowerCase());
    final clientId = connus.isEmpty
        ? await _db.into(_db.clients).insert(ClientsCompanion.insert(nom: nom))
        : connus.first.id;

    final creditId = await _db.into(_db.credits).insert(
          CreditsCompanion.insert(
            clientId: clientId,
            venteId: Value(venteId),
            date: Value(now),
          ),
        );
    if (input.paid > 0) {
      await _db.into(_db.paiements).insert(
            PaiementsCompanion.insert(
              creditId: creditId,
              montant: input.paid,
              date: Value(now),
            ),
          );
    }
  }

  @override
  Future<SaleDetailView?> getInvoiceDetail(int saleId) async {
    final sale = (await _ventes()).where((s) => s.id == saleId).firstOrNull;
    if (sale == null) return null;

    final rows = await (_db.select(_db.lignesVente).join([
      innerJoin(_db.produits, _db.produits.id.equalsExp(_db.lignesVente.produitId)),
    ])
          ..where(_db.lignesVente.venteId.equals(saleId))
          ..orderBy([OrderingTerm.asc(_db.lignesVente.id)]))
        .get();
    final photos = await photosPrincipales(_db);

    return SaleDetailView(
      sale: sale,
      resteDu: await _calculs.resteDuVente(saleId),
      items: [
        for (final row in rows)
          SaleItemView(
            id: row.readTable(_db.lignesVente).id,
            name: row.readTable(_db.produits).nom,
            price: row.readTable(_db.lignesVente).prixUnitaire,
            qty: row.readTable(_db.lignesVente).quantite,
            imagePath: photos[row.readTable(_db.produits).id],
          ),
      ],
    );
  }

  @override
  Future<List<SaleSummary>> getInvoices({InvoiceFilter filter = const InvoiceFilter()}) async {
    final query = filter.search?.trim().toLowerCase() ?? '';
    return (await _ventes()).where((sale) {
      final matchesSearch = query.isEmpty ||
          sale.label.toLowerCase().contains(query) ||
          (sale.customerName ?? '').toLowerCase().contains(query);
      return _dansPeriode(sale.createdAt, filter.from, filter.to) && matchesSearch;
    }).toList();
  }

  /// Toutes les ventes, de la plus récente à la plus ancienne.
  Future<List<SaleSummary>> _ventes() async {
    final totaux = await _calculs.totauxVentes();
    final restes = await _calculs.restesDusVentes();
    final rows = await (_db.select(_db.ventes).join([
      leftOuterJoin(_db.credits, _db.credits.venteId.equalsExp(_db.ventes.id)),
      leftOuterJoin(_db.clients, _db.clients.id.equalsExp(_db.credits.clientId)),
    ])
          ..orderBy([OrderingTerm.desc(_db.ventes.id)]))
        .get();

    return [
      for (final row in rows)
        SaleSummary(
          id: row.readTable(_db.ventes).id,
          createdAt: row.readTable(_db.ventes).date,
          total: totaux[row.readTable(_db.ventes).id] ?? 0,
          status: row.readTable(_db.ventes).annuleeLe == null
              ? SaleStatus.completed
              : SaleStatus.cancelled,
          customerName: row.readTableOrNull(_db.clients)?.nom,
          resteDu: restes[row.readTable(_db.ventes).id] ?? 0,
        ),
    ];
  }

  @override
  Future<void> cancelSale(int saleId) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final updated = await (_db.update(_db.ventes)
            ..where((t) => t.id.equals(saleId) & t.annuleeLe.isNull()))
          .write(VentesCompanion(annuleeLe: Value(now)));
      if (updated == 0) {
        throw AppException('Vente introuvable ou déjà annulée');
      }
      // Une annulation de vente ne s'annule pas : le bouton « retour » ne doit
      // pas non plus défaire en silence une action plus ancienne.
      await _journal.oublier();

      final lignes =
          await (_db.select(_db.lignesVente)..where((t) => t.venteId.equals(saleId))).get();
      for (final ligne in lignes) {
        await _db.into(_db.mouvementsStock).insert(
              MouvementsStockCompanion.insert(
                produitId: ligne.produitId,
                type: TypeMouvement.annulation,
                quantite: ligne.quantite,
                ligneVenteId: Value(ligne.id),
                date: Value(now),
              ),
            );
      }
    });
  }
}

/// [to] est compris jusqu'au lendemain : le calendrier donne un jour à minuit.
bool _dansPeriode(DateTime date, DateTime? from, DateTime? to) =>
    (from == null || !date.isBefore(from)) &&
    (to == null || !date.isAfter(to.add(const Duration(days: 1))));

class LocalReportsRepository implements ReportsRepository {
  LocalReportsRepository(this._db, this._productRepository);

  final AppDatabase _db;
  final ProductRepository _productRepository;

  @override
  Future<DashboardMetrics> getDashboardMetrics({DateTime? since}) async {
    final now = DateTime.now();
    final jour = DateTime(now.year, now.month, now.day);
    final mois = DateTime(now.year, now.month);

    final lignes = (await _lignesVendues())
        .where((l) => since == null || !l.date.isBefore(since))
        .where((l) => !l.date.isBefore(mois))
        .toList();
    final lignesJour = lignes.where((l) => !l.date.isBefore(jour)).toList();

    final bestSellers = _parProduit(lignes)..sort((a, b) => b.qty.compareTo(a.qty));

    return DashboardMetrics(
      todaySales: MoneyCalculator.total(lignesJour.map((l) => l.total)),
      todayInvoices: lignesJour.map((l) => l.venteId).toSet().length,
      monthSales: MoneyCalculator.total(lignes.map((l) => l.total)),
      monthInvoices: lignes.map((l) => l.venteId).toSet().length,
      bestSellers: [
        for (final m in bestSellers.take(5))
          BestSellerMetric(productName: m.productName, qty: m.qty),
      ],
    );
  }

  @override
  Future<List<ProductView>> lowStockProducts() =>
      _productRepository.getProducts(filter: const ProductFilter(lowStockOnly: true));

  @override
  Future<List<SalesByProductMetric>> salesByProduct({DateTime? from, DateTime? to}) async {
    final lignes = (await _lignesVendues()).where((l) => _dansPeriode(l.date, from, to));
    return _parProduit(lignes)..sort((a, b) => b.total.compareTo(a.total));
  }

  List<SalesByProductMetric> _parProduit(Iterable<_LigneVendue> lignes) {
    final metrics = <int, SalesByProductMetric>{};
    for (final ligne in lignes) {
      final existing = metrics[ligne.produitId];
      metrics[ligne.produitId] = SalesByProductMetric(
        productId: ligne.produitId,
        productName: ligne.nom,
        qty: (existing?.qty ?? 0) + ligne.quantite,
        total: (existing?.total ?? 0) + ligne.total,
      );
    }
    return metrics.values.toList();
  }

  /// Lignes des ventes non annulées.
  Future<List<_LigneVendue>> _lignesVendues() async {
    final rows = await (_db.select(_db.lignesVente).join([
      innerJoin(_db.ventes, _db.ventes.id.equalsExp(_db.lignesVente.venteId)),
      innerJoin(_db.produits, _db.produits.id.equalsExp(_db.lignesVente.produitId)),
    ])
          ..where(_db.ventes.annuleeLe.isNull()))
        .get();
    return rows.map((row) {
      final ligne = row.readTable(_db.lignesVente);
      return (
        venteId: ligne.venteId,
        produitId: ligne.produitId,
        nom: row.readTable(_db.produits).nom,
        date: row.readTable(_db.ventes).date,
        quantite: ligne.quantite,
        total: MoneyCalculator.lineTotal(unitPrice: ligne.prixUnitaire, qty: ligne.quantite),
      );
    }).toList();
  }
}

typedef _LigneVendue = ({
  int venteId,
  int produitId,
  String nom,
  DateTime date,
  int quantite,
  int total,
});

class LocalPartyRepository implements PartyRepository {
  LocalPartyRepository(this._db) : _calculs = CalculsDerives(_db);

  final AppDatabase _db;
  final CalculsDerives _calculs;

  @override
  Future<List<CustomerModel>> getCustomers() async {
    final restes = await _calculs.resteDuParClient();
    final rows =
        await (_db.select(_db.clients)..orderBy([(t) => OrderingTerm.asc(t.nom)])).get();
    return [
      for (final row in rows)
        CustomerModel(
          id: row.id,
          name: row.nom,
          phone: row.telephone,
          balance: restes[row.id] ?? 0,
        ),
    ];
  }
}
