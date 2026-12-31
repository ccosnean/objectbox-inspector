## 3.0.0

Works with both ObjectBox 5 (5.3.1 or newer) and ObjectBox 6 (tested with 6.0.0-rc.2). Keep the version you have, and upgrade ObjectBox whenever you like.

To upgrade, update both packages together, then run `dart run build_runner build` again. Your own code does not have to change.

* Compact new design:
  * Every entity and every property is a single line. Tapping a property edits it in a sheet at the bottom of the screen, and holding it copies the value.
  * The line of an open entity stays visible while its properties are scrolled.
  * Active filters are shown above the entities. Adding one shows how many entities match while typing.
  * Boxes can be searched right away.
  * The inspector has its own colors, and follows only whether the app is light or dark.
* Supports editing all types that ObjectBox can store:
  * All lists of `dart:typed_data`, such as `Uint8List` and `Float32List`.
  * Flex properties, as JSON.
  * Numbers are checked against the limits of their `PropertyType`. Unsigned numbers are shown as such, instead of as negative numbers.
  * Dates keep their seconds, milliseconds, microseconds and UTC. They can also be typed.
  * List items can be changed in place.
* Supports searching dates, lists and flex properties.
* Shows large lists, such as vectors, in parts.
* Shows a `float` without rounding errors, so 0.1 instead of 0.10000000149011612.
* Removes the dependency on `date_field`.
* Adds a refresh button to boxes. Boxes also show current data and counts whenever they are opened, and are no longer all loaded when the inspector opens.
* Search:
  * Nullable properties can be searched.
  * A `null` value no longer matches every condition.
  * The value is emptied when another property is picked.
  * A `bool` condition no longer looks like `false` is selected before a value is picked.
* Editing:
  * Emptying a nullable number sets it to `null`. Other invalid numbers are reported instead of silently saving the old value.
  * Deleting one of several equal list items deletes the tapped one.
* Adds `InspectableProperty.objectBoxType` and `isUnsigned`.

## 2.1.2

* Bumps ObjectBox dependencies to 5.3.1.

## 2.1.1

* Fix crash when the box is empty.

## 2.1.0

* Bumps versions to latest.

## 2.0.1

* Re-release on pub.dev (no code changes).

## 2.0.0

* Sync with objectbox 5.0.0

## 1.0.8

* Improves GitHub Actions testing workflow.
* Fixes code alignment issues.

## 1.0.7

* Updated more pub points...

## 1.0.6

* Updates documentation to improve pub.dev points.

## 1.0.5

* Upgrades deprecated methods to their latest versions.

## 1.0.4

* Updates underlying packages to work with latest objectbox version.

## 1.0.3

* Fixes bug where optional types were not supported in the search.
* Adds search for box name.

## 1.0.2

* Adds search by field support.

## 1.0.1

* changes the minimum sdk version to 3.1.0

## 1.0.0

* Adds editing support.
* Adds copy to clipboard support.
* Changes UI to fit new capabilities.

## 0.0.10

* Fixes ui bugs to fit dark theme better.

## 0.0.9

* Adjusts ui to fit dark theme better.

## 0.0.8

* Updates demo picture to fit new ui.

## 0.0.7

* Fixes generator for older versions of the SDK
* Skips part files in generator to avoid falar errors.
* Fixes ToMany relation preview
* Updates the README.md
* Changes the UI of the entity list tile and makes it expandable

## 0.0.6

* updates the generator flutter version to 1.17.0
* provides some documentation

## 0.0.5

* minor fixes

## 0.0.4

* fixes dependency issues (adds the same version of objectbox)
* adds automatic scrolling to the selected first entity

## 0.0.3

* updated the README.md

## 0.0.2

* lowers the minimum version of the SDK to 3.3.4

## 0.0.1

* initial version.
