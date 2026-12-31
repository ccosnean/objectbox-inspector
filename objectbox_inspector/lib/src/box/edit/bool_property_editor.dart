import 'package:flutter/material.dart';

class BoolPropertyEditor extends StatelessWidget {
  final bool? initialValue;
  final bool isNullable;
  final ValueChanged<bool?> onChanged;

  const BoolPropertyEditor({
    super.key,
    required this.initialValue,
    required this.isNullable,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: [
        for (final value in [true, false, if (isNullable) null])
          ButtonSegment(value: '$value', label: Text('$value')),
      ],
      selected: {'$initialValue'},
      onSelectionChanged:
          (selected) => onChanged(bool.tryParse(selected.single)),
    );
  }
}
