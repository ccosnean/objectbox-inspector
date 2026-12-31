import 'package:flutter/material.dart';

class StringPropertyEditor extends StatefulWidget {
  final String? initialValue;
  final ValueChanged<String?> onChanged;

  const StringPropertyEditor({
    super.key,
    this.initialValue,
    required this.onChanged,
  });

  @override
  State<StringPropertyEditor> createState() => _StringPropertyEditorState();
}

class _StringPropertyEditorState extends State<StringPropertyEditor> {
  late final controller = TextEditingController(text: widget.initialValue);
  late bool isNull = widget.initialValue == null;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    widget.onChanged(text);
    // An empty text is not null.
    setState(() => isNull = false);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: 6,
      minLines: 1,
      autofocus: true,
      style: const TextStyle(fontSize: 16),
      onChanged: _onChanged,
      decoration: InputDecoration(
        hintText: isNull ? 'null' : 'Empty text',
        suffixIcon:
            controller.text.isEmpty
                ? null
                : IconButton(
                  onPressed: () {
                    controller.clear();
                    _onChanged('');
                  },
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear),
                ),
      ),
    );
  }
}
