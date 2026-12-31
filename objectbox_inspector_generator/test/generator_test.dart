import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:objectbox_inspector_generator/objectbox_inspector_generator.dart';
import 'package:test/test.dart';

/// Tests named `KNOWN BUG: ...` pin down behaviour that is wrong today. When you
/// fix the bug, change the expectation and drop the prefix.
void main() {
  late TestReaderWriter sources;

  setUpAll(() async {
    sources = TestReaderWriter(rootPackage: 'app');
    await sources.testing.loadIsolateSources();
  });

  /// Runs both builders on [files] and returns the generated library.
  Future<String> generate(Map<String, String> files) async {
    await testBuilder(
      parseEntitiesAndGenerateItsCode(BuilderOptions.empty),
      {for (final f in files.entries) 'app|lib/${f.key}': f.value},
      rootPackage: 'app',
      readerWriter: sources,
    );
    final output = TestReaderWriter(rootPackage: 'app');
    await testBuilder(
      mergeCodeAndProduceOutput(BuilderOptions.empty),
      {'app|pubspec.yaml': 'name: app'},
      rootPackage: 'app',
      readerWriter: output,
    );
    // Sources are shared between tests, so leave no entities behind.
    for (final name in files.keys) {
      sources.testing.delete(AssetId('app', 'lib/$name'));
    }
    // Where the output is stored differs between build_test versions.
    final id = output.testing.assets.singleWhere(
      (id) => id.path.endsWith(outputFile),
    );
    return output.testing.readString(id);
  }

  /// The generated code for one entity, with whitespace collapsed.
  ///
  /// The builders keep state between builds, so every test uses entity names of
  /// its own and looks at those only.
  String section(String code, String entity) {
    final start = code.indexOf('InspectableBox build${entity}InspectableBox(');
    expect(start, isNot(-1), reason: '$entity was not generated');
    final end = code.indexOf('\n}\n', start);
    return code.substring(start, end).replaceAll(RegExp(r'\s+'), ' ');
  }

  String library(String body) => '''
    import 'dart:typed_data';
    import 'package:objectbox/objectbox.dart';
    $body
  ''';

  test('generates a box for each entity in every library', () async {
    final code = await generate({
      'one.dart': library('@Entity() class One { int id = 0; }'),
      'models/two.dart': library(
        '@Entity() class Two { int id = 0; } '
        '@Entity() class Three { int id = 0; } '
        'class NotAnEntity { int id = 0; }',
      ),
    });
    expect(code, startsWith('// GENERATED CODE - DO NOT MODIFY BY HAND'));
    expect(code, contains("import 'one.dart';"));
    expect(code, contains("import 'models/two.dart';"));
    expect(code, contains("import 'dart:typed_data';"));
    for (final name in ['One', 'Two', 'Three']) {
      expect(code, contains('build${name}InspectableBox(store),'));
      expect(section(code, name), contains("boxName: '$name'"));
    }
    expect(code, isNot(contains('NotAnEntity')));
  });

  test('keeps the exact type of a property', () async {
    const types = [
      'String', 'int', 'double', 'bool', 'DateTime?', //
      'List<String>', 'List<int>?', 'List<double>',
      'Int8List?', 'Uint8List?', 'Int16List?', 'Uint16List?', 'Int32List?',
      'Uint32List?', 'Int64List?', 'Uint64List?', 'Float32List?',
      'Float64List?', 'Map<String, dynamic>?',
    ];
    final fields = [
      for (var i = 0; i < types.length; i++) 'late ${types[i]} p$i;',
    ];
    final code = section(
      await generate({
        'types.dart': library(
          '@Entity() class Types { int id = 0; ${fields.join()} }',
        ),
      }),
      'Types',
    );
    for (var i = 0; i < types.length; i++) {
      expect(
        code,
        contains(
          "InspectableProperty<${types[i]}>( name: 'p$i', value: entity.p$i, "
          'onChanged: (value) { entity.p$i = value; box.put(entity); }, )',
        ),
      );
    }
  });

  test('ids and final fields are read-only', () async {
    final code = section(
      await generate({
        'readonly.dart': library(
          '@Entity() class Readonly { @Id() int key = 0; final int f = 1; }',
        ),
      }),
      'Readonly',
    );
    expect(code, contains('id: entity.key,'));
    expect(
      code,
      contains("InspectableProperty<int>(name: 'key', value: entity.key)"),
    );
    expect(
      code,
      contains("InspectableProperty<int>(name: 'f', value: entity.f)"),
    );
  });

  test('skips transient fields but keeps their converters', () async {
    final code = section(
      await generate({
        'converter.dart': library('''
          enum Role { admin, guest }
          @Entity() class Converter {
            int id = 0;
            @Transient() Role? role;
            int? get dbRole => role?.index;
            set dbRole(int? v) => role = v == null ? null : Role.values[v];
          }'''),
      }),
      'Converter',
    );
    expect(code, isNot(contains("'role'")));
    expect(code, contains("name: 'dbRole'"));
    expect(code, contains('entity.dbRole = value;'));
  });

  test('generates relations', () async {
    final code = section(
      await generate({
        'relations.dart': library('''
          @Entity() class Target { int id = 0; }
          @Entity() class Owner {
            int id = 0;
            final one = ToOne<Target>();
            final many = ToMany<Target>();
          }'''),
      }),
      'Owner',
    );
    expect(code, contains('ToOneRelation<Target>(rel: entity.one)'));
    expect(
      code,
      contains(
        'ToManyRelation<Target>( rel: entity.many, '
        'ids: entity.many.map((e) => e.id).toList(), )',
      ),
    );
  });

  test('ignores part files', () async {
    final code = await generate({
      'whole.dart': library(
        "part 'piece.dart'; @Entity() class Whole { int id = 0; }",
      ).replaceFirst('part', '\npart'),
      'piece.dart': "part of 'whole.dart'; class Piece {}",
    });
    expect(section(code, 'Whole'), isNotEmpty);
    expect(code, isNot(contains('piece.dart')));
  });

  test('KNOWN BUG: ToMany reads the id field of its owner', () async {
    final code = section(
      await generate({
        'ids.dart': library('''
          @Entity() class PlainTarget { int id = 0; }
          @Entity() class CustomOwner {
            @Id() int key = 0;
            final many = ToMany<PlainTarget>();
          }'''),
      }),
      'CustomOwner',
    );
    // PlainTarget has no `key`, so this does not compile.
    expect(code, contains('ids: entity.many.map((e) => e.key).toList()'));
  });

  test('KNOWN BUG: getter-only fields are treated as editable', () async {
    final code = section(
      await generate({
        'getter.dart': library(
          "@Entity() class Getter { int id = 0; String get label => ''; }",
        ),
      }),
      'Getter',
    );
    // There is no setter, so this does not compile.
    expect(code, contains('entity.label = value;'));
  });

  test(
    'KNOWN BUG: entities from an earlier build stay in the output',
    () async {
      await generate({
        'gone.dart': library('@Entity() class Gone { int id = 0; }'),
      });
      final code = await generate({
        'kept.dart': library('@Entity() class Kept { int id = 0; }'),
      });
      expect(code, contains('buildKeptInspectableBox(store)'));
      expect(code, contains('buildGoneInspectableBox(store)'));
    },
  );
}
