import 'package:flutter/material.dart';
import 'package:objectbox_inspector/src/box/edit/buttons/nullable_button.dart';
import 'package:objectbox_inspector/src/common/number_field.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';

/// Edits a list of numbers or strings.
class ListPropertyEditor extends StatefulWidget {
  /// The format of the items, or null if they are strings.
  final NumberFormat? format;
  final bool isNullable;
  final List? initialValue;

  /// Called with a new list for every change.
  final ValueChanged<List?> onChanged;

  const ListPropertyEditor({
    super.key,
    required this.format,
    required this.isNullable,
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

  /// The item that is edited, or null to add a new one.
  int? selected;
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final format = widget.format;
    final decoration = InputDecoration(
      hintText: 'Add new item',
      helperText: format?.hint,
      helperMaxLines: 2,
      errorMaxLines: 3,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      suffixIcon: IconButton(
        onPressed: _submit,
        tooltip: selected == null ? 'Add item' : 'Change item',
        icon: Icon(selected == null ? Icons.add : Icons.check),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Part of the form of the dialog, so that saving also includes an item
        // that was typed but not added yet.
        FormField<void>(
          validator: (_) {
            if (controller.text.isEmpty) return null;
            return itemForm.currentState!.validate() ? null : 'Invalid item';
          },
          onSaved: (_) {
            if (controller.text.isNotEmpty) _submit();
          },
          builder:
              (_) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Form(
                      key: itemForm,
                      child:
                          format == null
                              ? TextFormField(
                                controller: controller,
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
                  if (widget.isNullable)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, top: 4),
                      child: NullableButton(
                        isNull: isNull,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          setState(() {
                            items.clear();
                            selected = null;
                            isNull = true;
                            controller.clear();
                          });
                          widget.onChanged(null);
                        },
                      ),
                    ),
                ],
              ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            isNull ? 'null' : '${items.length} items',
            style: tt.bodySmall,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (index, item) in items.take(visibleCount).indexed)
              InputChip(
                label: Text(_format(item), style: tt.bodyMedium),
                selected: index == selected,
                showCheckmark: false,
                onPressed: () {
                  setState(() {
                    selected = index == selected ? null : index;
                    controller.text = selected == null ? '' : _format(item);
                  });
                },
                deleteIcon: Icon(Icons.delete, color: cs.error),
                onDeleted: () => _update(() => items.removeAt(index)),
              ),
            if (items.length > visibleCount)
              ActionChip(
                label: Text('${items.length - visibleCount} more'),
                onPressed: () => setState(() => visibleCount += 200),
              ),
          ],
        ),
      ],
    );
  }
}
