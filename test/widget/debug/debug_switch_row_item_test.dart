import 'package:flutter/semantics.dart';
import 'package:flutter_template/widget/debug/debug_switch_row_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../util/test_util.dart';

void main() {
  testWidgets('DebugRowSwitchItem selected state', (tester) async {
    final widget = DebugRowSwitchItem(
      title: 'Title',
      value: true,
      onChanged: (value) {},
    );

    await TestUtil.loadWidgetWithText(tester, widget);
    await TestUtil.takeScreenshot(tester, 'debug_switch_row_item_selected_state');
  });

  testWidgets('DebugRowSwitchItem selected state with subtitle', (tester) async {
    final widget = DebugRowSwitchItem(
      title: 'Title',
      subTitle: 'SubTitle',
      value: true,
      onChanged: (value) {},
    );

    await TestUtil.loadWidgetWithText(tester, widget);
    await TestUtil.takeScreenshot(tester, 'debug_switch_row_item_selected_state_subtitle');
  });

  testWidgets('DebugRowSwitchItem unselected state', (tester) async {
    final widget = DebugRowSwitchItem(
      title: 'Title',
      value: false,
      onChanged: (value) {},
    );

    await TestUtil.loadWidgetWithText(tester, widget);
    await TestUtil.takeScreenshot(tester, 'debug_switch_row_item_unselected_state');
  });

  testWidgets('DebugRowSwitchItem unselected state with subtitle', (tester) async {
    final widget = DebugRowSwitchItem(
      title: 'Title',
      subTitle: 'SubTitle',
      value: false,
      onChanged: (value) {},
    );

    await TestUtil.loadWidgetWithText(tester, widget);
    await TestUtil.takeScreenshot(tester, 'debug_switch_row_item_unselected_state_subtitle');
  });

  group('OnChanged', () {
    testWidgets('DebugRowSwitchItem selected state', (tester) async {
      bool? newValue;
      final widget = DebugRowSwitchItem(
        title: 'Title',
        value: true,
        onChanged: (value) {
          newValue = value;
        },
      );

      await TestUtil.loadWidgetWithText(tester, widget);
      final finder = find.byType(DebugRowSwitchItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, false);
    });

    testWidgets('DebugRowSwitchItem selected state with subtitle', (tester) async {
      bool? newValue;
      final widget = DebugRowSwitchItem(
        title: 'Title',
        subTitle: 'SubTitle',
        value: true,
        onChanged: (value) {
          newValue = value;
        },
      );

      await TestUtil.loadWidgetWithText(tester, widget);
      final finder = find.byType(DebugRowSwitchItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, false);
    });

    testWidgets('DebugRowSwitchItem unselected state', (tester) async {
      bool? newValue;
      final widget = DebugRowSwitchItem(
        title: 'Title',
        value: false,
        onChanged: (value) {
          newValue = value;
        },
      );

      await TestUtil.loadWidgetWithText(tester, widget);
      final finder = find.byType(DebugRowSwitchItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, true);
    });

    testWidgets('DebugRowSwitchItem unselected state with subtitle', (tester) async {
      bool? newValue;
      final widget = DebugRowSwitchItem(
        title: 'Title',
        subTitle: 'SubTitle',
        value: false,
        onChanged: (value) {
          newValue = value;
        },
      );

      await TestUtil.loadWidgetWithText(tester, widget);
      final finder = find.byType(DebugRowSwitchItem);
      expect(finder, findsOneWidget);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(newValue, true);
    });
  });

  group('Semantics', () {
    for (final value in [true, false]) {
      testWidgets('DebugRowSwitchItem is announced as one switch with value: $value', (tester) async {
        bool? newValue;
        final widget = DebugRowSwitchItem(
          title: 'Title',
          subTitle: 'SubTitle',
          value: value,
          onChanged: (value) {
            newValue = value;
          },
        );

        await TestUtil.loadWidgetWithText(tester, widget);

        // Nodes merged into their parent are not reachable by a screen reader.
        final tappableNodes = find.semantics.byPredicate(
          (node) => !node.isMergedIntoParent && node.getSemanticsData().hasAction(SemanticsAction.tap),
        );
        expect(tappableNodes, findsOne);
        expect(
          tappableNodes.evaluate().single,
          containsSemantics(
            label: 'Title\nSubTitle',
            hasToggledState: true,
            isToggled: value,
            hasTapAction: true,
          ),
        );

        tester.semantics.tap(tappableNodes);
        await tester.pumpAndSettle();
        expect(newValue, !value);
      });
    }
  });
}
