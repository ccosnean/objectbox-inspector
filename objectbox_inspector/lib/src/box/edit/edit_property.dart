import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/bool_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/date_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/edit_result.dart';
import 'package:objectbox_inspector/src/box/edit/flex_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/list_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/number_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/string_property_editor.dart';
import 'package:objectbox_inspector/src/common/inspector_sheet.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';
import 'package:objectbox_inspector/src/models/property_kind.dart';

Future<EditResult> editProperty(
  BuildContext context,
  InspectableProperty property,
) async {
  final result = await showInspectorSheet<EditResult>(
    context,
    (context) => EditPropertySheet(property: property),
  );

  return result ?? EditResult(value: null, wasChanged: false);
}

class EditPropertySheet extends StatefulWidget {
  final InspectableProperty property;

  const EditPropertySheet({super.key, required this.property});

  @override
  State<EditPropertySheet> createState() => _EditPropertySheetState();
}

class _EditPropertySheetState extends State<EditPropertySheet> {
  final formKey = GlobalKey<FormState>();
  late dynamic value = widget.property.value;
  bool isCopied = false;

  void _close(dynamic value) =>
      Navigator.pop(context, EditResult(value: value, wasChanged: true));

  void _save() {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();
    _close(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    final property = widget.property;
    final kind = PropertyKind.of(property);
    final isEditable = property.onChanged != null && kind != null;
    final isBool = kind == PropertyKind.boolean;

    Widget content =
        isEditable
            ? EditPropertyValue(
              property: property,
              initialValue: property.value,
              // There is nothing to type, so picking a value is enough.
              onChanged: isBool ? _close : (newValue) => value = newValue,
            )
            : _ReadOnlyValue(property: property);
    // The editor of lists scrolls only its items.
    final scrollsItself = isEditable && kind.isList;
    if (!scrollsItself) content = SingleChildScrollView(child: content);

    return InspectorSheet(
      title: property.name,
      subtitle: '${property.typeLabel}${isEditable ? '' : ', read only'}',
      action: TextButton.icon(
        onPressed: () {
          Clipboard.setData(ClipboardData(text: property.valueText));
          setState(() => isCopied = true);
        },
        icon: Icon(isCopied ? Icons.check : Icons.content_copy, size: 18),
        label: Text(isCopied ? 'Copied' : 'Copy'),
      ),
      leading:
          isEditable && property.isNullable && !isBool && property.value != null
              ? TextButton(
                onPressed: () => _close(null),
                style: TextButton.styleFrom(
                  foregroundColor: colors.muted,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: const Text('Set to null'),
              )
              : null,
      buttons: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: colors.text),
          child: Text(isEditable ? 'Cancel' : 'Close'),
        ),
        if (isEditable && !isBool)
          FilledButton(onPressed: _save, child: const Text('Save')),
      ],
      child: Form(key: formKey, child: content),
    );
  }
}

class _ReadOnlyValue extends StatelessWidget {
  final InspectableProperty property;

  const _ReadOnlyValue({required this.property});

  @override
  Widget build(BuildContext context) {
    final isFlex = PropertyKind.of(property) == PropertyKind.flex;
    final json = isFlex ? tryEncodeJson(property.value, indent: true) : null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: InspectorColors.of(context).field,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectableText(
        json ?? property.valueText,
        style: InspectorTheme.mono.copyWith(fontSize: 15),
      ),
    );
  }
}

/// The editor for the type of [property].
class EditPropertyValue extends StatelessWidget {
  final InspectableProperty property;
  final dynamic initialValue;
  final ValueChanged<dynamic> onChanged;

  const EditPropertyValue({
    super.key,
    required this.property,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isNullable = property.isNullable;
    switch (PropertyKind.of(property)) {
      case PropertyKind.string:
        return StringPropertyEditor(
          initialValue: initialValue as String?,
          onChanged: onChanged,
        );
      case PropertyKind.boolean:
        return BoolPropertyEditor(
          isNullable: isNullable,
          initialValue: initialValue as bool?,
          onChanged: onChanged,
        );
      case PropertyKind.int || PropertyKind.double:
        return NumberPropertyEditor(
          format: property.numberFormat!,
          isNullable: isNullable,
          initialValue: initialValue as num?,
          onChanged: onChanged,
        );
      case PropertyKind.date:
        return DatePropertyEditor(
          isUtc: property.isUtcDate,
          isNano: property.isNanoDate,
          isNullable: isNullable,
          initialValue: initialValue as DateTime?,
          onChanged: onChanged,
        );
      case PropertyKind.stringList ||
          PropertyKind.intList ||
          PropertyKind.doubleList:
        return ListPropertyEditor(
          format: property.numberFormat,
          initialValue: initialValue as List?,
          onChanged: (items) => onChanged(property.toTypedList(items)),
        );
      case PropertyKind.flex:
        return FlexPropertyEditor(
          dartType: property.dartType,
          isNullable: isNullable,
          initialValue: initialValue,
          onChanged: onChanged,
        );
      case null:
        return Text('Unsupported type for editing ${property.type}');
    }
  }
}
