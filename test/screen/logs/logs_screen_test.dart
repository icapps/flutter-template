import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/navigator/main_navigator.dart';
import 'package:flutter_template/screen/logs/logs_screen.dart';
import 'package:flutter_template/viewmodel/logs/logs_viewmodel.dart';
import 'package:flutter_template/widget/library/flutter_template_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import '../../util/test_util.dart';
import '../../util/test_util.mocks.dart';
import 'logs_screen_test.mocks.dart';

@GenerateMocks([
  LogsViewModel,
])
void main() {
  late MockLogsViewModel viewModel;
  late GlobalKey screenKey;

  setUp(() {
    viewModel = MockLogsViewModel();
    getIt.registerSingleton<LogsViewModel>(viewModel);
    screenKey = GlobalKey();
    final navigator = MockMainNavigator();
    getIt.registerSingleton<MainNavigator>(navigator);
    // The date format reads the locale from the navigator's context.
    when(navigator.context).thenAnswer((_) => screenKey.currentContext!);
    when(viewModel.availableDates).thenReturn([DateTime(2026, 1, 5), DateTime(2026, 1, 6)]);
    when(viewModel.availableLogLevels).thenReturn(LogLevel.values);
  });

  tearDown(() async {
    await getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('matches the golden in ${themeMode.name} mode', (tester) async {
      final testWidget = await TestUtil.loadScreen(tester, LogsScreen(key: screenKey), themeMode: themeMode);

      await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'logs_screen_${themeMode.name}');
    });

    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, LogsScreen(key: screenKey), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  group('Actions', () {
    testWidgets('opens the log that is tapped', (tester) async {
      await TestUtil.loadScreen(tester, LogsScreen(key: screenKey));

      await tester.tap(find.byType(TouchFeedBack).first);
      await tester.pumpAndSettle();

      verify(viewModel.onLogTapped(DateTime(2026, 1, 5))).calledOnce();
    });

    testWidgets('triggers a log for the tapped level', (tester) async {
      await TestUtil.loadScreen(tester, LogsScreen(key: screenKey));

      await tester.tap(find.widgetWithText(FlutterTemplateButton, LogLevel.warning.name));
      await tester.pumpAndSettle();

      verify(viewModel.triggerLog(LogLevel.warning)).calledOnce();
    });
  });
}
