import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_template/navigator/onboarding_navigator.dart';
import 'package:flutter_template/repository/shared_prefs/local/local_storage.dart';
import 'package:flutter_template/viewmodel/permission/analytics_permission_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'analytics_permission_viewmodel_test.mocks.dart';

@GenerateMocks([
  FirebaseAnalytics,
  FirebaseCrashlytics,
  LocalStorage,
  OnboardingNavigator,
])
void main() {
  late MockFirebaseAnalytics analytics;
  late MockFirebaseCrashlytics crashlytics;
  late MockLocalStorage localStorage;
  late MockOnboardingNavigator navigator;
  late AnalyticsPermissionViewModel sut;

  setUp(() {
    analytics = MockFirebaseAnalytics();
    crashlytics = MockFirebaseCrashlytics();
    localStorage = MockLocalStorage();
    navigator = MockOnboardingNavigator();
    sut = AnalyticsPermissionViewModel(navigator, localStorage, analytics, crashlytics);
  });

  test('collects nothing before the user accepts', () async {
    await sut.init();

    verifyZeroInteractions(analytics);
    verifyZeroInteractions(crashlytics);
    verifyZeroInteractions(localStorage);
  });

  test('saves the permission, starts collecting and continues', () async {
    await sut.onAcceptClicked();

    verifyInOrder([
      localStorage.updateHasAnalyticsPermission(true),
      analytics.setAnalyticsCollectionEnabled(true),
      crashlytics.setCrashlyticsCollectionEnabled(true),
      navigator.goToNextScreen(),
    ]);
  });
}
