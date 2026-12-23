import 'package:flutter_template/util/env/flavor_config.dart';
import 'package:flutter_template/widget/general/svg_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/test_util.dart';

void main() {
  testWidgets('SvgIcon initial state', (tester) async {
    const values = FlavorValues(
      baseUrl: 'https://jsonplaceholder.typicode.com/',
      logNetworkInfo: false,
      showFullErrorMessages: false,
      dsn: '',
    );
    FlavorConfig(
      flavor: Flavor.prod,
      color: Colors.purple,
      name: 'Test',
      values: values,
    );
    const sut = SvgIcon(
      svgAsset: 'assets/images/icons/android/done.svg',
      color: Colors.amber,
    );

    await TestUtil.loadWidgetWithText(tester, sut);
    await TestUtil.takeScreenshot(tester, 'svg_icon_prod_initial_state');
  });
}
