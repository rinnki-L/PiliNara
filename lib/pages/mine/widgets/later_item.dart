import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models_new/later/list.dart';
import 'package:PiliPlus/pages/later/widgets/video_card_h_later.dart'
    show onPushLater;
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:material_ui/material_ui.dart';

/// 稍后再看快捷卡片（我的页横向列表）
class MineLaterItem extends StatelessWidget {
  const MineLaterItem({super.key, required this.item, required this.onPop});

  final LaterItemModel item;
  final VoidCallback onPop;

  static const double _cardWidth = BentoTokens.thumbnailWidth;
  static const double _cardHeight = BentoTokens.thumbnailHeight;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final hasDuration = item.duration != null && item.duration != 0;
    final title = item.title ?? '';
    final author = item.owner?.name ?? '';
    return BentoPressable(
      onTap: () => onPushLater(item).whenComplete(onPop),
      semanticLabel: author.isEmpty ? title : '$title，UP $author',
      semanticHint: '继续观看稍后再看视频',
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
                          src: item.pic,
                          width: _cardWidth,
                          height: _cardHeight,
                          borderRadius: BorderRadius.circular(
                            BentoTokens.radiusSmall,
                          ),
                        ),
                        // 右上角：充电专属 / 合作 / pgc / 课堂
                        ?item.label,
                        // 右下角：进度（只显示角标文字，无进度条）
                        if (hasDuration)
                          PBadge(
                            text: item.progress == -1
                                ? '已看完'
                                : item.progress == null || item.progress == 0
                                ? DurationUtils.formatDuration(item.duration)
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
