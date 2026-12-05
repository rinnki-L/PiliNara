import 'package:PiliPlus/common/widgets/bento/bento_action_tile.dart';
import 'package:PiliPlus/common/widgets/bento/bento_card.dart';
import 'package:material_ui/material_ui.dart';

typedef BentoQuickAction = ({IconData icon, String title, VoidCallback onTap});

/// A 2x1 card with the four existing Mine shortcuts. The grid becomes one row
/// on wide cards and two columns on phones, never a fixed-height layout.
class BentoQuickActionsCard extends StatelessWidget {
  const BentoQuickActionsCard({super.key, required this.actions});

  final List<BentoQuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      size: BentoCardSize.medium,
      title: '快捷入口',
      subtitle: '常用功能一步直达',
      leading: const BentoIconTile(icon: Icons.grid_view_rounded),
      child: BentoActionGrid(
        actions: [
          for (final action in actions)
            BentoActionTile(
              icon: action.icon,
              label: action.title,
              onTap: action.onTap,
              semanticLabel: action.title,
              semanticHint: '打开${action.title}',
            ),
        ],
      ),
    );
  }
}
