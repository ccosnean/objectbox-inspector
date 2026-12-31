import 'package:objectbox_inspector/src/models/property_kind.dart';

enum InspectableOperation {
  equal(supportedTypes: _single),
  notEqual(supportedTypes: _single),

  /// Part of a text, or an item of a list.
  contains(
    supportedTypes: [
      PropertyKind.string,
      PropertyKind.stringList,
      PropertyKind.intList,
      PropertyKind.doubleList,
      PropertyKind.flex,
    ],
  ),
  startsWith(supportedTypes: [PropertyKind.string]),
  endsWith(supportedTypes: [PropertyKind.string]),
  greaterThan(supportedTypes: _ordered),
  lessThan(supportedTypes: _ordered),
  greaterThanOrEqual(supportedTypes: _ordered),
  lessThanOrEqual(supportedTypes: _ordered),
  isNull(supportedTypes: PropertyKind.values, requiresValue: false),
  isNotNull(supportedTypes: PropertyKind.values, requiresValue: false);

  static const _ordered = [
    PropertyKind.int,
    PropertyKind.double,
    PropertyKind.date,
  ];
  static const _single = [
    PropertyKind.string,
    PropertyKind.boolean,
    ..._ordered,
  ];

  /// How a condition on a property of the given [kind] is written.
  String labelFor(PropertyKind kind) => switch (this) {
    equal => _ordered.contains(kind) ? '=' : 'is',
    notEqual => _ordered.contains(kind) ? '≠' : 'is not',
    contains => 'contains',
    startsWith => 'starts with',
    endsWith => 'ends with',
    greaterThan => '>',
    lessThan => '<',
    greaterThanOrEqual => '≥',
    lessThanOrEqual => '≤',
    isNull => 'is null',
    isNotNull => 'is not null',
  };

  final List<PropertyKind> supportedTypes;
  final bool requiresValue;

  const InspectableOperation({
    required this.supportedTypes,
    this.requiresValue = true,
  });

  static List<InspectableOperation> supporting(PropertyKind type) =>
      values.where((o) => o.supportedTypes.contains(type)).toList();
}
