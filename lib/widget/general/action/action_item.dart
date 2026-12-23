import 'package:flutter_template/widget/provider/data_provider_widget.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:material_ui/material_ui.dart';

class ActionItem extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onClick;
  final String? semanticsLabel;
  final Color? color;

  const ActionItem({
    required this.icon,
    required this.onClick,
    this.semanticsLabel,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DataProviderWidget(
      childBuilderTheme: (context, theme) => SizedBox(
        height: 48,
        width: 48,
        child: Center(
          child: SizedBox(
            height: 48,
            width: 48,
            child: TouchFeedBack(
              semanticsLabel: semanticsLabel,
              borderRadius: BorderRadius.circular(48),
              onTapped: onClick,
              child: Center(
                child: Icon(
                  icon,
                  size: 24,
                  color: color ?? theme.bodyNeutralFaded,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
