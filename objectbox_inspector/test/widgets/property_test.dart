import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/tiles/property_row.dart';
import 'package:objectbox_inspector/src/box/tiles/property_value.dart';

import '../helpers.dart';

void main() {
  group('PropertyValue shows', () {
    final date = DateTime.utc(2024, 3, 5, 10, 20, 30, 456, 789);
    final cases = <(String, InspectableProperty, List<String>)>[
      ('null', prop<int?>('p', null), ['null']),
      ('String', prop<String>('p', 'hi'), ['"hi"']),
      ('int', prop<int>('p', -3), ['-3']),
      ('double', prop<double>('p', 2.5), ['2.5']),
      ('bool', prop<bool>('p', true), ['true']),
      ('DateTime', prop<DateTime>('p', date), ['$date']),
      ('an empty list', prop<List<int>>('p', []), ['[]']),
      ('List<String>', prop<List<String>>('p', ['a', 'b']), ['"a"', '"b"']),
      ('List<int>', prop<List<int>>('p', [1, 2]), ['1', '2']),
      ('List<double>', prop<List<double>>('p', [1.5]), ['1.5']),
      ('Int8List', prop('p', Int8List.fromList([-1])), ['-1']),
      ('Uint8List', prop('p', Uint8List.fromList([255])), ['255']),
      ('Int16List', prop('p', Int16List.fromList([-2])), ['-2']),
      ('Uint16List', prop('p', Uint16List.fromList([65535])), ['65535']),
      ('Int32List', prop('p', Int32List.fromList([-3])), ['-3']),
      (
        'Uint32List',
        prop('p', Uint32List.fromList([4294967295])),
        ['4294967295'],
      ),
      ('Int64List', prop('p', Int64List.fromList([-4])), ['-4']),
      ('Uint64List', prop('p', Uint64List.fromList([4])), ['4']),
      ('Float32List', prop('p', Float32List.fromList([0.5])), ['0.5']),
      ('Float64List', prop('p', Float64List.fromList([0.1])), ['0.1']),
      ('a flex map', prop<Map<String, dynamic>>('p', {'a': 1}), ['{a: 1}']),
    ];
    for (final (name, property, texts) in cases) {
      testWidgets(name, (t) async {
        await t.pumpWidget(app(PropertyValue(property: property)));
        for (final text in texts) {
          expect(find.text(text), findsOneWidget);
        }
      });
    }
  });

  group('PropertyRow', () {
    testWidgets('saves an edit and shows the new value', (t) async {
      final saved = <dynamic>[];
      final p = prop<String>('name', 'old', onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('"old"'));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.enterText(find.byType(TextFormField), 'new');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(saved, ['new']);
      expect(p.value, 'new');
      expect(find.text('"new"'), findsOneWidget);
    });

    testWidgets('cancel and dismiss save nothing', (t) async {
      final saved = <dynamic>[];
      final p = prop<String>('name', 'old', onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      for (final close in ['cancel', 'dismiss']) {
        await t.tap(find.text('"old"'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextFormField), 'new');
        if (close == 'cancel') {
          await t.tap(find.text('Cancel'));
        } else {
          await t.tapAt(const Offset(5, 5));
        }
        await t.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      }
      expect(saved, isEmpty);
      expect(find.text('"old"'), findsOneWidget);
    });

    testWidgets('does not save an invalid number', (t) async {
      final saved = <dynamic>[];
      final p = prop<int>('age', 42, onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('42'));
      await t.pumpAndSettle();
      for (final invalid in ['', '99999999999999999999']) {
        await t.enterText(find.byType(TextFormField), invalid);
        await t.tap(find.text('Save'));
        await t.pumpAndSettle();
        expect(find.text('Enter a valid number'), findsOneWidget);
        expect(saved, isEmpty);
      }
      await t.enterText(find.byType(TextFormField), '7');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(saved, [7]);
    });

    testWidgets('saves an emptied nullable number as null', (t) async {
      final saved = <dynamic>[];
      final p = prop<int?>('age', 42, onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('42'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), '');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(saved, [null]);
      expect(find.text('null'), findsOneWidget);
    });

    testWidgets('read-only properties cannot be edited', (t) async {
      await t.pumpWidget(app(PropertyRow(property: prop<int>('id', 1))));
      expect(find.byIcon(Icons.edit_off), findsOneWidget);
      await t.tap(find.text('1'));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('copies the value', (t) async {
      final copied = captureClipboard(t);
      await t.pumpWidget(app(PropertyRow(property: prop<int>('age', 7))));
      await t.tap(find.byIcon(Icons.content_copy));
      await t.pump();
      expect(copied, ['7']);
      expect(find.text('"age:7" -> Copied'), findsOneWidget);
    });
  });
}
