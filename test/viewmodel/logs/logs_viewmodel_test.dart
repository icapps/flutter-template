import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/navigator/main_navigator.dart';
import 'package:flutter_template/repository/remote_config/remote_config.dart';
import 'package:flutter_template/viewmodel/logs/logs_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:log_to_secure_file/log_to_secure_file.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'logs_viewmodel_test.mocks.dart';

@GenerateMocks([
  FirebaseCrashlytics,
  MainNavigator,
  SecureLogStorage,
])
void main() {
  late MockMainNavigator navigator;
  late MockSecureLogStorage secureLogStorage;
  late List<String> logLines;
  late LogsViewModel sut;

  setUp(() {
    navigator = MockMainNavigator();
    secureLogStorage = MockSecureLogStorage();
    logLines = [];
    LoggingFactory.configure(LoggingConfiguration(onLog: logLines.add));
    getIt
      ..registerSingleton<FirebaseCrashlytics>(MockFirebaseCrashlytics())
      ..registerSingleton<RemoteConfig>(RemoteConfig());
    sut = LogsViewModel(navigator, secureLogStorage);
  });

  tearDown(() async {
    LoggingFactory.configure(LoggingConfiguration());
    await getIt.reset();
  });

  test('shows the days that have logs', () async {
    final dates = [DateTime(2026, 1, 5), DateTime(2026, 1, 6)];
    when(secureLogStorage.availableDates()).thenAnswer((_) async => dates);
    var notified = false;
    sut.addListener(() => notified = true);

    await sut.init();

    expect(sut.availableDates, dates);
    expect(notified, true);
  });

  test('does not notify after dispose', () async {
    when(secureLogStorage.availableDates()).thenAnswer((_) async => []);
    var notified = false;
    sut.addListener(() => notified = true);

    final init = sut.init();
    sut.dispose();
    await init;

    expect(notified, false);
  });

  test('opens the logs of the day', () {
    sut.onLogTapped(DateTime(2026, 1, 5));

    verify(navigator.goToLogDetailScreen(date: '2026-01-05T00:00:00.000')).calledOnce();
  });

  group('triggerLog', () {
    const messages = {
      LogLevel.debug: 'Debug',
      LogLevel.info: 'Info',
      LogLevel.warning: 'Warning',
      LogLevel.fatal: 'Fatal',
      LogLevel.error: 'Error',
    };

    test('has a button for each level', () {
      expect(sut.availableLogLevels, unorderedEquals(messages.keys));
    });

    for (final MapEntry(key: level, value: message) in messages.entries) {
      test('writes a ${level.name} line', () {
        sut.triggerLog(level);

        expect(logLines.join('\n'), contains(message));
      });
    }
  });

  test('triggerError logs the exception', () {
    sut.triggerError();

    expect(logLines.join('\n'), contains('This is a test error'));
  });
}
