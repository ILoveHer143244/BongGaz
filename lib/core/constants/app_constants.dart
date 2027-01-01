/// App-wide constants. Values the owner can change (repaint/replace prices,
/// business name, theme, font size) only start from these and are then kept
/// in the `app_settings` table.
class AppConstants {
  AppConstants._();

  static const String appName = 'BongGaz';
  static const String version = '1.0.0';
  static const String currencySymbol = '₱';

  /// Default price to repaint one tank (₱50), in centavos.
  static const int defaultRepaintCentavos = 50 * 100;

  /// Default price to replace one unusable tank (₱500), in centavos.
  static const int defaultReplaceCentavos = 500 * 100;

  /// LPG refill sizes (kg) added on first run. Prices start at ₱0 so the
  /// owner sets their own.
  static const List<double> seedTankSizesKg = [2.8, 11, 22, 50];
}
