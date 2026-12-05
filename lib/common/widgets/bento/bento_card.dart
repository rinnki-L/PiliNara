import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:material_ui/material_ui.dart';

enum BentoCardSize {
  small,
  medium,
  large;

  double get radius => switch (this) {
    BentoCardSize.small => BentoTokens.radiusSmall,
    BentoCardSize.medium => BentoTokens.radiusMedium,
    BentoCardSize.large => BentoTokens.radiusLarge,
  };

  double get minHeight => switch (this) {
    BentoCardSize.small => BentoTokens.minHeightSmall,
    BentoCardSize.medium => BentoTokens.minHeightMedium,
    BentoCardSize.large => BentoTokens.minHeightLarge,
  };
}

/// A modular Bento surface with an optional tappable behaviour, visible focus
/// ring, hover feedback and a semantic label.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.semanticHint,
    this.excludeChildSemantics = true,
    this.size = BentoCardSize.medium,
    this.padding,
    this.minHeight,
    this.headerGap = BentoTokens.gap,
  });

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final String? semanticHint;
  final bool excludeChildSemantics;
  final BentoCardSize size;
  final EdgeInsetsGeometry? padding;
  final double? minHeight;
  final double headerGap;

  bool get _interactive => onTap != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    if (_interactive) {
      return BentoPressable(
        onTap: onTap,
        onLongPress: onLongPress,
        semanticLabel: semanticLabel ?? _fallbackSemantics,
        semanticHint: semanticHint,
        excludeChildSemantics: excludeChildSemantics,
        builder: _buildSurface,
      );
    }
    return Semantics(
      container: true,
      child: _buildSurface(
        context,
        const BentoInteractionState(
          hovered: false,
          focused: false,
          pressed: false,
          reduceMotion: false,
        ),
      ),
    );
  }

  String? get _fallbackSemantics {
    if (title == null) return null;
    return subtitle == null ? title : '$title，$subtitle';
  }

  Widget _buildSurface(BuildContext context, BentoInteractionState state) {
    final tokens = BentoTokens.of(context);
    final header = _buildHeader(context, tokens);
    final body = child;
    final content = <Widget>[
      ?header,
      if (header != null && body != null) SizedBox(height: headerGap),
      ?body,
    ];

    return AnimatedContainer(
      duration: state.reduceMotion ? Duration.zero : BentoTokens.motionDuration,
      curve: Curves.easeOutCubic,
      constraints: BoxConstraints(
        minHeight: minHeight ?? size.minHeight,
        minWidth: 0,
      ),
      decoration: BoxDecoration(
        color: state.hovered ? tokens.cardSurfaceHover : tokens.cardSurface,
        borderRadius: BorderRadius.circular(size.radius),
        border: Border.all(
          color: state.focused
              ? tokens.focusRing
              : state.hovered
              ? tokens.borderStrong
              : tokens.border,
          width: BentoTokens.focusRingWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            offset: BentoTokens.shadowOffset,
            blurRadius: BentoTokens.shadowBlurRadius,
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(BentoTokens.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: content,
        ),
      ),
    );
  }

  Widget? _buildHeader(BuildContext context, BentoTokens tokens) {
    if (title == null && leading == null && trailing == null) {
      return null;
    }
    final titleStyle = TextStyle(
      fontSize: BentoTokens.fontSizeTitle,
      fontWeight: FontWeight.w700,
      color: tokens.textPrimary,
      height: 1.25,
    );
    final subtitleStyle = TextStyle(
      fontSize: BentoTokens.fontSizeCaption,
      color: tokens.textSecondary,
      height: 1.35,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading case final leading?) ...[
          leading,
          const SizedBox(width: BentoTokens.space12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: titleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (subtitle != null) ...[
                if (title != null) const SizedBox(height: BentoTokens.space4),
                Text(
                  subtitle!,
                  style: subtitleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        if (trailing case final trailing?) ...[
          const SizedBox(width: BentoTokens.gapSmall),
          trailing,
        ],
      ],
    );
  }
}

/// A compact icon tile used as [BentoCard.leading].
class BentoIconTile extends StatelessWidget {
  const BentoIconTile({
    super.key,
    required this.icon,
    this.color,
    this.size = BentoTokens.iconTileSize,
  });

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.accentSoft,
        borderRadius: BorderRadius.circular(BentoTokens.radiusSmall - 4),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: color ?? tokens.accent),
    );
  }
}
