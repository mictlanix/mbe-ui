import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';

part 'expense_vouchers_filter.freezed.dart';

/// The "Tickets de gasto" list's addressable view state (spec 081 research
/// R12). Every field lives in the URL, so Back from a voucher returns to the
/// same page and filters. URL keys: `mine`, `creator`, `status`, `facility`,
/// `from`, `to`, `page`. There is no search: the API has none.
@freezed
abstract class ExpenseVouchersFilter with _$ExpenseVouchersFilter {
  const ExpenseVouchersFilter._();

  const factory ExpenseVouchersFilter({
    /// "Mis tickets" instead of "Todos". Never set together with
    /// [creatorId].
    @Default(false) bool mine,

    /// A creator picked by name (an employee id). Wins over [mine].
    int? creatorId,
    ExpenseVoucherStatusFilter? status,

    /// Administrators only; the screen drops it for anyone else.
    int? facilityId,

    /// Both ends or neither: a half-open or reversed range is dropped.
    DateTime? from,
    DateTime? to,
    @Default(0) int pageIndex,
  }) = _ExpenseVouchersFilter;

  /// An unknown `status` or a non-numeric `creator` or `facility` is ignored.
  /// When both `mine` and `creator` are in the address, `creator` wins.
  factory ExpenseVouchersFilter.fromQuery(ListQuery query) {
    var from = parsePaymentsDateFacet(query.facet('from'));
    var to = parsePaymentsDateFacet(query.facet('to'));
    if (from == null || to == null || to.isBefore(from)) {
      from = null;
      to = null;
    }
    final status = query.facet('status');
    final creatorId = int.tryParse(query.facet('creator') ?? '');
    return ExpenseVouchersFilter(
      mine: creatorId == null && query.facet('mine') == 'true',
      creatorId: creatorId,
      status: ExpenseVoucherStatusFilter.values
          .where((s) => s.name == status)
          .firstOrNull,
      facilityId: int.tryParse(query.facet('facility') ?? ''),
      from: from,
      to: to,
      pageIndex: query.pageIndex,
    );
  }

  /// This filter as a URL query, facets in their canonical order.
  ListQuery toQuery() => ListQuery(pageIndex: pageIndex)
      .withFacet('mine', mine ? 'true' : null)
      .withFacet('creator', creatorId?.toString())
      .withFacet('status', status?.name)
      .withFacet('facility', facilityId?.toString())
      .withFacet('from', from == null ? null : encodePaymentsDateFacet(from!))
      .withFacet('to', to == null ? null : encodePaymentsDateFacet(to!));

  /// "Mis tickets" on or off. Turning it on clears a picked creator.
  ExpenseVouchersFilter withMine(bool value) =>
      copyWith(mine: value, creatorId: value ? null : creatorId, pageIndex: 0);

  /// Picks a creator, or clears the pick with `null`. Picking one turns
  /// "Mis tickets" off.
  ExpenseVouchersFilter withCreator(int? id) =>
      copyWith(creatorId: id, mine: id == null ? mine : false, pageIndex: 0);

  /// What the drawer badge counts: "Mis tickets" or a picked creator as one,
  /// the state, the facility and the date range as one. Not the page.
  int get activeFilterCount =>
      (mine || creatorId != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (facilityId != null ? 1 : 0) +
      (from != null ? 1 : 0);

  /// Anything narrows the list: it tells an empty list from an over-filtered
  /// one.
  bool get isNarrowed => activeFilterCount > 0;

  /// "Limpiar todo": everything emptied, back to page 1.
  ExpenseVouchersFilter cleared() => const ExpenseVouchersFilter();
}
