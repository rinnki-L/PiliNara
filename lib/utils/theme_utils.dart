import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';

abstract final class ThemeUtils {
  static late ThemeData lightTheme;

  static late ThemeData darkTheme;

  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    final fontWeight = Pref.appFontWeight;
    final bentoBase = isDark ? BentoTokens.dark : BentoTokens.light;
    final bento = bentoBase.copyWith(
      accent: colorScheme.primary,
      onAccent: colorScheme.onPrimary,
      accentSoft: colorScheme.primary.withValues(
        alpha: isDark ? 0.18 : 0.08,
      ),
      focusRing: colorScheme.primary,
    );
    final bentoColorScheme = colorScheme.copyWith(
      surface: bento.pageBackground,
      onSurface: bento.textPrimary,
      surfaceTint: Colors.transparent,
      outline: bento.textSecondary,
      outlineVariant: bento.border,
      primary: bento.accent,
      onPrimary: bento.onAccent,
      surfaceContainerLowest: bento.pageBackground,
      surfaceContainerLow: bento.cardSurface,
      surfaceContainer: bento.cardSurface,
      surfaceContainerHigh: bento.cardSurfaceRaised,
      surfaceContainerHighest: bento.cardSurfaceRaised,
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
      side: BorderSide(color: bento.border),
    );
    final mediumShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BentoTokens.radiusMedium),
      side: BorderSide(color: bento.border),
    );
    final largeShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BentoTokens.radiusLarge),
      side: BorderSide(color: bento.border),
    );

    TextTheme? textTheme;
    if (fontWeight != .normal) {
      final textStyle = TextStyle(fontWeight: fontWeight);
      textTheme = TextTheme(
        displayLarge: textStyle,
        displayMedium: textStyle,
        displaySmall: textStyle,
        headlineLarge: textStyle,
        headlineMedium: textStyle,
        headlineSmall: textStyle,
        titleLarge: textStyle,
        titleMedium: textStyle,
        titleSmall: textStyle,
        bodyLarge: textStyle,
        bodyMedium: textStyle,
        bodySmall: textStyle,
        labelLarge: textStyle,
        labelMedium: textStyle,
        labelSmall: textStyle,
      );
    }

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: bentoColorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: bento.pageBackground,
      canvasColor: bento.pageBackground,
      extensions: [BentoThemeData(tokens: bento)],
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: bento.pageBackground,
        foregroundColor: bento.textPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: fontWeight,
          color: bento.textPrimary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bento.cardSurface,
        indicatorColor: bento.accentSoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: bento.textPrimary,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: bento.pageBackground,
        indicatorColor: bento.accentSoft,
        selectedIconTheme: IconThemeData(color: bento.accent),
        unselectedIconTheme: IconThemeData(color: bento.textSecondary),
        selectedLabelTextStyle: TextStyle(
          color: bento.accent,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: TextStyle(color: bento.textSecondary),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: bento.cardSurface,
        indicatorColor: bento.accentSoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: bento.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(BentoTokens.radiusLarge),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        actionTextColor: bento.accent,
        closeIconColor: bento.textSecondary,
        backgroundColor: bento.cardSurfaceRaised,
        contentTextStyle: TextStyle(color: bento.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: bento.cardSurface,
        elevation: 0,
        shadowColor: bento.shadow,
        surfaceTintColor: Colors.transparent,
        shape: mediumShape,
        menuPadding: const EdgeInsets.symmetric(vertical: 4),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            color: bento.textPrimary,
            fontSize: 14,
            letterSpacing: 0.1,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: cardShape,
        controlAffinity: ListTileControlAffinity.leading,
        iconColor: bento.textSecondary,
        textColor: bento.textPrimary,
        selectedColor: bento.accent,
        selectedTileColor: bento.accentSoft,
      ),
      cardTheme: CardThemeData(
        color: bento.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: bento.shadow,
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: bento.accent,
        linearTrackColor: bento.border,
        circularTrackColor: bento.border,
        // ignore: deprecated_member_use
        year2023: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bento.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: bento.shadow,
        shape: largeShape,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: fontWeight,
          color: bento.textPrimary,
        ),
        contentTextStyle: TextStyle(color: bento.textSecondary),
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bento.cardSurface,
        modalBackgroundColor: bento.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BentoTokens.radiusLarge),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: bento.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bento.iconTile,
        selectedColor: bento.accentSoft,
        disabledColor: bento.cardSurfaceRaised,
        labelStyle: TextStyle(color: bento.textPrimary, fontSize: 13),
        secondaryLabelStyle: TextStyle(color: bento.accent, fontSize: 13),
        side: BorderSide(color: bento.border),
        shape: cardShape,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: bento.cardSurfaceRaised,
        hintStyle: TextStyle(color: bento.textSecondary),
        labelStyle: TextStyle(color: bento.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          borderSide: BorderSide(color: bento.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          borderSide: BorderSide(color: bento.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          borderSide: BorderSide(
            color: bento.focusRing,
            width: BentoTokens.focusRingWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          borderSide: BorderSide(color: bento.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          borderSide: BorderSide(
            color: bento.error,
            width: BentoTokens.focusRingWidth,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: bento.textPrimary,
        unselectedLabelColor: bento.textSecondary,
        indicatorColor: bento.accent,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStatePropertyAll(bento.accentSoft),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(fontSize: 14, color: bento.textPrimary),
        decoration: BoxDecoration(
          color: bento.cardSurfaceRaised,
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          border: Border.all(color: bento.border),
        ),
      ),
      // ignore: deprecated_member_use
      sliderTheme: SliderThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        activeTrackColor: bento.accent,
        inactiveTrackColor: bento.border,
        thumbColor: bento.accent,
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: colorScheme.primary,
      ),
      switchTheme: SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? bento.onAccent
              : bento.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? bento.accent
              : bento.borderStrong,
        ),
        thumbIcon: const WidgetStateProperty<Icon?>.fromMap(
          <WidgetStatesConstraint, Icon?>{
            WidgetState.selected: Icon(Icons.done),
            WidgetState.any: null,
          },
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: bento.accent,
        selectionColor: bento.accentSoft,
        selectionHandleColor: bento.accent,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(bento.accent),
          foregroundColor: WidgetStatePropertyAll(bento.onAccent),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(cardShape),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(bento.accent),
          side: WidgetStatePropertyAll(
            BorderSide(color: bento.borderStrong),
          ),
          shape: WidgetStatePropertyAll(cardShape),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(bento.accent),
          shape: WidgetStatePropertyAll(cardShape),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(bento.textSecondary),
          shape: WidgetStatePropertyAll(cardShape),
        ),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: Pref.enablePredictiveBack
              ? const PredictiveBackPageTransitionsBuilder()
              : const ZoomPageTransitionsBuilder(),
        },
      ),
    );
    if (isDark && Pref.isPureBlackTheme) {
      return darkenTheme(theme);
    }
    return theme;
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final color = colorScheme.surfaceContainerHighest.darken(0.7);
    final darkenedScheme = colorScheme.copyWith(
      primary: colorScheme.primary.darken(0.1),
      onPrimary: colorScheme.onPrimary.darken(0.1),
      primaryContainer: colorScheme.primaryContainer.darken(0.1),
      onPrimaryContainer: colorScheme.onPrimaryContainer.darken(0.1),
      inversePrimary: colorScheme.inversePrimary.darken(0.1),
      secondary: colorScheme.secondary.darken(0.05),
      onSecondary: colorScheme.onSecondary.darken(0.05),
      secondaryContainer: colorScheme.secondaryContainer.darken(0.05),
      onSecondaryContainer: colorScheme.onSecondaryContainer.darken(0.05),
      error: colorScheme.error.darken(0.05),
      surface: Colors.black,
      onSurface: colorScheme.onSurface.darken(0.15),
      surfaceTint: colorScheme.surfaceTint.darken(),
      inverseSurface: colorScheme.inverseSurface.darken(),
      onInverseSurface: colorScheme.onInverseSurface.darken(),
      surfaceContainer: colorScheme.surfaceContainer.darken(),
      surfaceContainerHigh: colorScheme.surfaceContainerHigh.darken(),
      surfaceContainerHighest: colorScheme.surfaceContainerHighest.darken(
        0.4,
      ),
    );
    final bento = theme.extension<BentoThemeData>()?.tokens;
    final darkenedBento = bento?.copyWith(
      pageBackground: Colors.black,
      cardSurface: color,
      cardSurfaceHover: Color.lerp(color, Colors.white, 0.04),
      cardSurfaceRaised: Color.lerp(color, Colors.white, 0.06),
      accent: darkenedScheme.primary,
      onAccent: darkenedScheme.onPrimary,
      accentSoft: darkenedScheme.primary.withValues(alpha: 0.18),
      focusRing: darkenedScheme.primary,
    );
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: color,
      ),
      dialogTheme: theme.dialogTheme.copyWith(backgroundColor: color),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: color,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(color: color),
      colorScheme: darkenedScheme,
      extensions: [
        if (darkenedBento != null) BentoThemeData(tokens: darkenedBento),
      ],
    );
  }
}
