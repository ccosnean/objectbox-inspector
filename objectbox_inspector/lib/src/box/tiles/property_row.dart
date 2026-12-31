import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/edit_property.dart';
import 'package:objectbox_inspector/src/box/tiles/property_value.dart';
import 'package:objectbox_inspector/src/box_page_navigator.dart';
import 'package:objectbox_inspector/src/common/inspector_row.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';

/// A property of an entity.
///
/// Tapping it edits the value or follows the relation, holding it copies the
/// value.
class PropertyRow extends StatefulWidget {
  final InspectableProperty property;

  /// Called after the value was changed.
  final VoidCallback? onEdited;

  const PropertyRow({super.key, required this.property, this.onEdited});

  @override
  State<PropertyRow> createState() => _PropertyRowState();
}

class _PropertyRowState extends State<PropertyRow> {
  Future<void> _edit() async {
    final property = widget.property;
    final result = await editProperty(context, property);
    if (!result.wasChanged) return;

    property.value = result.value;
    property.onChanged?.call(result.value);
    if (!mounted) return;
    setState(() {});
    widget.onEdited?.call();
  }

  void _copy() {
    final property = widget.property;
    final value = property.valueText;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            'Copied ${property.name}: ${PropertyValue.textOf(property)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
  }

  /// What does not fit into the value: how many items there are, or that it
  /// cannot be edited.
  String? get _note {
    final property = widget.property;
    if (property.toManyRelation case final relation?) {
      return '${relation.ids.length}';
    }
    if (property.isRelation) return null;
    if (property.onChanged == null) return 'read only';
    final value = property.value;
    if (value is List && value.length > 5) return '${value.length}';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    final property = widget.property;
    final isLink = property.isRelation && property.targetIds.isNotEmpty;
    final width = MediaQuery.sizeOf(context).width;

    return Semantics(
      onLongPressHint: property.isRelation ? null : 'Copy',
      child: InspectorRow(
        onTap:
            property.isRelation
                ? isLink
                    ? () => BoxPageNavigator.push(
                      context,
                      property.targetBoxName,
                      property.targetIds,
                    )
                    : null
                : _edit,
        onLongPress: property.isRelation ? null : _copy,
        child: Row(
          children: [
            SizedBox(
              width: (width * 0.33).clamp(100, 240),
              child: Text(
                property.name,
                style: TextStyle(color: colors.muted, fontSize: 14),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: PropertyValue(property: property)),
            if (_note case final note?) ...[
              const SizedBox(width: 12),
              ConstrainedBox(
                // Leaves space for the value when the text size is large.
                constraints: BoxConstraints(maxWidth: width * 0.25),
                child: Text(
                  note,
                  style: TextStyle(color: colors.muted, fontSize: 13),
                ),
              ),
            ],
            if (isLink)
              Icon(Icons.chevron_right, size: 20, color: colors.accent),
          ],
        ),
      ),
    );
  }
}
