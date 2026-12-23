import 'package:flutter_template/repository/debug/debug_repository.dart';
import 'package:flutter_template/repository/locale/locale_repository.dart';
import 'package:flutter_template/repository/shared_prefs/local/local_storage.dart';
import 'package:flutter_template/util/locale/localization.dart';
import 'package:flutter_template/util/locale/localization_keys.dart';
import 'package:flutter_template/util/locale/localization_overrides.dart';
import 'package:flutter_template/util/theme/theme_config.dart';
import 'package:flutter_template/viewmodel/global/global_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'global_viewmodel_test.mocks.dart';

@GenerateMocks([
  LocaleRepository,
  DebugRepository,
  LocalStorage,
  ThemeConfigUtil,
  LocalizationOverrides,
])
void main() {
  late GlobalViewModel sut;
  late LocaleRepository localeRepo;
  late DebugRepository debugRepo;
  late LocalStorage localStorage;
  late ThemeConfigUtil themeConfigUtil;
  late LocalizationOverrides localizationOverrides;

  setUp(() async {
    localeRepo = MockLocaleRepository();
    debugRepo = MockDebugRepository();
    localStorage = MockLocalStorage();
    themeConfigUtil = MockThemeConfigUtil();
    localizationOverrides = MockLocalizationOverrides();

    sut = GlobalViewModel(
      localeRepo,
      debugRepo,
      localStorage,
      themeConfigUtil,
      localizationOverrides,
    );
  });
  tearDown(() {
    verifyNoMoreInteractions(localeRepo);
    verifyNoMoreInteractions(debugRepo);
    verifyNoMoreInteractions(localStorage);
    verifyNoMoreInteractions(themeConfigUtil);
  });

  test('GlobalViewModel init', () async {
    when(localeRepo.getCustomLocale()).thenAnswer((_) => null);
    when(debugRepo.getTargetPlatform()).thenReturn(null);
    when(localStorage.getThemeMode()).thenReturn(ThemeMode.system);
    await sut.init();
    verify(debugRepo.getTargetPlatform()).calledOnce();
    verify(localStorage.getThemeMode()).calledOnce();
    verify(localeRepo.getCustomLocale()).calledOnce();
    verify(themeConfigUtil.themeMode = ThemeMode.system).calledOnce();
  });

  test('GlobalViewModel init with saved locale', () async {
    when(localeRepo.getCustomLocale()).thenAnswer((_) => const Locale('nl'));
    when(debugRepo.getTargetPlatform()).thenReturn(null);
    when(localStorage.getThemeMode()).thenReturn(ThemeMode.system);
    await sut.init();
    verify(debugRepo.getTargetPlatform()).calledOnce();
    verify(localStorage.getThemeMode()).calledOnce();
    verify(localeRepo.getCustomLocale()).calledOnce();
    verify(themeConfigUtil.themeMode = ThemeMode.system).calledOnce();
  });

  group('After init', () {
    setUp(() async {
      when(localeRepo.getCustomLocale()).thenAnswer((_) => null);
      when(debugRepo.getTargetPlatform()).thenReturn(null);
      when(localStorage.getThemeMode()).thenReturn(ThemeMode.system);
      await sut.init();
      reset(localeRepo);
      reset(debugRepo);
      reset(localStorage);
      reset(themeConfigUtil);
    });

    test('GlobalViewModel onSwitchToDutch', () async {
      expect(sut.showsTranslationKeys, false);
      sut.toggleTranslationKeys();
      expect(sut.showsTranslationKeys, true);
    });

    group('Locale', () {
      test('GlobalViewModel onSwitchToDutch', () async {
        await sut.onSwitchToDutch();
        expect(sut.locale?.languageCode, 'nl');
        verify(localeRepo.setCustomLocale(any)).calledOnce();
      });

      test('GlobalViewModel onSwitchToEnglish', () async {
        await sut.onSwitchToDutch();
        expect(sut.locale?.languageCode, 'nl');
        reset(localeRepo);
        reset(debugRepo);
        await sut.onSwitchToEnglish();
        expect(sut.locale?.languageCode, 'en');
        verify(localeRepo.setCustomLocale(any)).calledOnce();
      });

      test('GlobalViewModel onSwitchToSystemLanguage', () async {
        await sut.onSwitchToDutch();
        expect(sut.locale?.languageCode, 'nl');
        reset(localeRepo);
        reset(debugRepo);
        await sut.onSwitchToSystemLanguage();
        expect(sut.locale, null);
        verify(localeRepo.setCustomLocale(null)).calledOnce();
      });

      group('getCurrentLanguage', () {
        test('GlobalViewModel getCurrentLanguage English', () async {
          await sut.onSwitchToEnglish();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.isLanguageSelected(null), false);
          expect(sut.isLanguageSelected('en'), true);
          expect(sut.isLanguageSelected('nl'), false);
          expect(sut.getCurrentLanguage(), 'English');
        });

        test('GlobalViewModel getCurrentLanguage Nederlands', () async {
          await sut.onSwitchToDutch();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.isLanguageSelected(null), false);
          expect(sut.isLanguageSelected('en'), false);
          expect(sut.isLanguageSelected('nl'), true);
          expect(sut.getCurrentLanguage(), 'Nederlands');
        });

        test('GlobalViewModel getCurrentPlatform default', () async {
          await sut.onSwitchToSystemLanguage();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.isLanguageSelected(null), true);
          expect(sut.isLanguageSelected('en'), false);
          expect(sut.isLanguageSelected('nl'), false);
          expect(sut.getCurrentLanguage(), 'English');
        });
      });
    });

    group('Selected Platform', () {
      test('GlobalViewModel setSelectedPlatformToAndroid', () async {
        when(debugRepo.getTargetPlatform()).thenReturn(null);
        await sut.setSelectedPlatformToAndroid();
        verify(debugRepo.saveSelectedPlatform('android')).calledOnce();
        verify(debugRepo.getTargetPlatform()).calledOnce();
      });

      test('GlobalViewModel setSelectedPlatformToIOS', () async {
        when(debugRepo.getTargetPlatform()).thenReturn(null);
        await sut.setSelectedPlatformToIOS();
        verify(debugRepo.saveSelectedPlatform('ios')).calledOnce();
        verify(debugRepo.getTargetPlatform()).calledOnce();
      });

      test('GlobalViewModel setSelectedPlatformToDefault', () async {
        when(debugRepo.getTargetPlatform()).thenReturn(null);
        await sut.setSelectedPlatformToDefault();
        verify(debugRepo.saveSelectedPlatform(null)).calledOnce();
        verify(debugRepo.getTargetPlatform()).calledOnce();
      });

      group('getCurrentPlatform', () {
        test('GlobalViewModel getCurrentPlatform android', () async {
          when(debugRepo.getTargetPlatform()).thenAnswer((_) => TargetPlatform.android);
          await sut.setSelectedPlatformToAndroid();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.getCurrentPlatform(), LocalizationKeys.generalLabelAndroid);
        });

        test('GlobalViewModel getCurrentPlatform ios', () async {
          when(debugRepo.getTargetPlatform()).thenAnswer((_) => TargetPlatform.iOS);
          await sut.setSelectedPlatformToIOS();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.getCurrentPlatform(), LocalizationKeys.generalLabelIos);
        });

        test('GlobalViewModel getCurrentPlatform android', () async {
          when(debugRepo.getTargetPlatform()).thenAnswer((_) => null);
          await sut.setSelectedPlatformToDefault();
          reset(localeRepo);
          reset(debugRepo);
          expect(sut.getCurrentPlatform(), LocalizationKeys.generalLabelSystemDefault);
        });
      });
    });

    test('GlobalViewModel locales', () {
      expect(sut.locale, isNull);
      expect(sut.localeDelegate, isNotNull);
      expect(sut.supportedLocales, unorderedEquals(const [Locale('en'), Locale('nl')]));
    });

    test('GlobalViewModel isLanguageSelected', () async {
      expect(sut.isLanguageSelected(null), true);
      expect(sut.isLanguageSelected('nl'), false);

      await sut.onSwitchToDutch();
      verify(localeRepo.setCustomLocale(const Locale('nl'))).calledOnce();

      expect(sut.isLanguageSelected('nl'), true);
      expect(sut.isLanguageSelected('en'), false);
      expect(sut.isLanguageSelected(null), false);
    });

    test('GlobalViewModel overrideLocalizations keeps the saved locale', () {
      when(localeRepo.getCustomLocale()).thenReturn(const Locale('nl'));

      sut.overrideLocalizations();

      expect(sut.locale, const Locale('nl'));
      verify(localeRepo.getCustomLocale()).calledOnce();
    });

    test('GlobalViewModel getAppearanceValue', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final localization = await Localization.load(locale: const Locale('en'));

      for (final MapEntry(key: themeMode, value: label) in {ThemeMode.dark: 'Dark', ThemeMode.light: 'Light', ThemeMode.system: 'System default'}.entries) {
        when(themeConfigUtil.themeMode).thenReturn(themeMode);
        expect(sut.getAppearanceValue(localization), label);
      }
      verify(themeConfigUtil.themeMode).called3Times();
    });
  });
}
