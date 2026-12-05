import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_card.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models/user/info.dart';
import 'package:PiliPlus/models/user/stat.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

/// The 2x2 hero card on the Mine page: account identity, three real stat
/// destinations and the level progress. Every interactive element keeps its
/// original behaviour and gets a focus ring plus a semantic label.
class BentoProfileCard extends StatelessWidget {
  const BentoProfileCard({
    super.key,
    required this.userInfo,
    required this.userStat,
    required this.isLogin,
    required this.onOpenProfile,
    required this.onLongPress,
    required this.onPush,
  });

  final UserInfoData userInfo;
  final UserStat userStat;
  final bool isLogin;
  final VoidCallback onOpenProfile;
  final VoidCallback onLongPress;
  final ValueChanged<String> onPush;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final theme = Theme.of(context);
    final levelInfo = userInfo.levelInfo;
    final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
    final uname = userInfo.uname?.isNotEmpty == true ? userInfo.uname! : '点击登录';
    final uidText = isLogin && userInfo.mid != null
        ? 'UID ${userInfo.mid}'
        : '登录后同步收藏与观看记录';
    final progress = levelInfo != null && (levelInfo.nextExp ?? 0) > 0
        ? (levelInfo.currentExp ?? 0) / levelInfo.nextExp!
        : 0.0;

    return BentoCard(
      size: BentoCardSize.large,
      title: '个人中心',
      subtitle: isLogin ? '账号与创作数据' : '登录后查看你的数据',
      leading: const BentoIconTile(icon: Icons.person_outline_rounded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          BentoPressable(
            onTap: onOpenProfile,
            onLongPress: onLongPress,
            semanticLabel: isLogin ? '$uname，个人主页' : '点击登录',
            semanticHint: isLogin ? '打开个人主页' : '打开登录页面',
            builder: (context, state) => AnimatedContainer(
              duration: state.reduceMotion
                  ? Duration.zero
                  : BentoTokens.motionDuration,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(BentoTokens.space4),
              decoration: BoxDecoration(
                color: state.hovered
                    ? tokens.cardSurfaceRaised
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
                border: Border.all(
                  color: state.focused ? tokens.focusRing : Colors.transparent,
                  width: BentoTokens.focusRingWidth,
                ),
              ),
              child: Row(
                children: [
                  _buildAvatar(context, isVip),
                  const SizedBox(width: BentoTokens.gapSmall + 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                uname,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: BentoTokens.fontSizeDisplay - 2,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                  color: isVip && userInfo.vipType == 2
                                      ? theme.colorScheme.vipColor
                                      : tokens.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: BentoTokens.space6),
                            BiliUtils.levelPicture(
                              levelInfo?.currentLevel ?? 0,
                              isSeniorMember: userInfo.isSeniorMember == 1,
                              height: 10,
                            ),
                          ],
                        ),
                        const SizedBox(height: BentoTokens.space4),
                        Text(
                          uidText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: BentoTokens.fontSizeCaption,
                            color: tokens.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: BentoTokens.gapSmall),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: BentoTokens.iconSize,
                    color: tokens.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BentoTokens.gap),
          _ProfileStatRow(
            stats: [
              _ProfileStat(
                label: '动态',
                value: userStat.dynamicCount,
                semanticHint: '查看我的动态',
                onTap: () => onPush('memberDynamics'),
              ),
              _ProfileStat(
                label: '关注',
                value: userStat.following,
                semanticHint: '查看关注列表',
                onTap: () => onPush('follow'),
              ),
              _ProfileStat(
                label: '粉丝',
                value: userStat.follower,
                semanticHint: '查看粉丝列表',
                onTap: () => onPush('fan'),
              ),
            ],
          ),
          const SizedBox(height: BentoTokens.gap),
          Wrap(
            spacing: BentoTokens.gapSmall + 4,
            runSpacing: BentoTokens.gapSmall,
            children: [
              _MetricPill(
                label: '硬币',
                value: userInfo.money?.toString() ?? '-',
              ),
              _MetricPill(
                label: '经验',
                value: levelInfo == null
                    ? '-'
                    : '${levelInfo.currentExp ?? '-'}/${levelInfo.nextExp ?? '-'}',
              ),
            ],
          ),
          const SizedBox(height: BentoTokens.gapSmall + 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(BentoTokens.radiusProgress),
            child: LinearProgressIndicator(
              minHeight: BentoTokens.progressHeight,
              value: progress.clamp(0.0, 1.0).toDouble(),
              backgroundColor: tokens.border,
              valueColor: AlwaysStoppedAnimation<Color>(tokens.accent),
              stopIndicatorColor: Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, bool isVip) {
    const avatarSize = BentoTokens.avatarSize;
    final avatar = userInfo.face != null
        ? NetworkImgLayer(
            src: userInfo.face,
            type: .avatar,
            width: avatarSize,
            height: avatarSize,
          )
        : ClipOval(
            child: Image.asset(
              width: avatarSize,
              height: avatarSize,
              cacheHeight: avatarSize.cacheSize(context),
              Assets.avatarPlaceHolder,
            ),
          );
    if (!isVip) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -2,
          child: SvgPicture.asset(
            Assets.vipIcon,
            height: 19,
            semanticsLabel: '大会员',
          ),
        ),
      ],
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({required this.stats});

  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final minWidth = 76 * scale;
        final columns = (constraints.maxWidth / minWidth)
            .floor()
            .clamp(1, stats.length)
            .toInt();
        final rows = <Widget>[];
        for (var i = 0; i < stats.length; i += columns) {
          final rowStats = stats.skip(i).take(columns).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < rowStats.length; j++) ...[
                    if (j > 0) const SizedBox(width: BentoTokens.gapSmall),
                    Expanded(child: rowStats[j]),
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
    required this.semanticHint,
    required this.onTap,
  });

  final String label;
  final int? value;
  final String semanticHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final valueText = value?.toString() ?? '-';
    return BentoPressable(
      onTap: onTap,
      semanticLabel: '$label $valueText',
      semanticHint: semanticHint,
      builder: (context, state) => AnimatedContainer(
        duration: state.reduceMotion
            ? Duration.zero
            : BentoTokens.motionDuration,
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(
          minHeight: BentoTokens.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.space6,
          vertical: BentoTokens.space10,
        ),
        decoration: BoxDecoration(
          color: state.hovered ? tokens.cardSurfaceRaised : tokens.iconTile,
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          border: Border.all(
            color: state.focused ? tokens.focusRing : Colors.transparent,
            width: BentoTokens.focusRingWidth,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valueText,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: BentoTokens.fontSizeTitle,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: BentoTokens.space2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: BentoTokens.fontSizeCaption,
                color: tokens.textSecondary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BentoTokens.space10,
        vertical: BentoTokens.space6,
      ),
      decoration: BoxDecoration(
        color: tokens.cardSurfaceRaised,
        borderRadius: BorderRadius.circular(BentoTokens.radiusSmall - 4),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: TextStyle(
                fontSize: BentoTokens.fontSizeCaption,
                color: tokens.textSecondary,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: BentoTokens.fontSizeLabel,
                fontWeight: FontWeight.w700,
                color: tokens.accent,
              ),
            ),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
