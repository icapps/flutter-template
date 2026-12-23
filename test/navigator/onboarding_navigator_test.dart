import 'package:flutter_template/navigator/main_navigator.dart';
import 'package:flutter_template/navigator/onboarding_navigator.dart';
import 'package:flutter_template/repository/login/login_repository.dart';
import 'package:flutter_template/repository/shared_prefs/local/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../util/test_extensions.dart';
import 'onboarding_navigator_test.mocks.dart';

@GenerateMocks([
  LocalStorage,
  LoginRepository,
  MainNavigator,
])
void main() {
  late MockLocalStorage localStorage;
  late MockLoginRepository loginRepository;
  late MockMainNavigator navigator;
  late OnboardingNavigator sut;

  setUp(() {
    localStorage = MockLocalStorage();
    loginRepository = MockLoginRepository();
    navigator = MockMainNavigator();
    sut = OnboardingNavigator(navigator, localStorage, loginRepository);
  });

  tearDown(() {
    verifyNoMoreInteractions(navigator);
  });

  test('asks for the analytics permission first', () async {
    when(localStorage.hasAnalyticsPermission).thenReturn(null);

    await sut.goToNextScreen();

    verify(navigator.goToAnalyticsPermissionScreen()).calledOnce();
  });

  for (final permission in [true, false]) {
    test('goes to the login after the answer $permission', () async {
      when(localStorage.hasAnalyticsPermission).thenReturn(permission);
      when(loginRepository.isNotLoggedIn).thenAnswer((_) async => true);

      await sut.goToNextScreen();

      verify(navigator.goToLoginScreen()).calledOnce();
    });
  }

  test('goes to the home screen when the user is logged in', () async {
    when(localStorage.hasAnalyticsPermission).thenReturn(true);
    when(loginRepository.isNotLoggedIn).thenAnswer((_) async => false);

    await sut.goToNextScreen();

    verify(navigator.goToHomeScreen()).calledOnce();
  });
}
