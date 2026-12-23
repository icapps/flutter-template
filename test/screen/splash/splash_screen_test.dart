import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/screen/splash/splash_screen.dart';
import 'package:flutter_template/viewmodel/splash/splash_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import '../../util/test_util.dart';
import 'splash_screen_test.mocks.dart';

@GenerateMocks([
  SplashViewModel,
])
void main() {
  late MockSplashViewModel splashViewModel;
  setUp(() {
    splashViewModel = MockSplashViewModel();
    getIt.registerLazySingleton<SplashViewModel>(() => splashViewModel);
    when(splashViewModel.finishAppLoadTransaction()).thenAnswer((_) => Future.value());
  });

  tearDown(() async {
    verifySplashViewModel();
    await getIt.reset();
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('meets the accessibility guidelines in ${themeMode.name} mode', (tester) async {
      await TestUtil.loadScreen(tester, const SplashScreen(), themeMode: themeMode);

      await TestUtil.expectMeetsAccessibilityGuidelines(tester);
    });
  }

  testWidgets('Test splash screen initial state', (tester) async {
    const sut = SplashScreen();
    final testWidget = await TestUtil.loadScreen(tester, sut);

    await TestUtil.takeScreenshotForAllSizes(tester, testWidget, 'splash_screen_inital_state');
  });
}

void verifySplashViewModel() {
  final splash = getIt<SplashViewModel>();
  verify(splash.init()).calledOnce();
}
