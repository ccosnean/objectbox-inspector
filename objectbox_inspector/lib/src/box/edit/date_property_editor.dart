import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/box/edit/buttons/nullable_button.dart';
import 'package:objectbox_inspector/src/common/date_field.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';

class DatePropertyEditor extends StatefulWidget {
  final bool isUtc;

  /// Whether the date is stored in nanoseconds instead of milliseconds.
  final bool isNano;
  final bool isNullable;
  final DateTime? initialValue;
  final ValueChanged<DateTime?> onChanged;

  const DatePropertyEditor({
    super.key,
    required this.isUtc,
    required this.isNano,
    required this.isNullable,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<DatePropertyEditor> createState() => _DatePropertyEditorState();
}

class _DatePropertyEditorState extends State<DatePropertyEditor> {
  /// The highest number of microseconds that fits in 64 bits as nanoseconds.
  static const _maxNanoMicros = 9223372036854775;

  late final controller = TextEditingController(
    text: switch (widget.initialValue) {
      null => '',
      final value => DateText.format(value),
    },
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String? _validate(String text) {
    if (text.isEmpty && widget.isNullable) return null;
    final date = DateText.tryParse(text, isUtc: widget.isUtc)?.start;
    if (date == null) return 'Enter a valid date like ${DateText.hint}';
    if (!widget.isNano && date.microsecond != 0) {
      return 'Only milliseconds are stored, use up to 3 decimals';
    }
    if (widget.isNano && date.microsecondsSinceEpoch.abs() > _maxNanoMicros) {
      return 'Enter a year from 1678 to 2261';
    }
    return null;
  }

  void _onChanged(String text) {
    if (_validate(text) == null) {
      widget.onChanged(DateText.tryParse(text, isUtc: widget.isUtc)?.start);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DateField(
            controller: controller,
            isUtc: widget.isUtc,
            decoration: InputDecoration(
              hintText: widget.isNullable ? 'null' : null,
              helperText: widget.isUtc ? 'UTC' : 'Local time',
              errorMaxLines: 3,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (text) => _validate(text!),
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
