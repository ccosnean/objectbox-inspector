import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';

/// A text field for a number of the given [format].
class NumberField extends StatelessWidget {
  final TextEditingController controller;
  final NumberFormat format;
  final bool isRequired;
  final bool autofocus;
  final InputDecoration decoration;

  /// Also called for text that is not a valid number.
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;

  const NumberField({
    super.key,
    required this.controller,
    required this.format,
    required this.isRequired,
    this.autofocus = false,
    this.decoration = const InputDecoration(),
    required this.onChanged,
    this.onSubmitted,
  });

  void _changeSign() {
    final text = controller.text;
    controller.text = text.startsWith('-') ? text.substring(1) : '-$text';
    onChanged(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      style: InspectorTheme.fieldText,
      decoration: decoration.copyWith(
        // The number keyboard of iOS has no minus.
        prefixIcon:
            format.allowsNegative
                ? IconButton(
                  onPressed: _changeSign,
                  tooltip: 'Change sign',
                  icon: const Icon(Icons.exposure),
                )
                : null,
      ),
      keyboardType: TextInputType.numberWithOptions(
        signed: format.allowsNegative,
        decimal: format is DecimalFormat,
      ),
      inputFormatters: [
        // The decimal separator of the keyboard depends on the language.
        if (format is DecimalFormat)
          FilteringTextInputFormatter.deny(',', replacementString: '.'),
        TextInputFormatter.withFunction(
          (old, updated) =>
              format.typing.hasMatch(updated.text) ? updated : old,
        ),
      ],
      validator: (text) {
        if (text!.isEmpty && !isRequired) return null;
        return format.validate(text);
      },
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    );
  }
}
