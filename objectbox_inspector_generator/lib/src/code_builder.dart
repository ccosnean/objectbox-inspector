import 'dart:convert';

import 'package:build/build.dart';
import 'package:dart_style/dart_style.dart';
import 'package:glob/glob.dart';
import 'package:objectbox_inspector_generator/src/entity_info.dart';
import 'package:objectbox_inspector_generator/src/entity_parser.dart';
import 'package:pub_semver/pub_semver.dart';

/// Writes `lib/objectbox.inspector.g.dart` from the intermediate files of all
/// libraries.
class CodeBuilder extends Builder {
  @override
  final buildExtensions = const {
    r'$lib$': ['objectbox.inspector.g.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final files =
        await buildStep
              .findAssets(Glob('lib/**${EntityParser.intermediateExtension}'))
              .toList()
          ..sort();

    final libraries = <String, List<EntityInfo>>{};
    for (final file in files) {
      final json = jsonDecode(await buildStep.readAsString(file)) as List;
      final path = file.path
          .substring('lib/'.length)
          .replaceFirst(EntityParser.intermediateExtension, '.dart');
      libraries[path] = [
        for (final e in json) EntityInfo.fromJson(e as Map<String, dynamic>),
      ];
    }

    await buildStep.writeAsString(
      buildStep.allowedOutputs.single,
      generateCode(libraries),
    );
  }
}

/// Generates the inspector code for the entities in [libraries], which are
/// identified by their path in `lib`.
String generateCode(Map<String, List<EntityInfo>> libraries) {
  final entities = libraries.values.expand((e) => e).toList();
  final usesTypedData = entities
      .expand((e) => e.properties)
      .any((p) => RegExp(r'^(Int|Uint|Float)\d+List\b').hasMatch(p.type));

  final code = StringBuffer('''
// GENERATED CODE - DO NOT MODIFY BY HAND

${usesTypedData ? "import 'dart:typed_data';\n" : ''}
import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

''');
  for (final path in libraries.keys) {
    code.writeln("import '$path';");
  }
  code.writeln('''

List<InspectableBox> getInspectableBoxes(Store store) {
  return [${entities.map((e) => 'build${e.name}InspectableBox(store),').join()}];
}
''');
  for (final entity in entities) {
    code.writeln(_box(entity));
  }

  return DartFormatter(
    languageVersion: Version(3, 7, 0),
  ).format(code.toString());
}

String _box(EntityInfo entity) => '''
InspectableBox build${entity.name}InspectableBox(Store store) {
  final box = store.box<${entity.name}>();

  InspectableEntity inspect(${entity.name} entity) {
    return InspectableEntity(
      id: entity.${entity.idName},
      properties: [${entity.properties.map(_property).join()}],
    );
  }

  return InspectableBox(
    boxName: ${_literal(entity.name)},
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}
''';

String _property(PropertyInfo p) {
  final name = _literal(p.name);
  final field = 'entity.${p.name}';
  switch (p.kind) {
    case PropertyKind.toOne:
      return '''
InspectableProperty(
  name: $name,
  toOneRelation: ToOneRelation<${p.type}>(rel: $field),
),
''';
    case PropertyKind.toMany:
      return '''
InspectableProperty(
  name: $name,
  toManyRelation: ToManyRelation<${p.type}>(
    rel: $field,
    ids: $field.map((e) => e.${p.targetIdName}).toList(),
  ),
),
''';
    case PropertyKind.value:
      final onChanged =
          p.isEditable
              ? '''
  onChanged: (value) {
    $field = value;
    box.put(entity);
  },
'''
              : '';
      return '''
InspectableProperty<${p.type}>(
  name: $name,
  value: $field,
  objectBoxType: ObjectBoxType.${p.objectBoxType},
${p.isUnsigned ? '  isUnsigned: true,\n' : ''}$onChanged),
''';
  }
}

/// Identifiers can contain a `$`.
String _literal(String identifier) => "'${identifier.replaceAll(r'$', r'\$')}'";
