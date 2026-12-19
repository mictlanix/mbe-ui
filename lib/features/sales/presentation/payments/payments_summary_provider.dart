import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';

part 'payments_summary_provider.g.dart';

/// Whether the user holds the payments analytics family: Read on Received
/// payments (33) or Received payments summary (109). Without it Pagos shows
/// no summary, no "Resumen por" and no Exportar….
bool canSeePaymentsSummary(AccessControlService access) =>
    heldFamilies(access).contains(AnalyticsFamily.payments);

/// Whether the summary may cover every branch (spec 089 research R3): the
/// all-facilities scope, for an administrator or a holder of 101
/// (`searchCreditsFromAllStores`). Only then is "Resumen por: Sucursal"
/// offered.
bool paymentsSummarySpansBranches(
  AccessControlService access,
  PaymentsFilter filter,
) =>
    filter.scope == PaymentsScope.allFacilities &&
    (access.isAdministrator ||
        access.can(SystemObject.searchCreditsFromAllStores, AccessRight.read));

/// The summary's key for [filter] (spec 089 data-model.md), or null without
/// a period: then no query runs and the summary asks for one.
///
/// - The facility scope is the user's own facility, as the list is.
/// - The all-facilities scope asks for every branch; the server limits a
///   user without 101 to their own, and the summary says so.
/// - Customer, method and cash session follow the list; the all-facilities
///   scope has already dropped the last two (spec 055 FR-012).
/// - "Resumen por: Sucursal" is honoured only when [spansBranches]; an
///   address naming it elsewhere reads as método.
PaymentsSummaryKey? paymentsSummaryKey(
  PaymentsFilter filter, {
  required bool spansBranches,
  required int? userFacilityId,
}) {
  final start = filter.dateFrom;
  final end = filter.dateTo;
  if (start == null || end == null) return null;
  final allFacilities = filter.scope == PaymentsScope.allFacilities;
  return PaymentsSummaryKey(
    start: start,
    end: end,
    facilityId: allFacilities ? null : userFacilityId,
    customerId: filter.customerId,
    methodCode: filter.methodCode,
    cashSessionId: filter.cashSessionId,
    by: spansBranches ? filter.summaryBy : SummaryBy.method,
  );
}

/// A list filter the summary (and Exportar…) can't apply.
enum UnappliedFilter { verified, search }

/// The active list filters the summary's key can't carry (spec 089
/// research R2): Verificación and the search box (a customer name or a
/// reference).
List<UnappliedFilter> unappliedFilters(PaymentsFilter filter) => [
  if (filter.verified != null) UnappliedFilter.verified,
  if (filter.customerSearch != null || filter.reference != null)
    UnappliedFilter.search,
];

/// Pagos' summary (spec 089 US1): one analytics query per key, dropped when
/// the screen leaves. The screen must not watch this without
/// [canSeePaymentsSummary].
@riverpod
Future<PaymentsSummary> paymentsSummary(Ref ref, PaymentsSummaryKey key) {
  if (!canSeePaymentsSummary(ref.watch(accessControlProvider))) {
    throw StateError('The payments summary needs the payments family');
  }
  return ref.watch(paymentsSummaryRepositoryProvider).summary(key);
}
