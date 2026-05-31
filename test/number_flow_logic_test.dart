import 'package:flutter_test/flutter_test.dart';
import 'package:animated_number_flow/animated_number_flow.dart';

void main() {
  group('groupThousands', () {
    test('short strings unchanged', () {
      expect(groupThousands(''), '');
      expect(groupThousands('0'), '0');
      expect(groupThousands('42'), '42');
      expect(groupThousands('999'), '999');
    });

    test('inserts separator every three from the right', () {
      expect(groupThousands('1000'), '1,000');
      expect(groupThousands('12345'), '12,345');
      expect(groupThousands('123456'), '123,456');
      expect(groupThousands('1234567'), '1,234,567');
      expect(groupThousands('12345678901'), '12,345,678,901');
    });

    test('custom grouping char', () {
      expect(groupThousands('1234567', grouping: '.'), '1.234.567');
      expect(groupThousands('1234567', grouping: ' '), '1 234 567');
    });
  });

  group('formatWithThousands', () {
    test('integer values, no decimals', () {
      expect(formatWithThousands(0), '0');
      expect(formatWithThousands(42), '42');
      expect(formatWithThousands(1247), '1,247');
      expect(formatWithThousands(1234567), '1,234,567');
    });

    test('negatives get a sign', () {
      expect(formatWithThousands(-1247), '-1,247');
      expect(
        formatWithThousands(-1234567.5, decimalPlaces: 2),
        '-1,234,567.50',
      );
    });

    test('negative zero does not get a sign', () {
      expect(formatWithThousands(-0.0), '0');
    });

    test('decimal places pad with zeros', () {
      expect(formatWithThousands(12.5, decimalPlaces: 2), '12.50');
      expect(formatWithThousands(12.0, decimalPlaces: 2), '12.00');
      expect(formatWithThousands(1000.0, decimalPlaces: 3), '1,000.000');
    });

    test('custom separators', () {
      expect(
        formatWithThousands(
          1234567.5,
          grouping: '.',
          decimalSeparator: ',',
          decimalPlaces: 2,
        ),
        '1.234.567,50',
      );
    });

    test('rejects out-of-range decimal places', () {
      expect(
        () => formatWithThousands(1.0, decimalPlaces: -1),
        throwsArgumentError,
      );
      expect(
        () => formatWithThousands(1.0, decimalPlaces: 13),
        throwsArgumentError,
      );
    });
  });

  group('NumberFlowDefaults', () {
    test('thousands matches the format helper', () {
      final format = NumberFlowDefaults.thousands(decimalPlaces: 2);
      expect(format(1234567.5), '1,234,567.50');
      expect(format(0), '0.00');
    });

    test('thousandsLong groups cleanly', () {
      final format = NumberFlowDefaults.thousandsLong();
      expect(format(1234567), '1,234,567');
      expect(format(-1000), '-1,000');
      expect(format(0), '0');
    });

    test('plainDouble strips trailing zero for integers', () {
      expect(NumberFlowDefaults.plainDouble(42.0), '42');
      expect(NumberFlowDefaults.plainDouble(0.0), '0');
      expect(NumberFlowDefaults.plainDouble(3.14), '3.14');
    });
  });
}
