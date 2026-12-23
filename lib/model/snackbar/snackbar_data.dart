import 'package:material_ui/material_ui.dart';

enum SnackBarStyle {
  neutral,
  success,
  error,
}

@immutable
class SnackBarStyleData {
  final Color textColor;
  final Color backgroundColor;

  const SnackBarStyleData({
    required this.textColor,
    required this.backgroundColor,
  });
}
