import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';

import '../helpers.dart';

void main() {
  test('the type of a property and its limits', () {
    for (final (property, label) in [
      (prop<int>('p', 1, storedAs: ObjectBoxType.byte), 'Byte, -128 to 127'),
      (
        prop<int>('p', 1, storedAs: ObjectBoxType.byte, isUnsigned: true),
        'Unsigned byte, 0 to 255',
      ),
      (
        prop<double>('p', 1, storedAs: ObjectBoxType.float),
        'Float, about 7 digits',
      ),
      (
        prop<Uint8List?>('p', null, storedAs: ObjectBoxType.byteVector),
        'Uint8List, 0 to 255',
      ),
      (
        prop<List<int>>('p', [], storedAs: ObjectBoxType.shortVector),
        'Short vector, -32768 to 32767',
      ),
      (
        prop<List<String>>('p', [], storedAs: ObjectBoxType.stringVector),
        'List of String',
      ),
      (prop<dynamic>('p', 1, storedAs: ObjectBoxType.flex), 'Flex, as JSON'),
      (
        prop<DateTime?>('p', null, storedAs: ObjectBoxType.date),
        'Date, local time',
      ),
      (
        prop<DateTime?>('p', null, storedAs: ObjectBoxType.dateNanoUtc),
        'DateNano, UTC',
      ),
    ]) {
      expect(property.typeLabel, label);
    }
  });

  test('conditions as text', () {
    String label(
      InspectableProperty property,
      InspectableOperation operation, [
      dynamic value,
    ]) =>
        InspectableCondition(
          property: property,
          operation: operation,
          value: value,
        ).label;

    final date = DateText.tryParse('2024-03-05', isUtc: false);
    final at = prop<DateTime>('at', DateTime(2024));
    expect(
      [
        label(prop<int>('n', 1), InspectableOperation.greaterThanOrEqual, 5),
        label(prop<String>('s', ''), InspectableOperation.equal, 'a b'),
        label(prop<bool>('b', true), InspectableOperation.notEqual, true),
        label(at, InspectableOperation.lessThan, date),
        label(prop<dynamic>('f', 1), InspectableOperation.contains, '"a":'),
        label(prop<String?>('s', ''), InspectableOperation.isNull, 'ignored'),
      ],
      [
        'n ≥ 5',
        's is "a b"',
        'b is not true',
        'at < 2024-03-05',
        'f contains "a":',
        's is null',
      ],
    );
  });
}
