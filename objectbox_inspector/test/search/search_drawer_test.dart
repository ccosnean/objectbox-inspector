import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/box/search/condition_row.dart';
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

Future<void> openDrawer(WidgetTester t, List<InspectableEntity> items) async {
  await t.pumpWidget(MaterialApp(home: BoxPage(box: boxOf('Person', items))));
  await t.tap(find.byIcon(Icons.search));
  await t.pumpAndSettle();
}

Future<void> choose(WidgetTester t, String current, String next) async {
  await t.tap(find.text(current).last);
  await t.pumpAndSettle();
  await t.tap(find.text(next).last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('filters by an int while typing', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [1, 2, 3], reason: 'no value entered yet');

    await t.enterText(find.byType(TextFormField), '2');
    await t.pumpAndSettle();
    expect(visibleIds(t), [2]);
  });

  testWidgets('filters by a String operation', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'name');
    await choose(t, 'equal', 'startsWith');
    await t.enterText(find.byType(TextFormField), 'Ann');
    await t.pumpAndSettle();
    expect(visibleIds(t), [1, 3]);
  });

  testWidgets('filters by a negative double', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'score');
    await choose(t, 'equal', 'lessThan');
    await t.enterText(find.byType(TextFormField), '-1.5');
    await t.pumpAndSettle();
    expect(visibleIds(t), [3]);
  });

  testWidgets('filters by a bool', (t) async {
    await openDrawer(t, [
      entity(1, [prop<bool>('on', true)]),
      entity(2, [prop<bool>('on', false)]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'on');
    await t.tap(find.text('True'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [1]);
  });

  testWidgets('combines conditions with AND, then removes the last', (t) async {
    await openDrawer(t, people());
    for (final (i, op, v) in [(0, 'greaterThan', '1'), (1, 'lessThan', '3')]) {
      await t.tap(find.text('Add condition'));
      await t.pumpAndSettle();
      final row = find.byType(ConditionRow).at(i);
      await t.tap(find.descendant(of: row, matching: find.text('equal')));
      await t.pumpAndSettle();
      await t.tap(find.text(op).last);
      await t.pumpAndSettle();
      await t.enterText(
        find.descendant(of: row, matching: find.byType(TextFormField)),
        v,
      );
      await t.pumpAndSettle();
    }
    expect(find.text('AND'), findsOneWidget);
    expect(visibleIds(t), [2]);

    await t.tap(find.text('Remove condition'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [2, 3]);
  });

  testWidgets('shows the number of active conditions', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('can still be changed when nothing matches', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '99');
    await t.pumpAndSettle();
    expect(find.text('No entities found'), findsOneWidget);
    await t.tap(find.text('Remove condition'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [1, 2, 3]);
  });

  testWidgets('isNull needs no value field', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'equal', 'isNull');
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('No entities found'), findsOneWidget);
  });

  testWidgets('offers only operations that fit the type', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await t.tap(find.text('equal'));
    await t.pumpAndSettle();
    expect(find.text('greaterThan'), findsWidgets);
    expect(find.text('contains'), findsNothing);
  });

  testWidgets('filters by a nullable property', (t) async {
    await openDrawer(t, [
      entity(1, [prop<String?>('nick', null)]),
      entity(2, [prop<String?>('nick', 'Bo')]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'nick');
    await t.enterText(find.byType(TextFormField), 'Bo');
    await t.pumpAndSettle();
    expect(visibleIds(t), [2]);
    await choose(t, 'equal', 'isNull');
    expect(visibleIds(t), [1]);
  });

  testWidgets('a bool condition selects nothing at first', (t) async {
    await openDrawer(t, [
      entity(1, [prop<bool?>('on', true)]),
      entity(2, [prop<bool?>('on', false)]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'on');
    final buttons = find.byType(SegmentedButton<bool>);
    expect(t.widget<SegmentedButton<bool>>(buttons).selected, isEmpty);
    expect(visibleIds(t), [1, 2]);
    await t.tap(find.text('False'));
    await t.pumpAndSettle();
    expect(visibleIds(t), [2]);
  });

  testWidgets('picking another property empties the value field', (t) async {
    await openDrawer(t, [
      entity(1, [prop<int>('age', 5)]),
      entity(2, [prop<int>('age', 6)]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '2');
    await t.pumpAndSettle();
    await choose(t, 'id', 'age');
    expect(find.widgetWithText(TextFormField, '2'), findsNothing);
    expect(visibleIds(t), [1, 2]);
  });

  testWidgets('shows the active conditions when opened again', (t) async {
    await openDrawer(t, people());
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '2');
    t.state<ScaffoldState>(find.byType(Scaffold).first).closeEndDrawer();
    await t.pumpAndSettle();
    expect(visibleIds(t), [2]);
    t.state<ScaffoldState>(find.byType(Scaffold).first).openEndDrawer();
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);
  });

  testWidgets('filters by a date', (t) async {
    await openDrawer(t, [
      entity(1, [prop<DateTime?>('at', DateTime(2024, 3, 5, 10))]),
      entity(2, [prop<DateTime?>('at', DateTime(2024, 3, 6, 10))]),
      entity(3, [prop<DateTime?>('at', null)]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'at');
    await t.enterText(find.byType(TextFormField), '2024-03-05');
    await t.pumpAndSettle();
    expect(visibleIds(t), [1]);
    await choose(t, 'equal', 'greaterThan');
    expect(visibleIds(t), [2]);
  });

  testWidgets('filters by an item of a list', (t) async {
    await openDrawer(t, [
      entity(1, [
        prop<List<String>>('tags', ['a']),
        prop<List<int>?>('n', [7]),
      ]),
      entity(2, [
        prop<List<String>>('tags', ['b']),
        prop<List<int>?>('n', null),
      ]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    // Lists cannot be compared, so another operation is chosen.
    await choose(t, 'id', 'tags');
    expect(find.text('contains'), findsOneWidget);
    expect(find.text('equal'), findsNothing);
    await t.enterText(find.byType(TextFormField), 'b');
    await t.pumpAndSettle();
    expect(visibleIds(t), [2]);
    await choose(t, 'tags', 'n');
    await t.enterText(find.byType(TextFormField), '7');
    await t.pumpAndSettle();
    expect(visibleIds(t), [1]);
  });

  testWidgets('filters by the text of a flex value', (t) async {
    await openDrawer(t, [
      entity(1, [
        prop<dynamic>('any', {'a': 1}),
      ]),
      entity(2, [prop<dynamic>('any', 'text')]),
    ]);
    await t.tap(find.text('Add condition'));
    await t.pumpAndSettle();
    await choose(t, 'id', 'any');
    await t.enterText(find.byType(TextFormField), '"a"');
    await t.pumpAndSettle();
    expect(visibleIds(t), [1]);
  });
}
