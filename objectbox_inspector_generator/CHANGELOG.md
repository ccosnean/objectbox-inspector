## 3.0.0

Works with both ObjectBox 5 (5.3.1 or newer) and ObjectBox 6 (tested with 6.0.0-rc.2). Keep the version you have, and upgrade ObjectBox whenever you like.

To upgrade, update both packages together, then run `dart run build_runner build` again. Your own code does not have to change.

* Picks up added, changed and removed entities without `build_runner clean`.
* Fixes generated code that did not compile, for entities with:
  * getters without a setter,
  * a `ToMany` to an entity with a different ID field name,
  * a real class set by `@Entity(realClass: ...)`, such as with freezed.
* Leaves out fields that ObjectBox does not store.
* Requires `analyzer` 8.1.1, `build` 4.0.0 and `source_gen` 4.0.1 or newer, like the ObjectBox generator.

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

* Version bump for package synchronization.

## 1.0.2

* Adds search by field support.

## 1.0.1

* changes the minimum sdk version to 3.1.0

## 1.0.0

* Adds editing support.
* Imports `dart:typed_data`.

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

## 0.0.6

* updates the generator flutter version to 1.17.0
* provides some documentation

## 0.0.5

* minor fixes

## 0.0.4

* fixes dependency issues (adds the same version of objectbox)
* matches the version of objectbox_inspector

## 0.0.3

* updated the README.md

## 0.0.2

* lowers the minimum version of the SDK to 3.3.4

## 0.0.1

* initial version.
