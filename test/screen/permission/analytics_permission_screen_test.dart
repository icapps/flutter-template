import 'package:flutter/semantics.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/screen/permission/analytics_permission_screen.dart';
import 'package:flutter_template/util/locale/localization_keys.dart';
import 'package:flutter_template/viewmodel/permission/analytics_permission_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import '../../util/test_util.dart';
import 'analytics_permission_screen_test.mocks.dart';

@GenerateMocks([
  AnalyticsPermissionViewModel,
])
void main() {
  setUp(() async {
    getIt.registerLazySingleton<AnalyticsPermissionViewModel>(() => MockAnalyticsPermissionViewModel());
  });

  tearDown(() {
    verifyAnalyticsPermissionViewModel();
    getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, const AnalyticsPermissionScreen(), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  testWidgets('Test analyticsPermissionScreen initial state in light mode', (tester) async {
    const sut = AnalyticsPermissionScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'analytics_permission_screen_initial_state_light_mode');
  });

  testWidgets('Test analyticsPermissionScreen initial state in dark mode', (tester) async {
    const sut = AnalyticsPermissionScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'analytics_permission_screen_initial_state_dark_mode');
  });

  testWidgets('Test analyticsPermissionScreen announces the image once', (tester) async {
    await TestUtil.loadScreen(tester, const AnalyticsPermissionScreen());

    expect(find.semantics.byFlag(SemanticsFlag.isImage), findsOne);
    expect(
      tester.getSemantics(find.bySemanticsLabel(LocalizationKeys.semanticAnalyticsScreenImage)),
      isSemantics(label: LocalizationKeys.semanticAnalyticsScreenImage, isImage: true),
    );
  });
}

void verifyAnalyticsPermissionViewModel() {
  final analyticsPermissionViewModel = getIt<AnalyticsPermissionViewModel>();
  verify(analyticsPermissionViewModel.init()).calledOnce();
}
