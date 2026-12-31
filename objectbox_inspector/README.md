# Objectbox Inspector for Objectbox

[![pub package](https://img.shields.io/pub/v/objectbox_inspector.svg)](https://pub.dev/packages/objectbox_inspector)

This package provides a visual interface for all the classes annotated with `@Entity` in [ObjectBox](https://pub.dev/packages/objectbox).

<p>
  <img src="./assets/entity.png" width="200" alt="An entity with its properties"/>
  <img src="./assets/editor.png" width="200" alt="Editing a flex property as JSON"/>
  <img src="./assets/filter.png" width="200" alt="Filtering entities"/>
  <img src="./assets/dark.png" width="200" alt="An entity in dark mode"/>
</p>

## Features

- [x] view boxes
- [x] auto navigate to related entities
- [x] view entities
- [x] Edit all non-relation & non-final entity properties
- [x] Query entities by fields

### Supported types

All types that ObjectBox can store can be viewed, edited and searched.

| Type | Editing | Searching |
| --- | --- | --- |
| `bool`, `String` | yes | equality, for strings also parts |
| `int`, `double` | within the limits of the `PropertyType`, including unsigned ones | equality and order |
| `DateTime` | in the precision and time zone that is stored | equality and order, for example `2026-03-14` for the whole day |
| `List<String>`, `List<int>`, `List<double>` and all lists of `dart:typed_data`, such as `Uint8List` | add, change and delete items | lists that contain an item |
| Flex properties, such as `Map<String, dynamic>` | as JSON | text in the JSON |

Every nullable property can be set to `null`, and searched for `null`.

Relations can be viewed and followed, but not edited or searched yet.

### Using the inspector

- Tap an entity to see its properties, and a property to edit it.
- Hold a property, or right-click it on a computer, to copy its value.
- Tap the filter button to show only the entities that match. Several filters can be combined.

## Usage

To use the Objectbox Inspector, you need to add the `objectbox_inspector` and [objectbox_inspector_generator](https://pub.dev/packages/objectbox_inspector_generator) dependency to your project.

> Note: Obviosly `objectbox` itself is required.

```yaml
dependencies:
  objectbox_inspector: latest

dev_dependencies:
  objectbox_inspector_generator: latest
```

After running `flutter pub get`, you can run the `objectbox_inspector` command to generate the inspector.

```zsh
flutter pub get
```

To generate the inspector data, run:

```zsh
dart run build_runner build --delete-conflicting-outputs
```

This will generate a `objectbox.inspector.g.dart` file in your project. That contains the necessary code to run the inspector.

## Example

```dart
final store = openStore(); // need the Store instance...

// ...
IconButton(
    onPressed: () => openObjectboxInspector(
        context,
        getInspectableBoxes(store),
    ),
    icon: const Icon(Icons.bug_report),
),
// ...
```

## Advanced relations preview

There might be a case where instead of the preview of the relation, you want to see the actual data.

Now for a `ToOne` relation you would get a default preview.

- `ToOne<User>(id: 1)`

To override this you can override the `@Entity`'s class `toString` method.

```dart
@Entity()
class User {
  @override
  String toString() => "User(id: $id)";
}
```

> Note: you cannot override the `ToMany` relation preview (for now).

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/cosneanuc2)
