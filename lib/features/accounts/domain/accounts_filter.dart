import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart'
    show formatIsoDate, parseIsoDate;

part 'accounts_filter.freezed.dart';

/// How the receivables summary is ordered. The enum name is the wire value of
/// the server's `sort` parameter (spec 083 research R5).
enum AccountsSort { owed, overdue, oldest }

/// The receivables summary's addressable view state (spec 083 research R4,
/// data-model). Every field lives in the URL, so Back from an account returns
/// to the same page and filters. URL keys: `sort`, `overdue`, `party`,
/// `agent`, `facility`, `collection`, `page`. There is no search box: the endpoint has no
/// free-text parameter.
///
/// Defaults are never written: the default sort (`owed`) and "overdue only"
/// off leave the URL bare.
@freezed
abstract class AccountsFilter with _$AccountsFilter {
  const AccountsFilter._();

  const factory AccountsFilter({
    @Default(AccountsSort.owed) AccountsSort sort,
    @Default(false) bool overdueOnly,

    /// The customer id the server filters by.
    int? partyId,

    /// The customer's sales agent (an employee id).
    int? salesAgentId,

    /// Honoured only in the wide scope; a scoped user's own facility is always
    /// sent instead (research R6).
    int? facilityId,

    /// The period the collection figures measure (spec 088, URL `collection`).
    /// It changes the figures, never the list.
    @Default(CollectionPeriod.lastMonth()) CollectionPeriod collectionPeriod,

    /// Receivables only (mbe-api#388, URL `as-of`): the balances at the end of
    /// this day, which the server reads at the stored month-end on or
    /// before it. Null is today.
    DateTime? asOf,
    @Default(0) int pageIndex,
  }) = _AccountsFilter;

  /// A non-numeric `party`, `agent` or `facility`, or an unknown `sort`, is
  /// ignored. `collection` and `as-of` are read only when [today] is given, since
  /// which days are valid depends on it; payables, which have neither, leave
  /// it out. An `as-of` of today or later is today (null).
  factory AccountsFilter.fromQuery(ListQuery query, {DateTime? today}) {
    final sort = query.facet('sort');
    return AccountsFilter(
      sort:
          AccountsSort.values.where((s) => s.name == sort).firstOrNull ??
          AccountsSort.owed,
      overdueOnly: query.facet('overdue') == '1',
      partyId: int.tryParse(query.facet('party') ?? ''),
      salesAgentId: int.tryParse(query.facet('agent') ?? ''),
      facilityId: int.tryParse(query.facet('facility') ?? ''),
      collectionPeriod: today == null
          ? const CollectionPeriod.lastMonth()
          : CollectionPeriod.fromUrl(query.facet('collection'), today),
      asOf: switch ((today, parseIsoDate(query.facet('as-of')))) {
        (final DateTime t, final DateTime day)
            when day.isBefore(DateTime(t.year, t.month, t.day)) =>
          day,
        _ => null,
      },
      pageIndex: query.pageIndex,
    );
  }

  /// This filter as a URL query, facets in their canonical order.
  ListQuery toQuery() => ListQuery(pageIndex: pageIndex)
      .withFacet('sort', sort == AccountsSort.owed ? null : sort.name)
      .withFacet('overdue', overdueOnly ? '1' : null)
      .withFacet('party', partyId?.toString())
      .withFacet('agent', salesAgentId?.toString())
      .withFacet('facility', facilityId?.toString())
      .withFacet('collection', collectionPeriod.toUrl())
      .withFacet('as-of', asOf == null ? null : formatIsoDate(asOf!));

  /// What the drawer badge counts: one per control in use, a non-default sort
  /// included (research R5). Not the page.
  int get activeFilterCount =>
      (sort != AccountsSort.owed ? 1 : 0) +
      (overdueOnly ? 1 : 0) +
      (partyId != null ? 1 : 0) +
      (salesAgentId != null ? 1 : 0) +
      (facilityId != null ? 1 : 0) +
      (collectionPeriod != const CollectionPeriod.lastMonth() ? 1 : 0) +
      (asOf != null ? 1 : 0);

  /// Anything narrows the list, which tells an empty list from an
  /// over-filtered one. A sort only reorders it, and the collection period
  /// only changes the figures above it.
  bool get isNarrowed =>
      overdueOnly ||
      partyId != null ||
      salesAgentId != null ||
      facilityId != null;

  /// A changed filter or sort returns to the first page.
  AccountsFilter onFirstPage() => copyWith(pageIndex: 0);

  /// This filter as the next address after [previous]: back to the first
  /// page, unless only the collection period changed, which leaves the list
  /// as it was (spec 088 data-model).
  AccountsFilter after(AccountsFilter previous) =>
      this == previous.copyWith(collectionPeriod: collectionPeriod)
      ? this
      : onFirstPage();

  /// "Limpiar": everything emptied, back to page 1.
  AccountsFilter cleared() => const AccountsFilter();
}
