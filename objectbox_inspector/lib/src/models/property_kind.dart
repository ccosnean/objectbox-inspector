import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';

/// The kinds of properties that are shown, edited and searched differently.
enum PropertyKind {
  string,
  int,
  double,
  boolean,
  date,
  stringList,
  intList,
  doubleList,
  flex;

  bool get isList =>
      this == stringList || this == intList || this == doubleList;

  /// Returns null for relations.
  static PropertyKind? of(InspectableProperty property) => switch (property
      .storedAs) {
    ObjectBoxType.string => string,
    ObjectBoxType.byte ||
    ObjectBoxType.short ||
    ObjectBoxType.char ||
    ObjectBoxType.int ||
    ObjectBoxType.long => int,
    ObjectBoxType.float || ObjectBoxType.double => double,
    ObjectBoxType.bool => boolean,
    ObjectBoxType.date ||
    ObjectBoxType.dateNano ||
    ObjectBoxType.dateUtc ||
    ObjectBoxType.dateNanoUtc => date,
    ObjectBoxType.stringVector => stringList,
    ObjectBoxType.byteVector ||
    ObjectBoxType.charVector ||
    ObjectBoxType.shortVector ||
    ObjectBoxType.intVector ||
    ObjectBoxType.longVector => intList,
    ObjectBoxType.floatVector || ObjectBoxType.doubleVector => doubleList,
    ObjectBoxType.flex => flex,
    null => null,
  };
}
