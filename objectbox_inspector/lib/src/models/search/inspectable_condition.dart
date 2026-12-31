import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';

/// Will support more types in the future.
enum SupportedPropertyTypes {
  string(type: 'String'),
  int(type: 'int'),
  double(type: 'double'),
  boolean(type: 'bool');

  final String type;

  const SupportedPropertyTypes({required this.type});

  bool matches(InspectableProperty property) {
    return property.type == type || property.type == '$type?';
  }
}

class InspectableCondition {
  final InspectableProperty property;
  final InspectableOperation operation;
  final dynamic value;

  InspectableCondition({
    required this.property,
    required this.operation,
    required this.value,
  });

  bool matches(InspectableEntity entity) {
    final entityProperty = entity.properties.firstWhere(
      (p) => p.name == property.name,
    );

    final stored = entityProperty.value;

    if (operation == InspectableOperation.isNull) return stored == null;
    if (operation == InspectableOperation.isNotNull) return stored != null;

    // No value was entered yet.
    if (value == null) return true;
    if (stored == null) return operation == InspectableOperation.notEqual;

    return switch (operation) {
      InspectableOperation.equal => stored == value,
      InspectableOperation.notEqual => stored != value,
      InspectableOperation.contains => '$stored'.contains('$value'),
      InspectableOperation.startsWith => '$stored'.startsWith('$value'),
      InspectableOperation.endsWith => '$stored'.endsWith('$value'),
      InspectableOperation.greaterThan => stored > value,
      InspectableOperation.lessThan => stored < value,
      InspectableOperation.greaterThanOrEqual => stored >= value,
      InspectableOperation.lessThanOrEqual => stored <= value,
      InspectableOperation.isNull || InspectableOperation.isNotNull => true,
    };
  }

  @override
  bool operator ==(Object other) {
    if (other is InspectableCondition) {
      return property == other.property &&
          operation == other.operation &&
          value == other.value;
    }
    return false;
  }

  @override
  int get hashCode => property.hashCode ^ operation.hashCode ^ value.hashCode;
}
