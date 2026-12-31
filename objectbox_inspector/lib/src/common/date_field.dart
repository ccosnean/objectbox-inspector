import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';

/// A text field for a date and time, which can also be picked.
class DateField extends StatelessWidget {
  final TextEditingController controller;
  final bool isUtc;
  final bool autofocus;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;

  /// Also called for text that is not a valid date.
  final ValueChanged<String> onChanged;

  const DateField({
    super.key,
    required this.controller,
    required this.isUtc,
    this.autofocus = false,
    this.decoration = const InputDecoration(),
    this.validator,
    required this.onChanged,
  });

  Future<void> _pick(BuildContext context) async {
    final text = controller.text;
    final current = DateText.tryParse(text, isUtc: isUtc)?.start;
    final first = DateTime(1);
    final last = DateTime(9999, 12, 31);
    final day = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: first,
      lastDate: last,
    );
    if (day == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current ?? DateTime(1)),
    );

    // Keep what cannot be picked, such as the seconds.
    var rest =
        current == null
            ? ''
            : text.trim().substring(text.trim().indexOf(RegExp(r'[ T]|$')));
    if (time != null) {
      final seconds = RegExp(r':\d{2}(:.*)$').firstMatch(rest)?[1] ?? '';
      rest =
          ' ${DateText.formatTime(DateTime(1, 1, 1, time.hour, time.minute))}$seconds';
    }
    controller.text = '${DateText.formatDay(day)}$rest';
    onChanged(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      style: InspectorTheme.fieldText,
      keyboardType: TextInputType.datetime,
      // On a phone, microseconds only fit in a second line.
      minLines: 1,
      maxLines: 2,
      inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
      decoration: decoration.copyWith(
        hintText: decoration.hintText ?? DateText.hint,
        suffixIcon: IconButton(
          onPressed: () => _pick(context),
          tooltip: 'Pick a date and time',
          icon: const Icon(Icons.calendar_month),
        ),
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
