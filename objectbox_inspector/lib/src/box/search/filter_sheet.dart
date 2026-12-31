import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/search/fields/bool_field.dart';
import 'package:objectbox_inspector/src/box/search/fields/date_search_field.dart';
import 'package:objectbox_inspector/src/box/search/fields/number_search_field.dart';
import 'package:objectbox_inspector/src/box/search/fields/string_text_field.dart';
import 'package:objectbox_inspector/src/common/inspector_sheet.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/property_kind.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_operation.dart';

/// Lets the user pick a condition, and returns it.
class FilterSheet extends StatefulWidget {
  final String boxName;
  final List<InspectableProperty> properties;

  /// The condition to change, or null to add one.
  final InspectableCondition? initial;

  /// How many entities would be shown with a condition, such as "1 of 3".
  final String Function(InspectableCondition condition) countMatches;

  const FilterSheet({
    super.key,
    required this.boxName,
    required this.properties,
    this.initial,
    required this.countMatches,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late final properties = [
    for (final property in widget.properties)
      if (PropertyKind.of(property) != null) property,
  ];
  // Usually, one does not search for the id, which comes first.
  late InspectableProperty property =
      widget.initial?.property ??
      properties.elementAtOrNull(1) ??
      properties.first;
  late InspectableOperation operation =
      widget.initial?.operation ?? operations.first;
  late dynamic value = widget.initial?.value;

  PropertyKind get kind => PropertyKind.of(property)!;

  List<InspectableOperation> get operations =>
      InspectableOperation.supporting(kind);

  void _pickProperty(InspectableProperty? picked) {
    if (picked == null || picked == property) return;
    setState(() {
      property = picked;
      value = null;
      if (!operations.contains(operation)) operation = operations.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = InspectorColors.of(context);
    final condition = InspectableCondition(
      property: property,
      operation: operation,
      value: value,
    );
    final isComplete = !operation.requiresValue || value != null;

    return InspectorSheet(
      title: 'Filter ${widget.boxName}',
      leading: Text(
        isComplete ? '${widget.countMatches(condition)} match' : '',
        style: TextStyle(color: colors.muted, fontSize: 14),
      ),
      buttons: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: colors.text),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed:
              isComplete ? () => Navigator.pop(context, condition) : null,
          child: const Text('Apply'),
        ),
      ],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: _Labeled(
                    'Property',
                    _Dropdown(
                      value: property,
                      items: {for (final p in properties) p: p.name},
                      onChanged: _pickProperty,
                    ),
                  ),
                ),
                Expanded(
                  child: _Labeled(
                    'Condition',
                    _Dropdown(
                      value: operation,
                      items: {for (final o in operations) o: o.labelFor(kind)},
                      onChanged: (o) => setState(() => operation = o!),
                    ),
                  ),
                ),
              ],
            ),
            if (operation.requiresValue) ...[
              const SizedBox(height: 12),
              _Labeled(
                'Value',
                KeyedSubtree(
                  // Start with an empty field when another property is picked.
                  key: ValueKey(property.name),
                  child: _buildField(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField() {
    void onChanged(dynamic value) => setState(() => this.value = value);

    switch (kind) {
      case PropertyKind.string || PropertyKind.stringList || PropertyKind.flex:
        return StringTextField(initialValue: value, onChanged: onChanged);
      case PropertyKind.boolean:
        return BoolField(initialValue: value, onChanged: onChanged);
      case PropertyKind.date:
        return DateSearchField(
          isUtc: property.isUtcDate,
          initialValue: value,
          onChanged: onChanged,
        );
      case PropertyKind.int ||
          PropertyKind.intList ||
          PropertyKind.double ||
          PropertyKind.doubleList:
        return NumberSearchField(
          format: property.numberFormat!,
          initialValue: value,
          onChanged: onChanged,
        );
    }
  }
}

class _Labeled extends StatelessWidget {
  final String label;
  final Widget child;

  const _Labeled(this.label, this.child);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            color: InspectorColors.of(context).muted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  final T value;
  final Map<T, String> items;
  final ValueChanged<T?> onChanged;

  const _Dropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: InspectorColors.of(context).field,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: InspectorColors.of(context).field,
          borderRadius: BorderRadius.circular(8),
          onChanged: onChanged,
          items: [
            for (final MapEntry(key: item, value: label) in items.entries)
              DropdownMenuItem(
                value: item,
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ),
    );
  }
}
