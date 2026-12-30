import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/features/analytics/domain/csv_download.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/recent_exports_table.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The row count up to which the server prepares an export at once (mbe-api
/// spec 038): larger ones are prepared in the background.
const kCsvInstantRows = 10000;

/// A file card's width where cards wrap, and the branch field's widest: as
/// wide as the cards' text needs, not the screen.
const _cardWidth = 320.0;
const _branchMaxWidth = 420.0;

/// Descargas CSV (spec 089 US5, contracts/ui-contract.md): one range and
/// branch for every file, a card per file the user may download, and the
/// session's recent exports. Gated by CSV downloads (113) at the route.
/// One vertical scroll at every width.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    final canPick = canPickDownloadsFacility(access);
    final range = DownloadsRange.fromQuery(
      query,
      today: ref.watch(analyticsTodayProvider),
      canPickFacility: canPick,
      userFacilityId: ref.watch(userFacilityIdProvider),
    );
    final files = availableCsvFiles(access);
    final fmt = ref.watch(formattersProvider);
    void goTo(DownloadsRange r) => context.go(
      r
          .toQuery(canPickFacility: canPick)
          .toUri(analyticsDownloadsPath)
          .toString(),
    );

    final compact = LayoutBreakpoints.isCompact(context);
    final cards = [for (final f in files) _CsvFileCard(file: f, range: range)];

    // The text, the range bar and the cards share the table's inset (its
    // theme margin), so the screen has one leading edge (#446).
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
      child: child,
    );

    return SingleChildScrollView(
      key: const Key('downloads_scroll'),
      padding: EdgeInsets.only(top: spacing.fieldGapVertical),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          inset(
            Text(
              l10n.analyticsDownloadsSubtitle,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          inset(
            _RangeBar(range: range, canPickFacility: canPick, onChanged: goTo),
          ),
          if (files.isEmpty)
            inset(
              Text(
                l10n.analyticsDownloadsNoFiles,
                key: const Key('downloads_no_files'),
                style: theme.textTheme.bodyLarge,
              ),
            )
          else ...[
            inset(
              compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: spacing.fieldGapVertical,
                      children: cards,
                    )
                  : _CardRows(cards: cards),
            ),
            inset(
              Text(
                l10n.analyticsDownloadsNote(fmt.display.count(kCsvInstantRows)),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
          inset(
            Text(
              l10n.analyticsDownloadsRecent,
              style: theme.textTheme.titleMedium,
            ),
          ),
          inset(
            Text(
              l10n.analyticsDownloadsRecentCaption,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const RecentExportsTable(),
        ],
      ),
    );
  }
}

/// The cards in rows of as many as fit, each row as tall as its tallest card
/// (#620).
class _CardRows extends StatelessWidget {
  const _CardRows({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final gap = Theme.of(context).spacing.fieldGapVertical;
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = math.max(
          1,
          ((constraints.maxWidth + gap) / (_cardWidth + gap)).floor(),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (var i = 0; i < cards.length; i += perRow)
              IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (final card in cards.skip(i).take(perRow))
                      SizedBox(width: _cardWidth, child: card),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Periodo and Sucursal (FR-009): the branch is a picker with "Todas las
/// sucursales" for an administrator or a holder of 101, and the user's own
/// branch, read-only, for anyone else.
class _RangeBar extends ConsumerWidget {
  const _RangeBar({
    required this.range,
    required this.canPickFacility,
    required this.onChanged,
  });

  final DownloadsRange range;
  final bool canPickFacility;
  final ValueChanged<DownloadsRange> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    final facilityId = range.facilityId;
    final canName =
        access.isAdministrator ||
        access.can(SystemObject.facilities, AccessRight.read);
    String facilityName(int id) =>
        (canName ? ref.watch(facilityDisplayNameProvider(id)).value : null) ??
        entityRef(l10n, EntityKind.facility, id);

    final period = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        Text(l10n.analyticsDownloadsPeriod, style: theme.textTheme.titleSmall),
        DateRangeFilterChip(
          key: const Key('downloads_period'),
          from: range.start,
          to: range.end,
          isToday: false,
          onChanged: (r) => onChanged(
            DownloadsRange(
              start: r.start,
              end: r.end,
              facilityId: range.facilityId,
            ),
          ),
          // A range is always set: clearing returns to the default month.
          onClear: () => onChanged(
            DownloadsRange.fromQuery(
              const ListQuery(),
              today: ref.read(analyticsTodayProvider),
              canPickFacility: canPickFacility,
              userFacilityId: range.facilityId,
            ).withFacility(range.facilityId),
          ),
        ),
      ],
    );

    final Widget branch;
    if (canPickFacility && canName) {
      branch = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing.sm,
        children: [
          Flexible(
            child: CatalogEntityPicker<FacilityListItem>(
              key: const Key('downloads_facility'),
              label: l10n.analyticsBranch,
              displayStringForOption: (f) => f.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(facilityRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (f) => onChanged(range.withFacility(f.facilityId)),
              initialDisplayText: facilityId == null
                  ? l10n.analyticsAllBranches
                  : facilityName(facilityId),
            ),
          ),
          if (facilityId != null)
            TextButton(
              key: const Key('downloads_facility_all'),
              onPressed: () => onChanged(range.withFacility(null)),
              child: Text(l10n.analyticsAllBranches),
            ),
        ],
      );
    } else {
      branch = InputDecorator(
        key: const Key('downloads_facility_fixed'),
        decoration: InputDecoration(labelText: l10n.analyticsBranch),
        child: Text(
          facilityId == null
              ? l10n.analyticsAllBranches
              : facilityName(facilityId),
        ),
      );
    }

    return Wrap(
      spacing: spacing.fieldGapVertical,
      runSpacing: spacing.fieldGapVertical,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        period,
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _branchMaxWidth),
          child: branch,
        ),
      ],
    );
  }
}

/// One file: what the server's file holds today (research R7, FR-010) and
/// Descargar CSV, busy while the export starts.
class _CsvFileCard extends ConsumerStatefulWidget {
  const _CsvFileCard({required this.file, required this.range});

  final CsvFile file;
  final DownloadsRange range;

  @override
  ConsumerState<_CsvFileCard> createState() => _CsvFileCardState();
}

class _CsvFileCardState extends ConsumerState<_CsvFileCard> {
  bool _busy = false;

  Future<void> _download() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final message = await startCsvExport(
        ref,
        source: widget.file.source(widget.range),
        title: csvFileTitle(l10n, widget.file),
        l10n: l10n,
      );
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } on AppError catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.userMessage(l10n, ref.read(formattersProvider)) ??
                l10n.analyticsExportFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final f = widget.file;
    return Card(
      key: Key('downloads_card_${f.name}'),
      // The screen's inset and gaps place the cards.
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.sm,
          children: [
            Text(csvFileTitle(l10n, f), style: theme.textTheme.titleMedium),
            Text(switch (f) {
              CsvFile.ventas => l10n.analyticsDownloadsSalesHint,
              CsvFile.pagos => l10n.analyticsDownloadsPaymentsHint,
              CsvFile.compras => l10n.analyticsDownloadsPurchasesHint,
              CsvFile.comisiones => l10n.analyticsDownloadsCommissionsHint,
              CsvFile.facturas => l10n.analyticsDownloadsInvoicesHint,
            }, style: theme.textTheme.bodySmall),
            FilledButton.tonalIcon(
              key: Key('downloads_button_${f.name}'),
              icon: _busy
                  ? SizedBox.square(
                      dimension: spacing.md,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined),
              label: Text(l10n.analyticsDownloadsButton),
              onPressed: _busy ? null : () => unawaited(_download()),
            ),
          ],
        ),
      ),
    );
  }
}

/// The file's title, also its job's title and file name's start.
String csvFileTitle(AppLocalizations l10n, CsvFile file) => switch (file) {
  CsvFile.ventas => l10n.analyticsDownloadsSales,
  CsvFile.pagos => l10n.analyticsDownloadsPayments,
  CsvFile.compras => l10n.analyticsDownloadsPurchases,
  CsvFile.comisiones => l10n.analyticsDownloadsCommissions,
  CsvFile.facturas => l10n.analyticsDownloadsInvoices,
};
