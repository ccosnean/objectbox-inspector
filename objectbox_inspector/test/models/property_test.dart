import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

class Plain {
  int id = 0;
}

class Named {
  int id = 0;
  @override
  String toString() => 'Named #$id';
}

void main() {
  test('type is the declared type, including nullability', () {
    expect(InspectableProperty<int>(name: 'p', value: 1).type, 'int');
    expect(InspectableProperty<int?>(name: 'p', value: 1).type, 'int?');
    expect(InspectableProperty<List<int>?>(name: 'p').type, 'List<int>?');
    expect(InspectableProperty<Uint8List?>(name: 'p').type, 'Uint8List?');
  });

  test('ToOne preview uses toString when it is overridden', () {
    final rel = ToOneRelation<Named>(rel: ToOne<Named>(target: Named()));
    expect(rel.previewString, 'Named #0');
    expect(rel.targetBoxName, 'Named');
  });

  test('ToOne preview of an unset relation', () {
    expect(ToOneRelation<Plain>(rel: ToOne<Plain>()).previewString, 'null');
  });

  test('ToMany preview shows type and count', () {
    final rel = ToManyRelation<Plain>(rel: ToMany<Plain>(), ids: [1, 2, 3]);
    expect(rel.previewString, 'ToMany<Plain>(3)');
    expect(rel.targetBoxName, 'Plain');
  });
}
