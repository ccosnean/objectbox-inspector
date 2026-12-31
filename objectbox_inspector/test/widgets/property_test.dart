import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/edit_property.dart';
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
      ('List<String>', prop<List<String>>('p', ['a', 'b']), ['"a", "b"']),
      ('List<int>', prop<List<int>>('p', [1, 2]), ['1, 2']),
      ('List<double>', prop<List<double>>('p', [1.5]), ['1.5']),
      ('Int8List', prop<Int8List>('p', Int8List.fromList([-1])), ['-1']),
      ('Uint8List', prop<Uint8List>('p', Uint8List.fromList([255])), ['255']),
      ('Int16List', prop<Int16List>('p', Int16List.fromList([-2])), ['-2']),
      (
        'Uint16List',
        prop<Uint16List>('p', Uint16List.fromList([65535])),
        ['65535'],
      ),
      ('Int32List', prop<Int32List>('p', Int32List.fromList([-3])), ['-3']),
      (
        'Uint32List',
        prop<Uint32List>('p', Uint32List.fromList([4294967295])),
        ['4294967295'],
      ),
      ('Int64List', prop<Int64List>('p', Int64List.fromList([-4])), ['-4']),
      ('Uint64List', prop<Uint64List>('p', Uint64List.fromList([4])), ['4']),
      (
        'Float32List',
        prop<Float32List>('p', Float32List.fromList([0.5])),
        ['0.5'],
      ),
      (
        'Float64List',
        prop<Float64List>('p', Float64List.fromList([0.1])),
        ['0.1'],
      ),
      ('a flex map', prop<Map<String, dynamic>>('p', {'a': 1}), ['{"a":1}']),
      ('a flex list', prop<List<dynamic>>('p', [1, 'a']), ['[1,"a"]']),
      ('a flex String', prop<dynamic>('p', 'a'), ['"a"']),
      ('a flex NaN', prop<dynamic>('p', double.nan), ['NaN']),
      (
        'an unsigned int',
        prop<int>('p', -56, storedAs: ObjectBoxType.byte, isUnsigned: true),
        ['200'],
      ),
      (
        'the largest Uint64List item',
        prop<Uint64List>('p', Uint64List.fromList([-1])),
        ['18446744073709551615'],
      ),
      (
        'a rounded Float32List item',
        prop<Float32List>('p', Float32List.fromList([0.1])),
        ['0.1'],
      ),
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

  group('a row has one line for', () {
    for (final (name, property, note) in [
      ('a vector', prop<Float32List>('p', Float32List(1536)), '1536'),
      ('a long text', prop<String>('p', 'word ' * 100000), null),
      ('a text with lines', prop<String>('p', 'a\nb\nc'), null),
      ('a large flex value', prop<dynamic>('p', List.filled(9999, 'a')), null),
    ]) {
      testWidgets(name, (t) async {
        final editable = prop(property.name, property.value, onChanged: (_) {});
        await t.pumpWidget(app(PropertyRow(property: editable)));
        expect(t.getSize(find.byType(PropertyRow)).height, 44);
        if (note != null) expect(find.text(note), findsOneWidget);
      });
    }
  });

  testWidgets('numbers and dates are never cut off', (t) async {
    setSize(t, 320, 480);
    for (final property in [
      prop<int>('p', -1, storedAs: ObjectBoxType.long, isUnsigned: true),
      prop<DateTime>('p', DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999)),
      prop<double>('p', -double.minPositive),
    ]) {
      await t.pumpWidget(app(PropertyRow(property: property)));
      final paragraph = t.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(PropertyValue),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: property.type);
    }
  });

  testWidgets('copies lists and flex values as they are shown', (t) async {
    final copied = captureClipboard(t);
    for (final property in [
      prop<Uint64List>('p', Uint64List.fromList([1, -1])),
      prop<dynamic>('p', {'a': 'b'}),
    ]) {
      await t.pumpWidget(app(PropertyRow(property: property)));
      await t.longPress(find.byType(PropertyRow));
      await t.pump();
    }
    expect(copied, ['[1, 18446744073709551615]', '{"a":"b"}']);
  });

  group('PropertyRow', () {
    testWidgets('saves an edit and shows the new value', (t) async {
      final saved = <dynamic>[];
      final p = prop<String>('name', 'old', onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('"old"'));
      await t.pumpAndSettle();
      expect(find.byType(EditPropertySheet), findsOneWidget);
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
        expect(find.byType(EditPropertySheet), findsNothing);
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
      for (final (invalid, error) in [
        ('', 'Enter a valid number'),
        ('99999999999999999999', 'Enter a number from'),
      ]) {
        await t.enterText(find.byType(TextFormField), invalid);
        await t.tap(find.text('Save'));
        await t.pumpAndSettle();
        expect(find.textContaining(error), findsOneWidget);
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

    testWidgets('saving includes a list item that was not added', (t) async {
      final saved = <dynamic>[];
      final p = prop<List<int>>('ages', [1], onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('1'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), '-');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('Enter a valid number'), findsOneWidget);
      await t.enterText(find.byType(TextFormField), '2');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(saved, [
        [1, 2],
      ]);
    });

    testWidgets('a long list can be edited on a small screen', (t) async {
      setSize(t, 320, 480);
      final p = prop<Float32List>('v', Float32List(1536), onChanged: (_) {});
      await t.pumpWidget(
        app(SingleChildScrollView(child: PropertyRow(property: p))),
      );
      await t.tap(find.text('v'));
      await t.pumpAndSettle();
      expect(find.text('1486 more'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('a date with microseconds is not cut off', (t) async {
      setSize(t, 412, 892);
      final p = prop(
        'at',
        DateTime(2024, 12, 31, 23, 59, 59, 999, 999),
        onChanged: (_) {},
      );
      await t.pumpWidget(app(PropertyRow(property: p)));
      await t.tap(find.text('at'));
      await t.pumpAndSettle();
      final input = t.renderObject<RenderEditable>(
        find.byElementPredicate((e) => e.renderObject is RenderEditable).last,
      );
      expect(input.maxScrollExtent, 0);
    });

    testWidgets('read-only properties can be read in full', (t) async {
      final long = 'word ' * 200;
      final copied = captureClipboard(t);
      await t.pumpWidget(app(PropertyRow(property: prop<String>('p', long))));
      expect(find.text('read only'), findsOneWidget);
      await t.tap(find.text('p'));
      await t.pumpAndSettle();
      expect(find.text('String, read only'), findsOneWidget);
      expect(find.text(long), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Save'), findsNothing);
      expect(find.text('Set to null'), findsNothing);
      await t.tap(find.text('Copy'));
      await t.pump();
      expect(copied, [long]);
      expect(find.text('Copied'), findsOneWidget);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(find.byType(EditPropertySheet), findsNothing);
    });

    testWidgets('only nullable values can be set to null', (t) async {
      for (final (property, canBeNull) in [
        (prop<String?>('p', 'a', onChanged: (_) {}), true),
        (prop<List<int>?>('p', [1], onChanged: (_) {}), true),
        (prop<dynamic>('p', {'a': 1}, onChanged: (_) {}), true),
        (prop<String?>('p', null, onChanged: (_) {}), false),
        (prop<String>('p', 'a', onChanged: (_) {}), false),
      ]) {
        await t.pumpWidget(
          app(PropertyRow(key: UniqueKey(), property: property)),
        );
        await t.tap(find.text('p'));
        await t.pumpAndSettle();
        expect(
          find.text('Set to null'),
          canBeNull ? findsOneWidget : findsNothing,
        );
        await t.tap(find.text(canBeNull ? 'Set to null' : 'Cancel'));
        await t.pumpAndSettle();
        expect(find.byType(EditPropertySheet), findsNothing);
        if (canBeNull) expect(property.value, isNull);
      }
    });

    testWidgets('picking a bool saves it', (t) async {
      final saved = <dynamic>[];
      final p = prop<bool?>('on', true, onChanged: saved.add);
      await t.pumpWidget(app(PropertyRow(property: p)));
      for (final next in ['false', 'null', 'true']) {
        await t.tap(find.text('on'));
        await t.pumpAndSettle();
        expect(find.text('Save'), findsNothing);
        await t.tap(find.text(next).last);
        await t.pumpAndSettle();
        expect(find.byType(EditPropertySheet), findsNothing);
      }
      expect(saved, [false, null, true]);
    });

    testWidgets('the keyboard does not cover the editor', (t) async {
      setSize(t, 320, 568);
      t.view.viewInsets = const FakeViewPadding(bottom: 260);
      for (final property in [
        prop<Uint8List?>('p', Uint8List(256), onChanged: (_) {}),
        prop<dynamic>('p', List.filled(50, 'a'), onChanged: (_) {}),
        prop<String?>('p', 'word ' * 200, onChanged: (_) {}),
      ]) {
        await t.pumpWidget(
          app(PropertyRow(key: UniqueKey(), property: property)),
        );
        await t.tap(find.text('p'));
        await t.pumpAndSettle();
        expect(t.getRect(find.text('Save')).bottom, lessThan(568 - 260));
        expect(t.getRect(find.text('p').last).top, greaterThanOrEqualTo(0));
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
      }
    });

    testWidgets('a right click copies on a computer', (t) async {
      final copied = captureClipboard(t);
      await t.pumpWidget(app(PropertyRow(property: prop<int>('age', 7))));
      await t.tap(find.text('7'), buttons: kSecondaryButton);
      await t.pump();
      expect(copied, ['7']);
    });

    testWidgets('copies the value', (t) async {
      final copied = captureClipboard(t);
      await t.pumpWidget(app(PropertyRow(property: prop<int>('age', 7))));
      await t.longPress(find.byType(PropertyRow));
      await t.pump();
      expect(copied, ['7']);
      expect(find.text('Copied age: 7'), findsOneWidget);
    });
  });
}
