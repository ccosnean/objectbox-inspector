import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

Future<T?> showInspectorSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: InspectorColors.of(context).background,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: builder,
  );
}

/// The content of a sheet at the bottom of the screen, above the keyboard.
class InspectorSheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  /// Has to scroll by itself when there is too little space for it.
  final Widget child;

  /// At the start of the row with the [buttons].
  final Widget? leading;
  final List<Widget> buttons;

  const InspectorSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.child,
    this.leading,
    required this.buttons,
  });

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    final mq = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + mq.viewInsets.bottom + mq.padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(color: colors.muted, fontSize: 13),
                      ),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 12),
          Flexible(child: child),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: leading,
                ),
              ),
              for (final button in buttons) ...[
                const SizedBox(width: 8),
                button,
              ],
            ],
          ),
        ],
      ),
    );
  }
}
