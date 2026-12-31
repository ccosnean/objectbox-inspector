import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/box/tiles/box_list_tile.dart';
import 'package:objectbox_inspector/src/box/tiles/entity_list_tile.dart';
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
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('0 items'), findsOneWidget);
    });

    testWidgets('search ignores case and resets when closed', (t) async {
      await openInspector(t, boxes);
      await t.tap(find.byIcon(Icons.search));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), 'PER');
      await t.pumpAndSettle();
      expect(names(t), ['Person']);
      await t.tap(find.byIcon(Icons.close));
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

    testWidgets('opens an empty box without search', (t) async {
      await openInspector(t, boxes);
      await t.tap(find.text('Empty'));
      await t.pumpAndSettle();
      expect(find.text('No entities found'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsNothing);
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
      expect(find.text('"new"'), findsNothing);
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(find.text('"new"'), findsOneWidget);
      expect(find.text('"B"'), findsOneWidget);
    });

    testWidgets('keeps the active conditions', (t) async {
      await openInspector(t, [liveBox()]);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.search));
      await t.pumpAndSettle();
      await t.tap(find.text('Add condition'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), '2');
      t.state<ScaffoldState>(find.byType(Scaffold).first).closeEndDrawer();
      await t.pumpAndSettle();
      expect(find.text('No entities found'), findsOneWidget);
      stored = [entity(1), entity(2), entity(3)];
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(find.byType(EntityListTile), findsOneWidget);
      t.state<ScaffoldState>(find.byType(Scaffold).first).openEndDrawer();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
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
      expect(find.text('1 items'), findsOneWidget);
      await t.tap(find.text('Live'));
      await t.pumpAndSettle();
      stored.add(entity(2));
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('2 items'), findsOneWidget);
    });
  });

  group('entity tile', () {
    testWidgets('collapsed shows the first property, expanded all', (t) async {
      final e = entity(1, [prop<String>('a', 'A'), prop<String>('b', 'B')]);
      await t.pumpWidget(app(EntityListTile(entity: e, isSelected: false)));
      expect(find.text('"A"'), findsOneWidget);
      expect(find.text('"B"'), findsNothing);
      await t.tap(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
      expect(find.text('"A"'), findsOneWidget);
      expect(find.text('"B"'), findsOneWidget);
      await t.tap(find.byIcon(Icons.expand_less));
      await t.pumpAndSettle();
      expect(find.text('"B"'), findsNothing);
    });

    testWidgets('falls back to the id when it is the only property', (t) async {
      await t.pumpWidget(
        app(EntityListTile(entity: entity(9), isSelected: false)),
      );
      expect(find.text('id'), findsOneWidget);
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
      await t.tap(find.text('ToMany<Author>(2)'));
      await t.pumpAndSettle();
      expect(t.widget<BoxPage>(find.byType(BoxPage)).box.boxName, 'Author');
      expect(selected(t), [1, 3]);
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
    final root = t.widget<RichText>(find.byType(RichText)).text as TextSpan;
    final marked =
        root.children!
            .cast<TextSpan>()
            .map((s) => s.style?.fontWeight == FontWeight.w900 ? s.text : '.')
            .join();
    expect(marked, '.anan.');
  });
}
