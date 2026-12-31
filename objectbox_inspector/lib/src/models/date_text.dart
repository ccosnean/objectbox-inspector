/// A date as it is typed, with the precision that it was typed in.
class DateText {
  static const hint = 'YYYY-MM-DD hh:mm:ss.sss';

  static final _pattern = RegExp(
    r'^(\d{4})-(\d{1,2})-(\d{1,2})'
    r'(?:[ T](\d{1,2}):(\d{2})(?::(\d{2})(?:\.(\d{1,6}))?)?)?$',
  );

  /// What was typed.
  final String text;
  final DateTime start;

  /// The first moment that is not covered any more. For a date without a time,
  /// that is the start of the next day.
  final DateTime end;

  const DateText._(this.text, this.start, this.end);

  /// Returns null if [text] is not a valid date.
  static DateText? tryParse(String text, {required bool isUtc}) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;

    int part(int group) => int.parse(match[group] ?? '0');
    final (month, day) = (part(2), part(3));
    final fraction = match[7] ?? '';
    final micros = int.parse(fraction.padRight(6, '0'));
    if (part(4) > 23 || part(5) > 59 || part(6) > 59) return null;

    DateTime date(
      int day, [
      int hour = 0,
      int min = 0,
      int sec = 0,
      int us = 0,
    ]) {
      return isUtc
          ? DateTime.utc(part(1), month, day, hour, min, sec, 0, us)
          : DateTime(part(1), month, day, hour, min, sec, 0, us);
    }

    // Dart accepts a February 30 as March 1.
    final start = date(day, part(4), part(5), part(6), micros);
    if (date(day, 12).day != day || date(day, 12).month != month) return null;

    if (match[4] == null) return DateText._(text, start, date(day + 1));
    var unit = Duration.microsecondsPerSecond;
    if (match[6] == null) unit = Duration.microsecondsPerMinute;
    for (var i = 0; i < fraction.length; i++) {
      unit ~/= 10;
    }
    return DateText._(text, start, start.add(Duration(microseconds: unit)));
  }

  /// The date and time in the format that [tryParse] reads.
  static String format(DateTime date) {
    final micros = date.millisecond * 1000 + date.microsecond;
    var text = '${formatDay(date)} ${formatTime(date)}:${_pad(date.second)}';
    if (micros > 0) {
      final digits = micros.toString().padLeft(6, '0');
      text += '.${date.microsecond == 0 ? digits.substring(0, 3) : digits}';
    }
    return text;
  }

  static String formatDay(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${_pad(date.month)}-${_pad(date.day)}';

  static String formatTime(DateTime date) =>
      '${_pad(date.hour)}:${_pad(date.minute)}';

  static String _pad(int number) => number.toString().padLeft(2, '0');

  @override
  bool operator ==(Object other) =>
      other is DateText && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);
}
