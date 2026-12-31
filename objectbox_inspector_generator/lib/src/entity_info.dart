/// What the code generator needs to know about an entity class.
///
/// Converted to JSON to pass it from the parser to the code builder through the
/// build cache.
class EntityInfo {
  final String name;
  final String idName;
  final List<PropertyInfo> properties;

  EntityInfo({
    required this.name,
    required this.idName,
    required this.properties,
  });

  EntityInfo.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      idName = json['idName'] as String,
      properties = [
        for (final p in json['properties'] as List)
          PropertyInfo.fromJson(p as Map<String, dynamic>),
      ];

  Map<String, dynamic> toJson() => {
    'name': name,
    'idName': idName,
    'properties': [for (final p in properties) p.toJson()],
  };
}

enum PropertyKind { value, toOne, toMany }

class PropertyInfo {
  final PropertyKind kind;
  final String name;

  /// The Dart type of a value, or the target entity of a relation.
  final String type;

  /// The name of the `ObjectBoxType` of a value.
  final String? objectBoxType;
  final bool isUnsigned;
  final bool isEditable;

  /// The name of the ID field of the target entity, for a ToMany.
  final String? targetIdName;

  PropertyInfo({
    required this.kind,
    required this.name,
    required this.type,
    this.objectBoxType,
    this.isUnsigned = false,
    this.isEditable = false,
    this.targetIdName,
  });

  PropertyInfo.fromJson(Map<String, dynamic> json)
    : kind = PropertyKind.values.byName(json['kind'] as String),
      name = json['name'] as String,
      type = json['type'] as String,
      objectBoxType = json['objectBoxType'] as String?,
      isUnsigned = json['isUnsigned'] as bool,
      isEditable = json['isEditable'] as bool,
      targetIdName = json['targetIdName'] as String?;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'name': name,
    'type': type,
    'objectBoxType': objectBoxType,
    'isUnsigned': isUnsigned,
    'isEditable': isEditable,
    'targetIdName': targetIdName,
  };
}
