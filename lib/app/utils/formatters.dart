import 'package:intl/intl.dart';

/// Shared number / currency formatting for the POS screens.
class Formatters {
  Formatters._();

  static final NumberFormat _decimal = NumberFormat('#,##0.##');
  static final NumberFormat _int = NumberFormat('#,##0');

  /// The company's currency code (e.g. "TZS"), prefixed on money values when no
  /// explicit currency is passed. Set from the company profile on login and in
  /// Tax & Currency settings.
  static String currency = '';

  static String money(num value, [String? currency]) {
    final code = (currency == null || currency.isEmpty)
        ? Formatters.currency
        : currency;
    final amount = _decimal.format(value);
    return code.isEmpty ? amount : '$code $amount';
  }

  static String number(num value) => _int.format(value);

  static num asNum(dynamic v) {
    if (v is num) return v;
    return num.tryParse('${v ?? ''}') ?? 0;
  }
}
