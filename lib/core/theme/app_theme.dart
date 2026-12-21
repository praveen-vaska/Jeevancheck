import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light({
    JCAppThemePalette palette = JCAppThemePalette.emerald,
    bool highContrast = false,
    bool useGoogleFonts = true,
  }) {
    final tokens = JCColorTokens.forPalette(
      palette,
      Brightness.light,
      highContrast: highContrast,
    );

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: tokens.brand,
      onPrimary: Colors.white,
      primaryContainer: tokens.brandSoft,
      onPrimaryContainer: tokens.brandDeep,
      secondary: tokens.brandSecondary,
      onSecondary: Colors.white,
      secondaryContainer: tokens.brandMint,
      onSecondaryContainer: tokens.brandDeep,
      tertiary: tokens.accentTeal,
      onTertiary: tokens.brandDeep,
      tertiaryContainer: tokens.infoContainer,
      onTertiaryContainer: tokens.primaryText,
      error: tokens.critical,
      onError: Colors.white,
      errorContainer: tokens.criticalContainer,
      onErrorContainer: tokens.critical,
      surface: tokens.surface,
      onSurface: tokens.primaryText,
      surfaceContainerHighest: tokens.subtleSurface,
      onSurfaceVariant: tokens.secondaryText,
      outline: tokens.divider,
      outlineVariant: tokens.divider,
      shadow: Colors.black.withValues(alpha: 0.06),
      scrim: Colors.black.withValues(alpha: 0.45),
      inverseSurface: AppColors.darkSurface,
      onInverseSurface: AppColors.darkPrimaryText,
      inversePrimary: tokens.accentTeal,
    );

    final textTheme = AppTypography.buildTextTheme(
      primaryColor: tokens.primaryText,
      secondaryColor: tokens.secondaryText,
      useGoogleFonts: useGoogleFonts,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      textTheme: textTheme,
      highContrast: highContrast,
    );
  }

  static ThemeData dark({
    JCAppThemePalette palette = JCAppThemePalette.emerald,
    bool highContrast = false,
    bool useGoogleFonts = true,
  }) {
    final tokens = JCColorTokens.forPalette(
      palette,
      Brightness.dark,
      highContrast: highContrast,
    );

    final darkBase = Color.lerp(Colors.black, tokens.heroStart, 0.35)!;

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: tokens.brand,
      onPrimary: darkBase,
      primaryContainer: tokens.brandSoft,
      onPrimaryContainer: tokens.brand,
      secondary: tokens.brandSecondary,
      onSecondary: Colors.white,
      secondaryContainer: tokens.brandMint,
      onSecondaryContainer: tokens.primaryText,
      tertiary: tokens.accentTeal,
      onTertiary: darkBase,
      tertiaryContainer: tokens.infoContainer,
      onTertiaryContainer: tokens.primaryText,
      error: tokens.critical,
      onError: const Color(0xFF330A0A),
      errorContainer: tokens.criticalContainer,
      onErrorContainer: tokens.critical,
      surface: tokens.surface,
      onSurface: tokens.primaryText,
      surfaceContainerHighest: tokens.elevatedSurface,
      onSurfaceVariant: tokens.secondaryText,
      outline: tokens.divider,
      outlineVariant: tokens.divider,
      shadow: Colors.black.withValues(alpha: 0.35),
      scrim: Colors.black.withValues(alpha: 0.65),
      inverseSurface: AppColors.surface,
      onInverseSurface: AppColors.primaryText,
      inversePrimary: tokens.heroStart,
    );

    final textTheme = AppTypography.buildTextTheme(
      primaryColor: tokens.primaryText,
      secondaryColor: tokens.secondaryText,
      useGoogleFonts: useGoogleFonts,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      textTheme: textTheme,
      highContrast: highContrast,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required JCColorTokens tokens,
    required TextTheme textTheme,
    required bool highContrast,
  }) {
    final borderWidth = highContrast ? 1.5 : 1.0;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      textTheme: textTheme,
      dividerColor: tokens.divider,
      extensions: [tokens],
      dividerTheme: DividerThemeData(
        color: tokens.divider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: colorScheme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: colorScheme.brightness,
          systemStatusBarContrastEnforced: false,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlAll,
          side: BorderSide(
            color: tokens.divider,
            width: borderWidth,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.elevatedSurface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.heroAll,
          side: BorderSide(color: tokens.divider, width: borderWidth),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: tokens.divider, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: tokens.divider, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: tokens.brand, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: tokens.critical, width: 1.5),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.mutedText),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.brand,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(48, 50),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.primaryText,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          side: BorderSide(color: tokens.divider, width: borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.brand,
          minimumSize: const Size(44, 44),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surface,
        selectedColor: tokens.brandSoft,
        side: BorderSide(color: tokens.divider, width: borderWidth),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: textTheme.labelMedium?.copyWith(color: tokens.primaryText),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs + 2,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.primaryText,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.background,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.primaryText,
          borderRadius: AppRadius.smAll,
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: tokens.background),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.brandSoft,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.brandSoft,
        selectedIconTheme: IconThemeData(color: tokens.brand),
        unselectedIconTheme: IconThemeData(color: tokens.secondaryText),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return tokens.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.brand;
          return tokens.subtleSurface;
        }),
      ),
    );
  }
}
