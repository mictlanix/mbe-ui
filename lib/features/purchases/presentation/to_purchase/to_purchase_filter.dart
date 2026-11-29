import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';

part 'to_purchase_filter.freezed.dart';

/// The `supplier` facet value that asks for the groups with no supplier.
const toPurchaseNoSupplierFacet = 'none';

/// Por comprar's addressable view state (spec 080 research R5,
/// mictlanix/mbe-api#354). URL keys: `search` (product code or name),
/// `facility`, `supplier` (an id, or [toPurchaseNoSupplierFacet]), `page`.
@freezed
abstract class ToPurchaseFilter with _$ToPurchaseFilter {
  const ToPurchaseFilter._();

  const factory ToPurchaseFilter({
    int? facilityId,

    /// Never set together with [noSupplier].
    int? supplierId,

    /// "Sin proveedor": only the groups with no supplier.
    @Default(false) bool noSupplier,

    /// The search box text as typed.
    @Default('') String search,
    @Default(0) int pageIndex,
  }) = _ToPurchaseFilter;

  /// A non-numeric `facility` or `supplier` (other than
  /// [toPurchaseNoSupplierFacet]) is ignored.
  factory ToPurchaseFilter.fromQuery(ListQuery query) {
    final supplier = query.facet('supplier');
    return ToPurchaseFilter(
      facilityId: int.tryParse(query.facet('facility') ?? ''),
      supplierId: int.tryParse(supplier ?? ''),
      noSupplier: supplier == toPurchaseNoSupplierFacet,
      search: query.search,
      pageIndex: query.pageIndex,
    );
  }

  /// What the drawer badge counts: the facility and the supplier facet, when
  /// chosen. Not the search box, nor the page.
  int get activeFilterCount =>
      (facilityId != null ? 1 : 0) + (supplierId != null || noSupplier ? 1 : 0);

  /// Anything narrows the list, the search box included: it tells an empty
  /// list from an over-filtered one.
  bool get isNarrowed => activeFilterCount > 0 || search.trim().isNotEmpty;
}
