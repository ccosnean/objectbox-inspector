import 'package:flutter/material.dart';

class StringTextField extends StatelessWidget {
  final String? initialValue;
  final void Function(String) onChanged;
  const StringTextField({
    super.key,
    this.initialValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const ValueKey("String"),
      initialValue: initialValue,
      autofocus: true,
      style: const TextStyle(fontSize: 16),
      onChanged: onChanged,
    );
  }
}
