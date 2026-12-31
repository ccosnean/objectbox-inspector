import 'package:objectbox_inspector/src/models/inspectable_entity.dart';

/// A callback that is ment to get the entities from the box.
typedef EntityGetter = List<InspectableEntity> Function();

/// A class that represents an inspectable ObjectBox box.
///
/// The [InspectableBox] contains metadata about a box and provides access to its entities
/// through the [entityGetter] callback.
///
/// The [boxName] is the name of the box class (e.g. "Person", "Order").
/// The [maxEntities] represents the total count of entities in the box.
/// The [entityGetter] is a callback that returns the list of [InspectableEntity] objects
/// representing the entities in the box.
///
/// This class is typically instantiated by generated code from the objectbox_inspector_generator
/// package and used by the ObjectBox Inspector UI to display box contents.
class InspectableBox<T> {
  /// A callback that returns the list of [InspectableEntity] objects
  /// representing the entities in the box.
  final EntityGetter entityGetter;

  final int Function()? _entityCounter;
  final int _maxEntities;

  /// The total count of entities in the box.
  int get maxEntities => _entityCounter?.call() ?? _maxEntities;

  /// The name of the box class (e.g. "Person", "Order").
  final String boxName;

  /// Creates a new [InspectableBox] instance.
  ///
  /// The [entityGetter] is a callback that returns the list of [InspectableEntity] objects
  /// representing the entities in the box.
  /// It is called again to refresh the entities.
  /// The [entityCounter] is a callback that returns the current total count of entities
  /// in the box. Without it, [maxEntities] is a fixed total count.
  /// The [boxName] is the name of the box class (e.g. "Person", "Order").
  InspectableBox({
    required this.entityGetter,
    int Function()? entityCounter,
    int maxEntities = 0,
    required this.boxName,
  }) : _entityCounter = entityCounter,
       _maxEntities = maxEntities;
}
