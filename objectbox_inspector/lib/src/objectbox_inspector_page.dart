import 'package:flutter/material.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';
import 'package:objectbox_inspector/src/box/tiles/box_list_tile.dart';
import 'package:objectbox_inspector/src/box_page_navigator.dart';
import 'package:objectbox_inspector/src/common/inspector_row.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

import 'models/inspectable_box.dart';

/// A page that displays a list of ObjectBox boxes and their entities for inspection.
///
/// The [ObjectboxInspectorPage] takes a list of [InspectableBox] objects that contain
/// the entity data to display. Each box is shown as a list tile that can be tapped
/// to view the entities within that box.
///
/// The boxes are typically generated using the `getInspectableBoxes()` function from
/// the objectbox.inspector.g.dart file.
///
/// Example usage:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (context) => ObjectboxInspectorPage(
///       boxes: getInspectableBoxes(store),
///     ),
///   ),
/// );
/// ```
class ObjectboxInspectorPage extends StatefulWidget {
  final List<InspectableBox> boxes;

  const ObjectboxInspectorPage({super.key, required this.boxes});

  @override
  State<ObjectboxInspectorPage> createState() => _ObjectboxInspectorPageState();
}

class _ObjectboxInspectorPageState extends State<ObjectboxInspectorPage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final boxes =
        widget.boxes
            .where(
              (box) => box.boxName.toLowerCase().contains(search.toLowerCase()),
            )
            .toList();

    return InspectorTheme(
      child: Builder(
        builder: (context) {
          final colors = InspectorColors.of(context);
          return Scaffold(
            appBar: AppBar(title: const Text('ObjectBox Inspector')),
            body: Column(
              children: [
                InspectorRow(
                  child: Center(
                    child: TextField(
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.search,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: 'Find a box',
                        prefixIcon: Icon(Icons.search, color: colors.muted),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (text) => setState(() => search = text.trim()),
                    ),
                  ),
                ),
                Expanded(
                  child:
                      boxes.isEmpty && search.isNotEmpty
                          ? Center(
                            child: Text(
                              'No box has that name',
                              style: TextStyle(color: colors.muted),
                            ),
                          )
                          : ListView.builder(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: boxes.length,
                            itemBuilder:
                                (context, index) => BoxListTile(
                                  box: boxes[index],
                                  highlight: search,
                                  onTap: () async {
                                    await BoxPageNavigator.push(
                                      context,
                                      boxes[index].boxName,
                                    );
                                    // The number of entities may have changed.
                                    if (mounted) setState(() {});
                                  },
                                ),
                          ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
