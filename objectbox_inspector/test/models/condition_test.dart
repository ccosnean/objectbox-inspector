import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_query.dart';

import '../helpers.dart';

typedef Op = InspectableOperation;

bool match<T>(T? stored, Op op, dynamic value) {
  final p = prop<T>('p', stored);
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
