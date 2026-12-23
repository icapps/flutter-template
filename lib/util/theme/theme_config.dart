import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

@lazySingleton
class ThemeConfigUtil {
  var themeMode = ThemeMode.system;
}
