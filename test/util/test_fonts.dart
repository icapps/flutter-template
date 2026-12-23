import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_template/styles/theme_fonts.dart';

Future<void> loadTestFonts() async {
  final fontLoader = FontLoader(ThemeFonts.body);
  for (final weight in ['Bold', 'Light', 'Medium', 'Regular']) {
    fontLoader.addFont(_readFont('assets/fonts/aeonik_pro/AeonikPro-$weight.otf'));
  }
  await fontLoader.load();
}

Future<ByteData> _readFont(String fontPath) async {
  // Android Studio can run the tests from /test instead of the root.
  final fontFile = File(Directory.current.path.endsWith('test') ? '../$fontPath' : fontPath);
  return ByteData.sublistView(await fontFile.readAsBytes());
}
