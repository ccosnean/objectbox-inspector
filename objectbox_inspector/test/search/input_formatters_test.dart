import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/src/box/search/input_formatters/double_input_formatter.dart';
import 'package:objectbox_inspector/src/box/search/input_formatters/int_input_formatter.dart';

void main() {
  bool accepts(TextInputFormatter f, String text) {
    const old = TextEditingValue(text: 'old');
    return f.formatEditUpdate(old, TextEditingValue(text: text)).text == text;
  }

  test('IntInputFormatter', () {
    final f = IntInputFormatter();
    for (final ok in ['', '-', '0', '12', '-12']) {
      expect(accepts(f, ok), isTrue, reason: ok);
    }
    for (final bad in ['a', '1.5', '--1', '1-', ' 1']) {
      expect(accepts(f, bad), isFalse, reason: bad);
    }
  });

  test('DoubleInputFormatter', () {
    final f = DoubleInputFormatter();
    for (final ok in ['', '-', '1', '1.', '-1.', '1.25', '-1.25']) {
      expect(accepts(f, ok), isTrue, reason: ok);
    }
    for (final bad in ['a', '1.2.3', '1,5', '--1', '.5']) {
      expect(accepts(f, bad), isFalse, reason: bad);
    }
  });
}
