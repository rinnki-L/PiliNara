import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_card.dart';
import 'package:material_ui/material_ui.dart';

/// The Bento module that owns one real feature section (history, favourites,
/// watch-later or subscriptions). It keeps the existing refresh / open-all
/// behaviour while adding a modular surface and a visible focus ring on every
/// action.
class BentoSectionCard extends StatelessWidget {
  const BentoSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onOpen,
    required this.onRefresh,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onOpen;
  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return BentoCard(
      size: BentoCardSize.medium,
      leading: BentoIconTile(icon: icon),
      title: title,
      subtitle: subtitle,
      excludeChildSemantics: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '查看全部$title',
            onPressed: onOpen,
            icon: const Icon(Icons.arrow_forward_rounded),
            iconSize: BentoTokens.iconSizeSmall,
            color: tokens.accent,
            style: _focusStyle(tokens),
          ),
          IconButton(
            tooltip: '刷新$title',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            iconSize: BentoTokens.iconSizeSmall,
            color: tokens.textSecondary,
            style: _focusStyle(tokens),
          ),
        ],
      ),
      child: child,
    );
  }
}

ButtonStyle _focusStyle(BentoTokens tokens) {
  return ButtonStyle(
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(BentoTokens.radiusSmall),
        ),
      ),
    ),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(
          color: tokens.focusRing,
          width: BentoTokens.focusRingWidth,
        );
      }
      return BorderSide.none;
    }),
  );
}

/// Compact loading state that grows with the card instead of using a fixed
/// placeholder height.
class BentoLoadingState extends StatelessWidget {
  const BentoLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BentoTokens.gap),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: tokens.accent,
            ),
          ),
          const SizedBox(width: BentoTokens.gapSmall + 4),
          Text(
            '正在加载',
            style: TextStyle(
              fontSize: BentoTokens.fontSizeBody,
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty state shown when a selected section really has no content.
class BentoEmptyState extends StatelessWidget {
  const BentoEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: BentoTokens.minHeightCompact,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.gap,
          vertical: BentoTokens.cardPadding,
        ),
        decoration: BoxDecoration(
          color: tokens.cardSurfaceRaised,
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
        ),
        child: Row(
          children: [
            Icon(icon, size: BentoTokens.iconSize, color: tokens.textSecondary),
            const SizedBox(width: BentoTokens.gapSmall + 4),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: BentoTokens.fontSizeBody,
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state with an explicit retry action (44px touch target, tooltip).
class BentoErrorState extends StatelessWidget {
  const BentoErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: BentoTokens.minHeightCompact,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.gap,
          vertical: BentoTokens.gapSmall,
        ),
        decoration: BoxDecoration(
          color: tokens.cardSurfaceRaised,
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: BentoTokens.iconSize,
              color: tokens.error,
            ),
            const SizedBox(width: BentoTokens.gapSmall + 4),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: BentoTokens.fontSizeBody,
                  color: tokens.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: BentoTokens.gapSmall),
            TextButton(onPressed: onRetry, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}
