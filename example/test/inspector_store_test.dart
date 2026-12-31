// Runs the generated inspector code against a real, in-memory ObjectBox store.
// Needs the native library: run tool/fetch_objectbox_lib.sh once.
import 'dart:typed_data';

import 'package:example/models/category.dart';
import 'package:example/models/comment.dart';
import 'package:example/models/post.dart';
import 'package:example/models/shape.dart';
import 'package:example/models/user.dart';
import 'package:example/objectbox.g.dart';
import 'package:example/objectbox.inspector.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

void main() {
  late Store store;
  var storeCount = 0;

  setUp(() {
    store = Store(
      getObjectBoxModel(),
      directory: 'memory:inspector-test-${storeCount++}',
    );
  });
  tearDown(() => store.close());

  InspectableBox boxNamed(String name) =>
      getInspectableBoxes(store).singleWhere((b) => b.boxName == name);
  InspectableProperty property(InspectableEntity entity, String name) =>
      entity.properties.singleWhere((p) => p.name == name);

  /// One post by the second of two users, with two comments.
  Post seedPost() {
    final users = [
      User(email: 'a@example.com', name: 'Ann'),
      User(email: 'b@example.com', name: 'Bob'),
    ];
    store.box<User>().putMany(users);
    final post = Post(title: 'Hello', content: 'World')
      ..author.target = users[1];
    store.box<Post>().put(post);
    for (final text in ['first', 'second']) {
      store.box<Comment>().put(
        Comment(content: text)
          ..post.target = post
          ..author.target = users[0],
      );
    }
    return post;
  }

  test('lists every entity type with its count', () {
    seedPost();
    store.box<Shape>().put(Shape(name: 'circle'));
    expect(
      {for (final b in getInspectableBoxes(store)) b.boxName: b.maxEntities},
      {
        'AllTypes': 0,
        'Category': 0,
        'Comment': 2,
        'Post': 1,
        'Shape': 1,
        'User': 2,
      },
    );
  });

  test('uses a custom id and leaves out transient fields', () {
    final id = store.box<Category>().put(Category(name: 'a'));
    final entity = boxNamed('Category').entityGetter().single;
    expect(entity.id, id);
    final names = entity.properties.map((p) => p.name);
    expect(names, contains('dbId'));
    expect(names, isNot(contains('testProperty')));
  });

  test('ids and final fields are read-only', () {
    store.box<Category>().put(Category(name: 'a'));
    final entity = boxNamed('Category').entityGetter().single;
    expect(
      entity.properties.where((p) => p.onChanged == null).map((p) => p.name),
      ['dbId', 'nonEditableProperty'],
    );
  });

  group('an edit is saved to the store:', () {
    final edits = <String, (Object?, Object? Function(Category))>{
      'name': ('new', (c) => c.name),
      'description': ('new', (c) => c.description),
      'boolProperty': (true, (c) => c.boolProperty),
      'nullableBoolProperty': (true, (c) => c.nullableBoolProperty),
      'amountOfItems': (-7, (c) => c.amountOfItems),
      'nullableAmountOfItems': (7, (c) => c.nullableAmountOfItems),
      'doubleProperty': (-1.25, (c) => c.doubleProperty),
      'nullableDoubleProperty': (1.25, (c) => c.nullableDoubleProperty),
      'stringListProperty': (<String>['x', ''], (c) => c.stringListProperty),
      'nullableStringListProperty': (
        <String>['x'],
        (c) => c.nullableStringListProperty,
      ),
      'intListProperty': (<int>[-1, 1], (c) => c.intListProperty),
      'nullableIntListProperty': (<int>[1], (c) => c.nullableIntListProperty),
      'doubleListProperty': (<double>[-0.1, 1], (c) => c.doubleListProperty),
      'optionalDoubleListProperty': (
        <double>[0.1],
        (c) => c.optionalDoubleListProperty,
      ),
      'int8ListProperty': (
        Int8List.fromList([-128, 127]),
        (c) => c.int8ListProperty,
      ),
      'uint8ListProperty': (
        Uint8List.fromList([0, 255]),
        (c) => c.uint8ListProperty,
      ),
      'int16ListProperty': (
        Int16List.fromList([-32768, 32767]),
        (c) => c.int16ListProperty,
      ),
      'uint16ListProperty': (
        Uint16List.fromList([0, 65535]),
        (c) => c.uint16ListProperty,
      ),
      'int32ListProperty': (
        Int32List.fromList([-2147483648, 2147483647]),
        (c) => c.int32ListProperty,
      ),
      'uint32ListProperty': (
        Uint32List.fromList([0, 4294967295]),
        (c) => c.uint32ListProperty,
      ),
      'int64ListProperty': (
        Int64List.fromList([-1, 9007199254740993]),
        (c) => c.int64ListProperty,
      ),
    };
    edits.forEach((name, edit) {
      final (value, read) = edit;
      test(name, () {
        final box = store.box<Category>();
        final id = box.put(Category(name: 'old'));
        final entity = boxNamed('Category').entityGetter().single;
        final p = property(entity, name);
        p.onChanged!(value);
        expect(read(box.get(id)!), value);
        if (p.type.endsWith('?')) {
          p.onChanged!(null);
          expect(read(box.get(id)!), isNull);
        }
      });
    });

    test('DateTime', () {
      final post = seedPost();
      final entity = boxNamed('Post').entityGetter().single;
      final date = DateTime(2024, 3, 5, 10, 20, 30, 456);
      property(entity, 'createdAt').onChanged!(date);
      property(entity, 'updatedAt').onChanged!(date);
      final saved = store.box<Post>().get(post.id)!;
      expect(saved.createdAt, date);
      expect(saved.updatedAt, date);
      expect(saved.author.targetId, 2, reason: 'relations are kept');
    });
  });

  test('relations expose their targets', () {
    seedPost();
    final post = boxNamed('Post').entityGetter().single;
    final author = property(post, 'author').toOneRelation!;
    expect(author.previewString, 'Bob');
    expect(author.rel.targetId, 2);
    final comments = property(post, 'comments').toManyRelation!;
    expect(comments.ids, [1, 2]);
    expect(comments.previewString, 'ToMany<Comment>(2)');

    final comment = boxNamed('Comment').entityGetter().first;
    expect(
      property(comment, 'post').toOneRelation!.previewString,
      'ToOne<Post>(id: 1)',
      reason: 'Post does not override toString',
    );
  });

  test('a box reads its rows and count again', () {
    final box = store.box<Shape>()..put(Shape(name: 'a'));
    final inspected = boxNamed('Shape');
    box.put(Shape(name: 'b'));
    expect(inspected.entityGetter(), hasLength(2));
    expect(inspected.maxEntities, 2);
  });

  group('in the UI', () {
    Future<void> open(WidgetTester t, String boxName) async {
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  openObjectboxInspector(context, getInspectableBoxes(store)),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.text(boxName));
      await t.pumpAndSettle();
    }

    testWidgets('editing a value saves it to the store', (t) async {
      store.box<Shape>().put(Shape(name: 'circle'));
      await open(t, 'Shape');
      await t.tap(find.text('circle'));
      await t.pumpAndSettle();
      await t.tap(find.text('"circle"'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), 'square');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('"square"'), findsOneWidget);
      expect(store.box<Shape>().getAll().single.name, 'square');
    });

    testWidgets('follows ToOne and ToMany relations', (t) async {
      seedPost();
      await open(t, 'Post');
      await t.tap(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
      await t.tap(find.text('Bob'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'User'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('comments'));
      await t.pumpAndSettle();
      await t.tap(find.text('comments'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Comment'), findsOneWidget);
      expect(find.text('first'), findsOneWidget);
      expect(find.text('second'), findsOneWidget);
    });
  });
}
