import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The layering, as a rule rather than a convention.
///
/// The gateways are only worth having if a screen cannot quietly reach past
/// them: one `import 'package:cloud_firestore/cloud_firestore.dart'` in a
/// widget and the app is untestable again, and nothing would say so. This is
/// the thing that says so.
void main() {
  final banned = <String>[
    'package:cloud_firestore/',
    'package:firebase_auth/',
    'package:firebase_core/',
  ];

  /// Everything that may talk to Firebase directly: the implementations.
  const allowed = <String>{'lib/services/', 'lib/firebase_options.dart'};

  test('nothing outside lib/services imports Firebase', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (allowed.any(path.startsWith)) continue;
      final lines = entity.readAsLinesSync();
      for (final line in lines) {
        if (!line.startsWith('import ')) continue;
        if (banned.any(line.contains)) offenders.add('$path: ${line.trim()}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these files reach past the gateways and talk to Firebase directly: '
          '$offenders',
    );
  });

  test('nothing outside lib/data hardcodes a price', () {
    // A price written in a widget is a price that will disagree with the
    // catalog the moment one of them changes.
    final offenders = <String>[];
    final money = RegExp(r"'\s*(EGP\s*)?\d+(\.\d+)?\s*EGP\s*'");
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/data/')) continue;
      if (path.endsWith('currency.dart')) continue;
      // The component gallery is a specimen page and is not in a release
      // build: its labels are samples of what a component looks like with a
      // price in it, not a price the app charges.
      if (path.contains('lib/screens/gallery/')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (money.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'prices written outside the catalog: '
          '$offenders',
    );
  });

  test('the day part is decided in one file and nowhere else', () {
    // The home changes with the clock: the greeting, the opening card and the
    // heading over the grid. If a screen compares an hour to a number of its
    // own, two parts of the same screen can disagree - a good morning above an
    // evening order - and nothing else in the suite would notice.
    final offenders = <String>[];
    final hourComparison = RegExp(r'\.hour\s*[<>]');
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (path == 'lib/core/day_part.dart') continue;
      for (final line in entity.readAsLinesSync()) {
        if (hourComparison.hasMatch(line)) offenders.add('$path: ${line.trim()}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these files decide a part of the day for themselves instead of '
          'asking lib/core/day_part.dart: $offenders',
    );
  });
}
