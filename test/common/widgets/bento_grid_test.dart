import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/widgets/bento/bento_card.dart';
import 'package:PiliPlus/common/widgets/bento/bento_grid.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _block(String id, double height) {
  return SizedBox(
    key: ValueKey(id),
    height: height,
    child: const ColoredBox(color: Color(0xFF000000)),
  );
}

List<BentoGridItem> _blocks(double width) {
  final columns = BentoGrid.columnsFor(width);
  final heroSpan = columns >= 4 ? 2 : columns;
  final sectionSpan = columns >= 4 ? 2 : 1;
  return [
    BentoGridItem(colSpan: heroSpan, rowSpan: 2, child: _block('hero', 220)),
    BentoGridItem(
      colSpan: columns >= 4 ? 2 : columns,
      child: _block('quick', 100),
    ),
    BentoGridItem(colSpan: sectionSpan, child: _block('section-1', 100)),
    BentoGridItem(colSpan: sectionSpan, child: _block('section-2', 100)),
    BentoGridItem(colSpan: sectionSpan, child: _block('section-3', 100)),
    BentoGridItem(colSpan: sectionSpan, child: _block('section-4', 100)),
  ];
}

void _setViewport(WidgetTester tester, double width, [double height = 2000]) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpGrid(
  WidgetTester tester,
  double width, [
  List<BentoGridItem>? items,
]) async {
  _setViewport(tester, width);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BentoGrid(
          columns: BentoGrid.columnsFor(width),
          items: items ?? _blocks(width),
        ),
      ),
    ),
  );
  await tester.pump();
}

Rect _rect(WidgetTester tester, String id) =>
    tester.getRect(find.byKey(ValueKey(id)));

void main() {
  testWidgets('360px stacks every card in declaration order', (tester) async {
    await _pumpGrid(tester, 360);
    final hero = _rect(tester, 'hero');
    final quick = _rect(tester, 'quick');
    final section1 = _rect(tester, 'section-1');
    final section2 = _rect(tester, 'section-2');

    expect(hero.left, closeTo(quick.left, 0.1));
    expect(hero.left, closeTo(section1.left, 0.1));
    expect(hero.left, closeTo(section2.left, 0.1));
    expect(hero.top, lessThan(quick.top));
    expect(quick.top, lessThan(section1.top));
    expect(section1.top, lessThan(section2.top));
    expect(hero.width, closeTo(360, 0.1));
  });

  testWidgets('768px uses two columns for section cards', (tester) async {
    await _pumpGrid(tester, 768);
    final hero = _rect(tester, 'hero');
    final quick = _rect(tester, 'quick');
    final section1 = _rect(tester, 'section-1');
    final section2 = _rect(tester, 'section-2');
    final section3 = _rect(tester, 'section-3');
    final section4 = _rect(tester, 'section-4');

    // The hero and the quick card span both columns on a tablet.
    expect(hero.width, closeTo(768, 0.1));
    expect(quick.width, closeTo(768, 0.1));

    // Content cards pair up: 2 columns, reading left to right.
    expect(section1.top, closeTo(section2.top, 0.1));
    expect(section1.left, lessThan(section2.left));
    expect(section1.width, closeTo((768 - BentoTokens.gap) / 2, 0.1));
    expect(section3.top, closeTo(section4.top, 0.1));
    expect(section3.top, greaterThan(section1.top));
  });

  testWidgets('1440px uses a 2x2 hero beside two stacked cards', (
    tester,
  ) async {
    await _pumpGrid(tester, 1440);
    final hero = _rect(tester, 'hero');
    final quick = _rect(tester, 'quick');
    final section1 = _rect(tester, 'section-1');
    final section2 = _rect(tester, 'section-2');
    final section3 = _rect(tester, 'section-3');
    final section4 = _rect(tester, 'section-4');

    expect(hero.top, closeTo(quick.top, 0.1));
    expect(hero.right, lessThan(quick.left));
    expect(quick.left, closeTo(section1.left, 0.1));
    expect(section1.top, greaterThan(quick.top));

    // Remaining 2x1 cards pair across four columns.
    expect(section2.top, closeTo(section3.top, 0.1));
    expect(section2.left, lessThan(section3.left));
    expect(section2.top, greaterThan(hero.top));
    expect(section4.top, greaterThan(section3.top));
  });

  testWidgets('focus traversal follows the declared visual order', (
    tester,
  ) async {
    final activated = <int>[];
    final items = [
      for (var i = 0; i < 5; i++)
        BentoGridItem(
          colSpan: 2,
          rowSpan: i == 0 ? 2 : 1,
          child: KeyedSubtree(
            key: ValueKey('focus-$i'),
            child: BentoCard(
              size: i == 0 ? BentoCardSize.large : BentoCardSize.medium,
              minHeight: i == 0 ? 220 : 100,
              title: 'Card $i',
              onTap: () => activated.add(i),
            ),
          ),
        ),
    ];
    await _pumpGrid(tester, 1440, items);

    String? focusedId() {
      final context = FocusManager.instance.primaryFocus?.context;
      if (context == null) return null;
      String? id;
      (context as Element).visitAncestorElements((element) {
        final key = element.widget.key;
        if (key is ValueKey<String> && key.value.startsWith('focus-')) {
          id = key.value;
          return false;
        }
        return true;
      });
      return id;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    final order = <String>[];
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final id = focusedId();
      if (id != null) order.add(id);
    }
    expect(order, ['focus-0', 'focus-1', 'focus-2', 'focus-3', 'focus-4']);

    final visualOrder =
        <String>[
          for (var i = 0; i < 5; i++) 'focus-$i',
        ]..sort((a, b) {
          final rectA = _rect(tester, a);
          final rectB = _rect(tester, b);
          final byTop = rectA.top.compareTo(rectB.top);
          return byTop != 0 ? byTop : rectA.left.compareTo(rectB.left);
        });
    expect(order, visualOrder);

    // Enter activates the currently focused card (keyboard parity with tap).
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(activated, hasLength(1));
  });

  testWidgets('200% text makes a Bento card grow instead of clipping', (
    tester,
  ) async {
    _setViewport(tester, 360);

    Widget app(double scale) {
      return MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          );
        },
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: BentoCard(
                size: BentoCardSize.small,
                title: '观看记录',
                subtitle: '最近观看的视频与进度',
                child: Text(
                  '这是一段用于验证文字放大后卡片会自然增高的内容，'
                  '不应该被固定高度截断，也不应该依赖省略号隐藏信息。',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(app(1));
    await tester.pump();
    final normalHeight = tester.getSize(find.byType(BentoCard)).height;

    await tester.pumpWidget(app(2));
    await tester.pump();
    final scaledHeight = tester.getSize(find.byType(BentoCard)).height;

    expect(scaledHeight, greaterThan(normalHeight + 20));
  });
}
