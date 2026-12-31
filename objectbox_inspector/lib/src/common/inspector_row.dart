import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

/// A row of a list, with a line below it.
class InspectorRow extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Widget child;

  const InspectorRow({
    super.key,
    this.onTap,
    this.onLongPress,
    this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    return Material(
      color: color ?? colors.background,
      shape: Border(bottom: BorderSide(color: colors.line)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // The right mouse button, as holding is unusual on a computer.
        onSecondaryTap: onLongPress,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: InspectorTheme.rowHeight(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: child,
          ),
        ),
      ),
    );
  }
}
