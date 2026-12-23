import 'package:flutter_navigation_generator_annotations/flutter_navigation_generator_annotations.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/styles/theme_data.dart';
import 'package:flutter_template/viewmodel/license/license_viewmodel.dart';
import 'package:flutter_template/widget/general/base_screen/base_screen.dart';
import 'package:flutter_template/widget/provider/provider_widget.dart';
import 'package:material_ui/material_ui.dart';

@flutterRoute
class LicenseScreen extends StatefulWidget {
  const LicenseScreen({super.key});

  @override
  LicenseScreenState createState() => LicenseScreenState();
}

@visibleForTesting
class LicenseScreenState extends State<LicenseScreen> {
  @override
  Widget build(BuildContext context) {
    return ProviderWidget<LicenseViewModel>(
      create: getIt.call,
      consumerWithThemeAndLocalization: (context, viewModel, child, theme, localization) => BaseScreen.builder(
        title: localization.debugLicensesTitle,
        itemCount: viewModel.licenses.length,
        itemBuilder: (context, index) {
          final item = viewModel.licenses[index];
          return Card(
            color: theme.level1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: theme.bodyNeutralDefault.headingS,
                  ),
                  Container(height: 8),
                  Text(
                    item.license,
                    style: theme.bodyNeutralDefault.paragraphS,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
