/// The type that ObjectBox stores a property as.
///
/// Different types can have the same Dart type: an `int`, for example, can be
/// stored as a [byte] or as a [long].
enum ObjectBoxType {
  bool,
  byte,
  short,
  char,
  int,
  long,
  float,
  double,
  string,
  date,
  dateNano,
  dateUtc,
  dateNanoUtc,
  byteVector,
  charVector,
  shortVector,
  intVector,
  longVector,
  floatVector,
  doubleVector,
  stringVector,
  flex,
}
