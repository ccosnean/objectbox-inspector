import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';

/// Edits a flex property as JSON.
class FlexPropertyEditor extends StatefulWidget {
  /// The declared type, which can limit it to a map or a list.
  final String dartType;
  final bool isNullable;
  final Object? initialValue;
  final ValueChanged<Object?> onChanged;

  const FlexPropertyEditor({
    super.key,
    required this.dartType,
    required this.isNullable,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<FlexPropertyEditor> createState() => _FlexPropertyEditorState();
}

class _FlexPropertyEditorState extends State<FlexPropertyEditor> {
  late final String? initialText = tryEncodeJson(
    widget.initialValue,
    indent: true,
  );
  late final controller = TextEditingController(text: initialText);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Returns the value for the property, or throws a [FormatException] with a
  /// message for the user.
  Object? _parse(String text) {
    final Object? json;
    try {
      json = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException catch (e) {
      throw FormatException('Invalid JSON: ${e.message}');
    }
    if (json == null) {
      if (widget.isNullable) return null;
      throw const FormatException('Enter a value, null is not allowed');
    }

    final type = widget.dartType;
    if (type.startsWith('Map<')) {
      if (json is! Map<String, dynamic>) {
        throw const FormatException('Enter a JSON object like {"key": 1}');
      }
      return _toMap(json, type);
    }
    if (type.startsWith('List<')) {
      if (json is! List) {
        throw const FormatException('Enter a JSON array like [1, 2]');
      }
      if (type.startsWith('List<Map<')) {
        if (json.any((e) => e is! Map<String, dynamic>)) {
          throw const FormatException('Every item must be a JSON object');
        }
        final itemType = type.substring('List<'.length, type.length - 1);
        final maps = json.cast<Map<String, dynamic>>();
        return itemType == 'Map<String, Object>'
            ? [for (final map in maps) _toNonNullMap(map)]
            : [...maps];
      }
      if (type == 'List<Object>') {
        if (json.contains(null)) {
          throw const FormatException('The items cannot be null');
        }
        return json.cast<Object>().toList();
      }
    }
    return json;
  }

  Map<String, Object?> _toMap(Map<String, dynamic> map, String type) =>
      type == 'Map<String, Object>' ? _toNonNullMap(map) : map;

  Map<String, Object> _toNonNullMap(Map<String, dynamic> map) {
    if (map.containsValue(null)) {
      throw const FormatException('The values cannot be null');
    }
    return Map<String, Object>.from(map);
  }

  String? _validate(String text) {
    try {
      _parse(text);
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (initialText == null) {
      return Text(
        'This value cannot be edited, because JSON does not support it:\n'
        '${widget.initialValue}',
      );
    }

    return TextFormField(
      controller: controller,
      autofocus: true,
      minLines: 4,
      maxLines: 14,
      // Quotes would be replaced by typographic ones, which are not JSON.
      smartQuotesType: SmartQuotesType.disabled,
      smartDashesType: SmartDashesType.disabled,
      autocorrect: false,
      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
      decoration: const InputDecoration(
        helperText: 'JSON',
        errorMaxLines: 4,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      validator: (text) => _validate(text!),
      onChanged: (text) {
        if (_validate(text) == null) widget.onChanged(_parse(text));
      },
    );
  }
}
