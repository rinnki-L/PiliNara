import 'dart:async';

import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_grid.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/mine_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/bento_profile_card.dart';
import 'package:PiliPlus/pages/mine/widgets/bento_quick_actions_card.dart';
import 'package:PiliPlus/pages/mine/widgets/bento_section_card.dart';
import 'package:PiliPlus/pages/mine/widgets/fav_item.dart';
import 'package:PiliPlus/pages/mine/widgets/history_item.dart';
import 'package:PiliPlus/pages/mine/widgets/later_item.dart';
import 'package:PiliPlus/pages/mine/widgets/sub_item.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key, this.showBackBtn = false});

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {
  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tokens = BentoTokens.of(context);
    return ColoredBox(
      color: tokens.pageBackground,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: BentoTokens.space10),
            child: _buildHeaderActions,
          ),
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: refreshIndicator(
                key: controller.refreshKey,
                onRefresh: controller.onRefresh,
                child: onBuild(
                  ListView(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.only(
                      left: BentoTokens.pagePadding,
                      right: BentoTokens.pagePadding,
                      top: BentoTokens.space4,
                      bottom: BentoTokens.pageBottomPadding,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: BentoTokens.pageMaxWidth,
                          ),
                          child: _buildBentoGrid(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoGrid() {
    final sections = <Widget>[
      for (final tab in controller.mineTabs)
        switch (tab) {
          .favorite => _buildFav(),
          .history => _buildHistory(),
          .later => _buildLater(),
          .sub => _buildSub(),
        },
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = BentoGrid.columnsFor(constraints.maxWidth);
        final heroSpan = columns >= 4 ? 2 : columns;
        final sectionSpan = columns >= 4 ? 2 : 1;
        return BentoGrid(
          columns: columns,
          items: [
            BentoGridItem(
              colSpan: heroSpan,
              rowSpan: columns >= 4 ? 2 : 1,
              child: _buildProfileCard(),
            ),
            BentoGridItem(
              colSpan: columns >= 4 ? 2 : columns,
              child: BentoQuickActionsCard(actions: controller.list),
            ),
            for (final section in sections)
              BentoGridItem(colSpan: sectionSpan, child: section),
          ],
        );
      },
    );
  }

  Widget _buildProfileCard() {
    return Obx(
      () => BentoProfileCard(
        userInfo: controller.userInfo.value,
        userStat: controller.userStat.value,
        isLogin: controller.isLogin,
        onOpenProfile: controller.onLogin,
        onLongPress: () => controller.onLogin(true),
        onPush: controller.push,
      ),
    );
  }

  Widget get _buildHeaderActions {
    const iconSize = BentoTokens.iconSize;
    const padding = EdgeInsets.all(BentoTokens.space8);
    const style = ButtonStyle(tapTargetSize: .shrinkWrap);
    return PlayerBar(
      left: widget.showBackBtn
          ? const Padding(
              padding: EdgeInsets.only(left: BentoTokens.space8),
              child: BackButton(),
            )
          : const SizedBox.shrink(),
      right: Row(
        spacing: BentoTokens.space4,
        mainAxisSize: .min,
        children: [
          if (!_mainController.hasHome) ...[
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '搜索',
              onPressed: () => Get.toNamed('/search'),
              icon: const Icon(Icons.search),
            ),
            msgBadge(_mainController),
          ],
          if (GStorage.reply != null)
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '评论记录',
              onPressed: () => Get.toNamed('/myReply'),
              icon: const Icon(Icons.message_outlined),
            ),
          Obx(() {
            final anonymity = MineController.anonymity.value;
            return IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: "${anonymity ? '退出' : '进入'}无痕模式",
              onPressed: MineController.onChangeAnonymity,
              icon: anonymity
                  ? const Icon(MdiIcons.incognito)
                  : const Icon(MdiIcons.incognitoOff),
            );
          }),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '切换账号',
            onPressed: () => LoginPageController.switchAccountDialog(context),
            icon: const Icon(Icons.switch_account_outlined),
          ),
          Obx(
            () => IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '切换至${controller.nextThemeType.label}主题',
              onPressed: controller.onChangeTheme,
              icon: controller.themeType.value.icon,
            ),
          ),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '设置',
            onPressed: () => Get.toNamed('/setting', preventDuplicates: false),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: BentoTokens.gap),
        ],
      ),
    );
  }

  void _autoRefresh(MineRefreshMixin tabCtr) => Timer(
    const Duration(milliseconds: 150),
    () => tabCtr.onRefresh(isManual: false),
  );

  Widget _buildFav() {
    return Obx(
      () => _buildSectionCard(
        .favorite,
        controller.favCtr!,
        itemBuilder: (element) => FavFolderItem(
          item: element,
          onPop: () => _autoRefresh(controller.favCtr!),
        ),
        onOpen: () =>
            Get.toNamed('/fav')
                ?.whenComplete(() => _autoRefresh(controller.favCtr!)),
      ),
    );
  }

  Widget _buildHistory() {
    return Obx(
      () => _buildSectionCard(
        .history,
        controller.historyCtr!,
        itemBuilder: (element) => MineHistoryItem(
          item: element,
          onPop: () => _autoRefresh(controller.historyCtr!),
        ),
        onOpen: () =>
            Get.toNamed('/history')
                ?.whenComplete(() => _autoRefresh(controller.historyCtr!)),
      ),
    );
  }

  Widget _buildLater() {
    return Obx(
      () => _buildSectionCard(
        .later,
        controller.laterCtr!,
        itemBuilder: (element) => MineLaterItem(
          item: element,
          onPop: () => _autoRefresh(controller.laterCtr!),
        ),
        onOpen: () =>
            Get.toNamed('/later')
                ?.whenComplete(() => _autoRefresh(controller.laterCtr!)),
      ),
    );
  }

  Widget _buildSub() {
    return Obx(
      () => _buildSectionCard(
        .sub,
        controller.subCtr!,
        itemBuilder: (element) => MineSubItem(
          item: element,
          onPop: () => _autoRefresh(controller.subCtr!),
        ),
        onOpen: () =>
            Get.toNamed('/subscription')
                ?.whenComplete(() => _autoRefresh(controller.subCtr!)),
      ),
    );
  }

  Widget _buildSectionCard<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr, {
    required Widget Function(T element) itemBuilder,
    required VoidCallback onOpen,
  }) {
    return BentoSectionCard(
      title: tab.label,
      subtitle: _sectionSubtitle(tab, tabCtr),
      icon: _sectionIcon(tab),
      onOpen: onOpen,
      onRefresh: tabCtr.onRefresh,
      child: _buildSectionContent(tab, tabCtr, itemBuilder),
    );
  }

  Widget _buildSectionContent<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr,
    Widget Function(T element) itemBuilder,
  ) {
    final state = tabCtr.loadingState.value;
    return switch (state) {
      Loading() => const BentoLoadingState(),
      Success(:final response) =>
        response == null || response.isEmpty
            ? BentoEmptyState(
                message: _emptyMessage(tab),
                icon: _sectionIcon(tab),
              )
            : _buildHorizontalItems(response, tabCtr, itemBuilder),
      Error(:final errMsg) => BentoErrorState(
        message: errMsg ?? '加载失败',
        onRetry: tabCtr.onRefresh,
      ),
    };
  }

  Widget _buildHorizontalItems<T>(
    List<T> response,
    MineRefreshMixin tabCtr,
    Widget Function(T element) itemBuilder,
  ) {
    final children = <Widget>[];
    for (var i = 0; i < response.length; i++) {
      if (i == response.length - 1) {
        tabCtr.onLoadMore();
      }
      if (i > 0) {
        children.add(const SizedBox(width: BentoTokens.space12));
      }
      children.add(itemBuilder(response[i]));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(
        top: BentoTokens.space4,
        bottom: BentoTokens.space4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  String _sectionSubtitle(MineTabType tab, MineRefreshMixin tabCtr) {
    final count = tabCtr.count;
    if (count != null) {
      final noun = switch (tab) {
        .favorite => '个收藏夹',
        .history => '条记录',
        .later => '个视频',
        .sub => '个订阅',
      };
      return '共 $count $noun';
    }
    return switch (tab) {
      .favorite => '收藏夹',
      .history => '最近观看',
      .later => '待看视频',
      .sub => '订阅内容',
    };
  }

  String _emptyMessage(MineTabType tab) {
    return switch (tab) {
      .favorite => '还没有收藏夹',
      .history => '还没有观看记录',
      .later => '稍后再看是空的',
      .sub => '还没有订阅内容',
    };
  }

  IconData _sectionIcon(MineTabType tab) {
    return switch (tab) {
      .favorite => Icons.star_outline_rounded,
      .history => Icons.history_rounded,
      .later => Icons.watch_later_outlined,
      .sub => Icons.subscriptions_outlined,
    };
  }
}
