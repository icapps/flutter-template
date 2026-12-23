import 'package:flutter_template/widget/general/sdk_material_theme.dart';
import 'package:flutter/material.dart' as sdk; // ignore: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('keeps the app font and colours inside an SDK Material', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          fontFamily: 'rubik',
          colorScheme: const ColorScheme.light(primary: Color(0xFF00FF00)),
        ),
        builder: (context, child) => SdkMaterialTheme(child: child!),
        home: const sdk.Material(child: Text('Ride')),
      ),
    );

    final context = tester.element(find.text('Ride'));
    expect(DefaultTextStyle.of(context).style.fontFamily, 'rubik');
    expect(sdk.Theme.of(context).colorScheme.primary, const Color(0xFF00FF00));
  });

  testWidgets('leaves the icons as the app theme draws them', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(iconTheme: const IconThemeData(color: Color(0xFFFF0000), size: 20)),
        builder: (context, child) => SdkMaterialTheme(child: child!),
        home: const Icon(Icons.add),
      ),
    );

    final icons = IconTheme.of(tester.element(find.byIcon(Icons.add)));
    expect(icons.color, const Color(0xFFFF0000));
    expect(icons.size, 20);
  });
}
