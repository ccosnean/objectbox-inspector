import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

/// The packages of this repository that are published with an `objectbox`
/// dependency.
const publishedPackages = [
  'objectbox_inspector',
  'objectbox_inspector_generator',
];

/// The packages that ObjectBox releases together, with the same version.
const _objectBoxPackages = [
  'objectbox',
  'objectbox_flutter_libs',
  'objectbox_generator',
];

/// The `objectbox` constraint in the contents of a pubspec.yaml.
VersionConstraint objectBoxConstraint(String pubspec) {
  final dependencies = (loadYaml(pubspec) as YamlMap)['dependencies'];
  return VersionConstraint.parse((dependencies as YamlMap)['objectbox']);
}

/// Replaces the constraint of every ObjectBox package in a pubspec.yaml with
/// exactly [version].
String pinObjectBox(String pubspec, Version version) {
  final line = RegExp(
    '^(  (?:${_objectBoxPackages.join('|')})): .*\$',
    multiLine: true,
  );
  return pubspec.replaceAllMapped(line, (m) => '${m[1]}: $version');
}

/// The ObjectBox releases worth testing against.
class Releases {
  final Version stable;

  /// The newest prerelease, if it is newer than [stable].
  final Version? prerelease;

  Releases(this.stable, this.prerelease);

  /// Reads the answer of `https://pub.dev/api/packages/objectbox`.
  factory Releases.fromPubDev(Map<String, dynamic> json) {
    final versions = [
      for (final v in json['versions'] as List)
        if ((v as Map)['retracted'] != true)
          Version.parse(v['version'] as String),
    ]..sort();
    final stable = versions.lastWhere((v) => !v.isPreRelease);
    final newest = versions.last;
    return Releases(stable, newest > stable ? newest : null);
  }
}

/// How the tests went against one ObjectBox version.
class TestRun {
  final bool passed;

  /// The step that failed, such as "Get dependencies".
  final String? failedStep;

  /// The end of the output of the failed step.
  final String log;

  /// Two logs of this size fit into a GitHub issue (65536 characters).
  static const maxLogLength = 25000;

  TestRun.passed() : passed = true, failedStep = null, log = '';
  TestRun.failed(String this.failedStep, String log)
    : passed = false,
      log =
          log.length > maxLogLength
              ? log.substring(log.length - maxLogLength)
              : log;
}

class Report {
  final Releases releases;

  /// The `objectbox` constraint of each published package.
  final Map<String, VersionConstraint> constraints;
  final Map<Version, TestRun> runs;

  Report(this.releases, this.constraints, this.runs);

  bool _fails(Version? v) => v != null && runs[v]?.passed == false;

  /// Whether users of the latest stable ObjectBox are blocked or broken.
  bool get stableNeedsUpgrade =>
      constraints.values.any((c) => !c.allows(releases.stable)) ||
      _fails(releases.stable);

  /// Whether there is anything to do, including for a prerelease that would
  /// break the packages once it becomes stable.
  bool get needsAttention => stableNeedsUpgrade || _fails(releases.prerelease);

  String get title =>
      stableNeedsUpgrade
          ? 'Upgrade to ObjectBox ${releases.stable}'
          : 'Prepare for ObjectBox ${releases.prerelease ?? releases.stable}';

  String get body {
    final b = StringBuffer();
    void section(String kind, Version v) {
      b
        ..writeln('### $kind: $v')
        ..writeln()
        ..writeln(
          '[Changelog](https://pub.dev/packages/objectbox/versions/$v/changelog)',
        )
        ..writeln();
      if (v == releases.stable) {
        for (final c in constraints.entries) {
          final allowed = c.value.allows(v) ? 'allows' : '**excludes**';
          b.writeln('- `${c.key}` $allowed it (`objectbox: ${c.value}`)');
        }
      }
      final run = runs[v];
      if (run == null) {
        b.writeln('- Not tested');
      } else if (run.passed) {
        b.writeln('- All tests pass');
      } else {
        b
          ..writeln('- **Failed** at: ${run.failedStep}')
          ..writeln()
          ..writeln('<details><summary>Output</summary>')
          ..writeln()
          ..writeln('``````text')
          ..writeln(run.log.trim().replaceAll('``````', "''''''"))
          ..writeln('``````')
          ..writeln()
          ..writeln('</details>');
      }
      b.writeln();
    }

    section('Latest stable', releases.stable);
    if (releases.prerelease case final v?) section('Latest prerelease', v);
    b.writeln(
      'To reproduce: `tool/test_against_objectbox.sh <version>`. '
      'This issue is updated by the "Watch ObjectBox" workflow, which closes '
      'it once nothing is left to do.',
    );
    return b.toString();
  }
}
