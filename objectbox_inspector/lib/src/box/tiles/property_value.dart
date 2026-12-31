import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';

extension PropertyRelation on InspectableProperty {
  bool get isRelation => toOneRelation != null || toManyRelation != null;

  /// The ids of the entities that a relation refers to.
  List<int> get targetIds {
    final target = toOneRelation?.rel.targetId ?? 0;
    return toManyRelation?.ids ?? [if (target != 0) target];
  }

  String get targetBoxName =>
      (toOneRelation?.targetBoxName ?? toManyRelation?.targetBoxName)!;
}

/// The value of a property, shortened to fit into a row.
class PropertyValue extends StatelessWidget {
  final InspectableProperty property;
  const PropertyValue({super.key, required this.property});

  static String textOf(InspectableProperty property) {
    if (property.toManyRelation != null) return property.targetBoxName;
    if (property.toOneRelation case final relation?) {
      if (property.targetIds.isEmpty) return 'null';
      final preview = relation.rel.target.toString();
      return preview.contains('Instance of')
          ? '${relation.targetBoxName} ${relation.rel.targetId}'
          : preview;
    }

    final value = property.value;
    if (value == null) return 'null';
    if (property.storedAs == ObjectBoxType.flex) {
      return _cut(property.valueText);
    }
    if (value is String) return '"${_cut(value)}"';
    if (value is List) {
      final format = property.numberFormat;
      if (value.isEmpty) return '[]';
      return [
        for (final item in value.take(30))
          item is num && format != null
              ? format.format(item)
              : '"${_cut('$item')}"',
        if (value.length > 30) '…',
      ].join(', ');
    }
    return property.valueText;
  }

  /// Does not lay out long texts of which only the start is visible.
  static String _cut(String text) =>
      text.length > 300 ? '${text.substring(0, 300)}…' : text;

  static Color _colorOf(InspectableProperty property, InspectorColors colors) {
    final value = property.value;
    if (property.isRelation) {
      return property.targetIds.isEmpty ? colors.muted : colors.accent;
    }
    if (value == null) return colors.muted;
    if (property.storedAs == ObjectBoxType.flex) return colors.flex;
    return switch (value) {
      List(isEmpty: true) => colors.muted,
      String() || List<String>() => colors.string,
      DateTime() => colors.date,
      bool() || num() || List() => colors.number,
      _ => colors.text,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isShort = property.value is num || property.value is DateTime;
    return Text(
      textOf(property),
      // Numbers and dates are never cut off.
      maxLines: isShort ? null : 1,
      overflow: isShort ? null : TextOverflow.ellipsis,
      style: InspectorTheme.mono.copyWith(
        color: _colorOf(property, InspectorColors.of(context)),
      ),
    );
  }
}
