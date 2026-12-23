import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/screen/log_detail/log_detail_screen.dart';
import 'package:flutter_template/viewmodel/log_detail/log_detail_viewmodel.dart';
import 'package:flutter_template/widget/library/flutter_template_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import '../../util/test_util.dart';
import 'log_detail_screen_test.mocks.dart';

@GenerateMocks([
  LogDetailViewModel,
])
void main() {
  late MockLogDetailViewModel viewModel;

  setUp(() {
    viewModel = MockLogDetailViewModel();
    getIt.registerSingleton<LogDetailViewModel>(viewModel);
    when(viewModel.isLoading).thenReturn(false);
    when(viewModel.logs).thenReturn(['First log', 'Second log']);
  });

  tearDown(() async {
    await getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('matches the golden in ${themeMode.name} mode', (tester) async {
      final testWidget = await TestUtil.loadScreen(tester, const LogDetailScreen(date: '2026-01-05'), themeMode: themeMode);

      await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'log_detail_screen_${themeMode.name}');
    });

    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, const LogDetailScreen(date: '2026-01-05'), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  group('Actions', () {
    testWidgets('uploads the log', (tester) async {
      await TestUtil.loadScreen(tester, const LogDetailScreen(date: '2026-01-05'));

      await tester.tap(find.byType(FlutterTemplateButton));
      await tester.pumpAndSettle();

      verify(viewModel.init('2026-01-05')).calledOnce();
      verify(viewModel.uploadLog()).calledOnce();
    });

    testWidgets('does not upload again while uploading', (tester) async {
      when(viewModel.isLoading).thenReturn(true);
      await TestUtil.loadScreen(tester, const LogDetailScreen(date: '2026-01-05'));

      await tester.tap(find.byType(FlutterTemplateButton));
      await tester.pumpAndSettle();

      verifyNever(viewModel.uploadLog());
    });
  });
}
