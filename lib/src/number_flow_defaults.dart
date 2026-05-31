import 'dart:math' as math;

/// Default values and ready-made `format` helpers for `NumberFlow`.
class NumberFlowDefaults {
  const NumberFlowDefaults._();

  /// The default per-digit roll duration.
  static const Duration animationDuration = Duration(milliseconds: 450);

  /// Default `(num) -> String` format: integers render without a trailing
  /// ".0", everything else uses `toString()`.
  static String plainDouble(num value) {
    final whole = value.toInt();
    return whole == value ? whole.toString() : value.toString();
  }

  /// Default `(num) -> String` format that always renders the integer part.
  static String plainLong(num value) => value.toInt().toString();

  /// `(num) -> String` format that adds thousands separators and renders to a
  /// fixed number of decimal places, e.g. `1234567.5` becomes `"1,234,567.50"`
  /// with `decimalPlaces: 2`.
  static String Function(num) thousands({
    String grouping = ',',
    String decimalSeparator = '.',
    int decimalPlaces = 0,
  }) {
    return (value) => formatWithThousands(
          value,
          grouping: grouping,
          decimalSeparator: decimalSeparator,
          decimalPlaces: decimalPlaces,
        );
  }

  /// `(num) -> String` format that adds thousands separators to the integer
  /// part only, e.g. `1234567` becomes `"1,234,567"`.
  static String Function(num) thousandsLong({String grouping = ','}) {
    return (value) {
      final whole = value.toInt();
      final sign = whole < 0 ? '-' : '';
      return sign + groupThousands(whole.abs().toString(), grouping: grouping);
    };
  }
}

/// Formats [value] with thousands separators and optional fixed decimal places.
///
/// Locale-aware formatting (currency symbols, region-specific separators) is out
/// of scope; callers wanting locale-aware output should provide their own format
/// function.
String formatWithThousands(
  num value, {
  String grouping = ',',
  String decimalSeparator = '.',
  int decimalPlaces = 0,
}) {
  if (decimalPlaces < 0 || decimalPlaces > 12) {
    throw ArgumentError.value(
      decimalPlaces,
      'decimalPlaces',
      'must be in 0..12',
    );
  }
  final isNegative = value < 0;
  final absolute = value.abs().toDouble();
  final scale = math.pow(10, decimalPlaces).toInt();
  final scaled = (absolute * scale).round();
  final wholePart = scaled ~/ scale;
  final fractionalPart = scaled - wholePart * scale;

  final wholeStr = groupThousands(wholePart.toString(), grouping: grouping);
  final sign = isNegative && scaled != 0 ? '-' : '';
  if (decimalPlaces == 0) {
    return '$sign$wholeStr';
  }
  final fracStr = fractionalPart.toString().padLeft(decimalPlaces, '0');
  return '$sign$wholeStr$decimalSeparator$fracStr';
}

/// Inserts [grouping] every three characters from the right of [digits], which
/// must consist of digits only (no sign, no decimal).
String groupThousands(String digits, {String grouping = ','}) {
  if (digits.length <= 3) return digits;
  final buffer = StringBuffer();
  final firstChunk = digits.length % 3;
  var index = 0;
  if (firstChunk > 0) {
    buffer.write(digits.substring(0, firstChunk));
    index = firstChunk;
  }
  while (index < digits.length) {
    if (buffer.isNotEmpty) buffer.write(grouping);
    buffer.write(digits.substring(index, index + 3));
    index += 3;
  }
  return buffer.toString();
}
