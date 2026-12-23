import 'package:material_ui/material_ui.dart';

// The generator's own route is the SDK's, which misses the app theme's page transitions.
class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute({required super.builder, super.settings, super.fullscreenDialog});
}
