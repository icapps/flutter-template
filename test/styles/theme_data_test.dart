import 'package:flutter_template/styles/theme_data.dart';
import 'package:flutter_template/styles/theme_fonts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../util/test_util.dart';

void main() {
  test('the theme follows the selected platform', () {
    expect(FlutterTemplateThemeData.lightTheme(TargetPlatform.iOS).platform, TargetPlatform.iOS);
    expect(FlutterTemplateThemeData.darkTheme(TargetPlatform.android).platform, TargetPlatform.android);
    expect(FlutterTemplateThemeData.lightTheme(null).textTheme.bodyMedium?.fontFamily, ThemeFonts.body);
  });

  testWidgets('a higher elevation has a larger shadow', (tester) async {
    late FlutterTemplateThemeEffects effects;
    await TestUtil.loadWidget(
      tester,
      Builder(
        builder: (context) {
          effects = FlutterTemplateTheme.of(context).effects;
          return const SizedBox.shrink();
        },
      ),
    );

    final blurs = [
      effects.elevation1,
      effects.elevation2,
      effects.elevation3,
      effects.elevation4,
      effects.elevation5,
    ].map((shadows) => shadows.first.blurRadius);

    expect(blurs, [8, 16, 24, 32, 48]);
  });
}
