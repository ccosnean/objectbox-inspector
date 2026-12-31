import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';
import 'package:objectbox_inspector/src/models/property_kind.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_query.dart';

import '../helpers.dart';

typedef Op = InspectableOperation;

bool match<T>(
  T? stored,
  Op op,
  dynamic value, {
  ObjectBoxType? storedAs,
  bool isUnsigned = false,
}) {
  final p = prop<T>('p', stored, storedAs: storedAs, isUnsigned: isUnsigned);
  return InspectableCondition(
    property: p,
    operation: op,
    value: value,
  ).matches(entity(1, [p]));
}

void main() {
  group('InspectableCondition', () {
    test('equal / notEqual on every supported type', () {
      for (final (a, b) in [('a', 'b'), (1, 2), (1.5, 2.5), (true, false)]) {
        expect(match<Object>(a, Op.equal, a), isTrue, reason: '$a == $a');
        expect(match<Object>(a, Op.equal, b), isFalse, reason: '$a == $b');
        expect(match<Object>(a, Op.notEqual, a), isFalse);
        expect(match<Object>(a, Op.notEqual, b), isTrue);
      }
    });

    test('string operations are case sensitive', () {
      expect(match('Hello', Op.contains, 'ell'), isTrue);
      expect(match('Hello', Op.contains, 'ELL'), isFalse);
      expect(match('Hello', Op.startsWith, 'He'), isTrue);
      expect(match('Hello', Op.startsWith, 'lo'), isFalse);
      expect(match('Hello', Op.endsWith, 'lo'), isTrue);
      expect(match('Hello', Op.endsWith, 'He'), isFalse);
    });

    test('ordering operations at, below and above the boundary', () {
      for (final (below, at, above) in [(1, 2, 3), (1.5, 2.0, 2.5)]) {
        List<bool> run(Op op) => [
          for (final v in [below, at, above]) match<num>(v, op, at),
        ];
        expect(run(Op.greaterThan), [false, false, true]);
        expect(run(Op.greaterThanOrEqual), [false, true, true]);
        expect(run(Op.lessThan), [true, false, false]);
        expect(run(Op.lessThanOrEqual), [true, true, false]);
      }
    });

    test('isNull / isNotNull', () {
      expect(match<String?>(null, Op.isNull, null), isTrue);
      expect(match<String?>('a', Op.isNull, null), isFalse);
      expect(match<String?>(null, Op.isNotNull, null), isFalse);
      expect(match<String?>('a', Op.isNotNull, null), isTrue);
    });

    test('a condition without a value yet matches everything', () {
      for (final op in Op.values.where((o) => o.requiresValue)) {
        expect(match('a', op, null), isTrue, reason: op.name);
      }
    });

    test('a stored null differs from every value', () {
      for (final op in Op.values.where((o) => o.requiresValue)) {
        expect(match<int?>(null, op, 5), op == Op.notEqual, reason: op.name);
      }
    });

    test('dates match with the precision that was entered', () {
      final date = DateTime(2024, 3, 5, 10, 20, 30, 456);
      List<bool> run(String text) => [
        for (final op in [Op.equal, Op.greaterThan, Op.lessThanOrEqual])
          match<DateTime>(date, op, DateText.tryParse(text, isUtc: false)),
      ];
      for (final same in [
        '2024-03-05',
        '2024-03-05 10:20',
        '2024-03-05 10:20:30',
        '2024-03-05 10:20:30.4',
        '2024-03-05 10:20:30.456',
      ]) {
        expect(run(same), [true, false, true], reason: same);
      }
      for (final earlier in ['2024-03-04', '2024-03-05 10:19']) {
        expect(run(earlier), [false, true, false], reason: earlier);
      }
      for (final later in ['2024-03-06', '2024-03-05 10:20:30.457']) {
        expect(run(later), [false, false, true], reason: later);
      }
    });

    test('contains finds an item of a list, not a part of one', () {
      expect(match<List<int>>([12, 3], Op.contains, BigInt.from(3)), isTrue);
      expect(match<List<int>>([12, 3], Op.contains, BigInt.from(1)), isFalse);
      expect(match<List<String>>(['ab'], Op.contains, 'ab'), isTrue);
      expect(match<List<String>>(['ab'], Op.contains, 'a'), isFalse);
      final floats = Float32List.fromList([0.1]);
      expect(match<Float32List>(floats, Op.contains, 0.1), isTrue);
      expect(match<List<int>?>(null, Op.contains, BigInt.one), isFalse);
    });

    test('contains finds text in the JSON of a flex value', () {
      final flex = {
        'a': [1, 'two'],
      };
      bool contains(String text) =>
          match<Map<String, dynamic>>(flex, Op.contains, text);
      expect(contains('"a":[1'), isTrue);
      expect(contains('two'), isTrue);
      expect(contains('three'), isFalse);
    });

    test('unsigned numbers are compared as they are shown', () {
      bool run(ObjectBoxType type, int stored, Op op, BigInt value) =>
          match<int>(stored, op, value, storedAs: type, isUnsigned: true);
      final max = BigInt.parse('18446744073709551615');
      expect(run(ObjectBoxType.byte, -56, Op.equal, BigInt.from(200)), isTrue);
      expect(
        run(ObjectBoxType.byte, -56, Op.greaterThan, BigInt.from(100)),
        isTrue,
      );
      expect(run(ObjectBoxType.long, -1, Op.equal, max), isTrue);
      expect(run(ObjectBoxType.long, 1, Op.lessThan, max), isTrue);
    });

    test('a float equals the number that was stored', () {
      final stored = Float32List.fromList([0.1])[0];
      expect(match<double>(stored, Op.equal, 0.1), isFalse);
      expect(
        match<double>(stored, Op.equal, 0.1, storedAs: ObjectBoxType.float),
        isTrue,
      );
    });

    test('NaN has no order, and -0.0 equals 0.0', () {
      for (final op in Op.values.where((o) => o.requiresValue)) {
        if (!op.supportedTypes.contains(PropertyKind.double)) continue;
        if (op == Op.contains) continue;
        expect(match(double.nan, op, 1.0), op == Op.notEqual, reason: op.name);
      }
      expect(match(-0.0, Op.equal, 0.0), isTrue);
    });

    test('compares by property, operation and value', () {
      final p = prop<int>('p', 1);
      InspectableCondition c(Op op, int v) =>
          InspectableCondition(property: p, operation: op, value: v);
      expect(c(Op.equal, 1), c(Op.equal, 1));
      expect(c(Op.equal, 1).hashCode, c(Op.equal, 1).hashCode);
      expect(c(Op.equal, 1), isNot(c(Op.equal, 2)));
      expect(c(Op.equal, 1), isNot(c(Op.lessThan, 1)));
    });
  });

  group('InspectableQuery', () {
    final entities = [
      for (var i = 1; i <= 5; i++) entity(i, [prop<String>('name', 'n$i')]),
    ];
    InspectableCondition idIs(Op op, int v) => InspectableCondition(
      property: entities.first.properties.first,
      operation: op,
      value: v,
    );
    List<int> run(List<InspectableCondition> c) =>
        InspectableQuery(
          conditions: c,
        ).execute(entities).map((e) => e.id).toList();

    test('without conditions returns everything in order', () {
      expect(run([]), [1, 2, 3, 4, 5]);
    });

    test('joins conditions with AND', () {
      expect(run([idIs(Op.greaterThan, 1), idIs(Op.lessThan, 4)]), [2, 3]);
      expect(run([idIs(Op.greaterThan, 4), idIs(Op.lessThan, 2)]), isEmpty);
    });
  });
}
