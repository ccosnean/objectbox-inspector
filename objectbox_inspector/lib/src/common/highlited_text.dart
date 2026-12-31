import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

/// Marks every occurrence of [highlight] in [text], ignoring case.
class HighlightedText extends StatelessWidget {
  final String text;
  final String highlight;
  final TextStyle? style;

  const HighlightedText({
    super.key,
    required this.text,
    required this.highlight,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final mark = TextStyle(
      backgroundColor: InspectorColors.of(context).searchMatch,
    );
    final spans = <TextSpan>[];
    if (highlight.isEmpty) {
      spans.add(TextSpan(text: text));
    } else {
      text.splitMapJoin(
        RegExp(RegExp.escape(highlight), caseSensitive: false),
        onMatch: (match) {
          spans.add(TextSpan(text: match[0], style: mark));
          return '';
        },
        onNonMatch: (rest) {
          if (rest.isNotEmpty) spans.add(TextSpan(text: rest));
          return '';
        },
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
