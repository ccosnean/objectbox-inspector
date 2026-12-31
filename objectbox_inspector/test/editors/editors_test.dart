import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/buttons/nullable_button.dart';
import 'package:objectbox_inspector/src/box/edit/edit_property.dart';

import '../helpers.dart';

/// Pumps the editor for [property] and returns the list its changes are added
/// to. The limits of the types and what is stored for them are tested with a
/// real store in the example.
Future<List<dynamic>> pumpEditor(
  WidgetTester t,
  InspectableProperty property,
) async {
  final changes = <dynamic>[];
  await t.pumpWidget(
    app(
      SingleChildScrollView(
        child: EditPropertyValue(
          key: UniqueKey(),
          property: property,
          initialValue: property.value,
          onChanged: changes.add,
        ),
      ),
    ),
  );
  return changes;
}

void main() {
  final field = find.byType(TextFormField);
  String text(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText)).controller.text;

  group('String', () {
    testWidgets('edits and clears', (t) async {
      final changes = await pumpEditor(t, prop<String>('p', 'old'));
      expect(find.text('old'), findsOneWidget);
      expect(find.byType(NullableButton), findsNothing);
      await t.enterText(field, 'new');
      await t.tap(find.byIcon(Icons.clear));
      expect(changes, ['new', '']);
    });

    testWidgets('can be set to null when nullable', (t) async {
      final changes = await pumpEditor(t, prop<String?>('p', 'old'));
      expect(find.text('null'), findsNothing);
      await t.tap(find.byType(NullableButton));
      await t.pump();
      expect(changes, [null]);
      expect(find.text('null'), findsOneWidget);
    });
  });

  group('numbers', () {
    for (final (property, nullable, typed, parsed)
        in <(InspectableProperty, InspectableProperty, String, num)>[
          (prop<int>('p', 42), prop<int?>('p', 42), '7', 7),
          (prop<double>('p', 4.5), prop<double?>('p', 4.5), '7.25', 7.25),
        ]) {
      testWidgets('${property.type}: edits', (t) async {
        final changes = await pumpEditor(t, property);
        expect(text(t), '${property.value}');
        await t.enterText(field, typed);
        await t.enterText(field, '-$typed');
        expect(changes, [parsed, -parsed]);
        expect(changes.first.runtimeType, property.value.runtimeType);
        expect(find.byType(NullableButton), findsNothing);
      });

      testWidgets('${property.type}: changes the sign', (t) async {
        final changes = await pumpEditor(t, property);
        await t.tap(find.byTooltip('Change sign'));
        expect(text(t), '-${property.value}');
        await t.tap(find.byTooltip('Change sign'));
        expect(text(t), '${property.value}');
        expect(changes, [-property.value, property.value]);
      });

      testWidgets('${property.type}: rejects letters', (t) async {
        final changes = await pumpEditor(t, property);
        await t.enterText(field, 'abc');
        expect(text(t), '${property.value}');
        expect(changes, isEmpty);
      });

      testWidgets('${nullable.type}: can be null', (t) async {
        final changes = await pumpEditor(t, nullable);
        await t.tap(find.byType(NullableButton));
        await t.enterText(field, typed);
        await t.enterText(field, '');
        expect(changes, [null, parsed, null]);
      });
    }

    testWidgets('unsigned: no sign, and a limit', (t) async {
      final changes = await pumpEditor(
        t,
        prop<int>('p', -56, storedAs: ObjectBoxType.byte, isUnsigned: true),
      );
      expect(text(t), '200');
      expect(find.text('0 to 255'), findsOneWidget);
      expect(find.byTooltip('Change sign'), findsNothing);
      await t.enterText(field, '-1');
      await t.enterText(field, '256');
      expect(changes, isEmpty);
    });

    testWidgets('double: accepts a comma and an exponent', (t) async {
      final changes = await pumpEditor(t, prop<double>('p', 0));
      await t.enterText(field, '1,5');
      await t.enterText(field, '1e-7');
      expect(changes, [1.5, 1e-7]);
    });

    for (final value in [double.nan, double.infinity, -double.infinity]) {
      testWidgets('double: shows $value and allows to replace it', (t) async {
        final changes = await pumpEditor(t, prop<double>('p', value));
        expect(text(t), '$value');
        await t.enterText(field, '1');
        expect(changes, [1.0]);
      });
    }

    testWidgets('float: shows no rounding error', (t) async {
      final stored = Float32List.fromList([0.1])[0];
      await pumpEditor(t, prop<double>('p', stored));
      expect(text(t), '0.10000000149011612');
      await pumpEditor(
        t,
        prop<double>('p', stored, storedAs: ObjectBoxType.float),
      );
      expect(text(t), '0.1');
    });
  });

  group('bool', () {
    testWidgets('toggles', (t) async {
      final changes = await pumpEditor(t, prop<bool>('p', false));
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(changes, [true]);
      expect(find.text('true'), findsOneWidget);
      expect(find.byType(NullableButton), findsNothing);
    });

    testWidgets('can be set to null when nullable', (t) async {
      final changes = await pumpEditor(t, prop<bool?>('p', true));
      await t.tap(find.byType(NullableButton));
      await t.pump();
      expect(changes, [null]);
      expect(find.text('null'), findsOneWidget);
    });
  });

  group('DateTime', () {
    Future<void> pickDay(WidgetTester t, String day) async {
      await t.tap(find.byTooltip('Pick a date and time'));
      await t.pumpAndSettle();
      await t.tap(find.text(day));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
    }

    testWidgets('picking keeps the seconds and smaller', (t) async {
      final date = DateTime(2024, 3, 5, 10, 20, 30, 456, 789);
      final changes = await pumpEditor(
        t,
        prop<DateTime>('p', date, storedAs: ObjectBoxType.dateNano),
      );
      expect(text(t), '2024-03-05 10:20:30.456789');
      expect(find.text('Local time'), findsOneWidget);
      await pickDay(t, '15');
      await t.tap(find.text('PM'));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(changes, [DateTime(2024, 3, 15, 22, 20, 30, 456, 789)]);
      expect(text(t), '2024-03-15 22:20:30.456789');
    });

    testWidgets('cancelling the time only changes the day', (t) async {
      final date = DateTime(2024, 3, 5, 10, 20, 30);
      final changes = await pumpEditor(t, prop<DateTime>('p', date));
      await pickDay(t, '15');
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(changes, [DateTime(2024, 3, 15, 10, 20, 30)]);
    });

    testWidgets('cancelling the day changes nothing', (t) async {
      final changes = await pumpEditor(
        t,
        prop<DateTime>('p', DateTime(2024, 3, 5)),
      );
      await t.tap(find.byTooltip('Pick a date and time'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('picks a date when there is none', (t) async {
      final changes = await pumpEditor(t, prop<DateTime?>('p', null));
      await pickDay(t, '15');
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect((changes.single as DateTime).day, 15);
    });

    testWidgets('stays in UTC', (t) async {
      final changes = await pumpEditor(
        t,
        prop<DateTime>(
          'p',
          DateTime.utc(2024, 3, 5),
          storedAs: ObjectBoxType.dateUtc,
        ),
      );
      expect(find.text('UTC'), findsOneWidget);
      await t.enterText(field, '2024-03-06');
      expect(changes, [DateTime.utc(2024, 3, 6)]);
    });

    testWidgets('can be cleared only when nullable', (t) async {
      final date = DateTime(2024, 3, 5);
      var changes = await pumpEditor(t, prop<DateTime>('p', date));
      expect(find.byType(NullableButton), findsNothing);
      await t.enterText(field, '');
      expect(changes, isEmpty);
      changes = await pumpEditor(t, prop<DateTime?>('p', date));
      await t.tap(find.byType(NullableButton));
      expect(changes, [null]);
    });
  });

  group('lists', () {
    Future<void> add(WidgetTester t, String item) async {
      await t.enterText(field, item);
      await t.tap(find.byTooltip('Add item'));
      await t.pump();
    }

    // Every type gets the list class that its field requires.
    for (final (property, item) in <(InspectableProperty, String)>[
      (prop<List<String>>('p', ['a', 'b']), 'c'),
      (prop<List<int>>('p', [1, 2]), '3'),
      (prop<List<double>>('p', [1, 2]), '3'),
      (prop<Int8List>('p', Int8List(2)), '3'),
      (prop<Uint8List>('p', Uint8List(2)), '3'),
      (prop<Int16List>('p', Int16List(2)), '3'),
      (prop<Uint16List>('p', Uint16List(2)), '3'),
      (prop<Int32List>('p', Int32List(2)), '3'),
      (prop<Uint32List>('p', Uint32List(2)), '3'),
      (prop<Int64List>('p', Int64List(2)), '3'),
      (prop<Uint64List>('p', Uint64List(2)), '3'),
      (prop<Float32List>('p', Float32List(2)), '3'),
      (prop<Float64List>('p', Float64List(2)), '3'),
    ]) {
      testWidgets('${property.type}: adds and deletes', (t) async {
        final original = List.of(property.value as List);
        final changes = await pumpEditor(t, property);
        await add(t, item);
        await t.tap(find.byIcon(Icons.delete).first);
        await t.pump();
        final added = item == 'c' ? 'c' : num.parse(item);
        expect(changes, [
          [...original, added],
          [original[1], added],
        ]);
        expect(changes.first.runtimeType, property.value.runtimeType);
        expect(property.value, original, reason: 'the entity is not changed');
      });
    }

    testWidgets('changes an item in its place', (t) async {
      final changes = await pumpEditor(t, prop<List<int>>('p', [1, 2, 3]));
      await t.tap(find.text('2'));
      await t.pump();
      expect(text(t), '2');
      await t.enterText(field, '20');
      await t.tap(find.byTooltip('Change item'));
      await t.pump();
      expect(changes, [
        [1, 20, 3],
      ]);
      expect(text(t), '');
      expect(find.byTooltip('Add item'), findsOneWidget);
    });

    testWidgets('tapping an item again cancels changing it', (t) async {
      final changes = await pumpEditor(t, prop<List<int>>('p', [1, 2]));
      await t.tap(find.byType(InputChip).first);
      await t.pump();
      await t.tap(find.byType(InputChip).first);
      await t.pump();
      expect(text(t), '');
      await add(t, '3');
      expect(changes, [
        [1, 2, 3],
      ]);
    });

    testWidgets('deletes the tapped one of two duplicates', (t) async {
      final changes = await pumpEditor(
        t,
        prop<List<String>>('p', ['a', 'b', 'a']),
      );
      await t.tap(find.byIcon(Icons.delete).last);
      expect(changes, [
        ['a', 'b'],
      ]);
    });

    testWidgets('can be null, empty or filled', (t) async {
      final changes = await pumpEditor(t, prop<List<int>?>('p', [1]));
      await t.tap(find.byType(NullableButton));
      await t.pump();
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('null'), findsOneWidget);
      await add(t, '5');
      await t.tap(find.byIcon(Icons.delete).last);
      await t.pump();
      expect(find.text('0 items'), findsOneWidget);
      expect(changes, [
        null,
        [5],
        <int>[],
      ]);
    });

    testWidgets('shows a large vector in parts', (t) async {
      final changes = await pumpEditor(
        t,
        prop<Float32List>('p', Float32List(1536)),
      );
      expect(find.text('1536 items'), findsOneWidget);
      expect(find.byType(InputChip), findsNWidgets(50));
      await t.ensureVisible(find.text('1486 more'));
      await t.tap(find.text('1486 more'));
      await t.pump();
      expect(find.byType(InputChip), findsNWidgets(250));
      await add(t, '1');
      expect(changes.single, hasLength(1537));
    });
  });

  group('flex', () {
    testWidgets('edits as indented JSON', (t) async {
      final changes = await pumpEditor(
        t,
        prop<Map<String, dynamic>>('p', {'a': 1}),
      );
      expect(text(t), '{\n  "a": 1\n}');
      await t.enterText(field, '{"a": ');
      expect(changes, isEmpty);
      await t.enterText(field, '{"a": 2}');
      expect(changes, [
        {'a': 2},
      ]);
    });

    // A wrong type would fail when it is assigned to the field.
    for (final (property, json, matcher, invalid)
        in <(InspectableProperty, String, Matcher, String)>[
          (
            prop<Map<String, Object?>>('p', {}),
            '{"a": null}',
            isA<Map<String, Object?>>(),
            'null',
          ),
          (
            prop<Map<String, Object>>('p', {}),
            '{"a": 1}',
            isA<Map<String, Object>>(),
            '{"a": null}',
          ),
          (prop<List<Object>>('p', []), '[1]', isA<List<Object>>(), '[null]'),
          (prop<List<Object?>>('p', []), '[null]', isA<List<Object?>>(), '1'),
          (
            prop<List<Map<String, dynamic>>>('p', []),
            '[{"a": 1}]',
            isA<List<Map<String, dynamic>>>(),
            '[1]',
          ),
          (
            prop<List<Map<String, Object>>>('p', []),
            '[{"a": 1}]',
            isA<List<Map<String, Object>>>(),
            '[{"a": null}]',
          ),
        ]) {
      testWidgets('returns a ${property.type}', (t) async {
        final changes = await pumpEditor(t, property);
        await t.enterText(field, invalid);
        expect(changes, isEmpty);
        await t.enterText(field, json);
        expect(changes.single, matcher);
      });
    }

    testWidgets('does not edit what JSON cannot express', (t) async {
      await pumpEditor(t, prop<dynamic>('p', double.nan));
      expect(field, findsNothing);
      expect(find.textContaining('cannot be edited'), findsOneWidget);
    });

    testWidgets('keeps straight quotes', (t) async {
      await pumpEditor(t, prop<dynamic>('p', 1));
      final input = t.widget<TextField>(find.byType(TextField));
      expect(input.smartQuotesType, SmartQuotesType.disabled);
      expect(input.autocorrect, isFalse);
    });
  });
}
