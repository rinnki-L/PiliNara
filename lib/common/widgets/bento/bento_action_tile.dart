import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:material_ui/material_ui.dart';

/// A single tappable shortcut inside a Bento card.
///
/// The tile keeps a 44px minimum target, paints a visible focus ring and
/// exposes a text label to screen readers.
class BentoActionTile extends StatelessWidget {
  const BentoActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.semanticHint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;
  final String? semanticHint;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return BentoPressable(
      onTap: onTap,
      semanticLabel: semanticLabel ?? label,
      semanticHint: semanticHint,
      builder: (context, state) => AnimatedContainer(
        duration: state.reduceMotion
            ? Duration.zero
            : BentoTokens.motionDuration,
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(
          minHeight: BentoTokens.minTouchTarget,
          minWidth: BentoTokens.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.space12,
          vertical: BentoTokens.space12,
        ),
        decoration: BoxDecoration(
          color: state.hovered ? tokens.cardSurfaceRaised : tokens.iconTile,
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          border: Border.all(
            color: state.focused
                ? tokens.focusRing
                : state.hovered
                ? tokens.borderStrong
                : Colors.transparent,
            width: BentoTokens.focusRingWidth,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: BentoTokens.iconSize, color: tokens.accent),
            const SizedBox(width: BentoTokens.space10),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: BentoTokens.fontSizeBody,
                  fontWeight: FontWeight.w600,
                  color: tokens.textPrimary,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lays out up to four shortcuts as one row on wide cards and two columns on
/// narrow cards, without any fixed card height.
class BentoActionGrid extends StatelessWidget {
  const BentoActionGrid({super.key, required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 520;
        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: BentoTokens.gapSmall),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < actions.length; i += 2) {
          final rowActions = actions.skip(i).take(2).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < rowActions.length; j++) ...[
                    if (j > 0) const SizedBox(width: BentoTokens.gapSmall),
                    Expanded(child: rowActions[j]),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: BentoTokens.gapSmall),
              rows[i],
            ],
          ],
        );
      },
    );
  }
}
