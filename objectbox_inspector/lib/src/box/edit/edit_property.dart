import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/edit/bool_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/date_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/edit_result.dart';
import 'package:objectbox_inspector/src/box/edit/flex_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/list_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/number_property_editor.dart';
import 'package:objectbox_inspector/src/box/edit/string_property_editor.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';
import 'package:objectbox_inspector/src/models/property_kind.dart';

Future<EditResult> editProperty<T>(
  BuildContext context,
  InspectableProperty<T> property,
) async {
  final result = await showDialog<EditResult>(
    context: context,
    builder: (context) => EditPropertyAlert<T>(property: property),
  );

  return result ?? EditResult(value: null, wasChanged: false);
}

class EditPropertyAlert<T> extends StatefulWidget {
  final InspectableProperty<T> property;

  const EditPropertyAlert({super.key, required this.property});

  @override
  State<EditPropertyAlert> createState() => _EditPropertyAlertState();
}

class _EditPropertyAlertState extends State<EditPropertyAlert> {
  final formKey = GlobalKey<FormState>();
  dynamic value;

  @override
  void initState() {
    super.initState();

    value = widget.property.value;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return AlertDialog(
      title: Text(widget.property.name),
      // Long values and the keyboard may leave too little space.
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      content: SizedBox(
        width: 400,
        child: Form(
          key: formKey,
          child: EditPropertyValue(
            property: widget.property,
            initialValue: value,
            onChanged: (newValue) {
              value = newValue;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, EditResult(value: value, wasChanged: false));
          },
          style: TextButton.styleFrom(foregroundColor: cs.secondary),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            formKey.currentState!.save();
            Navigator.pop(context, EditResult(value: value, wasChanged: true));
          },
          child: Text(
            "Save",
            style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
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
          isNullable: isNullable,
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
          isNullable: isNullable,
          initialValue: initialValue as List?,
          onChanged:
              (items) =>
                  onChanged(items == null ? null : property.toTypedList(items)),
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
