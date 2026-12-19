import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

/// Whether the user may open Descargas CSV: CSV downloads (113) read
/// (spec 089 FR-008).
bool canOpenDownloads(AccessControlService access) =>
    access.can(SystemObject.downloadCSVFiles, AccessRight.read);

/// Whether the user may choose any branch, or every branch, on Descargas
/// CSV: an administrator or a holder of 101 (`searchCreditsFromAllStores`).
/// Anyone else gets their own branch, fixed (FR-009).
bool canPickDownloadsFacility(AccessControlService access) =>
    access.isAdministrator ||
    access.can(SystemObject.searchCreditsFromAllStores, AccessRight.read);

/// One of Descargas CSV's files (spec 089 research R7): the server's detail
/// export of [kind] over the chosen range and branch, with no other filter.
/// The app never builds or reshapes the file (FR-010).
enum CsvFile {
  ventas(api.DetailKind.lines),
  pagos(api.DetailKind.payments),
  compras(api.DetailKind.purchases),
  // Spec 090 research R9: after Compras.
  comisiones(api.DetailKind.commissionLines),
  // Spec 091 research R9: after Comisiones, the fiscal documents.
  facturas(api.DetailKind.invoices);

  const CsvFile(this.kind);

  final api.DetailKind kind;

  /// Whether the user holds this file's rights, as the server requires them
  /// (data-model.md "CsvFile"):
  /// - ventas: SalesOrders (7) read and the sales family;
  /// - pagos: CustomerPayments (8) read and the payments family (33, 109);
  /// - compras: PurchasesOrders (20) read and the purchases family (20, 75);
  /// - comisiones: Commissions (112) read (an agent without 112 has no 113);
  /// - facturas: FiscalDocuments (23) read and the fiscal family (23, 48).
  bool canDownload(AccessControlService access) {
    final held = heldFamilies(access);
    return switch (this) {
      ventas =>
        access.can(SystemObject.salesOrders, AccessRight.read) &&
            held.contains(AnalyticsFamily.sales),
      pagos =>
        access.can(SystemObject.customerPayments, AccessRight.read) &&
            held.contains(AnalyticsFamily.payments),
      compras =>
        access.can(SystemObject.purchasesOrders, AccessRight.read) &&
            (access.isAdministrator ||
                kExploreOnlyFamilyObjects[api.Family.purchases]!.any(
                  (o) => access.can(o, AccessRight.read),
                )),
      comisiones => access.can(
        SystemObject.commissionsBySalesPerson,
        AccessRight.read,
      ),
      facturas =>
        access.can(SystemObject.fiscalDocuments, AccessRight.read) &&
            held.contains(AnalyticsFamily.fiscal),
    };
  }

  /// The export of this file for [range]: CSV, every payment class for
  /// pagos (no flag), and stamped and cancelled for facturas (the detail defaults to
  /// stamped, so the file names them, as Exportar… on Fiscal y proveedores).
  DetailExportSource source(DownloadsRange range) => DetailExportSource(
    DetailQuery(
      kind: kind,
      start: range.start,
      end: range.end,
      facilityId: range.facilityId,
      filters: [
        if (this == facturas)
          // Pending is left out: the server answers 500 to any status filter
          // that names it (mbe-api#399).
          for (final status in const ['stamped', 'cancelled'])
            (dimension: api.DimensionKey.documentStatus, value: status),
      ],
    ),
  );
}

/// The files the user may download, in display order.
List<CsvFile> availableCsvFiles(AccessControlService access) => [
  for (final f in CsvFile.values)
    if (f.canDownload(access)) f,
];

/// Descargas CSV's one range and branch for every file (spec 089 FR-009),
/// kept in the address as `desde`, `hasta` and `sucursal` so Back returns to
/// the same range.
class DownloadsRange {
  const DownloadsRange({
    required this.start,
    required this.end,
    this.facilityId,
  });

  /// [query]'s range, or the last complete month before [today]. An end
  /// before its start, or a half range, falls back to the default. The
  /// branch: for [canPickFacility] the address's `sucursal` (none: every
  /// branch); otherwise always [userFacilityId].
  factory DownloadsRange.fromQuery(
    ListQuery query, {
    required DateTime today,
    required bool canPickFacility,
    required int? userFacilityId,
  }) {
    var start = parseIsoDate(query.facet('desde'));
    var end = parseIsoDate(query.facet('hasta'));
    if (start == null || end == null || end.isBefore(start)) {
      (start, end) = const DashboardChoice(
        period: PresetPeriod(PeriodPreset.lastMonth),
      ).resolve(today);
    }
    return DownloadsRange(
      start: start,
      end: end,
      facilityId: canPickFacility
          ? int.tryParse(query.facet('sucursal') ?? '')
          : userFacilityId,
    );
  }

  final DateTime start;
  final DateTime end;

  /// Null: every branch.
  final int? facilityId;

  /// The address's keys. The branch is written only when [canPickFacility]:
  /// a fixed branch is never in the address.
  ListQuery toQuery({required bool canPickFacility}) => const ListQuery()
      .withFacet('desde', formatIsoDate(start))
      .withFacet('hasta', formatIsoDate(end))
      .withFacet('sucursal', canPickFacility ? facilityId?.toString() : null);

  /// This range on [facilityId] (null: every branch).
  DownloadsRange withFacility(int? facilityId) =>
      DownloadsRange(start: start, end: end, facilityId: facilityId);

  @override
  bool operator ==(Object other) =>
      other is DownloadsRange &&
      other.start == start &&
      other.end == end &&
      other.facilityId == facilityId;

  @override
  int get hashCode => Object.hash(start, end, facilityId);
}
