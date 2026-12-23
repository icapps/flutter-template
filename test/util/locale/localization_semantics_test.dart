import 'package:flutter/widgets.dart';
import 'package:flutter_template/util/locale/localization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('English semantic labels', () async {
    final localization = await Localization.load(locale: const Locale('en'));

    expect(localization.semanticAnalyticsScreenImage, 'Analytics permission');
    expect(localization.semanticTodoListScreenDownloadAction, 'Download todos');
    expect(localization.semanticTodoListScreenAddAction, 'Add todo');
    expect(localization.semanticBottomNavigationItem('Todo'), 'Bottom navigation item Todo');
    expect(localization.semanticBack, 'Back');
  });

  test('Dutch semantic labels', () async {
    final localization = await Localization.load(locale: const Locale('nl'));

    expect(localization.semanticAnalyticsScreenImage, 'Analytics permissie');
    expect(localization.semanticTodoListScreenDownloadAction, "Download todo's");
    expect(localization.semanticTodoListScreenAddAction, 'Voeg todo toe');
    expect(localization.semanticBottomNavigationItem('Todo'), 'Navigatie-item Todo');
    expect(localization.semanticBack, 'Terug');
  });
}
