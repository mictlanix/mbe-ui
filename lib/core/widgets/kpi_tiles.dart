import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/brand_ink.dart';
import 'package:mbe_ui/core/branding/semantic_colors.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// One KPI tile: an icon, a large figure and its label. The Home dashboard's
/// tile, shared so a screen whose main figures are what the user came for
/// shows them the same way (#341).
class KpiTile {
  const KpiTile({
    required this.icon,
    required this.value,
    required this.label,
    this.key,
    this.alert,
    this.tooltip,
    this.change,
    this.sparkline,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;

  /// Keys the tile's figure, for tests.
  final Key? key;

  /// Marks the figure as needing attention, such as credit used past the
  /// limit: the icon and the figure take the error tone, and [alert] is the
  /// icon's spoken label.
  final String? alert;

  /// Shown when the figure is hovered or long-pressed.
  final String? tooltip;

  /// The change against a comparison, drawn under the figure with an arrow
  /// for its direction. `null` draws no change line.
  final KpiChange? change;

  /// Drawn under the change, such as a `KpiSparkline`.
  final Widget? sparkline;

  /// Makes the card tappable, with a trailing chevron. `null` leaves the
  /// card inert.
  final VoidCallback? onTap;
}

/// Which way a [KpiChange] went; [KpiTrend] says whether that is good.
enum KpiChangeDirection { up, down, flat }

/// What a figure going up means, which gives a [KpiChange] its tone (#531):
/// good news for sales, bad news for refunds, neither for the stock's value.
enum KpiTrend { higherIsBetter, lowerIsBetter, neutral }

/// A [KpiTile]'s change against a comparison: [text] is the caller's
/// formatted, unsigned magnitude, and [direction] its sign, which the card
/// draws as an up or down arrow icon.
@immutable
class KpiChange {
  const KpiChange({
    required this.text,
    required this.direction,
    required this.trend,
  });

  final String text;
  final KpiChangeDirection direction;
  final KpiTrend trend;
}

/// Tiles that share one card in a [KpiTileRow], shown one at a time: a
/// breakdown that would otherwise take a row of its own, such as the aging
/// buckets (#446). The card pages with small previous/next buttons in its
/// icon row and with a horizontal drag; each tile's label says which one
/// shows.
class KpiTileGroup {
  const KpiTileGroup({
    required this.tiles,
    this.key,
    this.previousButtonKey,
    this.nextButtonKey,
    this.positionKey,
  });

  final List<KpiTile> tiles;

  /// Keys the group's card.
  final Key? key;
  final Key? previousButtonKey;
  final Key? nextButtonKey;

  /// Keys the "n / m" position text.
  final Key? positionKey;
}

/// [tiles] in a wrapping row, then [group]'s card if there is one. Each card
/// is as wide as the widest figure at the current text size (never narrower
/// than a minimum), so a figure stays on one line: narrower viewports wrap
/// cards onto more rows. Below the width of a single card, cards stretch to
/// the full width, so they line up with full-width content underneath.
/// With [fillRow], when every card fits on one row they share its full width
/// equally instead of leaving space at the end.
class KpiTileRow extends StatelessWidget {
  const KpiTileRow({
    super.key,
    required this.tiles,
    this.group,
    this.tileWidth,
    this.fillRow = false,
    this.groupSpan = 1,
  });

  final List<KpiTile> tiles;

  /// Tiles shown one at a time in a last, paged card.
  final KpiTileGroup? group;

  /// Every tile's width. `null` measures [tiles] with [widthFor]; a screen
  /// with several rows of tiles passes one width so their columns line up.
  final double? tileWidth;

  /// Stretch the cards to the row's full width when they all fit on it.
  final bool fillRow;

  /// How many columns [group]'s card takes, gap included, so a row with one
  /// card fewer still lines up with a full row above it (#476).
  final int groupSpan;

  static const _minTileWidth = 220.0;

  /// The gap between tiles.
  static const spacing = 16.0;

  static const _padding = 16.0;
  static const _borderWidth = 1.0;

  /// The width a tile needs to hold the widest of [values] on one line, in
  /// the figure's style at the current text size (#446), never less than
  /// the minimum tile width.
  static double widthFor(BuildContext context, Iterable<String> values) {
    final style = Theme.of(context).typeRoles.metricValue;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var widest = 0.0;
    for (final value in values) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    // Round up: a fractional shortfall would wrap the last glyph.
    final content = widest.ceilToDouble();
    return math.max(_minTileWidth, content + 2 * (_padding + _borderWidth));
  }

  /// The [tileWidth] that puts two tiles on each line of a row
  /// [maxWidth] wide: a phone's KPIs wrap two by two. Rounded down, so two
  /// always fit.
  static double twoUpWidth(double maxWidth) =>
      ((maxWidth - spacing) / 2).floorToDouble();

  @override
  Widget build(BuildContext context) {
    final group = this.group;
    final width =
        tileWidth ??
        widthFor(context, [
          ...tiles.map((t) => t.value),
          ...?group?.tiles.map((t) => t.value),
        ]);
    final cards = tiles.length + (group == null ? 0 : 1);
    final span = group == null ? 0 : groupSpan;
    final slots = tiles.length + span;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = ((constraints.maxWidth + spacing) / (width + spacing))
            .floor();
        final columns = fit.clamp(1, slots);
        if (fillRow && columns == slots && cards > 1) {
          // Each column's share of the row; the last card is Expanded so the
          // fractional widths never add up past the row.
          final cell = (constraints.maxWidth - (slots - 1) * spacing) / slots;
          final last = group == null ? tiles.length - 1 : tiles.length;
          Widget sized(int i, Widget Function(double width) card) =>
              i == last ? Expanded(child: card(double.infinity)) : card(cell);
          return _line([
            for (final (i, tile) in tiles.indexed)
              sized(i, (w) => KpiTileCard(tile: tile, width: w)),
            if (group != null)
              sized(
                last,
                (w) => _KpiPagedCard(key: group.key, group: group, width: w),
              ),
          ]);
        }
        // A lone tile keeps a tile's width where two would fit, except on a
        // phone, where it fills the row (#507).
        final fills =
            columns == 1 &&
            (fit < 2 || constraints.maxWidth < LayoutBreakpoints.compact);
        final tileWidth = fills ? constraints.maxWidth : width;
        final groupColumns = math.min(span, columns);
        final groupWidth = fills
            ? constraints.maxWidth
            : groupColumns * width + (groupColumns - 1) * spacing;
        final all = [
          for (final tile in tiles)
            (1, KpiTileCard(tile: tile, width: tileWidth)),
          if (group != null)
            (
              groupColumns,
              _KpiPagedCard(key: group.key, group: group, width: groupWidth),
            ),
        ];
        final lines = <List<Widget>>[];
        var used = columns;
        for (final (span, card) in all) {
          if (used + span > columns) {
            lines.add([]);
            used = 0;
          }
          lines.last.add(card);
          used += span;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [for (final line in lines) _line(line)],
        );
      },
    );
  }

  /// Cards side by side, each as tall as the tallest.
  static Widget _line(List<Widget> cards) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: cards,
    ),
  );
}

/// One [KpiTile] drawn as a card [width] wide. The figure never wraps: when
/// the card is narrower than the figure (a phone narrower than one tile) the
/// figure scales down to fit instead of being cut (constitution §VI).
class KpiTileCard extends StatelessWidget {
  static const _iconSize = 24.0;

  const KpiTileCard({
    super.key,
    required this.tile,
    required this.width,
    this.headerTrailing,
  });

  final KpiTile tile;
  final double width;

  /// Sits at the end of the icon row, no taller than the icon, so the card
  /// keeps the height of its neighbours.
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final alert = tile.alert != null;
    Widget figure = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        tile.value,
        key: tile.key,
        style: alert
            ? theme.typeRoles.metricValue.copyWith(color: scheme.error)
            : theme.typeRoles.metricValue,
        maxLines: 1,
        softWrap: false,
      ),
    );
    if (tile.tooltip != null) {
      figure = Tooltip(message: tile.tooltip, child: figure);
    }
    final change = tile.change;
    final onTap = tile.onTap;
    final radius = BorderRadius.circular(16);
    final decoration = BoxDecoration(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: radius,
      border: Border.all(
        color: theme.colorScheme.outlineVariant,
        width: KpiTileRow._borderWidth,
      ),
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: _iconSize,
          child: Row(
            children: [
              Icon(
                tile.icon,
                size: _iconSize,
                color: alert ? scheme.error : theme.brandInk.primary,
                semanticLabel: tile.alert,
              ),
              const Spacer(),
              ?headerTrailing,
              if (onTap != null)
                // Not a chevron: a paged card's next page is one (#593).
                Icon(
                  Icons.arrow_outward,
                  size: _iconSize,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        figure,
        Text(
          tile.label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (change != null) ...[
          SizedBox(height: theme.spacing.xxs),
          _KpiChangeLine(change: change),
        ],
        if (tile.sparkline != null) ...[
          SizedBox(height: theme.spacing.xs),
          tile.sparkline!,
        ],
      ],
    );
    if (onTap == null) {
      return Container(
        width: width,
        padding: const EdgeInsets.all(KpiTileRow._padding),
        decoration: decoration,
        child: content,
      );
    }
    // Ink paints the card on the Material, so the splash shows above it.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          width: width,
          padding: const EdgeInsets.all(KpiTileRow._padding),
          decoration: decoration,
          child: content,
        ),
      ),
    );
  }
}

/// A [KpiChange] as one line: an up or down arrow and the text, in the
/// success tone when the change is good, the error tone when it is bad and
/// the neutral tone when it is neither or flat (no arrow). The arrow is an icon, not a ▲/▼ glyph, so it never
/// depends on the font having that character.
class _KpiChangeLine extends StatelessWidget {
  const _KpiChangeLine({required this.change});

  final KpiChange change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final arrow = switch (change.direction) {
      KpiChangeDirection.up => Icons.arrow_upward,
      KpiChangeDirection.down => Icons.arrow_downward,
      KpiChangeDirection.flat => null,
    };
    final color = switch ((change.direction, change.trend)) {
      (KpiChangeDirection.flat, _) ||
      (_, KpiTrend.neutral) => scheme.onSurfaceVariant,
      (KpiChangeDirection.up, KpiTrend.higherIsBetter) ||
      (
        KpiChangeDirection.down,
        KpiTrend.lowerIsBetter,
      ) => theme.semanticColors.success,
      _ => scheme.error,
    };
    final style = theme.textTheme.bodySmall?.copyWith(color: color);
    final text = Text(change.text, style: style, maxLines: 1, softWrap: false);
    // Like the figure, it scales down rather than being cut in a card
    // narrower than it (two tiles a row on a phone at a large text size).
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: arrow == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(arrow, size: style?.fontSize, color: color),
                text,
              ],
            ),
    );
  }
}

/// A [KpiTileGroup]'s card: one of its tiles at a time, the same size and
/// layout as its neighbours. The previous and next buttons sit in the icon
/// row, no taller than the icon, focusable and named for screen readers, and
/// disabled on the first and last tile; between them an "n / m" says which
/// tile shows, read out as "Page n of m". A horizontal drag (touch or
/// trackpad) also pages: toward the start for the next tile, as a list
/// scrolls.
class _KpiPagedCard extends StatefulWidget {
  const _KpiPagedCard({super.key, required this.group, required this.width});

  final KpiTileGroup group;
  final double width;

  @override
  State<_KpiPagedCard> createState() => _KpiPagedCardState();
}

class _KpiPagedCardState extends State<_KpiPagedCard> {
  int _page = 0;
  double _dragDx = 0;

  /// How far a slow drag must travel to turn the page.
  static const _dragThreshold = 48.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tiles = widget.group.tiles;
    final page = _page.clamp(0, tiles.length - 1);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    void go(int to) {
      if (to >= 0 && to < tiles.length) setState(() => _page = to);
    }

    // Small enough to sit beside the icon without making the card taller.
    final buttonStyle = IconButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(32, KpiTileCard._iconSize),
      fixedSize: const Size(32, KpiTileCard._iconSize),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      iconSize: 20,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _dragDx = 0,
      onHorizontalDragUpdate: (d) => _dragDx += d.delta.dx,
      onHorizontalDragEnd: (d) {
        final velocity = d.primaryVelocity ?? 0;
        // Positive is toward the end of the reading direction.
        final towardEnd = rtl ? -_dragDx : _dragDx;
        final flingTowardEnd = rtl ? -velocity : velocity;
        final signal = towardEnd.abs() >= _dragThreshold
            ? towardEnd
            : flingTowardEnd.abs() >= kMinFlingVelocity
            ? flingTowardEnd
            : 0.0;
        if (signal == 0) return;
        // Dragging toward the start brings the next tile in.
        go(signal < 0 ? page + 1 : page - 1);
      },
      child: KpiTileCard(
        tile: tiles[page],
        width: widget.width,
        headerTrailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: widget.group.previousButtonKey,
              style: buttonStyle,
              tooltip: l10n.previousPageTooltip,
              icon: const Icon(Icons.chevron_left),
              onPressed: page > 0 ? () => go(page - 1) : null,
            ),
            Semantics(
              label: l10n.kpiGroupPositionLabel(page + 1, tiles.length),
              container: true,
              liveRegion: true,
              excludeSemantics: true,
              child: Text(
                l10n.kpiGroupPosition(page + 1, tiles.length),
                key: widget.group.positionKey,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              key: widget.group.nextButtonKey,
              style: buttonStyle,
              tooltip: l10n.nextPageTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: page < tiles.length - 1 ? () => go(page + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}
