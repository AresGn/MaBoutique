import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  /// [valueInUsd] : montant tel que stocké (héritage Mini-POS, à revoir en E0-S4 : entiers FCFA).
  /// [currency] : monnaie d'affichage des réglages.
  /// [exchangeRate] : taux de la seconde devise de Mini-POS, inutilisé en FCFA.
  static String money(
    double valueInUsd, {
    String currency = 'FCFA',
    double exchangeRate = 1,
  }) {
    // Le FCFA n'a pas de centimes : « 1 500 FCFA ».
    return '${NumberFormat.decimalPattern('fr').format(valueInUsd.round())} $currency';
  }

  /// Convertit un montant saisi dans la monnaie d'affichage vers la monnaie de stockage.
  static double toUsd(
    double valueInCurrentCurrency, {
    required String currency,
    required double exchangeRate,
  }) {
    return valueInCurrentCurrency;
  }

  static String shortDate(DateTime value) {
    return DateFormat('yyyy-MM-dd HH:mm').format(value);
  }
}
