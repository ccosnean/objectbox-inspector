// Edits every type that ObjectBox supports in the inspector, and checks what a
// real store then contains.
// Needs the native library: run tool/fetch_objectbox_lib.sh once.
import 'package:example/models/all_types.dart';
import 'package:example/objectbox.g.dart';
import 'package:example/objectbox.inspector.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/edit_property.dart';
import 'package:objectbox_inspector/src/box/tiles/property_row.dart';

void main() {
  late Store store;
  var storeCount = 0;

  setUp(() {
    store = Store(
      getObjectBoxModel(),
      directory: 'memory:all-types-test-${storeCount++}',
    );
  });
  tearDown(() => store.close());

  InspectableProperty read(String name) => getInspectableBoxes(store)
      .singleWhere((b) => b.boxName == 'AllTypes')
      .entityGetter()
      .single
      .properties
      .singleWhere((p) => p.name == name);

  Future<void> openEditor(WidgetTester t, String name) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PropertyRow(key: UniqueKey(), property: read(name)),
          ),
        ),
      ),
    );
    await t.tap(find.text(name));
    await t.pumpAndSettle();
  }

  Future<void> save(WidgetTester t) async {
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
  }

  /// Everything in the editor except for the text fields around it.
  Finder inRow(String text) =>
      find.descendant(of: find.byType(PropertyRow), matching: find.text(text));

  // The texts to enter, the values that are read back, and invalid texts.
  final numbers = <String, (List<String>, List<num>, List<String>)>{
    'byte': (['-128', '127'], [-128, 127], ['-129', '128']),
    'unsignedByte': (['0', '255'], [0, -1], ['256']),
    'short': (['-32768', '32767'], [-32768, 32767], ['-32769', '32768']),
    'unsignedShort': (['0', '65535'], [0, -1], ['65536']),
    'char': (['0', '65535'], [0, 65535], ['65536']),
    'integer': (
      ['-2147483648', '2147483647'],
      [-2147483648, 2147483647],
      ['-2147483649', '2147483648'],
    ),
    'unsignedInteger': (['0', '4294967295'], [0, -1], ['4294967296']),
    'long': (
      ['-9223372036854775808', '9223372036854775807'],
      [-9223372036854775808, 9223372036854775807],
      ['-9223372036854775809', '9223372036854775808'],
    ),
    'unsignedLong': (
      ['0', '18446744073709551615'],
      [0, -1],
      ['18446744073709551616'],
    ),
    'float': (
      ['-0.1', '16777216.0'],
      [-0.10000000149011612, 16777216],
      ['1e39'],
    ),
    'doubleValue': (['-0.1', '1e+300'], [-0.1, 1e300], ['-', '1e']),
  };
  numbers.forEach((name, expected) {
    testWidgets('$name keeps its limits', (t) async {
      final (texts, values, invalid) = expected;
      store.box<AllTypes>().put(AllTypes(name: 'a'));
      for (final (i, text) in texts.indexed) {
        await openEditor(t, name);
        await t.enterText(find.byType(TextFormField), text);
        await save(t);
        expect(inRow(text), findsOneWidget);
        expect(read(name).value, values[i]);
        // Shown the same after reading it from the store.
        await openEditor(t, name);
        expect(find.widgetWithText(TextFormField, text), findsOneWidget);
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
      }
      for (final text in invalid) {
        await openEditor(t, name);
        await t.enterText(find.byType(TextFormField), text);
        await save(t);
        expect(find.byType(EditPropertySheet), findsOneWidget, reason: text);
        expect(read(name).value, values.last);
        await t.pumpWidget(const SizedBox());
      }
    });
  });

  // The items to add, and the list that is read back.
  final lists = <String, (List<String>, List<Object>, String?)>{
    'strings': (['ä "q"', ''], ['ä "q"', ''], null),
    'longs': (['-1', '2'], [-1, 2], '9223372036854775808'),
    'doubles': (['-0.1', '2'], [-0.1, 2.0], '-'),
    'bytes': (['-128', '127'], [-128, 127], '128'),
    'chars': (['0', '65535'], [0, 65535], '65536'),
    'shorts': (['-32768', '32767'], [-32768, 32767], '32768'),
    'integers': (['-2147483648', '1'], [-2147483648, 1], '2147483648'),
    'floats': (['0.5', '-0.25'], [0.5, -0.25], '1e39'),
    'int8List': (['-128', '127'], [-128, 127], '128'),
    'uint8List': (['0', '255'], [0, 255], '256'),
    'int16List': (['-32768', '32767'], [-32768, 32767], '-32769'),
    'uint16List': (['0', '65535'], [0, 65535], '65536'),
    'int32List': (['-2147483648', '1'], [-2147483648, 1], '-2147483649'),
    'uint32List': (['0', '4294967295'], [0, 4294967295], '4294967296'),
    'int64List': (['-1', '2'], [-1, 2], '9223372036854775808'),
    'uint64List': (
      ['0', '18446744073709551615'],
      [0, -1],
      '18446744073709551616',
    ),
    'float32List': (['0.5', '-0.25'], [0.5, -0.25], '1e39'),
    'float64List': (['0.1', '-2'], [0.1, -2.0], '-'),
  };
  lists.forEach((name, expected) {
    testWidgets('$name adds, changes and deletes items', (t) async {
      final (texts, values, invalid) = expected;
      final field = find.byType(TextFormField);
      store.box<AllTypes>().put(AllTypes(name: 'a'));

      await openEditor(t, name);
      for (final text in texts) {
        await t.enterText(field, text);
        await t.tap(find.text('Add'));
        await t.pump();
      }
      if (invalid != null) {
        await t.enterText(field, invalid);
        await t.tap(find.text('Add'));
        await save(t);
        expect(find.byType(EditPropertySheet), findsOneWidget);
        await t.enterText(field, '');
      }
      await save(t);
      expect(read(name).value, values);

      // Replace the first item by the second one, without confirming it.
      await openEditor(t, name);
      await t.tap(find.byType(ChoiceChip).first);
      await t.pump();
      await t.enterText(field, texts.last.isEmpty ? 'x' : texts.last);
      await save(t);
      final replaced = [texts.last.isEmpty ? 'x' : values.last, values.last];
      expect(read(name).value, replaced);

      await openEditor(t, name);
      await t.tap(find.byType(ChoiceChip).last);
      await t.pump();
      await t.tap(find.byTooltip('Delete item'));
      await t.pump();
      await save(t);
      expect(read(name).value, replaced.take(1));
    });
  });

  for (final (name, isUtc, isNano) in [
    ('date', false, false),
    ('dateNano', false, true),
    ('dateUtc', true, false),
    ('dateNanoUtc', true, true),
  ]) {
    testWidgets('$name keeps its precision and time zone', (t) async {
      final field = find.byType(TextFormField);
      store.box<AllTypes>().put(AllTypes(name: 'a'));

      await openEditor(t, name);
      await t.enterText(field, '2024-02-29 23:59:58.123');
      await save(t);
      final date = isUtc
          ? DateTime.utc(2024, 2, 29, 23, 59, 58, 123)
          : DateTime(2024, 2, 29, 23, 59, 58, 123);
      expect(read(name).value, date);

      await openEditor(t, name);
      await t.enterText(field, '2024-02-29 23:59:58.123456');
      await save(t);
      expect(
        read(name).value,
        isNano ? date.add(const Duration(microseconds: 456)) : date,
      );
      await t.pumpWidget(const SizedBox());

      for (final invalid in ['2023-02-29', '2024-01-01 24:00', 'x', '-']) {
        await openEditor(t, name);
        await t.enterText(field, invalid);
        await save(t);
        expect(find.byType(EditPropertySheet), findsOneWidget, reason: invalid);
        await t.pumpWidget(const SizedBox());
      }

      await openEditor(t, name);
      await t.enterText(field, '');
      await save(t);
      expect(read(name).value, isNull);
    });
  }

  for (final (name, json, value, invalid) in <(String, String, Object, String)>[
    (
      'flexMap',
      '{"a": -1, "b": [1.5, null, "ü"], "c": {"d": true}, "e": null}',
      {
        'a': -1,
        'b': [1.5, null, 'ü'],
        'c': {'d': true},
        'e': null,
      },
      '[1]',
    ),
    (
      'flexList',
      '[1, "two", [3], {}]',
      [
        1,
        'two',
        [3],
        {},
      ],
      '{"a": 1}',
    ),
    (
      'flexMaps',
      '[{"a": 1}, {"b": 2}]',
      [
        {'a': 1},
        {'b': 2},
      ],
      '[1]',
    ),
    ('flexValue', '"text"', 'text', '{"a": }'),
    ('flexValue', '42', 42, 'text'),
    (
      'flexValue',
      '{"a": [1]}',
      {
        'a': [1],
      },
      "{'a': 1}",
    ),
  ]) {
    testWidgets('$name is edited as JSON: $json', (t) async {
      final field = find.byType(TextFormField);
      store.box<AllTypes>().put(AllTypes(name: 'a'));

      await openEditor(t, name);
      await t.enterText(field, json);
      await save(t);
      expect(read(name).value, value);

      await openEditor(t, name);
      await t.enterText(field, invalid);
      await save(t);
      expect(find.byType(EditPropertySheet), findsOneWidget);
      expect(read(name).value, value);
      await t.pumpWidget(const SizedBox());

      await openEditor(t, name);
      await t.enterText(field, 'null');
      await save(t);
      expect(read(name).value, isNull);
    });
  }

  testWidgets('no property is unsupported', (t) async {
    store.box<AllTypes>().put(AllTypes(name: 'a'));
    final names = getInspectableBoxes(store)
        .singleWhere((b) => b.boxName == 'AllTypes')
        .entityGetter()
        .single
        .properties
        .map((p) => p.name)
        .skip(1);
    for (final name in names) {
      await openEditor(t, name);
      expect(find.byType(EditPropertySheet), findsOneWidget);
      expect(find.textContaining('Unsupported'), findsNothing, reason: name);
      await t.pumpWidget(const SizedBox());
    }
  });
}
