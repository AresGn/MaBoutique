import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Textes de l'application, en français seulement (l'anglais et l'arabe de
/// Mini-POS sont retirés). L'interface finale passera par des images et le
/// haut-parleur ; ces textes servent de libellés et de lecture à voix haute.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('fr')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return localizations ?? AppLocalizations(const Locale('fr'));
  }

  static const Map<String, String> _fr = {
    'appTitle': 'Ma Boutique',
    'pos': 'Vendre',
    'products': 'Produits',
    'reports': 'Point',
    'settings': 'Réglages',
    'invoices': 'Ventes',
    'backup': 'Sauvegarde',
    'saved': 'Enregistré',
    'searchProducts': 'Chercher un produit',
    'checkout': 'Encaisser',
    'checkoutDetails': 'Détails du paiement',
    'total': 'Total',
    'paid': 'Payé',
    'change': 'Monnaie',
    'tax': 'Taxe',
    'discount': 'Remise',
    'orderDiscount': 'Remise sur la vente',
    'itemDiscount': 'Remise sur l’article',
    'editItemPrice': 'Changer le prix de l’article',
    'cartEmpty': 'Le panier est vide',
    'addProduct': 'Ajouter un produit',
    'save': 'Enregistrer',
    'cancel': 'Annuler',
    'delete': 'Supprimer',
    'stock': 'Stock',
    'lowStock': 'Stock bas',
    'invoiceHistory': 'Historique des ventes',
    'dashboard': 'Tableau de bord',
    'newSale': 'Nouvelle vente',
    'language': 'Langue',
    'storeSettings': 'Boutique',
    'allowNegativeStock': 'Autoriser un stock négatif',
    'currency': 'Monnaie',
    'storeName': 'Nom de la boutique',
    'storePhone': 'Téléphone de la boutique',
    'loading': 'Chargement…',
    'empty': 'Rien pour l’instant',
    'error': 'Une erreur est survenue',
    'retry': 'Réessayer',
    'all': 'Tout',
    'noProducts': 'Aucun produit',
    'paymentDetails': 'Paiement',
    'paymentMethod': 'Mode de paiement',
    'cash': 'Espèces',
    'amountPaid': 'Montant payé',
    'completeTransaction': 'Valider la vente',
    'saleSuccess': 'Vente enregistrée — n°',
    'invoiceDetails': 'Détail de la vente',
    'invoiceNotFound': 'Vente introuvable',
    'invoiceNumber': 'Numéro de vente',
    'customerName': 'Client',
    'noName': 'Sans nom',
    'item': 'Article',
    'qty': 'Qté',
    'price': 'Prix',
    'totalAfterTax': 'Total',
    'itemCount': 'Nombre d’articles',
    'items': 'Articles',
    'returnQty': 'Qté rendue',
    'processingReturn': 'Retour en cours…',
    'returnSelectedItems': 'Rendre les articles choisis',
    'returnCreated': 'Retour enregistré',
    'manageCategories': 'Catégories',
    'renameCategory': 'Renommer la catégorie',
    'deleteCategoryConfirm': 'Supprimer la catégorie',
    'newCategoryName': 'Nouvelle catégorie',
    'noCategoriesYet': 'Aucune catégorie',
    'confirmDeleteCategoryQuestion': 'Supprimer',
    'newName': 'Nouveau nom',
    'add': 'Ajouter',
    'chooseFromGallery': 'Choisir dans la galerie',
    'takePhoto': 'Prendre une photo',
    'removeImage': 'Retirer la photo',
    'noCategory': 'Sans catégorie',
    'range': 'Période',
    'pick': 'Choisir',
    'reset': 'Réinitialiser',
    'bestSellers': 'Les plus vendus',
    'salesByProduct': 'Ventes par produit',
    'allTime': 'Depuis le début',
    'today': 'Aujourd’hui',
    'thisWeek': 'Cette semaine',
    'thisMonth': 'Ce mois',
    'resetReports': 'Nouvelle période',
    'resetReportsConfirm': 'Le point repart de zéro à partir de maintenant. Les ventes passées restent enregistrées. Continuer ?',
    'deleteProductConfirm': 'Supprimer',
    'stockAction': 'Mouvement de stock',
    'stockLabel': 'Stock',
    'fieldName': 'Nom',
    'fieldSku': 'Référence',
    'fieldCategory': 'Catégorie',
    'fieldStock': 'Stock',
    'fieldLowStockThreshold': 'Seuil de stock bas',
    'fieldNotes': 'Notes',
    'fieldUnit': 'Unité (tas, mesure, sachet, kilo)',
    'fieldAction': 'Action',
    'fieldQuantity': 'Quantité',
    'fieldReason': 'Raison',
    'fieldPayment': 'Paiement',
    'fieldCost': 'Prix d’achat',
    'fieldPrice': 'Prix',
    'tapToPick': 'Toucher pour choisir',
    'todaySales': 'Ventes du jour',
    'monthSales': 'Ventes du mois',
    'todayProfit': 'Bénéfice du jour',
    'monthProfit': 'Bénéfice du mois',
    'invoicesWord': 'ventes',
    'noSalesYet': 'Pas encore de vente',
    'pcs': 'unités',
    'noProductSalesInRange': 'Aucune vente sur cette période',
    'allProductsHealthy': 'Aucun produit en stock bas',
    'noInvoicesInRange': 'Aucune vente sur cette période',
    'statusCompleted': 'terminée',
    'statusReturned': 'rendue',
  };

  String tr(String key) => _fr[key] ?? key;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'fr';

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
