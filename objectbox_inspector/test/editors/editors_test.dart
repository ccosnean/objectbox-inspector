import 'dart:typed_data';

import 'package:date_field/date_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/src/box/edit/buttons/nullable_button.dart';
import 'package:objectbox_inspector/src/box/edit/edit_property.dart';

import '../helpers.dart';

/// Pumps the editor for [type] and returns the list its changes are added to.
Future<List<dynamic>> pumpEditor(
  WidgetTester t,
  String type,
  dynamic initial,
) async {
  final changes = <dynamic>[];
  await t.pumpWidget(
    app(
      EditPropertyValue(
        type: type,
        initialValue: initial,
        onChanged: (v) => changes.add(v is List ? List.of(v) : v),
      ),
    ),
  );
  return changes;
}

void main() {
  final field = find.byType(TextFormField);

  group('String', () {
    testWidgets('edits and clears', (t) async {
      final changes = await pumpEditor(t, 'String', 'old');
      expect(find.text('old'), findsOneWidget);
      expect(find.byType(NullableButton), findsNothing);
      await t.enterText(field, 'new');
      await t.tap(find.byIcon(Icons.clear));
      expect(changes, ['new', '']);
    });

    testWidgets('can be set to null when nullable', (t) async {
      final changes = await pumpEditor(t, 'String?', 'old');
      await t.tap(find.byType(NullableButton));
      expect(changes, [null]);
    });
  });

  for (final (type, initial, typed, parsed) in <(String, num, String, num)>[
    ('int', 42, '7', 7),
    ('double', 4.5, '7.25', 7.25),
  ]) {
    group(type, () {
      testWidgets('edits', (t) async {
        final changes = await pumpEditor(t, type, initial);
        expect(find.text('$initial'), findsOneWidget);
        await t.enterText(field, typed);
        expect(changes, [parsed]);
        expect(find.byType(NullableButton), findsNothing);
      });

      testWidgets('shows a negative value and flips its sign', (t) async {
        final changes = await pumpEditor(t, type, -initial);
        expect(find.byIcon(Icons.remove), findsOneWidget);
        await t.tap(find.byIcon(Icons.remove));
        await t.pump();
        expect(find.byIcon(Icons.add), findsOneWidget);
        await t.tap(find.byIcon(Icons.add));
        expect(changes, [initial, -initial]);
      });

      testWidgets('rejects letters', (t) async {
        final changes = await pumpEditor(t, type, null);
        await t.enterText(field, 'abc');
        expect(changes, isEmpty);
      });

      testWidgets('can be set to null when nullable', (t) async {
        final changes = await pumpEditor(t, '$type?', initial);
        await t.tap(find.byType(NullableButton));
        expect(changes, [null]);
      });

      testWidgets('emptying a nullable field sets it to null', (t) async {
        final changes = await pumpEditor(t, '$type?', initial);
        await t.enterText(field, '');
        expect(changes, [null]);
      });
    });
  }

  group('bool', () {
    testWidgets('toggles', (t) async {
      final changes = await pumpEditor(t, 'bool', false);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(changes, [true]);
      expect(find.text('true'), findsOneWidget);
      expect(find.byType(NullableButton), findsNothing);
    });

    testWidgets('can be set to null when nullable', (t) async {
      final changes = await pumpEditor(t, 'bool?', true);
      await t.tap(find.byType(NullableButton));
      await t.pump();
      expect(changes, [null]);
      expect(find.text('null'), findsOneWidget);
    });
  });

  group('DateTime', () {
    Future<void> confirmPickers(WidgetTester t) async {
      await t.tap(find.byType(DateTimeFormField));
      await t.pumpAndSettle();
      await t.tap(find.text('15'));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
    }

    testWidgets('picks a date and time', (t) async {
      final changes = await pumpEditor(
        t,
        'DateTime',
        DateTime(2024, 3, 5, 10, 20),
      );
      await confirmPickers(t);
      expect(changes, [DateTime(2024, 3, 15, 10, 20)]);
    });

    testWidgets('KNOWN BUG: drops seconds and smaller', (t) async {
      final changes = await pumpEditor(
        t,
        'DateTime',
        DateTime(2024, 3, 5, 10, 20, 30, 456),
      );
      await confirmPickers(t);
      expect(changes, [DateTime(2024, 3, 15, 10, 20)]);
    });

    testWidgets('can be cleared only when nullable', (t) async {
      final date = DateTime(2024, 3, 5);
      await pumpEditor(t, 'DateTime', date);
      expect(find.byIcon(Icons.clear), findsNothing);
      await t.pumpWidget(const SizedBox());
      final changes = await pumpEditor(t, 'DateTime?', date);
      await t.tap(find.byIcon(Icons.clear));
      expect(changes, [null]);
    });
  });

  group('List<String>', () {
    testWidgets('adds and deletes items', (t) async {
      final changes = await pumpEditor(t, 'List<String>', ['a', 'b']);
      await t.enterText(field, 'c');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      await t.tap(find.byIcon(Icons.delete).first);
      await t.pump();
      expect(changes, [
        ['a', 'b', 'c'],
        ['b', 'c'],
      ]);
    });

    testWidgets('does not modify the original list', (t) async {
      final original = List<String>.unmodifiable(['a']);
      await pumpEditor(t, 'List<String>', original);
      await t.tap(find.byIcon(Icons.delete));
      expect(original, ['a']);
    });
  });

  for (final (type, initial, typed, added)
      in <(String, List<num>, String, num)>[
        ('List<int>', <int>[1, 2], '3', 3),
        ('List<double>', <double>[1.5, 2.5], '3.5', 3.5),
      ]) {
    group(type, () {
      testWidgets('adds and deletes items', (t) async {
        final changes = await pumpEditor(t, type, initial);
        await t.enterText(field, typed);
        await t.tap(find.byIcon(Icons.save));
        await t.pump();
        await t.tap(find.byIcon(Icons.delete).first);
        await t.pump();
        expect(changes, [
          [...initial, added],
          [initial[1], added],
        ]);
      });

      testWidgets('adds a negative item', (t) async {
        final changes = await pumpEditor(t, type, initial);
        await t.tap(find.byIcon(Icons.add));
        await t.enterText(field, typed);
        await t.tap(find.byIcon(Icons.save));
        expect(changes.last, [...initial, -added]);
      });
    });
  }

  for (final (type, initial) in <(String, List<Object>)>[
    ('List<String>?', <String>['a']),
    ('List<int>?', <int>[1]),
    ('List<double>?', <double>[1.5]),
  ]) {
    testWidgets('$type can be set to null', (t) async {
      final changes = await pumpEditor(t, type, initial);
      await t.tap(find.byType(NullableButton));
      await t.pump();
      expect(changes, [null]);
      expect(find.byType(Chip), findsNothing);
    });
  }

  for (final (type, initial, left) in <(String, List<Object>, List<Object>)>[
    ('List<String>', <String>['a', 'b', 'a'], ['a', 'b']),
    ('List<int>', <int>[7, 8, 7], [7, 8]),
    ('List<double>', <double>[7, 8, 7], [7.0, 8.0]),
  ]) {
    testWidgets('$type deletes the tapped one of two duplicates', (t) async {
      final changes = await pumpEditor(t, type, initial);
      await t.tap(find.byIcon(Icons.delete).last);
      expect(changes, [left]);
    });
  }

  group('no editor yet (see README limitations)', () {
    final lists = <String, List<num>>{
      'Int8List': Int8List(1),
      'Uint8List': Uint8List(1),
      'Int16List': Int16List(1),
      'Uint16List': Uint16List(1),
      'Int32List': Int32List(1),
      'Uint32List': Uint32List(1),
      'Int64List': Int64List(1),
      'Uint64List': Uint64List(1),
      'Float32List': Float32List(1),
      'Float64List': Float64List(1),
    };
    lists.forEach((type, value) {
      testWidgets(type, (t) async {
        await pumpEditor(t, type, value);
        expect(find.text('Unsupported type for editing $type'), findsOneWidget);
      });
    });
  });
}
