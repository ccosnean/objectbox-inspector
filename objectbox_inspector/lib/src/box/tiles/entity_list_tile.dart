import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/tiles/property_value.dart';
import 'package:objectbox_inspector/src/common/inspector_row.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

/// The line of an entity: its id and its first property.
class EntityListTile extends StatelessWidget {
  final InspectableEntity entity;

  /// Whether the relation that opened the page refers to this entity.
  final bool isSelected;
  final bool isExpanded;
  final VoidCallback onTap;

  const EntityListTile({
    super.key,
    required this.entity,
    required this.isSelected,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    // The id comes first.
    final property = entity.properties.elementAtOrNull(1);

    return Semantics(
      expanded: isExpanded,
      child: InspectorRow(
        color: isSelected || isExpanded ? colors.tint : null,
        onTap: onTap,
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 24),
              child: Text(
                '${entity.id}',
                style: InspectorTheme.mono.copyWith(color: colors.muted),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child:
                  property == null
                      ? const SizedBox()
                      : _title(property, colors),
            ),
            const SizedBox(width: 12),
            Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              size: 20,
              color: colors.muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(InspectableProperty property, InspectorColors colors) {
    final value = property.value;
    final muted = TextStyle(color: colors.muted, fontWeight: FontWeight.normal);
    return Text.rich(
      value is String
          ? TextSpan(text: value)
          // Without its name, most other values say little.
          : TextSpan(
            children: [
              TextSpan(text: '${property.name}  ', style: muted),
              TextSpan(
                text: PropertyValue.textOf(property),
                style: value == null && !property.isRelation ? muted : null,
              ),
            ],
          ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: colors.text,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
