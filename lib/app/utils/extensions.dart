import 'package:get/get.dart';

/// Translation helper that supports the `{placeholder}` syntax used by the
/// shared translation catalogue (ported from the web admin's vue-i18n keys).
///
/// Named after GetX's own `trArgs` (which only does positional `%s`); this
/// variant supports the catalogue's `{placeholder}` syntax.
///
/// Example:
///   'Hello, {name}'.trWith({'name': 'Asha'})        // -> "Hello, Asha"
///   'Charge {amount}'.trWith({'amount': 'TZS 5,000'})
extension TranslationArgs on String {
  String trWith([Map<String, String> args = const {}]) {
    var out = tr; // first resolve via GetX, then interpolate
    args.forEach((key, value) {
      out = out.replaceAll('{$key}', value);
    });
    return out;
  }
}

extension StringCasing on String {
  String get capitalizeFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
