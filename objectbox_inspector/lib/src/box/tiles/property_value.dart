import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box_page_navigator.dart';
import 'package:objectbox_inspector/src/box/tiles/relation_property_value.dart';
import 'package:objectbox_inspector/src/models/number_format.dart';
import 'package:objectbox_inspector/src/models/property_type.dart';

class PropertyValue extends StatelessWidget {
  final InspectableProperty property;
  const PropertyValue({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    if (property.toOneRelation != null) {
      return ToOneRelationshipPropertyValue(
        relation: property.toOneRelation!,
        onTap: () {
          BoxPageNavigator.push(
            context,
            property.toOneRelation!.targetBoxName,
            [property.toOneRelation!.rel.targetId],
          );
        },
      );
    }

    if (property.toManyRelation != null) {
      return ToManyRelationshipPropertyValue(
        relation: property.toManyRelation!,
        onTap: () {
          BoxPageNavigator.push(
            context,
            property.toManyRelation!.targetBoxName,
            property.toManyRelation!.ids,
          );
        },
      );
    }

    if (property.value != null && property.storedAs == ObjectBoxType.flex) {
      return FlexPropertyValue(property: property);
    }

    if (property.value is bool) {
      return BoolPropertyValue(value: property.value as bool);
    }

    if (property.value is int) {
      return NumberPropertyValue(text: property.valueText);
    }

    if (property.value is double) {
      return NumberPropertyValue(text: property.valueText);
    }

    if (property.value is String) {
      return StringPropertyValue(value: property.value as String);
    }

    if (property.value is DateTime) {
      return DatePropertyValue(value: property.value as DateTime);
    }

    if (property.value is List) {
      return ListPropertyValue(
        value: property.value as List,
        format: property.numberFormat,
      );
    }
    if (property.value == null) {
      return const NullPropertyValue();
    }

    return Text(property.value.toString(), style: tt.bodyLarge);
  }
}

class NullPropertyValue extends StatelessWidget {
  const NullPropertyValue({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Text(
      'null',
      style: tt.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: Colors.redAccent,
      ),
    );
  }
}

class BoolPropertyValue extends StatelessWidget {
  final bool value;
  const BoolPropertyValue({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Text(
      value.toString(),
      style: tt.bodyLarge?.copyWith(
        color: value ? Colors.blue : Colors.red,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class StringPropertyValue extends StatelessWidget {
  final String value;
  const StringPropertyValue({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Text(
      '"$value"',
      style: tt.bodyLarge?.copyWith(color: Colors.green.shade700),
    );
  }
}

class NumberPropertyValue extends StatelessWidget {
  final String text;
  const NumberPropertyValue({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Text(text, style: tt.titleMedium?.copyWith(color: Colors.blue));
  }
}

/// Shows any value that is not limited to one type as JSON.
class FlexPropertyValue extends StatelessWidget {
  final InspectableProperty property;
  const FlexPropertyValue({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final json = property.valueText;
    final isShort = json.length < 40;
    return Text(
      isShort ? json : tryEncodeJson(property.value, indent: true) ?? json,
      maxLines: 12,
      overflow: TextOverflow.ellipsis,
      style: tt.bodyMedium?.copyWith(
        fontFamily: 'monospace',
        color: Colors.teal,
      ),
    );
  }
}

class DatePropertyValue extends StatelessWidget {
  final DateTime value;
  const DatePropertyValue({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Text(
      value.toString(),
      style: tt.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: Colors.purple,
      ),
    );
  }
}

class ListPropertyValue extends StatefulWidget {
  final List<dynamic> value;

  /// The format of the items, if they are numbers.
  final NumberFormat? format;
  const ListPropertyValue({super.key, required this.value, this.format});

  @override
  State<ListPropertyValue> createState() => _ListPropertyValueState();
}

class _ListPropertyValueState extends State<ListPropertyValue> {
  /// Lists such as vectors and images can have thousands of items.
  int visibleCount = 20;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final value = widget.value;
    final isString = value is List<String>;
    final hidden = value.length - visibleCount;

    if (value.isEmpty) {
      return Text(
        '[]',
        style: tt.bodyLarge?.copyWith(
          color: cs.onSurface.withValues(alpha: 0.5),
        ),
      );
    }

    Widget item(String text, {required Color color, VoidCallback? onTap}) {
      return Material(
        color: cs.onSurface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isString ? 6 : 8,
              vertical: 2,
            ),
            child: Text(
              text,
              style: tt.bodyLarge?.copyWith(
                color: color,
                fontWeight: isString ? FontWeight.normal : FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final e in value.take(visibleCount))
          item(
            isString ? '"$e"' : widget.format?.format(e as num) ?? '$e',
            color: isString ? Colors.green : Colors.blue,
          ),
        if (hidden > 0)
          item(
            '$hidden more',
            color: cs.onSurface,
            onTap: () => setState(() => visibleCount += 200),
          ),
      ],
    );
  }
}
