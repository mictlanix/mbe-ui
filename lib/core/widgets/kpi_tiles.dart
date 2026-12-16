import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/brand_ink.dart';
import 'package:mbe_ui/core/design/design.dart';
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
  });

  final IconData icon;
  final String value;
  final String label;

  /// Keys the tile's figure, for tests.
  final Key? key;
}

/// [tiles] in a wrapping row. Each tile is as wide as the widest figure in
/// the row at the current text size (never narrower than a minimum), so a
/// figure stays on one line: narrower viewports wrap tiles onto more rows.
/// Below the width of a single tile, tiles stretch to the full width, so they
/// line up with full-width content underneath.
class KpiTileRow extends StatelessWidget {
  const KpiTileRow({super.key, required this.tiles, this.tileWidth});

  final List<KpiTile> tiles;

  /// Every tile's width. `null` measures [tiles] with [widthFor]; a screen
  /// with several rows of tiles passes one width so their columns line up.
  final double? tileWidth;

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

  @override
  Widget build(BuildContext context) {
    final width = tileWidth ?? widthFor(context, tiles.map((t) => t.value));
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + spacing) / (width + spacing))
            .floor()
            .clamp(1, tiles.length);
        final tileWidth = columns == 1 ? constraints.maxWidth : width;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tile in tiles) KpiTileCard(tile: tile, width: tileWidth),
          ],
        );
      },
    );
  }
}

/// One [KpiTile] drawn as a card [width] wide. The figure never wraps: when
/// the card is narrower than the figure (a phone narrower than one tile) the
/// figure scales down to fit instead of being cut (constitution §VI).
class KpiTileCard extends StatelessWidget {
  const KpiTileCard({super.key, required this.tile, required this.width});

  final KpiTile tile;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.all(KpiTileRow._padding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
          width: KpiTileRow._borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tile.icon, color: theme.brandInk.primary),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              tile.value,
              key: tile.key,
              style: theme.typeRoles.metricValue,
              maxLines: 1,
              softWrap: false,
            ),
          ),
          Text(
            tile.label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// [tiles] [tileWidth] wide on one row; when they don't all fit, a paged
/// carousel (#446). Previous and next buttons sit at the row's start and
/// end, focusable and named for screen readers, and are disabled on the
/// first and last page. A horizontal drag (touch or trackpad) also pages:
/// toward the start for the next page, as a list scrolls.
class KpiTileCarousel extends StatefulWidget {
  const KpiTileCarousel({
    super.key,
    required this.tiles,
    required this.tileWidth,
    this.previousButtonKey,
    this.nextButtonKey,
  });

  final List<KpiTile> tiles;
  final double tileWidth;
  final Key? previousButtonKey;
  final Key? nextButtonKey;

  @override
  State<KpiTileCarousel> createState() => _KpiTileCarouselState();
}

class _KpiTileCarouselState extends State<KpiTileCarousel> {
  /// Clamped to the page count at each layout, so a resize never strands it.
  int _page = 0;
  double _dragDx = 0;

  /// How far a slow drag must travel to turn the page.
  static const _dragThreshold = 48.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gap = Theme.of(context).spacing.xs;
    const s = KpiTileRow.spacing;
    final tiles = widget.tiles;
    final w = widget.tileWidth;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        if (tiles.length * w + (tiles.length - 1) * s <= maxWidth) {
          return Row(
            spacing: s,
            children: [
              for (final tile in tiles) KpiTileCard(tile: tile, width: w),
            ],
          );
        }
        final available = maxWidth - 2 * (kMinInteractiveDimension + gap);
        final perPage = ((available + s) / (w + s)).floor().clamp(
          1,
          tiles.length,
        );
        final pageCount = (tiles.length / perPage).ceil();
        final page = _page.clamp(0, pageCount - 1);
        final first = page * perPage;
        final visible = tiles.sublist(
          first,
          math.min(tiles.length, first + perPage),
        );
        // A tile wider than the room left by the arrows shrinks to it; its
        // figure scales down rather than wrap.
        final cardWidth = math.min(w, math.max(0.0, available));
        final rtl = Directionality.of(context) == TextDirection.rtl;

        void go(int to) => setState(() => _page = to);

        return Row(
          spacing: gap,
          children: [
            IconButton(
              key: widget.previousButtonKey,
              tooltip: l10n.previousPageTooltip,
              icon: const Icon(Icons.chevron_left),
              onPressed: page > 0 ? () => go(page - 1) : null,
            ),
            Expanded(
              child: GestureDetector(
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
                  // Dragging toward the start brings the next page in.
                  final to = signal < 0 ? page + 1 : page - 1;
                  if (to >= 0 && to < pageCount) go(to);
                },
                child: Row(
                  key: ValueKey(page),
                  spacing: s,
                  children: [
                    for (final tile in visible)
                      KpiTileCard(tile: tile, width: cardWidth),
                  ],
                ),
              ),
            ),
            IconButton(
              key: widget.nextButtonKey,
              tooltip: l10n.nextPageTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: page < pageCount - 1 ? () => go(page + 1) : null,
            ),
          ],
        );
      },
    );
  }
}
