import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/date_field.dart';
import 'package:objectbox_inspector/src/models/date_text.dart';

/// Searches for a date as precise as it is entered: a date without a time
/// stands for the whole day.
class DateSearchField extends StatefulWidget {
  final bool isUtc;
  final DateText? initialValue;
  final ValueChanged<DateText?> onChanged;

  const DateSearchField({
    super.key,
    required this.isUtc,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<DateSearchField> createState() => _DateSearchFieldState();
}

class _DateSearchFieldState extends State<DateSearchField> {
  late final controller = TextEditingController(
    text: widget.initialValue?.text,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DateField(
      controller: controller,
      isUtc: widget.isUtc,
      decoration: const InputDecoration(
        hintText: 'YYYY-MM-DD hh:mm',
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        border: InputBorder.none,
      ),
      onChanged:
          (text) =>
              widget.onChanged(DateText.tryParse(text, isUtc: widget.isUtc)),
    );
  }
}
