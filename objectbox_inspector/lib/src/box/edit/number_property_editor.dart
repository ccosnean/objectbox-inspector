import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/number_field.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';

class NumberPropertyEditor extends StatefulWidget {
  final NumberFormat format;
  final bool isNullable;
  final num? initialValue;
  final ValueChanged<num?> onChanged;

  const NumberPropertyEditor({
    super.key,
    required this.format,
    required this.isNullable,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<NumberPropertyEditor> createState() => _NumberPropertyEditorState();
}

class _NumberPropertyEditorState extends State<NumberPropertyEditor> {
  late final controller = TextEditingController(
    text: switch (widget.initialValue) {
      null => '',
      final value => widget.format.format(value),
    },
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    if (text.isEmpty) {
      if (widget.isNullable) widget.onChanged(null);
    } else if (widget.format.validate(text) == null) {
      widget.onChanged(widget.format.parse(text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return NumberField(
      controller: controller,
      format: widget.format,
      isRequired: !widget.isNullable,
      autofocus: true,
      decoration: InputDecoration(hintText: widget.isNullable ? 'null' : null),
      onChanged: _onChanged,
    );
  }
}
