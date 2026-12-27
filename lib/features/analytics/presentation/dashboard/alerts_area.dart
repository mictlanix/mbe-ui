import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Alertas: every loaded family's alerts in one row of alert tiles
/// (FR-016), or as the rows of one card on a phone, where a tile per alert
/// pushed the figures off the screen (#512), in the order given (the caller's:
/// family order, then the server's). Each tile shows the alert's label, with the branch for a
/// refund alert, and `count · amount` (the amount omitted when null).
///
/// An alert with a `detail` whose documents the user may read
/// ([canOpenDetail], research R13 "Alert tap") pushes its drill-down; any
/// other alert keeps its figures but has no `onTap` and no chevron.
///
/// With no alert it says so, once no family is still loading; while one is,
/// it shows a placeholder instead, so the line doesn't flash.
class AlertsArea extends ConsumerWidget {
  const AlertsArea({super.key, required this.alerts, this.loading = false});

  final List<AlertFigure> alerts;

  /// A family is still loading, so more alerts may arrive.
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final access = ref.watch(accessControlProvider);
    // Facilities (29) read names a branch; without it the id stands in.
    final canName = access.can(SystemObject.facilities, AccessRight.read);

    VoidCallback? open(AlertFigure alert) {
      final query = detailQueryForAlert(alert);
      if (query == null || !canOpenDetail(access, query.kind)) return null;
      return () => context.push(query.toUri(analyticsDetailPath).toString());
    }

    String? branch(int? facilityId) {
      if (facilityId == null) return null;
      final name = canName
          ? ref.watch(facilityDisplayNameProvider(facilityId)).value
          : null;
      return name ?? entityRef(l10n, EntityKind.facility, facilityId);
    }

    final Widget body;
    if (alerts.isNotEmpty) {
      final tiles = [
        for (final alert in alerts)
          _tile(
            alert,
            alertLabel(l10n, alert.key, facilityName: branch(alert.facilityId)),
            fmt,
            open(alert),
          ),
      ];
      body = LayoutBreakpoints.isCompact(context)
          ? _AlertRows(tiles: tiles)
          : KpiTileRow(tiles: tiles);
    } else if (loading) {
      body = Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      body = Text(
        l10n.analyticsNoAlerts,
        key: const Key('analytics_no_alerts'),
        style: theme.textTheme.bodyMedium,
      );
    }

    return Column(
      key: const Key('analytics_alerts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(l10n.analyticsAlertsTitle, style: theme.typeRoles.sectionHeading),
        body,
      ],
    );
  }

  KpiTile _tile(
    AlertFigure alert,
    String label,
    AppFormatters fmt,
    VoidCallback? onTap,
  ) => KpiTile(
    key: Key(
      alert.facilityId == null
          ? 'analytics_alert_${alert.key}'
          : 'analytics_alert_${alert.key}_${alert.facilityId}',
    ),
    icon: Icons.warning_amber_outlined,
    alert: label,
    value: [
      fmt.display.count(alert.count),
      if (alert.amount != null) fmt.display.currency(alert.amount),
    ].join(' · '),
    label: label,
    onTap: onTap,
  );
}

/// The alert [tiles] as the rows of one card: the icon, the label with the
/// figure beside it (under it when they don't fit), and the chevron of an
/// alert that opens its list.
class _AlertRows extends StatelessWidget {
  const _AlertRows({required this.tiles});

  final List<KpiTile> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = theme.spacing;
    return Material(
      key: const Key('analytics_alert_rows'),
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(theme.shapes.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0) const Divider(height: 1),
            _row(theme, scheme, spacing, tile),
          ],
        ],
      ),
    );
  }

  Widget _row(
    ThemeData theme,
    ColorScheme scheme,
    Spacing spacing,
    KpiTile tile,
  ) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.xs,
        ),
        child: Row(
          spacing: spacing.xs,
          children: [
            Icon(tile.icon, color: scheme.error, semanticLabel: tile.alert),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: spacing.xs,
                children: [
                  Text(tile.label, style: theme.textTheme.bodyMedium),
                  Text(
                    tile.value,
                    key: tile.key,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ],
              ),
            ),
            if (tile.onTap != null)
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
    return tile.onTap == null
        ? content
        : InkWell(onTap: tile.onTap, child: content);
  }
}
