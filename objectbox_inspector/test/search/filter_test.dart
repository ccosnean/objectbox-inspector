import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/box/search/filter_bar.dart';
import 'package:objectbox_inspector/src/box/search/filter_sheet.dart';
import 'package:objectbox_inspector/src/box/tiles/entity_list_tile.dart';

import '../helpers.dart';

List<InspectableEntity> people() => [
  entity(1, [prop<String>('name', 'Ann'), prop<double>('score', 1.5)]),
  entity(2, [prop<String>('name', 'Bob'), prop<double>('score', 2.5)]),
  entity(3, [prop<String>('name', 'Anna'), prop<double>('score', -3.5)]),
];

List<int> visibleIds(WidgetTester t) =>
    t
        .widgetList<EntityListTile>(find.byType(EntityListTile))
        .map((e) => e.entity.id)
        .toList();

Future<void> open(WidgetTester t, List<InspectableEntity> items) async {
  await t.pumpWidget(MaterialApp(home: BoxPage(box: boxOf('Person', items))));
}

/// Picks [next] in the dropdown for the 'Property' or the 'Condition'.
Future<void> choose(WidgetTester t, String label, String next) async {
  final dropdowns = find.byWidgetPredicate((w) => w is DropdownButton);
  await t.tap(label == 'Property' ? dropdowns.first : dropdowns.last);
  await t.pumpAndSettle();
  await t.tap(find.text(next).last);
  await t.pumpAndSettle();
}

/// Adds a condition. Without a [value], the operation needs none.
Future<void> addFilter(
  WidgetTester t,
  String property,
  String operation, [
  String? value,
]) async {
  await t.tap(find.byTooltip('Add a filter'));
  await t.pumpAndSettle();
  await choose(t, 'Property', property);
  await choose(t, 'Condition', operation);
  if (value != null) await t.enterText(find.byType(TextFormField), value);
  await t.pump();
  await tapText(t, 'Apply');
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.tap(find.text(text).last);
  await t.pumpAndSettle();
}

/// The operations that can be picked for the current property.
List<String> operations(WidgetTester t) {
  final dropdown = t.widget<DropdownButton>(
    find.byWidgetPredicate((w) => w is DropdownButton).last,
  );
  return [for (final item in dropdown.items!) (item.child as Text).data!];
}

void main() {
  testWidgets('filters by an int', (t) async {
    await open(t, people());
    await addFilter(t, 'id', '=', '2');
    expect(visibleIds(t), [2]);
    expect(find.text('id = 2'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('filters by a String operation', (t) async {
    await open(t, people());
    await addFilter(t, 'name', 'starts with', 'Ann');
    expect(visibleIds(t), [1, 3]);
    expect(find.text('name starts with "Ann"'), findsOneWidget);
  });

  testWidgets('filters by a negative double', (t) async {
    await open(t, people());
    await addFilter(t, 'score', '<', '-1.5');
    expect(visibleIds(t), [3]);
  });

  testWidgets('filters by a bool, which is not selected at first', (t) async {
    await open(t, [
      entity(1, [prop<bool?>('on', true)]),
      entity(2, [prop<bool?>('on', false)]),
    ]);
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    final buttons = find.byType(SegmentedButton<bool>);
    expect(t.widget<SegmentedButton<bool>>(buttons).selected, isEmpty);
    await tapText(t, 'false');
    await tapText(t, 'Apply');
    expect(visibleIds(t), [2]);
    expect(find.text('on is false'), findsOneWidget);
  });

  testWidgets('counts the matches while typing', (t) async {
    await open(t, people());
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    for (final (text, count) in [('A', 0), ('Ann', 1), ('Bob', 1)]) {
      await t.enterText(find.byType(TextFormField), text);
      await t.pump();
      expect(find.text('$count of 3 match'), findsOneWidget);
    }
    expect(visibleIds(t), [1, 2, 3], reason: 'not applied yet');
    await tapText(t, 'Cancel');
    expect(visibleIds(t), [1, 2, 3]);
    expect(find.byType(FilterBar), findsNothing);
  });

  testWidgets('cannot be applied without a value', (t) async {
    await open(t, [
      entity(1, [prop<DateTime>('at', DateTime(2024))]),
    ]);
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    bool canApply() =>
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;
    expect(canApply(), isFalse);
    await t.enterText(find.byType(TextFormField), '2024-13');
    await t.pump();
    expect(canApply(), isFalse, reason: 'not a date');
    await t.enterText(find.byType(TextFormField), '2024-01-01');
    await t.pump();
    expect(canApply(), isTrue);
  });

  testWidgets('combines conditions, and removes any of them', (t) async {
    await open(t, people());
    await addFilter(t, 'id', '>', '1');
    await addFilter(t, 'id', '<', '3');
    expect(visibleIds(t), [2]);
    // The match count includes the other conditions.
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Ann');
    await t.pump();
    expect(find.text('0 of 3 match'), findsOneWidget);
    await tapText(t, 'Cancel');

    await t.tap(find.byTooltip('Remove filter').first);
    await t.pumpAndSettle();
    expect(find.text('id > 1'), findsNothing);
    expect(visibleIds(t), [1, 2]);
  });

  testWidgets('changes a condition', (t) async {
    await open(t, people());
    await addFilter(t, 'id', '>', '1');
    await addFilter(t, 'name', 'contains', 'nn');
    await tapText(t, 'id > 1');
    expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);
    await choose(t, 'Condition', '=');
    expect(find.text('1 of 3 match'), findsOneWidget);
    await tapText(t, 'Apply');
    expect(visibleIds(t), [1]);
    expect(find.text('id = 1'), findsOneWidget);
    expect(find.text('name contains "nn"'), findsOneWidget);
  });

  testWidgets('can still be changed when nothing matches', (t) async {
    await open(t, people());
    await addFilter(t, 'id', '=', '99');
    expect(find.text('Nothing matches these filters'), findsOneWidget);
    await t.tap(find.byTooltip('Remove filter'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [1, 2, 3]);
  });

  testWidgets('null conditions need no value', (t) async {
    await open(t, [
      entity(1, [prop<String?>('nick', null)]),
      entity(2, [prop<String?>('nick', 'Bo')]),
    ]);
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    await choose(t, 'Condition', 'is null');
    expect(find.byType(TextFormField), findsNothing);
    await tapText(t, 'Apply');
    expect(visibleIds(t), [1]);
    await tapText(t, 'nick is null');
    await choose(t, 'Condition', 'is not null');
    await tapText(t, 'Apply');
    expect(visibleIds(t), [2]);
  });

  testWidgets('offers only operations that fit the type', (t) async {
    await open(t, [
      entity(1, [
        prop<String>('text', 'a'),
        prop<List<int>>('list', [1]),
        prop<bool>('on', true),
      ]),
    ]);
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    for (final (property, expected) in [
      ('id', ['=', '≠', '>', '<', '≥', '≤', 'is null', 'is not null']),
      (
        'text',
        [
          'is',
          'is not',
          'contains',
          'starts with',
          'ends with',
          'is null',
          'is not null',
        ],
      ),
      ('list', ['contains', 'is null', 'is not null']),
      ('on', ['is', 'is not', 'is null', 'is not null']),
    ]) {
      await choose(t, 'Property', property);
      expect(operations(t), expected);
    }
  });

  testWidgets('picking another property empties the value', (t) async {
    await open(t, [
      entity(1, [prop<int>('age', 5)]),
      entity(2, [prop<int>('age', 6)]),
    ]);
    await t.tap(find.byTooltip('Add a filter'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '2');
    await choose(t, 'Property', 'id');
    expect(find.widgetWithText(TextFormField, '2'), findsNothing);
  });

  testWidgets('works for a box with only ids', (t) async {
    await open(t, [entity(1), entity(2)]);
    await addFilter(t, 'id', '>', '1');
    expect(visibleIds(t), [2]);
  });

  testWidgets('filters by a date', (t) async {
    await open(t, [
      entity(1, [prop<DateTime?>('at', DateTime(2024, 3, 5, 10))]),
      entity(2, [prop<DateTime?>('at', DateTime(2024, 3, 6, 10))]),
      entity(3, [prop<DateTime?>('at', null)]),
    ]);
    await addFilter(t, 'at', '=', '2024-03-05');
    expect(visibleIds(t), [1]);
    await tapText(t, 'at = 2024-03-05');
    await choose(t, 'Condition', '>');
    await tapText(t, 'Apply');
    expect(visibleIds(t), [2]);
  });

  testWidgets('filters by an item of a list', (t) async {
    await open(t, [
      entity(1, [
        prop<List<String>>('tags', ['a']),
        prop<List<int>?>('n', [7]),
      ]),
      entity(2, [
        prop<List<String>>('tags', ['b']),
        prop<List<int>?>('n', null),
      ]),
    ]);
    await addFilter(t, 'tags', 'contains', 'b');
    expect(visibleIds(t), [2]);
    await t.tap(find.byTooltip('Remove filter'));
    await t.pumpAndSettle();
    await addFilter(t, 'n', 'contains', '7');
    expect(visibleIds(t), [1]);
  });

  testWidgets('filters by the text of a flex value', (t) async {
    await open(t, [
      entity(1, [
        prop<dynamic>('any', {'a': 1}),
      ]),
      entity(2, [prop<dynamic>('any', 'text')]),
    ]);
    await addFilter(t, 'any', 'contains', '"a"');
    expect(visibleIds(t), [1]);
  });

  testWidgets('fits a small screen with a keyboard', (t) async {
    setSize(t, 320, 480);
    await open(t, people());
    await addFilter(t, 'name', 'contains', 'a very long text ' * 9);
    t.view.viewInsets = const FakeViewPadding(bottom: 250);
    await t.tap(find.byType(InputChip));
    await t.pumpAndSettle();
    expect(find.byType(FilterSheet), findsOneWidget);
    expect(t.getRect(find.text('Apply')).bottom, lessThan(230));
  });
}
