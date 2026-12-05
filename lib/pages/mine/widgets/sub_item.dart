import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/sub/sub/list.dart';
import 'package:PiliPlus/pages/subscription/widgets/item.dart' show onPushSub;
import 'package:PiliPlus/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

class MineSubItem extends StatelessWidget {
  const MineSubItem({super.key, required this.item, required this.onPop});

  final SubItemModel item;
  final VoidCallback onPop;

  static const double _cardWidth = BentoTokens.thumbnailWidth;
  static const double _cardHeight = BentoTokens.thumbnailHeight;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final heroTag = Utils.makeHeroTag(item.id);
    final label = item.type2Label;
    final title = item.title ?? '';
    return BentoPressable(
      onTap: () => onPushSub(label, heroTag, item)?.whenComplete(onPop),
      semanticLabel: '$title，$label',
      semanticHint: '打开订阅内容',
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
                        Hero(
                          tag: heroTag,
                          child: NetworkImgLayer(
                            src: item.cover,
                            width: _cardWidth,
                            height: _cardHeight,
                            borderRadius: BorderRadius.circular(
                              BentoTokens.radiusSmall,
                            ),
                          ),
                        ),
                        PBadge(right: 6, top: 6, text: label),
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
            ],
          ),
        ),
      ),
    );
  }
}
