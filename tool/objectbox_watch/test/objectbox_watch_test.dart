import 'package:objectbox_watch/objectbox_watch.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';

Releases releases(List<String> versions, {List<String> retracted = const []}) {
  return Releases.fromPubDev({
    'versions': [
      for (final v in versions)
        {'version': v, if (retracted.contains(v)) 'retracted': true},
    ],
  });
}

Report report(
  List<String> versions, {
  String inspector = '^5.3.1',
  String generator = '^5.3.1',
  Map<String, bool> results = const {},
}) {
  return Report(
    releases(versions),
    {
      'objectbox_inspector': VersionConstraint.parse(inspector),
      'objectbox_inspector_generator': VersionConstraint.parse(generator),
    },
    {
      for (final r in results.entries)
        Version.parse(r.key):
            r.value ? TestRun.passed() : TestRun.failed('Test', 'some log'),
    },
  );
}

void main() {
  group('Releases', () {
    test('finds the newest stable and a newer prerelease', () {
      final r = releases([
        '6.0.0-rc.2', '5.3.2', '5.10.0', '6.0.0-beta', '6.0.0-rc.10', //
      ]);
      expect(r.stable, Version(5, 10, 0));
      expect(r.prerelease, Version.parse('6.0.0-rc.10'));
    });

    test('ignores prereleases of a version that is out', () {
      expect(releases(['5.3.2-dev.0', '5.3.2']).prerelease, isNull);
    });

    test('ignores retracted versions', () {
      final r = releases(['5.3.1', '5.3.2'], retracted: ['5.3.2']);
      expect(r.stable, Version(5, 3, 1));
      expect(r.prerelease, isNull);
    });
  });

  group('Report', () {
    test('a compatible release that passes needs nothing', () {
      final r = report(['5.3.2'], results: {'5.3.2': true});
      expect(r.needsAttention, isFalse);
      expect(r.stableNeedsUpgrade, isFalse);
    });

    test('a stable release outside of the range needs an upgrade', () {
      final r = report(['6.0.0'], results: {'6.0.0': true});
      expect(r.stableNeedsUpgrade, isTrue);
      expect(r.title, 'Upgrade to ObjectBox 6.0.0');
      expect(r.body, contains('**excludes**'));
    });

    test('one excluding package is enough', () {
      final r = report(
        ['6.0.0'],
        inspector: '>=5.3.1 <7.0.0',
        results: {'6.0.0': true},
      );
      expect(r.stableNeedsUpgrade, isTrue);
      expect(r.body, contains('`objectbox_inspector` allows it'));
      expect(r.body, contains('`objectbox_inspector_generator` **excludes**'));
    });

    test('a compatible release that fails needs an upgrade', () {
      final r = report(['5.3.2'], results: {'5.3.2': false});
      expect(r.stableNeedsUpgrade, isTrue);
      expect(r.body, contains('**Failed** at: Test'));
      expect(r.body, contains('some log'));
    });

    test('a failing prerelease only needs preparation', () {
      final r = report(
        ['5.3.2', '6.0.0-rc.2'],
        results: {'5.3.2': true, '6.0.0-rc.2': false},
      );
      expect(r.needsAttention, isTrue);
      expect(r.stableNeedsUpgrade, isFalse);
      expect(r.title, 'Prepare for ObjectBox 6.0.0-rc.2');
    });

    test('a passing prerelease outside of the range needs nothing yet', () {
      final r = report(
        ['5.3.2', '6.0.0-rc.2'],
        results: {'5.3.2': true, '6.0.0-rc.2': true},
      );
      expect(r.needsAttention, isFalse);
    });

    test('stays below the size limit of an issue', () {
      final log = 'x' * 100000;
      final r = Report(releases(['5.3.2', '6.0.0-rc.2']), {}, {
        Version(5, 3, 2): TestRun.failed('Test', log),
        Version.parse('6.0.0-rc.2'): TestRun.failed('Test', log),
      });
      expect(r.body.length, lessThan(65536));
    });

    test('a log cannot break out of its code block', () {
      final r = Report(releases(['5.3.2']), {}, {
        Version(5, 3, 2): TestRun.failed('Test', 'a\n``````\nb'),
      });
      expect('``````'.allMatches(r.body), hasLength(2));
    });
  });

  test('objectBoxConstraint reads the dependency', () {
    expect(
      objectBoxConstraint('dependencies:\n  objectbox: ^5.3.1\n'),
      VersionConstraint.parse('^5.3.1'),
    );
  });

  test('pinObjectBox changes only the ObjectBox packages', () {
    final pinned = pinObjectBox('''
dependencies:
  objectbox: ^5.3.1
  objectbox_flutter_libs: ^5.3.1
  objectbox_inspector:
    path: ../objectbox_inspector/
dev_dependencies:
  objectbox_generator: ^5.3.1
  objectbox_inspector_generator:
    path: ../objectbox_inspector_generator/
''', Version.parse('6.0.0-rc.2'));
    expect(pinned, '''
dependencies:
  objectbox: 6.0.0-rc.2
  objectbox_flutter_libs: 6.0.0-rc.2
  objectbox_inspector:
    path: ../objectbox_inspector/
dev_dependencies:
  objectbox_generator: 6.0.0-rc.2
  objectbox_inspector_generator:
    path: ../objectbox_inspector_generator/
''');
  });
}
