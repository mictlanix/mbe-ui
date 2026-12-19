import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/features/analytics/domain/commission_detail_link.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Exportar…: the month's commission lines, under the chosen agent, as the
/// server's CSV through 085's export (spec 090 US5). Offered with
/// Commissions (112) read or to an agent reading their own lines; absent
/// otherwise. The server's first page gives the count, so it waits for that
/// and stays off for an empty month.
class CommissionExportButton extends ConsumerWidget {
  const CommissionExportButton({super.key, required this.month, this.agentId});

  final CommissionMonth month;
  final int? agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessControlProvider);
    if (!canOpenDetail(access, api.DetailKind.commissionLines)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1, 0);
    final source = commissionLinesExportSource(
      start: start,
      end: end,
      agentId: agentId,
    );
    final detail = ref.watch(detailPageProvider(source.query));
    final VoidCallback? onPressed = switch (detail.value) {
      final DetailPage page when !detail.isLoading && page.page.total > 0 =>
        () {
          final d = ref.read(formattersProvider).display;
          showAnalyticsExportDialog(
            context,
            source: source,
            title: l10n.navCommissions,
            total: page.page.total,
            scope: l10n.commissionExportScope(d.date(start), d.date(end)),
          );
        },
      _ => null,
    };
    const key = Key('commission_export');
    const icon = Icon(Icons.download_outlined);
    // The strip is narrow at phone width or with larger text: the compact
    // form (icon and tooltip), as Pagos.
    if (LayoutBreakpoints.isCompact(context) ||
        MediaQuery.textScalerOf(context).scale(1) > 1) {
      return IconButton.outlined(
        key: key,
        icon: icon,
        tooltip: l10n.analyticsExploreExport,
        onPressed: onPressed,
      );
    }
    return OutlinedButton.icon(
      key: key,
      icon: icon,
      label: Text(l10n.analyticsExploreExport),
      onPressed: onPressed,
    );
  }
}
