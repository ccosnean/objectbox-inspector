import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';

void main() {
  DateText? parse(String text) => DateText.tryParse(text, isUtc: true);

  test('reads what it formats', () {
    for (final date in [
      DateTime.utc(2024, 2, 29),
      DateTime.utc(2024, 12, 31, 23, 59, 59, 999),
      DateTime.utc(987, 1, 2, 3, 4, 5, 6, 7),
      DateTime.utc(2024, 1, 1, 0, 0, 0, 0, 1),
    ]) {
      expect(parse(DateText.format(date))!.start, date);
      expect(
        DateText.tryParse(DateText.format(date), isUtc: false)!.start,
        DateTime.parse(date.toString().replaceAll('Z', '')),
      );
    }
  });

  test('covers what is not specified', () {
    final cases = {
      '2024-02-28': (DateTime.utc(2024, 2, 28), DateTime.utc(2024, 2, 29)),
      '2024-12-31 23:59': (
        DateTime.utc(2024, 12, 31, 23, 59),
        DateTime.utc(2025),
      ),
      '2024-1-1T1:02:03': (
        DateTime.utc(2024, 1, 1, 1, 2, 3),
        DateTime.utc(2024, 1, 1, 1, 2, 4),
      ),
      '2024-01-01 00:00:00.05': (
        DateTime.utc(2024, 1, 1, 0, 0, 0, 50),
        DateTime.utc(2024, 1, 1, 0, 0, 0, 60),
      ),
    };
    cases.forEach((text, expected) {
      final date = parse(text)!;
      expect((date.start, date.end), expected, reason: text);
    });
  });

  test('rejects invalid dates', () {
    for (final text in [
      '', '2024', '2024-13-01', '2024-00-01', '2024-01-00', '2024-04-31', //
      '2023-02-29', '2024-01-01 24:00', '2024-01-01 10:60', '2024-01-01 10',
      '2024-01-01 10:00:60', '2024-01-01 10:00:00.1234567', '01.02.2024',
    ]) {
      expect(parse(text), isNull, reason: text);
    }
  });
}
