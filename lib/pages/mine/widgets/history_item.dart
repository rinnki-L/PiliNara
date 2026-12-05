import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/pages/history/widgets/item.dart' show onPushHistory;
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:material_ui/material_ui.dart';

/// 观看记录快捷卡片（我的页横向列表）
class MineHistoryItem extends StatelessWidget {
  const MineHistoryItem({super.key, required this.item, required this.onPop});

  final HistoryItemModel item;
  final VoidCallback onPop;

  // 宽高比与 HistoryItem 大图区一致（16:10）
  static const double _cardWidth = BentoTokens.thumbnailWidth;
  static const double _cardHeight = BentoTokens.thumbnailHeight;

  bool get _isArticle => item.history.business?.contains('article') == true;

  bool get _isLive => item.history.business == 'live';

  bool get _isPgc => item.history.business == 'pgc';

  bool get _isCheese => item.history.business == 'cheese';

  bool get _isVideo => !_isArticle && !_isLive && !_isPgc && !_isCheese;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final hasDuration = item.hasDuration;
    final coverSrc = item.cover?.isNotEmpty == true
        ? item.cover
        : item.covers?.firstOrNull ?? '';
    final title = item.title ?? '';
    final author = item.authorName ?? item.showTitle ?? '';
    return BentoPressable(
      onTap: () => onPushHistory(item).whenComplete(onPop),
      semanticLabel: author.isEmpty ? title : '$title，UP $author',
      semanticHint: '继续观看',
      builder: (context, state) => AnimatedContainer(
        duration: state.reduceMotion
            ? Duration.zero
            : BentoTokens.motionDuration,
        padding: const EdgeInsets.all(BentoTokens.space4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
          border: Border.all(
            color: state.focused ? tokens.focusRing : Colors.transparent,
            width: BentoTokens.focusRingWidth,
          ),
        ),
        child: SizedBox(
          width: _cardWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
                  boxShadow: [
                    BoxShadow(
                      color: tokens.shadow,
                      offset: BentoTokens.shadowOffset,
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(BentoTokens.radiusSmall),
                  child: SizedBox(
                    width: _cardWidth,
                    height: _cardHeight,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        NetworkImgLayer(
                          src: coverSrc,
                          width: _cardWidth,
                          height: _cardHeight,
                          borderRadius: BorderRadius.circular(
                            BentoTokens.radiusSmall,
                          ),
                        ),
                        // 右上角：直播状态 / 专栏 / 已收藏 / 角标
                        if (_isLive)
                          PBadge(
                            text: item.liveStatus == 1 ? '直播中' : '未开播',
                            top: 6,
                            right: 6,
                            type: item.liveStatus == 1
                                ? PBadgeType.primary
                                : PBadgeType.gray,
                          )
                        else if (_isArticle)
                          const PBadge(
                            text: '专栏',
                            top: 6,
                            right: 6,
                            type: PBadgeType.secondary,
                          )
                        else if (item.isFav == 1)
                          const PBadge(
                            text: '已收藏',
                            top: 6,
                            right: 6,
                            type: PBadgeType.gray,
                          )
                        else if (item.badge?.isNotEmpty == true)
                          PBadge(
                            text: item.badge,
                            top: 6,
                            right: 6,
                            type: PBadgeType.primary,
                          ),
                        // 右下角：视频进度（只显示角标文字，无进度条）
                        if (_isVideo && hasDuration)
                          PBadge(
                            text: item.progress == -1
                                ? '已看完'
                                : '${DurationUtils.formatDuration(item.progress)}/${DurationUtils.formatDuration(item.duration)}',
                            right: 6,
                            bottom: 6,
                            type: PBadgeType.gray,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: BentoTokens.gapSmall),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: BentoTokens.fontSizeBody,
                  color: tokens.textPrimary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: BentoTokens.space2),
              Text(
                author,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: BentoTokens.fontSizeCaption,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
