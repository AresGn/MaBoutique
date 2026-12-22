import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  /// Le FCFA n'a pas de centimes : « 1 500 FCFA ».
  static String money(int montant, {String currency = 'FCFA'}) =>
      '${NumberFormat.decimalPattern('fr').format(montant)} $currency';

  static String shortDate(DateTime value) {
    return DateFormat('yyyy-MM-dd HH:mm').format(value);
  }
}
