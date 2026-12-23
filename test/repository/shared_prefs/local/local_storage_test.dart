import 'package:flutter_template/repository/secure_storage/auth/auth_storage.dart';
import 'package:flutter_template/repository/shared_prefs/local/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../util/test_extensions.dart';
import 'local_storage_test.mocks.dart';

@GenerateMocks([
  AuthStorage,
  SharedPreferenceStorage,
])
void main() {
  late MockAuthStorage authStorage;
  late MockSharedPreferenceStorage sharedPreferences;
  late LocalStorage sut;

  setUp(() {
    authStorage = MockAuthStorage();
    sharedPreferences = MockSharedPreferenceStorage();
    sut = LocalStorage(authStorage, sharedPreferences);
  });

  group('checkForNewInstallation', () {
    test('clears the login on the first start after an installation', () async {
      when(sharedPreferences.getBoolean('UNINSTALL_CHECK')).thenReturn(null);

      await sut.checkForNewInstallation();

      verify(authStorage.clear()).calledOnce();
      verify(sharedPreferences.saveBoolean(key: 'UNINSTALL_CHECK', value: true)).calledOnce();
    });

    test('keeps the login on the next starts', () async {
      when(sharedPreferences.getBoolean('UNINSTALL_CHECK')).thenReturn(true);

      await sut.checkForNewInstallation();

      verifyNever(authStorage.clear());
    });
  });

  group('theme mode', () {
    for (final themeMode in ThemeMode.values) {
      test('reads back the saved ${themeMode.name} mode', () async {
        await sut.updateThemeMode(themeMode);
        final saved = verify(sharedPreferences.saveString(key: 'APPEARANCE_THEME', value: captureAnyNamed('value'))).captured.single as String;
        when(sharedPreferences.getString('APPEARANCE_THEME')).thenReturn(saved);

        expect(sut.getThemeMode(), themeMode);
      });
    }

    test('is null when nothing was saved', () {
      when(sharedPreferences.getString('APPEARANCE_THEME')).thenReturn(null);

      expect(sut.getThemeMode(), isNull);
    });
  });

  group('analytics permission', () {
    test('is null until the user answered', () {
      when(sharedPreferences.getBoolean('HAS_ANALYTICS_PERMISSION')).thenReturn(null);

      expect(sut.hasAnalyticsPermission, isNull);
    });

    test('saves the answer', () async {
      await sut.updateHasAnalyticsPermission(false);

      verify(sharedPreferences.saveBoolean(key: 'HAS_ANALYTICS_PERMISSION', value: false)).calledOnce();
    });

    test('is removed when it is reset', () async {
      await sut.updateHasAnalyticsPermission(null);

      verify(sharedPreferences.deleteKey('HAS_ANALYTICS_PERMISSION')).calledOnce();
    });
  });
}
