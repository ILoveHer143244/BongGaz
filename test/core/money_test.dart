import 'package:flutter_test/flutter_test.dart';
import 'package:bonggaz/core/utils/money.dart';

void main() {
  group('formatPeso', () {
    test('adds peso sign, thousands commas and centavos', () {
      expect(formatPeso(125000), '₱1,250.00');
      expect(formatPeso(125050), '₱1,250.50');
      expect(formatPeso(5), '₱0.05');
      expect(formatPeso(123456789), '₱1,234,567.89');
      expect(formatPeso(-5000), '-₱50.00');
    });
  });

  group('parsePesoToCentavos', () {
    test('accepts what people type', () {
      expect(parsePesoToCentavos('1250'), 125000);
      expect(parsePesoToCentavos('1,250.5'), 125050);
      expect(parsePesoToCentavos('₱ 1,280.75'), 128075);
    });

    test('rejects invalid amounts', () {
      expect(parsePesoToCentavos(''), isNull);
      expect(parsePesoToCentavos('abc'), isNull);
      expect(parsePesoToCentavos('12.345'), isNull);
      expect(parsePesoToCentavos('-50'), isNull);
    });
  });
}
