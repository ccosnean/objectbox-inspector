import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/number_field.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';

/// Searches for any number, even one that the property cannot store.
class NumberSearchField extends StatefulWidget {
  final NumberFormat format;

  /// A [num] or [BigInt].
  final Object? initialValue;
  final ValueChanged<Object?> onChanged;

  const NumberSearchField({
    super.key,
    required this.format,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<NumberSearchField> createState() => _NumberSearchFieldState();
}

class _NumberSearchFieldState extends State<NumberSearchField> {
  late final controller = TextEditingController(
    text: widget.initialValue?.toString(),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInteger = widget.format is IntegerFormat;
    return NumberField(
      controller: controller,
      format: widget.format,
      isRequired: false,
      decoration: InputDecoration(
        hintText: isInteger ? 'Int Value' : 'Double Value',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        border: InputBorder.none,
      ),
      onChanged:
          (text) => widget.onChanged(
            isInteger ? BigInt.tryParse(text) : double.tryParse(text),
          ),
    );
  }
}
