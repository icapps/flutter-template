import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_template/repository/analytics/firebase_analytics_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'firebase_analytics_repository_test.mocks.dart';

@GenerateMocks([
  FirebaseAnalytics,
])
void main() {
  late MockFirebaseAnalytics analytics;
  late FireBaseAnalyticsRepository sut;

  setUp(() {
    analytics = MockFirebaseAnalytics();
    sut = FireBaseAnalyticsRepository(analytics);
  });

  test('tracks that the app opens and goes to the background', () {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    sut.init();
    addTearDown(sut.dispose);
    verify(analytics.logAppOpen()).calledOnce();

    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    verify(analytics.logEvent(name: 'app_background')).calledOnce();

    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    verify(analytics.logAppOpen()).calledOnce();
  });

  test('stops tracking after dispose', () {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    sut
      ..init()
      ..dispose();
    clearInteractions(analytics);

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    verifyNever(analytics.logEvent(name: anyNamed('name')));
    verifyNever(analytics.logAppOpen());
  });

  test('leaves out the arguments without a value', () {
    sut.trackEvent('todo_added', arguments: {'length': 3, 'label': null});

    verify(analytics.logEvent(name: 'todo_added', parameters: {'length': 3})).calledOnce();
  });

  test('tracks an event without arguments', () {
    sut.trackEvent('todo_added');

    verify(analytics.logEvent(name: 'todo_added')).calledOnce();
  });

  test('tracks login and sign up', () {
    sut
      ..onLoggedIn()
      ..onSignedUp();

    verify(analytics.logLogin()).calledOnce();
    verify(analytics.logSignUp(signUpMethod: 'email')).calledOnce();
  });

  test('tracks the screens', () {
    expect(sut.routeObserver, isA<FirebaseAnalyticsObserver>());
  });
}
