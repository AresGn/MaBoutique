import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  /// [valueInUsd] : montant tel que stocké (héritage Mini-POS, à revoir en E0-S4 : entiers FCFA).
  /// [currency] : monnaie d'affichage des réglages.
  /// [exchangeRate] : taux de la seconde devise de Mini-POS, inutilisé en FCFA.
  static String money(
    double valueInUsd, {
    String currency = 'USD',
    double exchangeRate = 1,
  }) {
    if (currency == 'FCFA') {
      // Le FCFA n'a pas de centimes : « 1 500 FCFA ».
      return '${NumberFormat.decimalPattern('fr').format(valueInUsd.round())} FCFA';
    }
    final displayValue = currency == 'LBP' ? valueInUsd * exchangeRate : valueInUsd;
    final decimals = currency == 'LBP' ? 0 : 2;
    final format = NumberFormat.currency(symbol: '$currency ', decimalDigits: decimals);
    return format.format(displayValue);
  }

  /// Convertit un montant saisi dans la monnaie d'affichage vers la monnaie de stockage.
  static double toUsd(
    double valueInCurrentCurrency, {
    required String currency,
    required double exchangeRate,
  }) {
    if (currency == 'LBP' && exchangeRate > 0) {
      return valueInCurrentCurrency / exchangeRate;
    }
    return valueInCurrentCurrency;
  }

  static String shortDate(DateTime value) {
    return DateFormat('yyyy-MM-dd HH:mm').format(value);
  }
}
