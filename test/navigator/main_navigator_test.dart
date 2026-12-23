import 'package:another_flushbar/flushbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/model/exceptions/bad_request_error.dart';
import 'package:flutter_template/model/exceptions/general_error.dart';
import 'package:flutter_template/model/snackbar/snackbar_data.dart';
import 'package:flutter_template/navigator/main_navigator.dart';
import 'package:flutter_template/styles/theme_durations.dart';
import 'package:flutter_template/util/env/flavor_config.dart';
import 'package:flutter_template/util/locale/localization_keys.dart';
import 'package:flutter_template/util/snackbar/error_util.dart';
import 'package:flutter_template/util/theme/theme_config.dart';
import 'package:flutter_template/viewmodel/global/global_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../screen/seed.dart';
import '../util/test_util.mocks.dart';

void main() {
  late MainNavigator sut;

  void seedFlavor({required bool showFullErrorMessages}) => FlavorConfig(
    // The snack bar closes after 1 ms in the test flavor, while it is still opening.
    flavor: Flavor.alpha,
    name: 'main_navigator_test',
    color: Colors.amber,
    values: FlavorValues(
      baseUrl: 'https://localhost/',
      logNetworkInfo: false,
      showFullErrorMessages: showFullErrorMessages,
      dsn: '',
    ),
  );

  setUp(() {
    sut = MainNavigator(ErrorUtil());
    getIt
      ..registerSingleton<MainNavigator>(sut)
      ..registerSingleton<GlobalViewModel>(MockGlobalViewModel())
      ..registerSingleton<ThemeConfigUtil>(ThemeConfigUtil());
    seedGlobalViewModel();
    seedFlavor(showFullErrorMessages: false);
  });

  tearDown(() async {
    await getIt.reset();
  });

  /// Runs [check] while the snack bar of [show] is visible, and then lets it close.
  Future<void> withSnackBar(WidgetTester tester, {required void Function() show, required void Function(Flushbar<dynamic> snackBar) check}) async {
    await tester.pumpWidget(const InternalApp.test(home: Scaffold()));
    await tester.pumpAndSettle();
    show();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    check(tester.widget<Flushbar<dynamic>>(find.byWidgetPredicate((widget) => widget is Flushbar)));
    await tester.pump(ThemeDurations.snackBarDuration);
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((widget) => widget is Flushbar), findsNothing);
  }

  double contrast(Color first, Color second) {
    final luminances = [first.computeLuminance(), second.computeLuminance()]..sort();
    return (luminances.last + 0.05) / (luminances.first + 0.05);
  }

  for (final style in SnackBarStyle.values) {
    testWidgets('a ${style.name} snack bar has a readable text', (tester) async {
      await withSnackBar(
        tester,
        show: () => sut.showCustomSnackBar(title: 'Title', message: 'Message', style: style),
        check: (snackBar) {
          expect(find.text('Title'), findsOneWidget);
          expect(find.text('Message'), findsOneWidget);
          expect(contrast(snackBar.messageColor!, snackBar.backgroundColor), greaterThanOrEqualTo(4.5));
          expect(contrast(snackBar.titleColor!, snackBar.backgroundColor), greaterThanOrEqualTo(4.5));
        },
      );
    });
  }

  testWidgets('shows a text error as it is', (tester) async {
    await withSnackBar(
      tester,
      show: () => sut.showError('Try again later'),
      check: (_) => expect(find.text('Try again later'), findsOneWidget),
    );
  });

  testWidgets('shows the translation of a title and a message key', (tester) async {
    await withSnackBar(
      tester,
      show: () => sut.showErrorWithLocaleKey(titleKey: LocalizationKeys.todoTitle, messageKey: LocalizationKeys.errorGeneral),
      check: (_) {
        expect(find.text('Todo'), findsOneWidget);
        expect(find.text('Something went wrong'), findsOneWidget);
      },
    );
  });

  testWidgets('shows the translation of a localized error', (tester) async {
    await withSnackBar(
      tester,
      show: () => sut.showError(GeneralError()),
      check: (_) => expect(find.text('Something went wrong'), findsOneWidget),
    );
  });

  testWidgets('shows a general message for an unknown error', (tester) async {
    await withSnackBar(
      tester,
      show: () => sut.showError(Exception('unknown')),
      check: (_) => expect(find.text('Something went wrong'), findsOneWidget),
    );
  });

  testWidgets('shows the translation of a network error', (tester) async {
    await withSnackBar(
      tester,
      show: () => sut.showError(BadRequestError(DioException(requestOptions: RequestOptions()))),
      check: (_) => expect(find.text('Bad request error'), findsOneWidget),
    );
  });

  group('a network error that users should not see', () {
    final error = _InternalNetworkError(DioException(requestOptions: RequestOptions()));

    testWidgets('is a general message for the user', (tester) async {
      await withSnackBar(
        tester,
        show: () => sut.showError(error),
        check: (_) => expect(find.text('Something went wrong'), findsOneWidget),
      );
    });

    testWidgets('shows the code to testers', (tester) async {
      seedFlavor(showFullErrorMessages: true);
      await withSnackBar(
        tester,
        show: () => sut.showError(error),
        check: (_) => expect(find.text('Something went wrong (code: 400)'), findsOneWidget),
      );
    });
  });
}

class _InternalNetworkError extends BadRequestError {
  _InternalNetworkError(super.dioException);

  @override
  bool get showInProduction => false;
}
