import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/highlited_text.dart';
import 'package:objectbox_inspector/src/common/inspector_row.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/inspectable_box.dart';

class BoxListTile extends StatelessWidget {
  final InspectableBox box;
  final String highlight;
  final VoidCallback onTap;

  const BoxListTile({
    super.key,
    required this.box,
    required this.onTap,
    this.highlight = '',
  });

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    return InspectorRow(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: HighlightedText(
              text: box.boxName,
              highlight: highlight,
              style: TextStyle(
                color: colors.text,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${box.maxEntities}',
            style: TextStyle(color: colors.muted, fontSize: 15),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 20, color: colors.muted),
        ],
      ),
    );
  }
}
