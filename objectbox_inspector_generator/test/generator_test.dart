import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:objectbox_inspector_generator/objectbox_inspector_generator.dart';
import 'package:test/test.dart';

void main() {
  late TestReaderWriter sources;

  setUpAll(() async {
    sources = TestReaderWriter(rootPackage: 'app');
    await sources.testing.loadIsolateSources();
  });

  /// Runs both builders on [files] and returns the generated library.
  Future<String> generate(Map<String, String> files) async {
    await testBuilders(
      [
        parseEntitiesAndGenerateItsCode(BuilderOptions.empty),
        mergeCodeAndProduceOutput(BuilderOptions.empty),
      ],
      {for (final f in files.entries) 'app|lib/${f.key}': f.value},
      rootPackage: 'app',
      readerWriter: sources,
    );
    // Where the output is stored differs between build_test versions.
    final id = sources.testing.assets.singleWhere(
      (id) => id.path.endsWith(outputFile),
    );
    final code = sources.testing.readString(id);
    // Sources are shared between tests, so leave nothing behind.
    for (final id in sources.testing.assets.toList()) {
      if (id.package == 'app') sources.testing.delete(id);
    }
    return code;
  }

  /// The generated code for one entity, with whitespace collapsed.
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
    expect(code, isNot(contains('dart:typed_data')), reason: 'not needed');
    for (final name in ['One', 'Two', 'Three']) {
      expect(code, contains('build${name}InspectableBox(store),'));
      expect(section(code, name), contains("boxName: '$name'"));
    }
    expect(code, isNot(contains('NotAnEntity')));
  });

  test('keeps the exact type of a property', () async {
    const types = {
      'bool': 'bool',
      'int': 'long',
      'double': 'double',
      'String': 'string',
      'DateTime?': 'date',
      'List<String>': 'stringVector',
      'List<int>?': 'longVector',
      'List<double>': 'doubleVector',
      'Int8List?': 'byteVector',
      'Uint8List?': 'byteVector',
      'Int16List?': 'shortVector',
      'Uint16List?': 'shortVector',
      'Int32List?': 'intVector',
      'Uint32List?': 'intVector',
      'Int64List?': 'longVector',
      'Uint64List?': 'longVector',
      'Float32List?': 'floatVector',
      'Float64List?': 'doubleVector',
      'dynamic': 'flex',
      'Object?': 'flex',
      'Map<String, dynamic>?': 'flex',
      'Map<String, Object?>': 'flex',
      'List<dynamic>': 'flex',
      'List<Map<String, dynamic>>?': 'flex',
    };
    final code = await generate({
      'types.dart': library(
        '@Entity() class Types { int id = 0; '
        '${types.keys.indexed.map((e) => 'late ${e.$2} p${e.$1};').join()} }',
      ),
    });
    expect(code, contains("import 'dart:typed_data';"));
    for (final (i, type) in types.entries.indexed) {
      expect(
        section(code, 'Types'),
        contains(
          "InspectableProperty<${type.key}>( name: 'p$i', value: entity.p$i, "
          'objectBoxType: ObjectBoxType.${type.value}, '
          'onChanged: (value) { entity.p$i = value; box.put(entity); }, )',
        ),
      );
    }
  });

  test('uses the type and signedness of a @Property annotation', () async {
    const types = {
      'byte': 'int', 'short': 'int', 'char': 'int', 'int': 'int', //
      'float': 'double',
      'date': 'DateTime', 'dateNano': 'DateTime',
      'dateUtc': 'DateTime', 'dateNanoUtc': 'DateTime',
      'byteVector': 'List<int>', 'charVector': 'List<int>',
      'shortVector': 'List<int>', 'intVector': 'List<int>',
      'floatVector': 'List<double>',
      'flex': 'dynamic',
    };
    final fields = [
      for (final t in types.entries)
        '@Property(type: PropertyType.${t.key}) late ${t.value} ${t.key}P;',
    ];
    final code = section(
      await generate({
        'annotated.dart': library(
          '@Entity() class Annotated { int id = 0; ${fields.join()} '
          '@Property(type: PropertyType.byte, signed: false) int? unsigned; }',
        ),
      }),
      'Annotated',
    );
    for (final t in types.entries) {
      expect(
        code,
        contains(
          'value: entity.${t.key}P, objectBoxType: ObjectBoxType.${t.key}, '
          'onChanged',
        ),
      );
    }
    expect(
      code,
      contains('objectBoxType: ObjectBoxType.byte, isUnsigned: true,'),
    );
  });

  test('ids and final fields are read-only', () async {
    final code = section(
      await generate({
        'readonly.dart': library(
          '@Entity() class Readonly { @Id() int key = 0; final int f; '
          'Readonly(this.f); }',
        ),
      }),
      'Readonly',
    );
    expect(code, contains('id: entity.key,'));
    expect(code, contains("name: 'key'"));
    expect(code, contains("name: 'f'"));
    expect(code, isNot(contains('onChanged')));
  });

  test('leaves out what ObjectBox does not store', () async {
    final code = section(
      await generate({
        'unstored.dart': library('''
          enum Role { admin }
          @Entity() class Unstored {
            int id = 0;
            static int counter = 0;
            String _private = '';
            Role? unsupported;
            final int constant = 1;
            String get label => _private;
            @override int get hashCode => id;
          }'''),
      }),
      'Unstored',
    );
    expect(RegExp("name: '").allMatches(code), hasLength(1));
    expect(code, contains("name: 'id'"));
  });

  test('finds an id field in any case', () async {
    final code = await generate({
      'case.dart': library('@Entity() class Case { int ID = 0; }'),
    });
    expect(section(code, 'Case'), contains('id: entity.ID,'));
  });

  test('uses the real class of a generated entity', () async {
    final code = await generate({
      'real.dart': library('''
        abstract class Real { int get id; }
        @Entity(realClass: Real) class _Real implements Real {
          @override @Id(assignable: true) final int id;
          final String name;
          _Real(this.id, this.name);
        }'''),
    });
    expect(section(code, 'Real'), contains('store.box<Real>()'));
    expect(section(code, 'Real'), contains("name: 'name'"));
    expect(code, isNot(contains('_Real')));
  });

  test('escapes names with a dollar sign', () async {
    final code = await generate({
      'dollar.dart': library(
        r'@Entity() class A$B { int id = 0; int c$d = 0; }',
      ),
    });
    expect(code, contains(r"boxName: 'A\$B'"));
    expect(code, contains(r"name: 'c\$d'"));
    expect(code, contains(r'entity.c$d = value;'));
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

  test('ToMany reads the id field of its target', () async {
    final code = section(
      await generate({
        'ids.dart': library('''
          @Entity() class Target { @Id() int key = 0; }
          @Entity() class Owner { int id = 0; final many = ToMany<Target>(); }
        '''),
      }),
      'Owner',
    );
    expect(code, contains('ids: entity.many.map((e) => e.key).toList()'));
  });

  test('reads the box again for every refresh', () async {
    final code = section(
      await generate({
        'lazy.dart': library('@Entity() class Lazy { int id = 0; }'),
      }),
      'Lazy',
    );
    expect(code, contains('entityCounter: box.count,'));
    expect(
      code,
      contains('entityGetter: () => box.getAll().map(inspect).toList(),'),
    );
  });

  test('a build contains only the entities of its libraries', () async {
    await generate({
      'gone.dart': library('@Entity() class Gone { int id = 0; }'),
    });
    final code = await generate({
      'kept.dart': library('@Entity() class Kept { int id = 0; }'),
    });
    expect(code, contains('buildKeptInspectableBox(store)'));
    expect(code, isNot(contains('Gone')));
  });

  test('without entities the list is empty', () async {
    final code = await generate({'empty.dart': 'class Empty {}'});
    expect(code, contains('return [];'));
  });
}
