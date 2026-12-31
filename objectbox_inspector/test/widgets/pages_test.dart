import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/box/tiles/box_list_tile.dart';
import 'package:objectbox_inspector/src/box/tiles/entity_list_tile.dart';
import 'package:objectbox_inspector/src/box/tiles/property_row.dart';
import 'package:objectbox_inspector/src/common/highlited_text.dart';

import '../helpers.dart';

class Author {}

Future<void> openInspector(WidgetTester t, List<InspectableBox> boxes) async {
  await t.pumpWidget(
    MaterialApp(
      home: Builder(
        builder:
            (context) => TextButton(
              onPressed: () => openObjectboxInspector(context, boxes),
              child: const Text('open'),
            ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  group('box list', () {
    final boxes = [
      boxOf('Post', [entity(1), entity(2)]),
      boxOf('Person', [entity(1)]),
      boxOf('Empty', []),
    ];
    List<String> names(WidgetTester t) =>
        t
            .widgetList<BoxListTile>(find.byType(BoxListTile))
            .map((b) => b.box.boxName)
            .toList();

    testWidgets('shows every box with its count', (t) async {
      await openInspector(t, boxes);
      expect(names(t), ['Post', 'Person', 'Empty']);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('search ignores case and can be emptied', (t) async {
      await openInspector(t, boxes);
      await t.enterText(find.byType(TextField), 'PER');
      await t.pumpAndSettle();
      expect(names(t), ['Person']);
      await t.enterText(find.byType(TextField), 'x');
      await t.pumpAndSettle();
      expect(find.text('No box has that name'), findsOneWidget);
      await t.enterText(find.byType(TextField), '');
      await t.pumpAndSettle();
      expect(names(t), ['Post', 'Person', 'Empty']);
    });

    testWidgets('opens a box and goes back', (t) async {
      await openInspector(t, boxes);
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();
      expect(find.byType(EntityListTile), findsNWidgets(2));
      await t.pageBack();
      await t.pumpAndSettle();
      expect(names(t), hasLength(3));
    });

    testWidgets('opens an empty box without filters', (t) async {
      await openInspector(t, boxes);
      await t.tap(find.text('Empty'));
      await t.pumpAndSettle();
      expect(find.text('This box is empty'), findsOneWidget);
      expect(find.byTooltip('Add a filter'), findsNothing);
    });
  });

  group('refreshing', () {
    late List<InspectableEntity> stored;
    InspectableBox liveBox() => InspectableBox(
      boxName: 'Live',
      entityCounter: () => stored.length,
      entityGetter: () => List.of(stored),
    );
    setUp(
      () =>
          stored = [
            entity(1, [prop<String>('a', 'A')]),
          ],
    );

    testWidgets('shows rows added meanwhile, keeping tiles open', (t) async {
      stored = [
        entity(5, [prop<String>('a', 'A'), prop<String>('b', 'B')]),
      ];
      await openInspector(t, [liveBox()]);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
      stored.insert(0, entity(2, [prop<String>('a', 'new')]));
      expect(find.text('new'), findsNothing);
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(find.text('new'), findsOneWidget);
      expect(find.text('"B"'), findsOneWidget);
    });

    testWidgets('keeps the active conditions', (t) async {
      await openInspector(t, [liveBox()]);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Add a filter'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), 'B');
      await t.pump();
      await t.tap(find.text('Apply'));
      await t.pumpAndSettle();
      expect(find.text('Nothing matches these filters'), findsOneWidget);
      stored = [
        for (final (i, name) in ['A', 'B', 'C'].indexed)
          entity(i + 1, [prop<String>('a', name)]),
      ];
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(find.byType(EntityListTile), findsOneWidget);
      await t.tap(find.text('a is "B"'));
      await t.pumpAndSettle();
      expect(find.text('1 of 3 match'), findsOneWidget);
    });

    testWidgets('an empty box can be refreshed', (t) async {
      stored = [];
      await openInspector(t, [liveBox()]);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      stored.add(entity(1));
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(find.byType(EntityListTile), findsOneWidget);
    });

    testWidgets('going back updates the counts', (t) async {
      await openInspector(t, [liveBox()]);
      expect(find.text('1'), findsOneWidget);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      stored.add(entity(2));
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('entities', () {
    Future<void> openBox(
      WidgetTester t,
      List<InspectableEntity> entities, {
      List<int> selectedIds = const [],
    }) => t.pumpWidget(
      MaterialApp(
        home: BoxPage(box: boxOf('Box', entities), selectedIds: selectedIds),
      ),
    );
    List<InspectableEntity> many(int count, [int properties = 1]) => [
      for (var i = 1; i <= count; i++)
        entity(i, [
          for (var p = 0; p < properties; p++) prop<String>('p$p', 'v$i-$p'),
        ]),
    ];
    Finder tile(int id) =>
        find.byWidgetPredicate((w) => w is EntityListTile && w.entity.id == id);

    testWidgets('are one line until they are expanded', (t) async {
      await openBox(t, many(3, 2));
      expect(t.getSize(tile(1)).height, 44);
      expect(find.text('v1-0'), findsOneWidget);
      expect(find.byType(PropertyRow), findsNothing);
      await t.tap(tile(1));
      await t.pumpAndSettle();
      expect(find.byType(PropertyRow), findsNWidgets(3));
      expect(find.text('"v1-1"'), findsOneWidget);
      await t.tap(tile(1));
      await t.pumpAndSettle();
      expect(find.byType(PropertyRow), findsNothing);
    });

    testWidgets('several can be expanded', (t) async {
      await openBox(t, many(4));
      for (final id in [3, 1, 4]) {
        await t.tap(tile(id));
        await t.pumpAndSettle();
      }
      expect(find.byType(PropertyRow), findsNWidgets(6));
      final tops = [for (var i = 1; i <= 4; i++) t.getTopLeft(tile(i)).dy];
      expect(tops, [...tops]..sort());
    });

    testWidgets('show a name for values that say little', (t) async {
      await openBox(t, [
        entity(1, [prop<String>('a', 'text')]),
        entity(2, [prop<int>('age', 5)]),
        entity(3, [prop<String?>('nick', null)]),
        entity(4),
      ]);
      expect(find.text('text'), findsOneWidget);
      expect(find.text('age  5'), findsOneWidget);
      expect(find.text('nick  null'), findsOneWidget);
      expect(find.text('4'), findsNWidgets(2), reason: 'the count and the id');
    });

    testWidgets('editing the first property updates the line', (t) async {
      await openBox(t, [
        entity(1, [prop<String>('a', 'old', onChanged: (_) {})]),
      ]);
      await t.tap(tile(1));
      await t.pumpAndSettle();
      await t.tap(find.text('"old"'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), 'new');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('new'), findsOneWidget);
      expect(find.text('"new"'), findsOneWidget);
      expect(find.text('old'), findsNothing);
    });

    testWidgets('the line stays visible above its properties', (t) async {
      await openBox(t, many(20, 40));
      final top = t.getTopLeft(tile(1)).dy;
      await t.tap(tile(2));
      await t.pumpAndSettle();
      await t.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await t.pumpAndSettle();
      expect(tile(1), findsNothing);
      expect(t.getTopLeft(tile(2)).dy, top);

      // Collapsing it does not lose the place in the list.
      await t.tap(tile(2));
      await t.pumpAndSettle();
      expect(t.getTopLeft(tile(2)).dy, top);
      expect(t.getTopLeft(tile(3)).dy, top + 44);
    });

    testWidgets('only the visible ones of a large box are built', (t) async {
      await openBox(t, many(100000));
      expect(find.byType(EntityListTile).evaluate().length, lessThan(30));
      await t.tap(tile(2));
      await t.pumpAndSettle();
      expect(find.byType(EntityListTile).evaluate().length, lessThan(30));
    });

    testWidgets('the page starts at the selected one', (t) async {
      for (final (id, isFirst) in [(1, true), (500, true), (999, false)]) {
        await t.pumpWidget(const SizedBox());
        await openBox(t, many(1000), selectedIds: [id]);
        final top = t.getTopLeft(find.byType(CustomScrollView)).dy;
        expect(tile(id), findsOneWidget);
        expect(t.widget<EntityListTile>(tile(id)).isSelected, isTrue);
        expect(t.getTopLeft(tile(id)).dy == top, isFirst);
        await t.pumpAndSettle();
        final position = t.state<ScrollableState>(find.byType(Scrollable).last);
        expect(position.position.outOfRange, isFalse);
      }
    });

    testWidgets('grow with the text size of the phone', (t) async {
      setSize(t, 360, 640);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await openBox(t, many(3), selectedIds: [2]);
      expect(t.getSize(tile(1)).height, greaterThan(50));
      await t.tap(tile(1));
      await t.pumpAndSettle();
      await t.tap(find.text('p0'));
      await t.pumpAndSettle();
      expect(find.text('read only'), findsWidgets);
    });
  });

  // Relations that need a store are covered in example/test.
  group('relations', () {
    List<InspectableBox> boxes() => [
      boxOf('Post', [
        entity(1, [
          InspectableProperty(
            name: 'authors',
            toManyRelation: ToManyRelation<Author>(
              rel: ToMany<Author>(),
              ids: [1, 3],
            ),
          ),
        ]),
      ]),
      boxOf('Author', [for (var i = 1; i <= 3; i++) entity(i)]),
    ];
    List<int> selected(WidgetTester t) =>
        t
            .widgetList<EntityListTile>(find.byType(EntityListTile))
            .where((e) => e.isSelected)
            .map((e) => e.entity.id)
            .toList();

    testWidgets('ToMany marks all targets', (t) async {
      await openInspector(t, boxes());
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();
      await t.tap(find.byType(EntityListTile));
      await t.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      await t.tap(find.text('authors'));
      await t.pumpAndSettle();
      expect(t.widget<BoxPage>(find.byType(BoxPage)).box.boxName, 'Author');
      expect(selected(t), [1, 3]);
    });

    testWidgets('an empty relation cannot be followed', (t) async {
      final empty = ToManyRelation<Author>(rel: ToMany<Author>(), ids: []);
      await openInspector(t, [
        boxOf('Post', [
          entity(1, [InspectableProperty(name: 'x', toManyRelation: empty)]),
        ]),
        boxOf('Author', [entity(1)]),
      ]);
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();
      await t.tap(find.byType(EntityListTile));
      await t.pumpAndSettle();
      await t.tap(find.text('x'));
      await t.pumpAndSettle();
      expect(t.widget<BoxPage>(find.byType(BoxPage)).box.boxName, 'Post');
    });
  });

  testWidgets('HighlightedText marks every match, ignoring case', (t) async {
    await t.pumpWidget(
      app(
        const HighlightedText(
          text: 'Banana',
          highlight: 'AN',
          style: TextStyle(),
        ),
      ),
    );
    final marked = StringBuffer();
    t.widget<Text>(find.byType(Text)).textSpan!.visitChildren((span) {
      final text = (span as TextSpan).text ?? '';
      final isMarked = span.style?.backgroundColor != null;
      marked.write(isMarked ? text : '.' * text.length);
      return true;
    });
    expect('$marked', '.anan.');
  });
}
