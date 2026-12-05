import 'package:material_ui/material_ui.dart';

/// Design tokens for the Bento Box Grid pilot (Mine page).
///
/// All visual constants used by the Bento components live here. Widget files
/// must reference this class instead of embedding colors, radii or spacing.
///
/// Style source: ui-ux-pro-max / `bento-box-grid` (active).
/// The light and dark palettes are paired 1:1 so every token has a dark
/// counterpart. Hex literals are intentionally allowed only in this file.
@immutable
class BentoTokens {
  const BentoTokens({
    required this.pageBackground,
    required this.cardSurface,
    required this.cardSurfaceHover,
    required this.cardSurfaceRaised,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.shadow,
    required this.focusRing,
    required this.iconTile,
    required this.success,
    required this.warning,
    required this.error,
  });

  /// Page canvas. Light: warm off-white. Dark: Apple elevated graphite.
  final Color pageBackground;

  /// Resting card surface.
  final Color cardSurface;

  /// Surface while hovered (still an enhancement over the resting state).
  final Color cardSurfaceHover;

  /// Slightly raised surface for nested tiles / empty states.
  final Color cardSurfaceRaised;

  /// Brand accent used for interactive highlights and counts.
  final Color accent;

  /// Translucent accent used for icon tiles and soft highlights.
  final Color accentSoft;

  /// Foreground used on top of [accent].
  final Color onAccent;

  /// Primary copy.
  final Color textPrimary;

  /// Secondary copy (still >= 4.5:1 on both card and page surfaces).
  final Color textSecondary;

  /// Hairline card border.
  final Color border;

  /// Stronger border used on hover / pressed states.
  final Color borderStrong;

  /// Soft downward shadow. Kept very light in both modes.
  final Color shadow;

  /// Visible keyboard focus ring (>= 3:1 against surfaces).
  final Color focusRing;

  /// Neutral tile behind leading icons.
  final Color iconTile;

  final Color success;
  final Color warning;
  final Color error;

  static const BentoTokens light = BentoTokens(
    pageBackground: Color(0xFFF4F3F1),
    cardSurface: Color(0xFFFFFFFF),
    cardSurfaceHover: Color(0xFFFBFAF8),
    cardSurfaceRaised: Color(0xFFF7F5F2),
    accent: Color(0xFF4268E2),
    accentSoft: Color(0x144268E2),
    onAccent: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C1C1E),
    textSecondary: Color(0xFF6B6B70),
    border: Color(0xFFE7E4DF),
    borderStrong: Color(0xFFD6D1CA),
    shadow: Color(0x0D000000),
    focusRing: Color(0xFF4268E2),
    iconTile: Color(0xFFF0EEEB),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFF9A5B00),
    error: Color(0xFFB3261E),
  );

  static const BentoTokens dark = BentoTokens(
    pageBackground: Color(0xFF1C1C1E),
    cardSurface: Color(0xFF2C2C2E),
    cardSurfaceHover: Color(0xFF323234),
    cardSurfaceRaised: Color(0xFF3A3A3C),
    accent: Color(0xFF8AA4FF),
    accentSoft: Color(0x1F8AA4FF),
    onAccent: Color(0xFF10214F),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFAEAEB2),
    border: Color(0xFF3A3A3C),
    borderStrong: Color(0xFF48484A),
    shadow: Color(0x1F000000),
    focusRing: Color(0xFF8AA4FF),
    iconTile: Color(0xFF3A3A3C),
    success: Color(0xFF6ED49A),
    warning: Color(0xFFFFC66B),
    error: Color(0xFFFF8A80),
  );

  static BentoTokens of(BuildContext context) {
    final extension = Theme.of(context).extension<BentoThemeData>();
    if (extension != null) return extension.tokens;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  /// Returns a copy with the dynamic brand accent resolved from the app theme.
  ///
  /// Surfaces stay neutral so the Bento hierarchy is stable while the accent
  /// follows the user's seed / Android dynamic colour.
  BentoTokens copyWith({
    Color? pageBackground,
    Color? cardSurface,
    Color? cardSurfaceHover,
    Color? cardSurfaceRaised,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? shadow,
    Color? focusRing,
    Color? iconTile,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return BentoTokens(
      pageBackground: pageBackground ?? this.pageBackground,
      cardSurface: cardSurface ?? this.cardSurface,
      cardSurfaceHover: cardSurfaceHover ?? this.cardSurfaceHover,
      cardSurfaceRaised: cardSurfaceRaised ?? this.cardSurfaceRaised,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      shadow: shadow ?? this.shadow,
      focusRing: focusRing ?? this.focusRing,
      iconTile: iconTile ?? this.iconTile,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  // ---------------------------------------------------------------------------
  // Geometry
  // ---------------------------------------------------------------------------

  /// 1x1 cards.
  static const double radiusSmall = 16;

  /// 2x1 cards.
  static const double radiusMedium = 20;

  /// 2x2 hero cards.
  static const double radiusLarge = 24;

  /// Unified grid gap for both modes and every breakpoint.
  static const double gap = 16;

  /// Small spacing steps (logical pixels) used inside cards.
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space24 = 24;

  /// Tight gap inside a card.
  static const double gapSmall = space8;

  /// Section gap.
  static const double gapLarge = space24;

  static const double cardPadding = 20;
  static const double pagePadding = 16;
  static const double pageBottomPadding = 150;
  static const double pageMaxWidth = 1440;

  /// Minimum touch target required by the accessibility checklist.
  static const double minTouchTarget = 44;

  /// Height of the icon tile in a card header.
  static const double iconTileSize = 40;

  /// Common icon sizes.
  static const double iconSizeSmall = 20;
  static const double iconSize = 22;
  static const double iconSizeLarge = 24;

  /// Width / height of the horizontal content thumbnails on the Mine page.
  static const double thumbnailWidth = 180;
  static const double thumbnailHeight = 110;

  /// Avatar in the hero card.
  static const double avatarSize = 62;

  /// Minimum heights are lower bounds only; cards grow with their content.
  static const double minHeightCompact = 64;
  static const double minHeightSmall = 96;
  static const double minHeightMedium = 168;
  static const double minHeightLarge = 344;

  static const double radiusProgress = 3;
  static const double progressHeight = 6;

  /// Width of the visible focus ring.
  static const double focusRingWidth = 2;

  /// Soft card shadow (0 4px 16px rgba(0, 0, 0, 0.05) in light mode).
  static const Offset shadowOffset = Offset(0, 4);
  static const double shadowBlurRadius = 16;

  /// Hover scale is an enhancement; reduced-motion disables it.
  static const double hoverScale = 1.02;

  static const Duration motionDuration = Duration(milliseconds: 180);
  static const Duration themeMotionDuration = Duration(milliseconds: 220);

  // ---------------------------------------------------------------------------
  // Type scale (logical pixels, before system text scaling)
  // ---------------------------------------------------------------------------

  static const double fontSizeDisplay = 24;
  static const double fontSizeTitle = 18;
  static const double fontSizeSection = 17;
  static const double fontSizeBody = 14;
  static const double fontSizeCaption = 12;
  static const double fontSizeLabel = 13;

  /// Breakpoints for the 4 / 2 / 1 column layout.
  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 900;

  static int columnsFor(double width) {
    if (width >= desktopBreakpoint) return 4;
    if (width >= tabletBreakpoint) return 2;
    return 1;
  }
}

/// Resolved Bento tokens for the current [ThemeData].
///
/// [ThemeUtils] installs this extension so widgets automatically receive the
/// user's seed / dynamic accent while keeping the neutral Bento surfaces.
@immutable
class BentoThemeData extends ThemeExtension<BentoThemeData> {
  const BentoThemeData({required this.tokens});

  final BentoTokens tokens;

  @override
  BentoThemeData copyWith({BentoTokens? tokens}) =>
      BentoThemeData(tokens: tokens ?? this.tokens);

  @override
  BentoThemeData lerp(covariant BentoThemeData? other, double t) {
    if (other == null) return this;
    Color blend(Color a, Color b) => Color.lerp(a, b, t)!;
    final a = tokens;
    final b = other.tokens;
    return BentoThemeData(
      tokens: BentoTokens(
        pageBackground: blend(a.pageBackground, b.pageBackground),
        cardSurface: blend(a.cardSurface, b.cardSurface),
        cardSurfaceHover: blend(a.cardSurfaceHover, b.cardSurfaceHover),
        cardSurfaceRaised: blend(a.cardSurfaceRaised, b.cardSurfaceRaised),
        accent: blend(a.accent, b.accent),
        accentSoft: blend(a.accentSoft, b.accentSoft),
        onAccent: blend(a.onAccent, b.onAccent),
        textPrimary: blend(a.textPrimary, b.textPrimary),
        textSecondary: blend(a.textSecondary, b.textSecondary),
        border: blend(a.border, b.border),
        borderStrong: blend(a.borderStrong, b.borderStrong),
        shadow: blend(a.shadow, b.shadow),
        focusRing: blend(a.focusRing, b.focusRing),
        iconTile: blend(a.iconTile, b.iconTile),
        success: blend(a.success, b.success),
        warning: blend(a.warning, b.warning),
        error: blend(a.error, b.error),
      ),
    );
  }
}
