import 'package:flutter/semantics.dart';
import 'package:flutter_template/widget/todo/todo_row_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/test_util.dart';

void main() {
  testWidgets('TodoRowItem selected state', (tester) async {
    final sut = TodoRowItem(
      onChanged: (value) {},
      title: 'Title',
      value: true,
    );
    await TestUtil.loadWidgetWithText(tester, sut);
    await TestUtil.takeScreenshot(tester, 'todo_row_item_selected_state');
  });

  testWidgets('TodoRowItem unselected state', (tester) async {
    final sut = TodoRowItem(
      onChanged: (value) {},
      title: 'Title',
      value: false,
    );
    await TestUtil.loadWidgetWithText(tester, sut);
    await TestUtil.takeScreenshot(tester, 'todo_row_item_unselected_state');
  });

  group('OnChanged', () {
    testWidgets('TodoRowItem selected state on changed', (tester) async {
      bool? newValue;
      final sut = TodoRowItem(
        title: 'Title',
        value: true,
        onChanged: (value) {
          newValue = value;
        },
      );
      await TestUtil.loadWidgetWithText(tester, sut);
      final finder = find.byType(TodoRowItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, false);
    });
    testWidgets('TodoRowItem unselected state on changed', (tester) async {
      bool? newValue;

      final sut = TodoRowItem(
        title: 'Title',
        value: false,
        onChanged: (value) {
          newValue = value;
        },
      );
      await TestUtil.loadWidgetWithText(tester, sut);
      final finder = find.byType(TodoRowItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, true);
    });
  });

  group('Semantics', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      for (final value in [true, false]) {
        testWidgets('TodoRowItem is announced as one checkbox on ${platform.name} with value: $value', (tester) async {
          bool? newValue;
          final sut = Theme(
            data: ThemeData(platform: platform),
            child: TodoRowItem(
              title: 'Title',
              value: value,
              onChanged: (value) {
                newValue = value;
              },
            ),
          );
          await TestUtil.loadWidgetWithText(tester, sut);

          // Nodes merged into their parent are not reachable by a screen reader.
          final tappableNodes = find.semantics.byPredicate(
            (node) => !node.isMergedIntoParent && node.getSemanticsData().hasAction(SemanticsAction.tap),
          );
          expect(tappableNodes, findsOne);
          expect(
            tappableNodes.evaluate().single,
            isSemantics(label: 'Title', hasCheckedState: true, isChecked: value, hasTapAction: true),
          );

          tester.semantics.tap(tappableNodes);
          await tester.pumpAndSettle();
          expect(newValue, !value);
        });
      }
    }
  });
}
