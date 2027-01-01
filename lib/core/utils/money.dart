import '../constants/app_constants.dart';

// All money in the app is stored as whole centavos (int), never as double
// pesos, so that monthly sums never drift. ₱1,250.00 is stored as 125000.

/// Formats centavos for display, e.g. 125050 -> "₱1,250.50".
String formatPeso(int centavos) {
  final sign = centavos < 0 ? '-' : '';
  final abs = centavos.abs();
  final pesos = (abs ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final cents = (abs % 100).toString().padLeft(2, '0');
  return '$sign${AppConstants.currencySymbol}$pesos.$cents';
}

/// Parses what the user typed ("1250", "1,250.5", "₱1250.50") into centavos.
/// Returns null if the text is not a valid amount.
int? parsePesoToCentavos(String input) {
  final cleaned = input.replaceAll(RegExp(r'[₱,\s]'), '');
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
  if (match == null) return null;
  final pesos = int.parse(match.group(1)!);
  final cents = int.parse((match.group(2) ?? '').padRight(2, '0'));
  return pesos * 100 + cents;
}

/// Centavos as plain text for an input box: 125000 -> "1250",
/// 125050 -> "1250.50".
String centavosToInput(int centavos) {
  final pesos = centavos ~/ 100;
  final cents = centavos % 100;
  return cents == 0 ? '$pesos' : '$pesos.${cents.toString().padLeft(2, '0')}';
}
