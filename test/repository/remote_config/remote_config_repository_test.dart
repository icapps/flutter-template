import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/model/data/remote_config/localized_message.dart';
import 'package:flutter_template/repository/remote_config/remote_config.dart';
import 'package:flutter_template/repository/remote_config/remote_config_repository.dart';
import 'package:flutter_template/util/locale/localization_overrides.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'remote_config_repository_test.mocks.dart';

@GenerateMocks([
  FirebaseRemoteConfig,
  FirebaseCrashlytics,
  LocalizationOverrides,
])
void main() {
  late MockFirebaseRemoteConfig firebaseRemoteConfig;
  late MockLocalizationOverrides localizationOverrides;
  late RemoteConfigRepository sut;

  void seed(Map<String, String> values) {
    final remoteValues = values.map((key, value) => MapEntry(key, RemoteConfigValue(value.codeUnits, ValueSource.valueRemote)));
    when(firebaseRemoteConfig.getAll()).thenReturn(remoteValues);
    when(firebaseRemoteConfig.getValue(any)).thenAnswer((invocation) => remoteValues[invocation.positionalArguments.single]!);
  }

  setUp(() {
    firebaseRemoteConfig = MockFirebaseRemoteConfig();
    localizationOverrides = MockLocalizationOverrides();
    getIt
      ..registerSingleton<LocalizationOverrides>(localizationOverrides)
      ..registerSingleton<RemoteConfig>(RemoteConfig())
      ..registerSingleton<FirebaseCrashlytics>(MockFirebaseCrashlytics());
    sut = RemoteConfigRepository(firebaseRemoteConfig);
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('refreshRemoteConfig', () {
    test('fetches the values and updates the translations', () async {
      when(firebaseRemoteConfig.fetchAndActivate()).thenAnswer((_) async => true);

      await sut.refreshRemoteConfig();

      verify(firebaseRemoteConfig.fetchAndActivate()).calledOnce();
      verify(localizationOverrides.refreshOverrideLocalizations()).calledOnce();
    });

    test('keeps the cached values when fetching fails', () async {
      when(firebaseRemoteConfig.fetchAndActivate()).thenThrow(Exception('offline'));

      await sut.refreshRemoteConfig();

      verifyNever(localizationOverrides.refreshOverrideLocalizations());
    });
  });

  test('parses the values', () {
    seed({'text': 'abc', 'int': '3', 'bool': 'true', 'double': '1.5'});

    expect(sut.getOptionalString('text'), 'abc');
    expect(sut.getOptionalInt('int'), 3);
    expect(sut.getOptionalBool('bool'), true);
    expect(sut.getOptionalDouble('double'), 1.5);
  });

  test('gives null for a missing or invalid value', () {
    seed({'text': 'abc'});

    expect(sut.getOptionalString('missing'), isNull);
    expect(sut.getOptionalInt('text'), isNull);
    expect(sut.getOptionalBool('text'), isNull);
    expect(sut.getOptionalDouble('text'), isNull);
  });

  test('parses a map and a list of objects', () {
    seed({'map': '{"title": {"en": "Hello"}}', 'list': '[{"en": "Hello"}, {"en": "Bye"}]'});

    final map = sut.getCustomObjectMap<String, LocalizedMessage>('map', LocalizedMessage.fromJson);
    final list = sut.getCustomObjectList('list', LocalizedMessage.fromJson);

    expect(map.map((key, value) => MapEntry(key, value.toJson())), {
      'title': {'en': 'Hello'},
    });
    expect(list.map((message) => message.en), ['Hello', 'Bye']);
  });

  test('gives an empty map and list for a missing value', () {
    seed({});

    expect(sut.getCustomObjectMap<String, LocalizedMessage>('map', LocalizedMessage.fromJson), isEmpty);
    expect(sut.getCustomObjectList('list', LocalizedMessage.fromJson), isEmpty);
  });

  test('RemoteConfig has a default for every value', () {
    final remoteConfig = RemoteConfig();

    expect(remoteConfig.minimumBuild, 1);
    expect(remoteConfig.latestBuild, 1);
    expect(remoteConfig.reviewBuild, 1);
    expect(remoteConfig.sendBlockedErrorsToFirebase, false);
    expect(remoteConfig.overriddenTranslations, isEmpty);
  });
}
