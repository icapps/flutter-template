import 'package:flutter_template/model/data/remote_config/localized_message.dart';
import 'package:flutter_template/util/extension/localized_message_extension.dart';
import 'package:flutter_template/util/extension/text_style_extensions.dart';
import 'package:flutter_template/util/extension/theme_mode_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_util.dart';

void main() {
  test('ThemeMode has a stable value to save', () {
    expect(ThemeMode.dark.stringValue, 'dark');
    expect(ThemeMode.light.stringValue, 'light');
    expect(ThemeMode.system.stringValue, 'system');
  });

  test('TextStyle opacity', () {
    const style = TextStyle(color: Color(0xFF112233), fontSize: 12);

    expect(style.withOpacity0().color!.a, 0);
    expect(style.withOpacity20().color!.a, closeTo(0.2, 0.001));
    expect(style.withOpacity40().color!.a, closeTo(0.4, 0.001));
    expect(style.withOpacity60().color!.a, closeTo(0.6, 0.001));
    expect(style.withOpacity60().fontSize, 12);
  });

  group('LocalizedMessage', () {
    const message = LocalizedMessage(en: 'Hello');

    test('falls back to English', () {
      expect(message.fromLocale(const Locale('en')), 'Hello');
      expect(message.fromLocale(const Locale('nl')), 'Hello');
    });

    testWidgets('uses the locale of the app', (tester) async {
      String? text;
      await TestUtil.loadWidgetWithText(
        tester,
        Builder(
          builder: (context) {
            text = message.localized(context);
            return const SizedBox.shrink();
          },
        ),
      );

      expect(text, 'Hello');
    });
  });
}
