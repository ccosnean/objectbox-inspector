import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/box/edit/buttons/nullable_button.dart';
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
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: NumberField(
            controller: controller,
            format: widget.format,
            isRequired: !widget.isNullable,
            autofocus: true,
            decoration: InputDecoration(
              hintText: widget.isNullable ? 'null' : null,
              helperText: widget.format.hint,
              helperMaxLines: 2,
              errorMaxLines: 3,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            onChanged: _onChanged,
          ),
        ),
        if (widget.isNullable)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 4),
            child: NullableButton(
              isNull: controller.text.isEmpty,
              onPressed: () {
                controller.clear();
                FocusScope.of(context).unfocus();
                _onChanged('');
              },
            ),
          ),
      ],
    );
  }
}
