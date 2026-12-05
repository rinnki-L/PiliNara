import 'package:PiliPlus/pages/mine/widgets/bento_quick_actions_card.dart';
import 'package:PiliPlus/pages/mine/widgets/bento_section_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void _setViewport(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1600);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _app(Widget child, {double textScale = 1}) {
  return MaterialApp(
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      );
    },
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('section and quick-action cards fit 360px at 200% text', (
    tester,
  ) async {
    _setViewport(tester, 360);
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BentoSectionCard(
                title: '我的收藏',
                subtitle: '共 12 个收藏夹',
                icon: Icons.star_outline_rounded,
                onOpen: () {},
                onRefresh: () {},
                child: const Text('收藏夹内容区域'),
              ),
              const SizedBox(height: 16),
              BentoQuickActionsCard(
                actions: [
                  (
                    icon: Icons.download_outlined,
                    title: '离线缓存',
                    onTap: () {},
                  ),
                  (
                    icon: Icons.history_rounded,
                    title: '观看记录',
                    onTap: () {},
                  ),
                  (
                    icon: Icons.subscriptions_outlined,
                    title: '我的订阅',
                    onTap: () {},
                  ),
                  (
                    icon: Icons.watch_later_outlined,
                    title: '稍后再看',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(BentoSectionCard)).height,
      greaterThan(0),
    );
    expect(
      tester.getSize(find.byType(BentoQuickActionsCard)).height,
      greaterThan(0),
    );
  });

  testWidgets('every quick action exposes a semantic button label', (
    tester,
  ) async {
    _setViewport(tester, 360);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: BentoQuickActionsCard(
            actions: [
              (icon: Icons.download_outlined, title: '离线缓存', onTap: () {}),
              (icon: Icons.history_rounded, title: '观看记录', onTap: () {}),
              (icon: Icons.subscriptions_outlined, title: '我的订阅', onTap: () {}),
              (icon: Icons.watch_later_outlined, title: '稍后再看', onTap: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final labels = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((widget) => widget.properties.label)
        .whereType<String>();
    expect(labels, contains('离线缓存'));
    expect(labels, contains('观看记录'));
    expect(labels, contains('我的订阅'));
    expect(labels, contains('稍后再看'));
    semantics.dispose();
  });
}
