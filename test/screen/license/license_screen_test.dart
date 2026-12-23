import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/screen/license/license_screen.dart';
import 'package:flutter_template/viewmodel/global/global_viewmodel.dart';
import 'package:flutter_template/viewmodel/license/license_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_util.dart';
import '../seed.dart';
import 'license_screen_test.mocks.dart';

@GenerateMocks([
  LicenseViewModel,
  GlobalViewModel,
])
void main() {
  late LicenseViewModel licenseViewModel;
  late GlobalViewModel globalViewModel;

  setUp(() async {
    licenseViewModel = MockLicenseViewModel();
    globalViewModel = MockGlobalViewModel();
    getIt.registerLazySingleton<LicenseViewModel>(() => licenseViewModel);
    getIt.registerLazySingleton<GlobalViewModel>(() => globalViewModel);
    seedsLicenses();
    seedGlobalViewModel();
  });

  tearDown(() {
    verifyLicenseViewModel();
    verifyGlobalViewModel();
    getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, const LicenseScreen(), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  testWidgets('Test license screen initial state', (tester) async {
    const sut = LicenseScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'license_screen_inital_state');
  });

  testWidgets('Test license screen initial state darkmode', (tester) async {
    const sut = LicenseScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut, themeMode: ThemeMode.dark);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'license_screen_inital_state_dark_mode');
  });

  testWidgets('Test license screen empty state', (tester) async {
    when(licenseViewModel.licenses).thenReturn([]);
    const sut = LicenseScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'license_screen_empty_list');
  });
}

void verifyLicenseViewModel() {
  final licenseViewModel = getIt<LicenseViewModel>();
  verify(licenseViewModel.licenses);
}
