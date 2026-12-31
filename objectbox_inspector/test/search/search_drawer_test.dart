import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/box/search/condition_row.dart';
import 'package:objectbox_inspector/src/box/tiles/entity_list_tile.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';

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

  testWidgets('KNOWN BUG: nullable properties cannot be picked', (t) async {
    final id = prop<int>('id', 1);
    await t.pumpWidget(
      app(
        ConditionRow(
          condition: InspectableCondition(
            property: id,
            operation: InspectableOperation.equal,
            value: null,
          ),
          properties: [id, prop<String?>('nick', 'a')],
          onChanged: (_) {},
        ),
      ),
    );
    await t.tap(find.text('id'));
    await t.pumpAndSettle();
    expect(find.text('nick'), findsNothing);
  });
}
