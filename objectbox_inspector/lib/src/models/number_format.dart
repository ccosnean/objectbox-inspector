import 'dart:typed_data';

/// How the numbers of a property are stored, which decides which numbers are
/// valid and how they are shown.
sealed class NumberFormat {
  const NumberFormat();

  static const invalidNumber = 'Enter a valid number';

  bool get allowsNegative;

  /// Describes the valid numbers, if there is a limit worth mentioning.
  String? get hint;

  /// What a user can type, including unfinished numbers.
  RegExp get typing;

  String format(num value);

  /// Returns an error message, or null if [text] is a valid number.
  String? validate(String text);

  /// Reads a valid [text].
  num parse(String text);
}

class IntegerFormat extends NumberFormat {
  final int bits;
  final bool isSigned;

  const IntegerFormat(this.bits, {required this.isSigned});

  BigInt get min => isSigned ? -(BigInt.one << (bits - 1)) : BigInt.zero;
  BigInt get max => (BigInt.one << (isSigned ? bits - 1 : bits)) - BigInt.one;

  /// The number that is meant by [value].
  ///
  /// ObjectBox restores unsigned numbers as if they were signed, so an unsigned
  /// byte of 200 is a Dart `int` of -56.
  BigInt interpret(int value) {
    final big = BigInt.from(value);
    return isSigned ? big : big.toUnsigned(bits);
  }

  @override
  bool get allowsNegative => isSigned;

  @override
  String? get hint => bits == 64 && isSigned ? null : '$min to $max';

  @override
  RegExp get typing => RegExp(isSigned ? r'^-?\d*$' : r'^\d*$');

  @override
  String format(num value) =>
      value is int ? interpret(value).toString() : value.toString();

  @override
  String? validate(String text) {
    final value = BigInt.tryParse(text);
    if (value == null) return NumberFormat.invalidNumber;
    return value < min || value > max
        ? 'Enter a number from $min to $max'
        : null;
  }

  @override
  int parse(String text) => BigInt.parse(text).toSigned(64).toInt();
}

class DecimalFormat extends NumberFormat {
  final bool isFloat32;

  const DecimalFormat({required this.isFloat32});

  @override
  bool get allowsNegative => true;

  @override
  String? get hint => isFloat32 ? 'Stored with about 7 digits' : null;

  @override
  RegExp get typing => RegExp(
    r'^-?(\d*\.?\d*(\d[eE][+-]?\d*)?|N(aN?)?|I(n(f(i(n(i(ty?)?)?)?)?)?)?)$',
  );

  /// The number that ObjectBox restores after storing [value].
  double round(num value) =>
      isFloat32
          ? (Float32List(1)..[0] = value.toDouble())[0]
          : value.toDouble();

  /// Shows the shortest number that is stored as [value]. Otherwise a `float`
  /// of 0.1 would be shown as 0.10000000149011612.
  @override
  String format(num value) {
    if (!isFloat32 || !value.isFinite) return value.toDouble().toString();
    final stored = round(value);
    for (var digits = 1; digits < 9; digits++) {
      final short = double.parse(stored.toStringAsPrecision(digits));
      if (round(short) == stored) return short.toString();
    }
    return stored.toString();
  }

  @override
  String? validate(String text) {
    final value = double.tryParse(text);
    if (value == null) return NumberFormat.invalidNumber;
    if (value.isFinite && !round(value).isFinite) {
      return 'Too large for a 32-bit float';
    }
    return null;
  }

  @override
  double parse(String text) => double.parse(text);
}
