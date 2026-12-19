import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// One thing Exportar… can export: a section's list.
enum _Source { invoices, purchases }

/// Exportar… for the page (spec 091 US6): each visible section's source
/// through 085's export. A user with both sections chooses which; with one it
/// opens that export directly. A section counts only with its family and the
/// right to open its list (23 for the documents, 20 for the purchase lines).
/// The server's first page gives the count, so an empty list is off. Absent
/// when nothing can be exported.
class FiscalExportButton extends ConsumerWidget {
  const FiscalExportButton({
    super.key,
    required this.query,
    required this.showInvoicing,
    required this.showPurchases,
  });

  final FiscalSuppliersQuery query;
  final bool showInvoicing;
  final bool showPurchases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessControlProvider);
    final sources = <_Source, DetailExportSource>{
      if (showInvoicing &&
          holdsFiscalFamily(access) &&
          canOpenDetail(access, api.DetailKind.invoices))
        _Source.invoices: query.invoicesExport(),
      if (showPurchases &&
          holdsPurchasesFamily(access) &&
          canOpenDetail(access, api.DetailKind.purchases))
        _Source.purchases: query.purchasesExport(),
    };
    if (sources.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;

    // The list's count: null until the server answers, and for a failure.
    int? totalOf(DetailExportSource source) {
      final page = ref.watch(detailPageProvider(source.query));
      return switch (page.value) {
        final DetailPage p when !page.isLoading => p.page.total,
        _ => null,
      };
    }

    final totals = {for (final e in sources.entries) e.key: totalOf(e.value)};
    bool ready(_Source s) => (totals[s] ?? 0) > 0;

    String title(_Source s) => switch (s) {
      _Source.invoices => l10n.fiscalInvoicingTitle,
      _Source.purchases => l10n.fiscalPurchasesTitle,
    };

    void export(_Source s) => showAnalyticsExportDialog(
      context,
      source: sources[s]!,
      title: title(s),
      total: totals[s]!,
      scope: l10n.fiscalScopeLine(d.date(query.start), d.date(query.end)),
    );

    const key = Key('fiscal_export');
    const icon = Icon(Icons.download_outlined);
    // The strip is narrow at phone width or with larger text: the compact
    // form (icon and tooltip), as Pagos and Comisiones.
    final compact =
        LayoutBreakpoints.isCompact(context) ||
        MediaQuery.textScalerOf(context).scale(1) > 1;
    final anyReady = sources.keys.any(ready);

    if (sources.length == 1) {
      final only = sources.keys.single;
      final VoidCallback? onPressed = ready(only) ? () => export(only) : null;
      return compact
          ? IconButton.outlined(
              key: key,
              icon: icon,
              tooltip: l10n.analyticsExploreExport,
              onPressed: onPressed,
            )
          : OutlinedButton.icon(
              key: key,
              icon: icon,
              label: Text(l10n.analyticsExploreExport),
              onPressed: onPressed,
            );
    }

    // Both sections: the user picks which list to export.
    return PopupMenuButton<_Source>(
      key: key,
      enabled: anyReady,
      tooltip: l10n.analyticsExploreExport,
      onSelected: export,
      itemBuilder: (context) => [
        for (final s in sources.keys)
          PopupMenuItem(
            key: Key('fiscal_export_${s.name}'),
            value: s,
            enabled: ready(s),
            child: Text(title(s)),
          ),
      ],
      child: IgnorePointer(
        child: compact
            ? IconButton.outlined(
                icon: icon,
                onPressed: anyReady ? () {} : null,
              )
            : OutlinedButton.icon(
                icon: icon,
                label: Text(l10n.analyticsExploreExport),
                onPressed: anyReady ? () {} : null,
              ),
      ),
    );
  }
}
