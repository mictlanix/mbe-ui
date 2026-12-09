import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/brand_ink.dart';
import 'package:mbe_ui/core/design/design.dart';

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

/// [tiles] in a wrapping row. Each tile sizes to its own content (no fixed
/// aspect ratio), so it never overflows at any width: narrower viewports wrap
/// tiles onto more rows. Below the width of a single tile, tiles stretch to
/// the full width, so they line up with full-width content underneath.
class KpiTileRow extends StatelessWidget {
  const KpiTileRow({super.key, required this.tiles});

  final List<KpiTile> tiles;

  static const _tileWidth = 220.0;
  static const _spacing = 16.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / (_tileWidth + _spacing))
            .floor()
            .clamp(1, tiles.length);
        final tileWidth = columns == 1 ? constraints.maxWidth : _tileWidth;
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final tile in tiles)
              Container(
                width: tileWidth,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tile.icon, color: theme.brandInk.primary),
                    const SizedBox(height: 12),
                    Text(
                      tile.value,
                      key: tile.key,
                      style: theme.typeRoles.metricValue,
                    ),
                    Text(
                      tile.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
