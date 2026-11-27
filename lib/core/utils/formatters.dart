import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Formato centralizado de moneda, fechas y duraciones.
class Formatters {
  const Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'es_CO',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');

  static String currency(double amount) => _currency.format(amount);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String date(DateTime date) => _date.format(date);

  static String duration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final parts = <String>[];
    if (days > 0) parts.add('${days}d');
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0) parts.add('${minutes}m');
    if (seconds > 0 || parts.isEmpty) parts.add('${seconds}s');

    return parts.join(' ');
  }

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
