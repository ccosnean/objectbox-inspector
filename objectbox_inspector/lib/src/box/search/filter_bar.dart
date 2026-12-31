import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';

/// Shows the active conditions. Tapping one changes it.
class FilterBar extends StatelessWidget {
  final List<InspectableCondition> conditions;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onRemove;

  const FilterBar({
    super.key,
    required this.conditions,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 8,
          children: [
            for (final (index, condition) in conditions.indexed)
              InputChip(
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Text(
                    condition.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                labelStyle: TextStyle(color: colors.accent, fontSize: 14),
                backgroundColor: colors.tint,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                onPressed: () => onEdit(index),
                deleteIcon: Icon(Icons.close, size: 16, color: colors.accent),
                deleteButtonTooltipMessage: 'Remove filter',
                onDeleted: () => onRemove(index),
              ),
          ],
        ),
      ),
    );
  }
}
