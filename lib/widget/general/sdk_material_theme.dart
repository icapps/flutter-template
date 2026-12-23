import 'package:flutter/material.dart' as sdk; // ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';

class SdkMaterialTheme extends StatelessWidget {
  final Widget child;

  const SdkMaterialTheme({required this.child, super.key});

  // Packages still on the SDK's Material (buttons, snackbars, HTML) read its theme, not the app's.
  // MaterialUiCompatibilityBridge would do this too, but blanks the app while the translations load.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    return sdk.Theme(
      data: sdk.ThemeData(
        platform: theme.platform,
        iconTheme: theme.iconTheme,
        colorScheme: sdk.ColorScheme(
          brightness: colors.brightness,
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          primaryContainer: colors.primaryContainer,
          onPrimaryContainer: colors.onPrimaryContainer,
          secondary: colors.secondary,
          onSecondary: colors.onSecondary,
          secondaryContainer: colors.secondaryContainer,
          onSecondaryContainer: colors.onSecondaryContainer,
          tertiary: colors.tertiary,
          onTertiary: colors.onTertiary,
          tertiaryContainer: colors.tertiaryContainer,
          onTertiaryContainer: colors.onTertiaryContainer,
          error: colors.error,
          onError: colors.onError,
          errorContainer: colors.errorContainer,
          onErrorContainer: colors.onErrorContainer,
          surface: colors.surface,
          onSurface: colors.onSurface,
          onSurfaceVariant: colors.onSurfaceVariant,
          surfaceContainerLowest: colors.surfaceContainerLowest,
          surfaceContainerLow: colors.surfaceContainerLow,
          surfaceContainer: colors.surfaceContainer,
          surfaceContainerHigh: colors.surfaceContainerHigh,
          surfaceContainerHighest: colors.surfaceContainerHighest,
          outline: colors.outline,
          outlineVariant: colors.outlineVariant,
          inverseSurface: colors.inverseSurface,
          onInverseSurface: colors.onInverseSurface,
          inversePrimary: colors.inversePrimary,
          surfaceTint: colors.surfaceTint,
        ),
        textTheme: sdk.TextTheme(
          displayLarge: text.displayLarge,
          displayMedium: text.displayMedium,
          displaySmall: text.displaySmall,
          headlineLarge: text.headlineLarge,
          headlineMedium: text.headlineMedium,
          headlineSmall: text.headlineSmall,
          titleLarge: text.titleLarge,
          titleMedium: text.titleMedium,
          titleSmall: text.titleSmall,
          bodyLarge: text.bodyLarge,
          bodyMedium: text.bodyMedium,
          bodySmall: text.bodySmall,
          labelLarge: text.labelLarge,
          labelMedium: text.labelMedium,
          labelSmall: text.labelSmall,
        ),
      ),
      child: child,
    );
  }
}
