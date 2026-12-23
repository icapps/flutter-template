import 'package:flutter/semantics.dart';
import 'package:flutter_template/util/locale/localization_keys.dart';
import 'package:flutter_template/widget/general/base_screen/base_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../util/test_util.dart';

void main() {
  Future<void> loadPushedScreen(WidgetTester tester, Widget child) async {
    final sut = Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => BaseScreen.child(title: 'Title', child: child),
          ),
        ),
        child: const Text('Open'),
      ),
    );
    await TestUtil.loadWidgetWithText(tester, sut);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('BaseScreen announces its texts separately and only the back button as tappable', (tester) async {
    await loadPushedScreen(tester, const Column(children: [Text('First'), Text('Second')]));

    expect(find.semantics.byLabel('TITLE'), findsOne);
    expect(find.semantics.byLabel('First'), findsOne);
    expect(find.semantics.byLabel('Second'), findsOne);

    final tappableNodes = find.semantics.byAction(SemanticsAction.tap);
    expect(tappableNodes, findsOne);
    expect(tappableNodes.evaluate().single, isSemantics(label: LocalizationKeys.semanticBack, isButton: true));
  });

  testWidgets('BaseScreen removes the focus when tapping outside the input field', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await loadPushedScreen(
      tester,
      Column(
        children: [
          TextField(focusNode: focusNode),
          const SizedBox(height: 100),
          const Text('Outside'),
        ],
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, true);

    await tester.tap(find.text('Outside'));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, false);
  });
}
