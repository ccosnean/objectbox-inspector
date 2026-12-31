import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/search/filter_bar.dart';
import 'package:objectbox_inspector/src/box/search/filter_sheet.dart';
import 'package:objectbox_inspector/src/box/tiles/entity_list_tile.dart';
import 'package:objectbox_inspector/src/box/tiles/property_row.dart';
import 'package:objectbox_inspector/src/common/inspector_sheet.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_condition.dart';
import 'package:objectbox_inspector/src/models/search/inspectable_query.dart';

/// A page that displays the entities within a specific ObjectBox box.
///
/// The [BoxPage] takes an [InspectableBox] and displays its entities in a list.
/// Each entity is shown as a list tile that can be expanded to view its properties.
///
/// The [selectedIds] parameter can be used to highlight specific entities and
/// start the page at the first selected entity.
///
/// Example usage:
/// ```dart
/// BoxPage(
///   box: myInspectableBox,
///   selectedIds: [1, 2, 3],
/// )
/// ```
class BoxPage extends StatefulWidget {
  final InspectableBox box;
  final List<int> selectedIds;
  const BoxPage({super.key, required this.box, this.selectedIds = const []});

  @override
  State<BoxPage> createState() => _BoxPageState();
}

class _BoxPageState extends State<BoxPage> {
  ScrollController? controller;
  List<InspectableCondition> conditions = [];
  List<InspectableEntity> allEntities = [];
  List<InspectableEntity> entities = [];
  List<InspectableProperty> properties = [];

  /// The ids of the expanded entities, which stay expanded after a refresh.
  final expanded = <int>{};

  @override
  void initState() {
    super.initState();
    _loadEntities();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  /// Reads the entities from the box.
  void _loadEntities() {
    allEntities = widget.box.entityGetter();
    entities = _filter(conditions);
    // Conditions refer to these properties, so keep them once they are known.
    if (properties.isEmpty) {
      properties = allEntities.firstOrNull?.properties ?? [];
    }
  }

  List<InspectableEntity> _filter(List<InspectableCondition> conditions) =>
      InspectableQuery(conditions: conditions).execute(allEntities);

  void _setConditions(List<InspectableCondition> newConditions) {
    setState(() {
      conditions = newConditions;
      entities = _filter(conditions);
    });
  }

  void _refresh(BuildContext context) {
    setState(_loadEntities);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 1),
          content: Text('Refreshed'),
        ),
      );
  }

  /// Changes the condition at [index], or adds one.
  Future<void> _editCondition(BuildContext context, [int? index]) async {
    List<InspectableCondition> updated(InspectableCondition condition) =>
        index == null
            ? [...conditions, condition]
            : ([...conditions]..[index] = condition);

    final condition = await showInspectorSheet<InspectableCondition>(
      context,
      (_) => FilterSheet(
        boxName: widget.box.boxName,
        properties: properties,
        initial: index == null ? null : conditions[index],
        countMatches:
            (condition) =>
                '${_filter(updated(condition)).length} of '
                '${allEntities.length}',
      ),
    );
    if (condition != null && mounted) _setConditions(updated(condition));
  }

  void _toggle(BuildContext tile, int id) {
    // The line of an expanded entity stays at the top while its properties are
    // scrolled. Without them, scroll back to where it is.
    final group =
        tile.findAncestorRenderObjectOfType<RenderSliverMainAxisGroup>();
    final scrolled = group?.constraints.scrollOffset ?? 0;
    if (scrolled > 0) controller!.jumpTo(controller!.offset - scrolled);
    setState(() => expanded.remove(id) || expanded.add(id));
  }

  /// All entities are as high as each other until they are expanded.
  ScrollController _createController(double rowHeight, double pageHeight) {
    final index =
        widget.selectedIds.isEmpty
            ? 0
            : entities.indexWhere((e) => widget.selectedIds.contains(e.id));
    final last = entities.length * rowHeight - pageHeight;
    return ScrollController(
      initialScrollOffset: min(
        index * rowHeight,
        last,
      ).clamp(0, double.infinity),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InspectorTheme(child: Builder(builder: _buildPage));
  }

  Widget _buildPage(BuildContext context) {
    final colors = InspectorColors.of(context);
    final rowHeight = InspectorTheme.rowHeight(context);
    final count =
        conditions.isEmpty
            ? '${allEntities.length}'
            : '${entities.length} of ${allEntities.length}';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(widget.box.boxName, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            Text(
              count,
              style: TextStyle(
                color: colors.muted,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _refresh(context),
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          if (properties.isNotEmpty)
            IconButton(
              onPressed: () => _editCondition(context),
              tooltip: 'Add a filter',
              icon: const Icon(Icons.filter_list),
            ),
        ],
      ),
      body: Column(
        children: [
          if (conditions.isNotEmpty)
            FilterBar(
              conditions: conditions,
              onEdit: (index) => _editCondition(context, index),
              onRemove:
                  (index) => _setConditions([...conditions]..removeAt(index)),
            ),
          Expanded(
            child:
                entities.isEmpty
                    ? Center(
                      child: Text(
                        allEntities.isEmpty
                            ? 'This box is empty'
                            : 'Nothing matches these filters',
                        style: TextStyle(color: colors.muted),
                      ),
                    )
                    : LayoutBuilder(
                      builder:
                          (context, constraints) => CustomScrollView(
                            controller:
                                controller ??= _createController(
                                  rowHeight,
                                  constraints.maxHeight,
                                ),
                            slivers: [
                              ..._buildEntities(rowHeight),
                              SliverPadding(
                                padding: EdgeInsets.only(
                                  bottom: MediaQuery.paddingOf(context).bottom,
                                ),
                              ),
                            ],
                          ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(InspectableEntity entity) {
    return Builder(
      builder:
          (context) => EntityListTile(
            entity: entity,
            isSelected: widget.selectedIds.contains(entity.id),
            isExpanded: expanded.contains(entity.id),
            onTap: () => _toggle(context, entity.id),
          ),
    );
  }

  /// Boxes can be large, so only the expanded entities get slivers of their own.
  List<Widget> _buildEntities(double rowHeight) {
    final slivers = <Widget>[];
    void addCollapsed(int start, int end) {
      if (start == end) return;
      slivers.add(
        SliverFixedExtentList.builder(
          itemExtent: rowHeight,
          itemCount: end - start,
          itemBuilder: (context, index) => _buildTile(entities[start + index]),
        ),
      );
    }

    if (expanded.isEmpty) {
      addCollapsed(0, entities.length);
      return slivers;
    }

    var start = 0;
    for (final (index, entity) in entities.indexed) {
      if (!expanded.contains(entity.id)) continue;
      addCollapsed(start, index);
      start = index + 1;
      slivers.add(
        SliverMainAxisGroup(
          key: ValueKey(entity.id),
          slivers: [
            PinnedHeaderSliver(
              child: SizedBox(height: rowHeight, child: _buildTile(entity)),
            ),
            SliverList.builder(
              itemCount: entity.properties.length,
              itemBuilder:
                  (context, index) => PropertyRow(
                    // A refresh creates new properties.
                    key: ObjectKey(entity.properties[index]),
                    property: entity.properties[index],
                    // The value may also be shown in the line of the entity.
                    onEdited: () => setState(() {}),
                  ),
            ),
          ],
        ),
      );
    }
    addCollapsed(start, entities.length);
    return slivers;
  }
}
