To release new version:

- bump the version of `objectbox_inspector/pubspec.yaml`
- Add a changelog to `objectbox_inspector/CHANGELOG.MD`

- bump the version of `objectbox_inspector_generator/pubspec.yaml`
- Add a changelog to `objectbox_inspector_generator/CHANGELOG.MD`

- commit all changes (and add a commit message describing the change)
- add a git tag (with the versions in the pubspec.yaml) in the format `vX.X.X`.

- push to `main`.

NOTE:
    Keep the versions between `objectbox_inspector` & `objectbox_inspector_generator` the same.

Pushing the tag runs all tests, publishes both packages to pub.dev, and then creates a GitHub release with the changelog entries of this version. Nothing is published if a test fails, or if a package does not have this version in its `pubspec.yaml` and `CHANGELOG.md`.

If a job fails after that, open the run on the Actions page and pick "Re-run failed jobs". This continues where it stopped.

## Tests

```bash
(cd objectbox_inspector && flutter test)
(cd objectbox_inspector_generator && dart test)
# With a real ObjectBox store, needs the native library:
(cd example && flutter pub get && ../tool/fetch_objectbox_lib.sh && flutter test)
```

Tests named `KNOWN BUG: ...` pin down behaviour that is wrong today. When you fix the bug, change the expectation and drop the prefix.

## New ObjectBox versions

The "Watch ObjectBox" workflow tests the packages against the latest stable and prerelease ObjectBox every week. It keeps an issue labeled `objectbox-upgrade` open while a stable version is excluded or fails, or a prerelease fails. To check a version yourself:

```bash
tool/test_against_objectbox.sh 5.3.2
```

The example uses the ObjectBox 6 release candidate, and therefore needs Flutter 3.44 or newer. The packages have to keep working with ObjectBox 5, which CI tests separately.
