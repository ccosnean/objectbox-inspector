import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/common/number_field.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';

/// Edits a list of numbers in the given [format], or of texts without one.
class ListPropertyEditor extends StatefulWidget {
  final NumberFormat? format;
  final List? initialValue;

  /// Called with a new list for every change.
  final ValueChanged<List> onChanged;

  const ListPropertyEditor({
    super.key,
    required this.format,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<ListPropertyEditor> createState() => _ListPropertyEditorState();
}

class _ListPropertyEditorState extends State<ListPropertyEditor> {
  final itemForm = GlobalKey<FormState>();
  final controller = TextEditingController();
  late final List items = [...?widget.initialValue];
  late bool isNull = widget.initialValue == null;

  /// The index of the item that is being changed.
  int? selected;

  /// Vectors can have thousands of items.
  int visibleCount = 50;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String _format(dynamic item) => widget.format?.format(item as num) ?? '$item';

  void _update(VoidCallback change) {
    setState(() {
      change();
      isNull = false;
      selected = null;
      controller.clear();
    });
    widget.onChanged(List.of(items));
  }

  void _submit() {
    if (!itemForm.currentState!.validate()) return;
    final text = controller.text;
    final item = widget.format?.parse(text) ?? text;
    _update(() {
      if (selected case final index?) {
        items[index] = item;
      } else {
        items.add(item);
      }
    });
  }

  /// Whether there is an item that was typed but not added yet. A text can also
  /// be changed to an empty one.
  bool get _isPending =>
      controller.text.isNotEmpty || (selected != null && widget.format == null);

  @override
  Widget build(BuildContext context) {
    // Part of the form of the sheet, so that saving includes a pending item.
    return FormField<void>(
      validator: (_) {
        if (!_isPending || itemForm.currentState!.validate()) return null;
        return 'Invalid item';
      },
      onSaved: (_) {
        if (_isPending) _submit();
      },
      builder:
          (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: SingleChildScrollView(child: _buildItems(context)),
                ),
              ),
              const SizedBox(height: 12),
              _buildField(context),
            ],
          ),
    );
  }

  Widget _buildItems(BuildContext context) {
    final colors = InspectorColors.of(context);
    if (items.isEmpty) {
      return Text(
        isNull ? 'null' : 'No items',
        style: TextStyle(color: colors.muted, fontSize: 14),
      );
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    const padding = EdgeInsets.symmetric(horizontal: 4, vertical: 8);
    final style = InspectorTheme.mono.copyWith(
      color: widget.format == null ? colors.string : colors.number,
    );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (index, item) in items.take(visibleCount).indexed)
          ChoiceChip(
            label: Text(_format(item)),
            labelStyle: style,
            shape: shape,
            side: BorderSide(
              color: index == selected ? colors.accent : colors.line,
            ),
            backgroundColor: colors.background,
            selectedColor: colors.tint,
            selected: index == selected,
            showCheckmark: false,
            padding: padding,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onSelected: (isSelected) {
              setState(() {
                selected = isSelected ? index : null;
                controller.text = isSelected ? _format(item) : '';
              });
            },
          ),
        if (items.length > visibleCount)
          ActionChip(
            label: Text('${items.length - visibleCount} more'),
            shape: shape,
            side: BorderSide.none,
            padding: padding,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: colors.field,
            onPressed: () => setState(() => visibleCount += 200),
          ),
      ],
    );
  }

  Widget _buildField(BuildContext context) {
    final colors = InspectorColors.of(context);
    final format = widget.format;
    final decoration = InputDecoration(
      hintText: selected == null ? 'New item' : 'Empty text',
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Form(
            key: itemForm,
            child:
                format == null
                    ? TextFormField(
                      controller: controller,
                      style: const TextStyle(fontSize: 16),
                      decoration: decoration,
                      onFieldSubmitted: (_) => _submit(),
                    )
                    : NumberField(
                      controller: controller,
                      format: format,
                      isRequired: true,
                      decoration: decoration,
                      onChanged: (_) {},
                      onSubmitted: _submit,
                    ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(selected == null ? 'Add' : 'Change'),
        ),
        if (selected case final index?)
          IconButton(
            onPressed: () => _update(() => items.removeAt(index)),
            tooltip: 'Delete item',
            color: colors.error,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
  }
}
