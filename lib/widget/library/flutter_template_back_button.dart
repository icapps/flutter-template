import 'package:flutter_template/util/keys.dart';
import 'package:flutter_template/widget/general/action/action_item.dart';
import 'package:flutter_template/widget/provider/data_provider_widget.dart';
import 'package:icapps_icons/icapps_icons.dart';
import 'package:material_ui/material_ui.dart';

class FlutterTemplateBackButton extends StatelessWidget {
  final VoidCallback? onClick;
  final bool fullScreen;
  final bool isLight;

  const FlutterTemplateBackButton({
    required this.onClick,
    this.isLight = true,
    this.fullScreen = false,
    super.key,
  });

  const FlutterTemplateBackButton.light({
    required this.onClick,
    this.fullScreen = false,
    super.key,
  }) : isLight = true;

  const FlutterTemplateBackButton.dark({
    required this.onClick,
    this.fullScreen = false,
    super.key,
  }) : isLight = false;

  @override
  Widget build(BuildContext context) {
    return DataProviderWidget(
      childBuilder: (context, theme, localization) => ActionItem(
        key: Keys.backButton,
        icon: getCorrectIcon(context),
        color: isLight ? theme.pureWhite : theme.main,
        semanticsLabel: localization.semanticBack,
        onClick: onClick,
      ),
    );
  }

  IconData getCorrectIcon(BuildContext context) {
    if (fullScreen) {
      return IcappsIcons.x;
    }
    return IcappsIcons.arrowLeft;
  }
}
