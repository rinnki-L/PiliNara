import 'dart:math' as math;

import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One cell in a [BentoGrid].
///
/// [colSpan] is expressed in the grid's column count. [rowSpan] only marks the
/// hero cell: a 2x2 card at the start of a four-column grid. All cells keep
/// their declaration order in the widget tree, which keeps keyboard traversal
/// and screen-reader order aligned with the visual reading order.
@immutable
class BentoGridItem {
  const BentoGridItem({
    required this.child,
    this.colSpan = 1,
    this.rowSpan = 1,
  });

  final Widget child;
  final int colSpan;
  final int rowSpan;
}

/// Responsive Bento layout built from Rows, Columns and Expanded.
///
/// The layout intentionally avoids Stack / positional placement so the widget
/// order always matches the visual order. Four columns use a 2x2 hero next to
/// two stacked 2x1 cards, then pairs of 2x1 cards. Two columns pair 1x1 cards.
/// One column stacks every card in declaration order.
class BentoGrid extends StatelessWidget {
  const BentoGrid({
    super.key,
    required this.columns,
    required this.items,
    this.gap = BentoTokens.gap,
  });

  final int columns;
  final List<BentoGridItem> items;
  final double gap;

  static int columnsFor(double width) => BentoTokens.columnsFor(width);

  @override
  Widget build(BuildContext context) {
    assert(columns > 0, 'BentoGrid needs at least one column');
    if (items.isEmpty) return const SizedBox.shrink();
    if (columns == 1) return _buildStacked();

    final widgets = <Widget>[];
    var index = 0;

    if (columns == 4 && items.first.rowSpan > 1) {
      final heroBand = _takeHeroBand();
      if (heroBand != null) {
        widgets.add(heroBand.$1);
        index = heroBand.$2;
      }
    }

    while (index < items.length) {
      final group = <BentoGridItem>[];
      var used = 0;
      while (index < items.length && used < columns) {
        final item = items[index];
        final span = math.min(item.colSpan, columns);
        if (used + span > columns) break;
        group.add(item);
        used += span;
        index++;
      }
      if (group.isEmpty) {
        // A single item wider than the grid: render it full width.
        final item = items[index++];
        widgets.add(item.child);
      } else {
        widgets.add(_buildRow(group));
      }
    }

    return _joinVertically(widgets);
  }

  Widget _buildStacked() {
    return _joinVertically([for (final item in items) item.child]);
  }

  Widget _joinVertically(List<Widget> widgets) {
    if (widgets.length == 1) return widgets.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widgets.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          widgets[i],
        ],
      ],
    );
  }

  Widget _buildRow(List<BentoGridItem> group) {
    if (group.length == 1) {
      // Do not leave a visual hole: a lone remainder card spans the row.
      return group.first.child;
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < group.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(
              flex: math.min(group[i].colSpan, columns),
              child: group[i].child,
            ),
          ],
        ],
      ),
    );
  }

  /// The four-column hero band: a 2x2 card on the left and up to two cards
  /// stacked on the right. Returns the row and the next item index.
  (Widget, int)? _takeHeroBand() {
    final hero = items.first;
    final heroSpan = math.min(hero.colSpan, columns);
    final sideSpan = columns - heroSpan;
    if (sideSpan <= 0) return null;

    final side = <BentoGridItem>[];
    var index = 1;
    // The right track is two columns wide. Stack up to two cards there; each
    // one fills the whole side track, which is what makes the 2x2 hero work.
    while (index < items.length && side.length < 2) {
      final item = items[index];
      if (item.colSpan != sideSpan) break;
      side.add(item);
      index++;
    }
    if (side.isEmpty) return null;

    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: heroSpan, child: hero.child),
          SizedBox(width: gap),
          Expanded(
            flex: sideSpan,
            child: side.length == 1
                ? side.single.child
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < side.length; i++) ...[
                        if (i > 0) SizedBox(height: gap),
                        side[i].child,
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
    return (row, index);
  }
}
