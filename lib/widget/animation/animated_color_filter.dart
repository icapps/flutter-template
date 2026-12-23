import 'package:flutter_template/styles/theme_durations.dart';
import 'package:material_ui/material_ui.dart';

class AnimatedColorFilter extends StatelessWidget {
  final Color color;
  final Widget Function(BuildContext, Color) builder;

  const AnimatedColorFilter({
    required this.color,
    required this.builder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: ColorTween(begin: Colors.white, end: color),
      duration: ThemeDurations.shortAnimationDuration,
      builder: (_, color, _) => builder(context, color ?? Colors.transparent),
    );
  }
}
