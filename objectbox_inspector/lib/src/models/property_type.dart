import 'dart:convert';
import 'dart:typed_data';

import 'package:objectbox_inspector/src/models/inspectable_property.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';
import 'package:objectbox_inspector/src/models/object_box_type.dart';

/// What the type of a property means for showing, editing and searching it.
extension PropertyType on InspectableProperty {
  bool get isNullable => type == 'dynamic' || type.endsWith('?');

  /// The Dart type without the `?` of a nullable type.
  String get dartType =>
      type.endsWith('?') ? type.substring(0, type.length - 1) : type;

  /// The [objectBoxType], or the default one for the Dart type in code that was
  /// generated before it was added.
  ObjectBoxType? get storedAs {
    if (toOneRelation != null || toManyRelation != null) return null;
    return objectBoxType ??
        switch (dartType) {
          'bool' => ObjectBoxType.bool,
          'int' => ObjectBoxType.long,
          'double' => ObjectBoxType.double,
          'String' => ObjectBoxType.string,
          'DateTime' => ObjectBoxType.date,
          'Int8List' || 'Uint8List' => ObjectBoxType.byteVector,
          'Int16List' || 'Uint16List' => ObjectBoxType.shortVector,
          'Int32List' || 'Uint32List' => ObjectBoxType.intVector,
          'Int64List' ||
          'Uint64List' ||
          'List<int>' => ObjectBoxType.longVector,
          'Float32List' => ObjectBoxType.floatVector,
          'Float64List' || 'List<double>' => ObjectBoxType.doubleVector,
          'List<String>' => ObjectBoxType.stringVector,
          'dynamic' => ObjectBoxType.flex,
          final t when t == 'Object' && isNullable => ObjectBoxType.flex,
          final t when t.startsWith('Map<') || t.startsWith('List<') =>
            ObjectBoxType.flex,
          _ => null,
        };
  }

  bool get isUtcDate =>
      storedAs == ObjectBoxType.dateUtc ||
      storedAs == ObjectBoxType.dateNanoUtc ||
      // Without the ObjectBox type, the value is the only hint.
      (objectBoxType == null && value is DateTime && value.isUtc as bool);

  bool get isNanoDate =>
      storedAs == ObjectBoxType.dateNano ||
      storedAs == ObjectBoxType.dateNanoUtc;

  /// The format of a number, or of the items of a list of numbers.
  NumberFormat? get numberFormat {
    IntegerFormat integer(int bits) =>
        IntegerFormat(bits, isSigned: !isUnsigned);

    if (RegExp(r'^(Int|Uint)(\d+)List$').firstMatch(dartType)
        case final match?) {
      return IntegerFormat(int.parse(match[2]!), isSigned: match[1] == 'Int');
    }
    return switch (storedAs) {
      ObjectBoxType.byte || ObjectBoxType.byteVector => integer(8),
      ObjectBoxType.short || ObjectBoxType.shortVector => integer(16),
      ObjectBoxType.char ||
      ObjectBoxType.charVector => const IntegerFormat(16, isSigned: false),
      ObjectBoxType.int || ObjectBoxType.intVector => integer(32),
      ObjectBoxType.long || ObjectBoxType.longVector => integer(64),
      ObjectBoxType.float ||
      ObjectBoxType.floatVector => const DecimalFormat(isFloat32: true),
      ObjectBoxType.double ||
      ObjectBoxType.doubleVector => const DecimalFormat(isFloat32: false),
      _ => null,
    };
  }

  /// The type and its limits, such as "Unsigned byte, 0 to 255".
  String get typeLabel {
    final stored = storedAs;
    final format = numberFormat;
    var label = switch (stored) {
      null => type,
      ObjectBoxType.stringVector => 'List of String',
      ObjectBoxType.flex => 'Flex, as JSON',
      ObjectBoxType.date || ObjectBoxType.dateUtc => 'Date',
      ObjectBoxType.dateNano || ObjectBoxType.dateNanoUtc => 'DateNano',
      _ when dartType.endsWith('List') => dartType,
      _ => stored.name.replaceFirst('Vector', ' vector'),
    };
    if (isUnsigned && label != dartType) label = 'unsigned $label';
    if (stored != null) label = label[0].toUpperCase() + label.substring(1);
    if (label.startsWith('Date')) {
      label += isUtcDate ? ', UTC' : ', local time';
    }
    return [label, if (format?.hint case final hint?) hint].join(', ');
  }

  /// Turns [items] into a list of the type of this property.
  List toTypedList(List items) => switch (dartType) {
    'Int8List' => Int8List.fromList(items.cast()),
    'Uint8List' => Uint8List.fromList(items.cast()),
    'Int16List' => Int16List.fromList(items.cast()),
    'Uint16List' => Uint16List.fromList(items.cast()),
    'Int32List' => Int32List.fromList(items.cast()),
    'Uint32List' => Uint32List.fromList(items.cast()),
    'Int64List' => Int64List.fromList(items.cast()),
    'Uint64List' => Uint64List.fromList(items.cast()),
    'Float32List' => Float32List.fromList(items.cast()),
    'Float64List' => Float64List.fromList(items.cast()),
    'List<int>' => List<int>.of(items.cast()),
    'List<double>' => List<double>.of(items.cast()),
    'List<String>' => List<String>.of(items.cast()),
    _ => throw ArgumentError.value(dartType, 'dartType', 'not a typed list'),
  };

  /// The [value] as text, for example to copy it.
  String get valueText {
    final value = this.value;
    if (storedAs == ObjectBoxType.flex) {
      return tryEncodeJson(value) ?? value.toString();
    }
    final format = numberFormat;
    if (format != null && value is num) return format.format(value);
    if (format != null && value is List<num>) {
      return value.map(format.format).toList().toString();
    }
    return value.toString();
  }
}

/// Returns null if [value] contains something that JSON does not support, such
/// as an infinite number.
String? tryEncodeJson(Object? value, {bool indent = false}) {
  try {
    return JsonEncoder.withIndent(indent ? '  ' : null).convert(value);
  } on JsonUnsupportedObjectError {
    return null;
  }
}
