import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_pressable.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/fav/fav_folder/list.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FavFolderItem extends StatelessWidget {
  const FavFolderItem({super.key, required this.item, required this.onPop});

  final FavFolderInfo item;
  final VoidCallback onPop;

  static const double _cardWidth = BentoTokens.thumbnailWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = BentoTokens.of(context);
    final heroTag = Utils.makeHeroTag(item.id);
    final total =
        '共${item.mediaCount}条视频 · ${BiliUtils.isPublicFavText(item.attr)}';
    return BentoPressable(
      onTap: () => Get.toNamed(
        '/favDetail',
        arguments: item,
        parameters: {'mediaId': item.id.toString(), 'heroTag': heroTag},
      )?.whenComplete(onPop),
      semanticLabel: '${item.title}，$total',
      semanticHint: '打开收藏夹',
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
                  child: Hero(
                    tag: heroTag,
                    child: NetworkImgLayer(
                      src: item.cover,
                      width: _cardWidth,
                      height: 110,
                      borderRadius: BorderRadius.circular(
                        BentoTokens.radiusSmall,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: BentoTokens.gapSmall),
              Text(
                item.title,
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
                total,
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
