import 'package:flutter_localizations/flutter_localizations.dart' as sdk show GlobalMaterialLocalizations; // ignore: deprecated_member_use
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/styles/theme_data.dart';
import 'package:flutter_template/util/locale/localization_delegate.dart';
import 'package:flutter_template/util/locale/localization_fallback_cupertino_delegate.dart';
import 'package:flutter_template/viewmodel/global/global_viewmodel.dart';
import 'package:flutter_template/widget/provider/provider_widget.dart';
import 'package:material_ui/material_ui.dart';

class TestApp extends StatelessWidget {
  final Widget home;
  final LocalizationDelegate? localeDelegate;

  const TestApp({
    required this.home,
    required this.localeDelegate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ProviderWidget<GlobalViewModel>(
      create: () => getIt()..init(),
      lazy: true,
      consumer: (context, viewModel, consumerChild) => MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: [
          if (localeDelegate == null && viewModel.localeDelegate != null) ...[
            viewModel.localeDelegate!,
          ] else if (localeDelegate != null) ...[
            localeDelegate!,
          ],
          ...GlobalMaterialLocalizations.delegates,
          // Packages still on the SDK's Material need its localizations.
          ...sdk.GlobalMaterialLocalizations.delegates, // ignore: deprecated_member_use
          GlobalWidgetsLocalizations.delegate,
          FallbackCupertinoLocalisationsDelegate.delegate,
        ],
        locale: viewModel.locale,
        supportedLocales: viewModel.supportedLocales,
        themeMode: viewModel.themeMode,
        theme: FlutterTemplateThemeData.lightTheme(viewModel.targetPlatform),
        darkTheme: FlutterTemplateThemeData.darkTheme(viewModel.targetPlatform),
        home: home,
      ),
    );
  }
}
