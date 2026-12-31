import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

/// Tests named `KNOWN BUG: ...` pin down behaviour that is wrong today, so a
/// refactoring cannot change it by accident. When you fix the bug, change the
/// expectation and drop the prefix.

/// Wraps [child] in the minimum app needed to pump it.
Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

InspectableEntity entity(int id, [List<InspectableProperty> props = const []]) {
  return InspectableEntity(
    id: id,
    properties: [InspectableProperty<int>(name: 'id', value: id), ...props],
  );
}

InspectableProperty<T> prop<T>(
  String name,
  T? value, {
  ObjectBoxType? storedAs,
  bool isUnsigned = false,
  ValueChanged<dynamic>? onChanged,
}) {
  return InspectableProperty<T>(
    name: name,
    value: value,
    objectBoxType: storedAs,
    isUnsigned: isUnsigned,
    onChanged: onChanged,
  );
}

InspectableBox boxOf(String name, List<InspectableEntity> entities) {
  return InspectableBox(
    boxName: name,
    maxEntities: entities.length,
    entityGetter: () => entities,
  );
}

/// Captures what is written to the clipboard for the duration of a test.
List<String> captureClipboard(WidgetTester tester) {
  final copied = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return copied;
}

/// Sets the size of the screen in logical pixels for the duration of a test.
void setSize(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
