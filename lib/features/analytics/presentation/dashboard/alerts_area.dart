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
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Alertas: every loaded family's alerts in one row of alert tiles
/// (FR-016), in the order given (the caller's: family order, then the
/// server's). Each tile shows the alert's label, with the branch for a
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
      body = KpiTileRow(
        tiles: [
          for (final alert in alerts)
            _tile(
              alert,
              alertLabel(
                l10n,
                alert.key,
                facilityName: branch(alert.facilityId),
              ),
              fmt,
              open(alert),
            ),
        ],
      );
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
        Text(l10n.analyticsAlertsTitle, style: theme.textTheme.titleMedium),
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
