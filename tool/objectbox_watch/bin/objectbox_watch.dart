import 'dart:convert';
import 'dart:io';

import 'package:objectbox_watch/objectbox_watch.dart';
import 'package:pub_semver/pub_semver.dart';

const _usage = '''
Usage: dart run objectbox_watch <command>

  versions                 Print the ObjectBox versions to test, one per line:
                           the latest stable, then a newer prerelease if any.
  pin <version> <repo>     Make all packages in <repo> use exactly <version>.
  report <repo> <results>  Write report.json to <results>, the directory that
                           tool/watch_objectbox.sh filled with test results.
''';

Future<void> main(List<String> args) async {
  switch (args) {
    case ['versions']:
      final releases = await _fetchReleases();
      print(releases.stable);
      if (releases.prerelease case final v?) print(v);
    case ['pin', final version, final repo]:
      _pin(Version.parse(version), repo);
    case ['report', final repo, final results]:
      await _report(repo, results);
    default:
      stderr.write(_usage);
      exitCode = 64;
  }
}

Future<Releases> _fetchReleases() async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.https('pub.dev', '/api/packages/objectbox'),
    );
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('pub.dev answered ${response.statusCode}');
    }
    final json = await response.transform(utf8.decoder).join();
    return Releases.fromPubDev(jsonDecode(json) as Map<String, dynamic>);
  } finally {
    client.close();
  }
}

void _pin(Version version, String repo) {
  for (final package in [...publishedPackages, 'example']) {
    final file = File('$repo/$package/pubspec.yaml');
    file.writeAsStringSync(pinObjectBox(file.readAsStringSync(), version));
  }
}

Future<void> _report(String repo, String results) async {
  final releases = await _fetchReleases();
  final runs = <Version, TestRun>{};
  for (final v in [releases.stable, if (releases.prerelease case final p?) p]) {
    final log = File('$results/$v.log');
    if (!log.existsSync()) continue;
    final lines = log.readAsLinesSync();
    const failed = 'FAILED STEP: ';
    final last = lines.isEmpty ? '' : lines.last;
    if (File('$results/$v.passed').existsSync()) {
      runs[v] = TestRun.passed();
    } else {
      runs[v] = TestRun.failed(
        last.startsWith(failed) ? last.substring(failed.length) : 'unknown',
        lines.skip(lines.length > 60 ? lines.length - 60 : 0).join('\n'),
      );
    }
  }
  final report = Report(releases, {
    for (final p in publishedPackages)
      p: objectBoxConstraint(File('$repo/$p/pubspec.yaml').readAsStringSync()),
  }, runs);
  File('$results/report.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'stable': '${releases.stable}',
      'prerelease': releases.prerelease?.toString(),
      'stableNeedsUpgrade': report.stableNeedsUpgrade,
      'needsAttention': report.needsAttention,
      'title': report.title,
      'body': report.body,
    }),
  );
}
