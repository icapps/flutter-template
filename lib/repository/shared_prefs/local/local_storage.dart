import 'package:flutter_template/repository/secure_storage/auth/auth_storage.dart';
import 'package:flutter_template/util/extension/theme_mode_extension.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

@lazySingleton
abstract class LocalStorage {
  @factoryMethod
  factory LocalStorage(AuthStorage storage, SharedPreferenceStorage preferences) = _LocalStorage;

  Future<void> checkForNewInstallation();

  ThemeMode? getThemeMode();

  bool? get hasAnalyticsPermission;

  Future<void> updateThemeMode(ThemeMode themeMode);

  Future<void> updateHasAnalyticsPermission(bool? permissionGranted);
}

class _LocalStorage implements LocalStorage {
  static const _uninstallCheckKey = 'UNINSTALL_CHECK';
  static const _appearanceThemeKey = 'APPEARANCE_THEME';
  static const _analyticsPermissionKey = 'HAS_ANALYTICS_PERMISSION';

  final AuthStorage _authStorage;
  final SharedPreferenceStorage _sharedPreferences;

  _LocalStorage(this._authStorage, this._sharedPreferences);

  @override
  Future<void> checkForNewInstallation() async {
    final result = _sharedPreferences.getBoolean(_uninstallCheckKey);
    if (result == null) {
      await _sharedPreferences.saveBoolean(key: _uninstallCheckKey, value: true);
      await _authStorage.clear();
    }
  }

  @override
  Future<void> updateThemeMode(ThemeMode themeMode) async => _sharedPreferences.saveString(
        key: _appearanceThemeKey,
        value: themeMode.stringValue,
      );

  @override
  ThemeMode? getThemeMode() {
    final themeString = _sharedPreferences.getString(_appearanceThemeKey);
    return ThemeMode.values.find((element) => element.stringValue == themeString);
  }

  @override
  Future<void> updateHasAnalyticsPermission(bool? permissionGranted) async {
    if (permissionGranted == null) {
      await _sharedPreferences.deleteKey(_analyticsPermissionKey);
    } else {
      await _sharedPreferences.saveBoolean(key: _analyticsPermissionKey, value: permissionGranted);
    }
  }

  @override
  bool? get hasAnalyticsPermission => _sharedPreferences.getBoolean(_analyticsPermissionKey);
}
