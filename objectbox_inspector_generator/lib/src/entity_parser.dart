import 'dart:convert';

import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';
import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector_generator/src/entity_info.dart';
import 'package:source_gen/source_gen.dart';

/// Finds the entities of a library and describes them in an intermediate file.
///
/// Follows the rules of the ObjectBox generator to decide which fields are
/// stored, and as which type.
class EntityParser extends Builder {
  static const intermediateExtension = '.objectbox_inspector.json';

  static const _package = 'objectbox';
  static const _entity = TypeChecker.typeNamed(Entity, inPackage: _package);
  static const _id = TypeChecker.typeNamed(Id, inPackage: _package);
  static const _property = TypeChecker.typeNamed(Property, inPackage: _package);
  static const _transient = TypeChecker.typeNamed(
    Transient,
    inPackage: _package,
  );

  @override
  final buildExtensions = const {
    '.dart': [intermediateExtension],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    // Skips part files, which are read together with their library.
    if (!await buildStep.resolver.isLibrary(buildStep.inputId)) return;

    final library = LibraryReader(await buildStep.inputLibrary);
    final entities = [
      for (final annotated in library.annotatedWith(_entity))
        if (annotated.element case final ClassElement element)
          _parse(element, annotated.annotation),
    ];
    if (entities.isEmpty) return;

    await buildStep.writeAsString(
      buildStep.inputId.changeExtension(intermediateExtension),
      jsonEncode(entities),
    );
  }

  EntityInfo _parse(ClassElement element, ConstantReader annotation) {
    final realClass = annotation.read('realClass');
    final idName = _idName(element);
    return EntityInfo(
      // The class can be generated, for example by freezed.
      name:
          realClass.isNull
              ? element.displayName
              : realClass.typeValue.element!.displayName,
      idName: idName,
      properties: [
        for (final field in element.fields)
          if (_parseField(field, element, idName) case final property?)
            property,
      ],
    );
  }

  /// Returns null if ObjectBox does not store [field].
  PropertyInfo? _parseField(
    FieldElement field,
    ClassElement element,
    String idName,
  ) {
    final name = field.displayName;
    // Annotations of a getter are not on the field it implies.
    final annotated = field.nonSynthetic;
    if (field.isStatic ||
        field.isPrivate ||
        _transient.hasAnnotationOfExact(annotated)) {
      return null;
    }

    final type = field.type;
    final typeName = type.element?.name;
    if (typeName == 'ToOne' || typeName == 'ToMany') {
      final target = (type as ParameterizedType).typeArguments.single.element;
      if (target is! ClassElement) return null;
      final isToMany = typeName == 'ToMany';
      return PropertyInfo(
        kind: isToMany ? PropertyKind.toMany : PropertyKind.toOne,
        name: name,
        type: target.displayName,
        targetIdName: isToMany ? _findIdName(target) ?? 'id' : null,
      );
    }

    // ObjectBox can only restore fields that it can set in some way.
    final isWritable = field.setter != null;
    final isConstructorParameter =
        element.unnamedConstructor?.formalParameters.any(
          (p) => p.displayName == name,
        ) ??
        false;
    if (!isWritable && !isConstructorParameter && name != idName) return null;

    final property = _property.firstAnnotationOfExact(annotated);
    final objectBoxType = _annotatedType(property) ?? _defaultType(type);
    if (objectBoxType == null) {
      log.info("Skipping property '$name': type '$type' is not supported.");
      return null;
    }

    return PropertyInfo(
      kind: PropertyKind.value,
      name: name,
      type: type.getDisplayString(),
      objectBoxType: objectBoxType,
      isUnsigned:
          name != idName &&
          property?.getField('signed')?.toBoolValue() == false,
      isEditable: isWritable && name != idName,
    );
  }

  String _idName(ClassElement element) {
    final name = _findIdName(element);
    if (name != null) return name;
    throw InvalidGenerationSourceError(
      "Entity '${element.displayName}' has no ID, "
      'add an int field annotated with @Id().',
      element: element,
    );
  }

  /// The name of the field annotated with `@Id()`, or else of the `int` field
  /// called "id" in any case.
  String? _findIdName(ClassElement element) {
    // With freezed, the fields are in a supertype.
    final fields = [
      ...element.fields,
      for (final type in element.allSupertypes) ...type.element.fields,
    ];
    for (final field in fields) {
      if (_id.hasAnnotationOfExact(field.nonSynthetic)) {
        return field.displayName;
      }
    }
    for (final field in fields) {
      if (field.type.isDartCoreInt &&
          field.displayName.toLowerCase() == 'id' &&
          !_transient.hasAnnotationOfExact(field.nonSynthetic)) {
        return field.displayName;
      }
    }
    return null;
  }

  String? _annotatedType(DartObject? property) {
    final index = property?.getField('type')?.getField('index')?.toIntValue();
    return index == null ? null : PropertyType.values[index].name;
  }

  /// The type that ObjectBox uses if there is none in a `@Property` annotation.
  String? _defaultType(DartType type) {
    if (type.isDartCoreInt) return 'long';
    if (type.isDartCoreString) return 'string';
    if (type.isDartCoreBool) return 'bool';
    if (type.isDartCoreDouble) return 'double';
    if (_isFlex(type)) return 'flex';
    if (type.isDartCoreList) {
      final item = (type as ParameterizedType).typeArguments.single;
      if (item.isDartCoreInt) return 'longVector';
      if (item.isDartCoreDouble) return 'doubleVector';
      if (item.isDartCoreString) return 'stringVector';
      return null;
    }
    return switch (type.element?.name) {
      'DateTime' => 'date',
      'Int8List' || 'Uint8List' => 'byteVector',
      'Int16List' || 'Uint16List' => 'shortVector',
      'Int32List' || 'Uint32List' => 'intVector',
      'Int64List' || 'Uint64List' => 'longVector',
      'Float32List' => 'floatVector',
      'Float64List' => 'doubleVector',
      _ => null,
    };
  }

  bool _isFlex(DartType type) {
    if (type is DynamicType) return true;
    if (type.isDartCoreObject) {
      return type.nullabilitySuffix == NullabilitySuffix.question;
    }
    if (type.isDartCoreList) {
      final item = (type as ParameterizedType).typeArguments.single;
      return _isAnything(item) || _isFlexMap(item);
    }
    return _isFlexMap(type);
  }

  bool _isFlexMap(DartType type) {
    if (!type.isDartCoreMap) return false;
    final [key, value] = (type as ParameterizedType).typeArguments;
    return key.isDartCoreString && _isAnything(value);
  }

  bool _isAnything(DartType type) =>
      type is DynamicType || type.isDartCoreObject;
}
