import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';
import 'package:objectbox_inspector/src/models/property_kind.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';

class InspectableCondition {
  final InspectableProperty property;
  final InspectableOperation operation;

  /// What to compare with: a [String], [num], [BigInt], [bool] or [DateText].
  /// Null if no value was entered yet.
  final dynamic value;

  InspectableCondition({
    required this.property,
    required this.operation,
    required this.value,
  });

  /// The condition as text, such as `age > 5`.
  String get label {
    final kind = PropertyKind.of(property)!;
    final value = this.value;
    return [
      property.name,
      operation.labelFor(kind),
      if (operation.requiresValue)
        switch (value) {
          DateText() => value.text,
          String() when kind != PropertyKind.flex => '"$value"',
          _ => '$value',
        },
    ].join(' ');
  }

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

    if (operation == InspectableOperation.contains) {
      if (entityProperty.storedAs == ObjectBoxType.flex) {
        return entityProperty.valueText.contains('$value');
      }
      if (stored is List) return stored.any((item) => _compare(item) == 0);
      return '$stored'.contains('$value');
    }

    if (operation == InspectableOperation.startsWith) {
      return '$stored'.startsWith('$value');
    }
    if (operation == InspectableOperation.endsWith) {
      return '$stored'.endsWith('$value');
    }

    final order = _compare(stored);
    if (operation == InspectableOperation.notEqual) return order != 0;
    if (order == null) return false;
    return switch (operation) {
      InspectableOperation.equal => order == 0,
      InspectableOperation.greaterThan => order > 0,
      InspectableOperation.lessThan => order < 0,
      InspectableOperation.greaterThanOrEqual => order >= 0,
      InspectableOperation.lessThanOrEqual => order <= 0,
      _ => throw StateError('$operation was handled above'),
    };
  }

  /// Compares [stored] with [value], like a [Comparator]. Returns null if they
  /// have no order, such as different types or NaN.
  int? _compare(Object stored) {
    final value = this.value;
    final format = property.numberFormat;

    if (value is DateText && stored is DateTime) {
      if (stored.isBefore(value.start)) return -1;
      return stored.isBefore(value.end) ? 0 : 1;
    }
    if (stored is int && format is IntegerFormat) {
      return format
          .interpret(stored)
          .compareTo(value is BigInt ? value : BigInt.from(value as num));
    }
    if (stored is num && value is num) {
      final other = format is DecimalFormat ? format.round(value) : value;
      if (stored == other) return 0;
      if (stored < other) return -1;
      return stored > other ? 1 : null;
    }
    return stored == value ? 0 : null;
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
