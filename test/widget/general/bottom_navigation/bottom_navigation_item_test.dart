import 'package:flutter_template/util/locale/localization_keys.dart';
import 'package:flutter_template/widget/general/bottom_navigation/bottom_navigation_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_icons/icapps_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../util/test_util.dart';

void main() {
  Future<void> loadItem(WidgetTester tester, {required TargetPlatform platform, bool isSelected = false, VoidCallback? onTap}) async {
    final sut = Theme(
      data: ThemeData(platform: platform),
      child: Row(
        children: [
          BottomNavigationItem(
            isSelected: isSelected,
            labelKey: LocalizationKeys.todoTitle,
            iconActive: IcappsIcons.alarmFilled,
            iconInactive: IcappsIcons.alarm,
            onTap: onTap ?? () {},
          ),
        ],
      ),
    );
    await TestUtil.loadWidgetWithText(tester, sut);
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    group('BottomNavigationItem semantics on ${platform.name}', () {
      for (final isSelected in [true, false]) {
        testWidgets('is announced once as a button with isSelected: $isSelected', (tester) async {
          await loadItem(tester, platform: platform, isSelected: isSelected);

          expect(find.semantics.byLabel(RegExp(LocalizationKeys.todoTitle)), findsNothing);
          expect(
            tester.getSemantics(find.bySemanticsLabel(LocalizationKeys.semanticBottomNavigationItem)),
            isSemantics(
              label: LocalizationKeys.semanticBottomNavigationItem,
              isButton: true,
              isSelected: isSelected,
              hasTapAction: true,
            ),
          );
        });
      }

      testWidgets('can be activated with a semantic tap', (tester) async {
        var taps = 0;
        await loadItem(tester, platform: platform, onTap: () => taps++);

        tester.semantics.tap(find.semantics.byLabel(LocalizationKeys.semanticBottomNavigationItem));
        await tester.pumpAndSettle();

        expect(taps, 1);
      });
    });
  }
}
