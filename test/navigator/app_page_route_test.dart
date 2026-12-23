import 'package:flutter_template/navigator/app_page_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows its page with the transitions of the theme', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const SizedBox.shrink()),
    );

    final route = AppPageRoute<void>(builder: (_) => const Text('page'));
    navigatorKey.currentState!.push(route);
    await tester.pumpAndSettle();

    expect(route, isA<MaterialPageRoute<void>>());
    expect(find.text('page'), findsOneWidget);
  });
}
