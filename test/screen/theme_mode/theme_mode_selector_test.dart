import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/screen/theme_mode/theme_mode_selector.dart';
import 'package:flutter_template/viewmodel/debug/debug_theme_selector_viewmodel.dart';
import 'package:flutter_template/widget/debug/selector_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import '../../util/test_util.dart';
import 'theme_mode_selector_test.mocks.dart';

@GenerateMocks([
  DebugThemeSelectorViewModel,
])
void main() {
  late MockDebugThemeSelectorViewModel viewModel;

  setUp(() {
    viewModel = MockDebugThemeSelectorViewModel();
    getIt.registerSingleton<DebugThemeSelectorViewModel>(viewModel);
    when(viewModel.themeMode).thenReturn(ThemeMode.light);
  });

  tearDown(() async {
    await getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('matches the golden in ${themeMode.name} mode', (tester) async {
      final testWidget = await TestUtil.loadScreen(tester, const ThemeModeSelectorScreen(), themeMode: themeMode);

      await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'theme_mode_selector_screen_${themeMode.name}');
    });

    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, const ThemeModeSelectorScreen(), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  group('Actions', () {
    testWidgets('selects the tapped theme mode', (tester) async {
      await TestUtil.loadScreen(tester, const ThemeModeSelectorScreen());

      await tester.tap(find.byType(SelectorItem).last);
      await tester.pumpAndSettle();

      verify(viewModel.updateThemeMode(ThemeMode.dark)).calledOnce();
    });
  });
}
