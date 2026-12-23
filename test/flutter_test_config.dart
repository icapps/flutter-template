import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'local_file_comparator_with_threshold.dart';
import 'util/test_fonts.dart';

/// Customise your threshold here
/// For example, the error threshold here is 0.1%
/// Golden tests will pass if the pixel difference is equal to or below 0.1%
const _kGoldenTestsThreshold = 0.1 / 100;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Loading a font relayouts all text. Doing it here, before a widget exists, keeps that out of the tests.
  await loadTestFonts();

  if (goldenFileComparator is LocalFileComparator) {
    final testUrl = (goldenFileComparator as LocalFileComparator).basedir;

    goldenFileComparator = LocalFileComparatorWithThreshold(
      // flutter_test's LocalFileComparator expects the test's URI to be passed
      // as an argument, but it only uses it to parse the baseDir in order to
      // obtain the directory where the golden tests will be placed.
      // As such, we use the default `testUrl`, which is only the `baseDir` and
      // append a generically named `test.dart` so that the `baseDir` is
      // properly extracted.
      Uri.parse('$testUrl/test.dart'),
      _kGoldenTestsThreshold,
    );
  } else {
    throw Exception(
      'Expected `goldenFileComparator` to be of type `LocalFileComparator`, '
      'but it is of type `${goldenFileComparator.runtimeType}`',
    );
  }

  await testMain();
}
