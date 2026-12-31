import 'dart:typed_data';

import 'package:objectbox/objectbox.dart';

/// Sample data for the inspector. Has a property of every type that ObjectBox
/// supports, and each property is named after its type.
@Entity()
class Sensor {
  @Id()
  int id = 0;

  String name;

  bool? boolean;

  @Property(type: PropertyType.byte)
  int? byte;
  @Property(type: PropertyType.byte, signed: false)
  int? unsignedByte;
  @Property(type: PropertyType.short)
  int? short;
  @Property(type: PropertyType.short, signed: false)
  int? unsignedShort;
  @Property(type: PropertyType.char)
  int? char;
  @Property(type: PropertyType.int)
  int? integer;
  @Property(type: PropertyType.int, signed: false)
  int? unsignedInteger;
  int? long;
  @Property(signed: false)
  int? unsignedLong;

  @Property(type: PropertyType.float)
  double? float;
  double? doubleValue;

  @Property(type: PropertyType.date)
  DateTime? date;
  @Property(type: PropertyType.dateNano)
  DateTime? dateNano;
  @Property(type: PropertyType.dateUtc)
  DateTime? dateUtc;
  @Property(type: PropertyType.dateNanoUtc)
  DateTime? dateNanoUtc;

  List<String>? strings;
  List<int>? longs;
  List<double>? doubles;

  @Property(type: PropertyType.byteVector)
  List<int>? bytes;
  @Property(type: PropertyType.charVector)
  List<int>? chars;
  @Property(type: PropertyType.shortVector)
  List<int>? shorts;
  @Property(type: PropertyType.intVector)
  List<int>? integers;
  @Property(type: PropertyType.floatVector)
  List<double>? floats;

  Int8List? int8List;
  Uint8List? uint8List;
  Int16List? int16List;
  Uint16List? uint16List;
  Int32List? int32List;
  Uint32List? uint32List;
  Int64List? int64List;
  Uint64List? uint64List;
  Float32List? float32List;
  Float64List? float64List;

  Map<String, dynamic>? flexMap;
  List<dynamic>? flexList;
  List<Map<String, dynamic>>? flexMaps;
  @Property(type: PropertyType.flex)
  dynamic flexValue;

  Sensor({required this.name});
}
