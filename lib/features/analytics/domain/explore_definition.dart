import 'package:built_value/built_value.dart' show EnumClass;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';

part 'explore_definition.freezed.dart';

/// A definition names at most this many measures and dimensions (research R3).
const kMaxExploreMeasures = 12;
const kMaxExploreDimensions = 3;

/// The measures of the commissions family.
const kCommissionMeasures = {
  api.MeasureKey.commission,
  api.MeasureKey.commissionBase,
  api.MeasureKey.commissionLines,
};

/// Top N bounds (FR-003).
const kMinTop = 1;
const kMaxTop = 100;

/// The first day the server holds data for (spec: history starts in 2025).
final kExploreHistoryStart = DateTime(2025, 1, 1);

/// The server's bounds for the stock options (research R12).
const kVelocityDaysRange = (min: 30, max: 365);
const kDeadDaysOptions = [90, 180, 365];
const kSlowCoverDaysRange = (min: 30, max: 730);
const kLeadDaysRange = (min: 0, max: 120);
const kCoverDaysRange = (min: 1, max: 365);

/// What the second period is, or none at all (research R12). Tablero's
/// `DashboardComparison` has no "none".
enum ExploreComparison { previous, lastYear, none }

/// URL `show` (`table`, `heatmap`); absent means chart and table.
enum ExploreView {
  chartAndTable(null),
  table('table'),
  heatmap('heatmap');

  const ExploreView(this.urlValue);

  final String? urlValue;
}

/// A choice a ready-made report needs before it can run (URL `need`).
enum NeedChoice {
  customer('customer', api.DimensionKey.customer),
  salesperson('salesperson', api.DimensionKey.salesperson),
  // Spec 091: Productos por proveedor asks for a supplier.
  supplier('supplier', api.DimensionKey.supplier);

  const NeedChoice(this.urlValue, this.dimension);

  final String urlValue;

  /// The dimension a filter must exist on for the need to be met.
  final api.DimensionKey dimension;
}

/// How the chart is drawn, from the definition's shape (research R6).
enum ChartShape { line, bar, heatmap, none }

/// A filter on one dimension; [label] is resolved per research R11 and is not
/// part of the address.
@freezed
abstract class ExploreFilter with _$ExploreFilter {
  const factory ExploreFilter({
    required api.DimensionKey dimension,
    required String value,
    String? label,
  }) = _ExploreFilter;
}

/// The server's sort: a measure or dimension wire key, descending or not.
@freezed
abstract class ExploreSort with _$ExploreSort {
  const ExploreSort._();

  const factory ExploreSort({
    required String key,
    @Default(false) bool descending,
  }) = _ExploreSort;

  /// `-net_sales` for descending; null for anything blank.
  static ExploreSort? fromWire(String? value) {
    if (value == null || value.isEmpty) return null;
    final desc = value.startsWith('-');
    final key = desc ? value.substring(1) : value;
    return key.isEmpty ? null : ExploreSort(key: key, descending: desc);
  }

  String get wire => descending ? '-$key' : key;
}

/// The inventory options. Null means the server's default; a value out of its
/// bounds is dropped when decoded.
@freezed
abstract class StockOptionsChoice with _$StockOptionsChoice {
  const StockOptionsChoice._();

  const factory StockOptionsChoice({
    int? velocityDays,
    int? deadDays,
    int? slowCoverDays,
    int? leadDays,
    int? coverDays,
  }) = _StockOptionsChoice;

  static bool _within(int? v, ({int min, int max}) r) =>
      v == null || (v >= r.min && v <= r.max);

  bool get isEmpty =>
      velocityDays == null &&
      deadDays == null &&
      slowCoverDays == null &&
      leadDays == null &&
      coverDays == null;

  /// Every set value is inside its bounds.
  bool get isValid =>
      _within(velocityDays, kVelocityDaysRange) &&
      (deadDays == null || kDeadDaysOptions.contains(deadDays)) &&
      _within(slowCoverDays, kSlowCoverDaysRange) &&
      _within(leadDays, kLeadDaysRange) &&
      _within(coverDays, kCoverDaysRange);

  /// A copy with every out-of-bounds value set to null.
  StockOptionsChoice dropInvalid() => StockOptionsChoice(
    velocityDays: _within(velocityDays, kVelocityDaysRange)
        ? velocityDays
        : null,
    deadDays: deadDays != null && kDeadDaysOptions.contains(deadDays)
        ? deadDays
        : null,
    slowCoverDays: _within(slowCoverDays, kSlowCoverDaysRange)
        ? slowCoverDays
        : null,
    leadDays: _within(leadDays, kLeadDaysRange) ? leadDays : null,
    coverDays: _within(coverDays, kCoverDaysRange) ? coverDays : null,
  );
}

/// Something the address or the remembered definition asked for that the
/// screen did not honour; shown once (research R3).
@freezed
sealed class DefinitionNote with _$DefinitionNote {
  /// Measures the user's catalog does not offer.
  const factory DefinitionNote.droppedMeasures(int count) = DroppedMeasures;

  /// Dimensions no remaining measure accepts.
  const factory DefinitionNote.droppedDimensions(int count) = DroppedDimensions;

  /// Filters that can't be used: a dimension this app or the user's catalog
  /// doesn't have, or that a chosen measure doesn't accept. Without them the
  /// report covers more than was asked for (#536).
  const factory DefinitionNote.droppedFilters(int count) = DroppedFilters;

  /// The period was outside the history, in the future or too long.
  const factory DefinitionNote.clampedPeriod() = ClampedPeriod;
}

/// The address keys the request does not carry: chart or table, "Otros" and the
/// report's required choices. A saved view keeps them as they are here.
const kExploreScreenKeys = ['show', 'others', 'need'];

const _defaultPeriod = PresetPeriod(PeriodPreset.thisMonth);

/// A report definition: what Explorar asks the server and what its address
/// carries (research R3, data-model.md). Every change produces a new value.
/// Invariants (12 measures, 3 dimensions, no duplicates, sort and filters
/// following the chosen measures, grain only with `date`) are kept by the
/// `add*`/`remove*` methods and re-checked by [normalized].
@freezed
abstract class ExploreDefinition with _$ExploreDefinition {
  const ExploreDefinition._();

  const factory ExploreDefinition({
    @Default(_defaultPeriod) PeriodChoice period,

    /// Null means every facility the user may see; ignored for scoped users.
    int? facility,
    @Default(ExploreComparison.previous) ExploreComparison comparison,
    @Default(<api.MeasureKey>[]) List<api.MeasureKey> measures,
    @Default(<api.DimensionKey>[]) List<api.DimensionKey> dimensions,
    @Default(api.Grain.month) api.Grain grain,
    @Default(<ExploreFilter>[]) List<ExploreFilter> filters,

    /// 1 to 100; null means every row.
    int? top,

    /// Hides the received "Otros" row only.
    @Default(true) bool showOthers,
    @Default(false) bool vatIncluded,
    ExploreSort? sort,
    @Default(StockOptionsChoice()) StockOptionsChoice stock,
    @Default(ExploreView.chartAndTable) ExploreView view,
    @Default(<NeedChoice>{}) Set<NeedChoice> needs,
  }) = _ExploreDefinition;

  bool get hasDate => dimensions.contains(api.DimensionKey.date);

  /// At least one measure, and every need has a filter on its dimension.
  bool get isRunnable =>
      measures.isNotEmpty &&
      needs.every((n) => filters.any((f) => f.dimension == n.dimension));

  /// Whether every chosen measure is a commission: the labels are then the
  /// commission labels, not the products' (#626), and a reader of Commissions
  /// (112) gets every branch (#627).
  bool get onlyCommissions =>
      measures.isNotEmpty && measures.every(kCommissionMeasures.contains);

  /// The chart the definition's shape allows (research R6).
  ChartShape get chartShape {
    if (dimensions.length == 1) {
      return dimensions.single == api.DimensionKey.date
          ? ChartShape.line
          : ChartShape.bar;
    }
    if (dimensions.length == 2 &&
        dimensions.contains(api.DimensionKey.weekday) &&
        dimensions.contains(api.DimensionKey.hour) &&
        measures.length == 1) {
      return ChartShape.heatmap;
    }
    return ChartShape.none;
  }

  /// Whether a heatmap would fit if only one measure were chosen
  /// (mbe-ui#541).
  bool get heatmapNeedsOneMeasure =>
      measures.length > 1 &&
      copyWith(measures: [measures.first]).chartShape == ChartShape.heatmap;

  /// The measures [toRequest] adds on top of [measures] (FR-013): the cost
  /// coverage, when a margin measure is chosen without it, the catalog has it
  /// and fewer than 12 are chosen. The table and chart do not show them and
  /// the address never carries them.
  List<api.MeasureKey> hiddenMeasures(ExploreCatalog? catalog) {
    final margin =
        measures.contains(api.MeasureKey.grossMargin) ||
        measures.contains(api.MeasureKey.marginPct);
    if (margin &&
        catalog?.measure(api.MeasureKey.costCoverage) != null &&
        !measures.contains(api.MeasureKey.costCoverage) &&
        measures.length < kMaxExploreMeasures) {
      return const [api.MeasureKey.costCoverage];
    }
    return const [];
  }

  /// Adds [key]; unchanged when it is already chosen or 12 are.
  ExploreDefinition addMeasure(api.MeasureKey key) =>
      measures.contains(key) || measures.length >= kMaxExploreMeasures
      ? this
      : _withMeasures([...measures, key]);

  /// Removes [key], and the sort and filters that no longer apply.
  ExploreDefinition removeMeasure(
    api.MeasureKey key, [
    ExploreCatalog? catalog,
  ]) => _withMeasures([
    for (final m in measures)
      if (m != key) m,
  ]).normalized(catalog);

  /// A label's id names another label once the labels change between the
  /// products' and the commissions', so its filters go (#626).
  ExploreDefinition _withMeasures(List<api.MeasureKey> chosen) {
    final next = copyWith(measures: chosen);
    return next.onlyCommissions == onlyCommissions
        ? next
        : next.copyWith(
            filters: [
              for (final f in filters)
                if (f.dimension != api.DimensionKey.label) f,
            ],
          );
  }

  /// Adds [key]; unchanged when it is already chosen, 3 are, or [catalog]
  /// says a chosen measure rejects it.
  ExploreDefinition addDimension(
    api.DimensionKey key, [
    ExploreCatalog? catalog,
  ]) =>
      dimensions.contains(key) ||
          dimensions.length >= kMaxExploreDimensions ||
          (catalog?.disabledReason(key, measures) != null)
      ? this
      : copyWith(dimensions: [...dimensions, key]);

  /// Removes [key]; without `date` the grain returns to its default.
  ExploreDefinition removeDimension(
    api.DimensionKey key, [
    ExploreCatalog? catalog,
  ]) => copyWith(
    dimensions: [
      for (final d in dimensions)
        if (d != key) d,
    ],
  ).normalized(catalog);

  /// Re-checks the invariants: no duplicates, the caps, a sort that names a
  /// chosen key, filters (deduplicated, and with [catalog] only on dimensions
  /// every chosen measure accepts), the default grain without `date`.
  ExploreDefinition normalized([ExploreCatalog? catalog]) {
    final ms = measures.toSet().take(kMaxExploreMeasures).toList();
    final ds = dimensions.toSet().take(kMaxExploreDimensions).toList();
    final fs = <ExploreFilter>[];
    for (final f in filters) {
      final rejected = !_accepts(catalog, f.dimension, ms);
      final dup = fs.any(
        (x) => x.dimension == f.dimension && x.value == f.value,
      );
      if (!rejected && !dup) fs.add(f);
    }
    final keys = {for (final m in ms) wireOf(m), for (final d in ds) wireOf(d)};
    final stockApplies =
        catalog == null ||
        ms.any((m) => catalog.measure(m)?.family == api.Family.inventory);
    return copyWith(
      measures: ms,
      dimensions: ds,
      filters: fs,
      grain: ds.contains(api.DimensionKey.date) ? grain : api.Grain.month,
      sort: sort != null && keys.contains(sort!.key) ? sort : null,
      stock: stockApplies ? stock.dropInvalid() : const StockOptionsChoice(),
      top: top != null && top! >= kMinTop && top! <= kMaxTop ? top : null,
    );
  }

  static bool _accepts(
    ExploreCatalog? catalog,
    api.DimensionKey dimension,
    List<api.MeasureKey> measures,
  ) =>
      catalog == null ||
      (catalog.dimensions.containsKey(dimension) &&
          catalog.disabledReason(dimension, measures) == null);

  /// Total: never throws. A wire key the generated enums do not know (but for
  /// a filter's, which is counted), a stock value out of bounds and a sort
  /// naming nothing chosen are ignored silently. With a [catalog], measures it
  /// does not offer and dimensions and filters no remaining measure accepts
  /// are dropped and counted in the notes; a custom
  /// period outside the history, in the future or too long is clamped
  /// against [today] and noted.
  static (ExploreDefinition, List<DefinitionNote>) fromQuery(
    ListQuery query,
    ExploreCatalog? catalog,
    DateTime today,
  ) {
    final notes = <DefinitionNote>[];
    final choice = DashboardChoice.fromQuery(query);
    final day = DateTime(today.year, today.month, today.day);
    final (period, clamped) = _clamp(choice.period, day);
    if (clamped) notes.add(const DefinitionNote.clampedPeriod());

    var measures = _parseAll(api.MeasureKey.values, query.facetValues('m'));
    if (catalog != null) {
      final kept = [
        for (final m in measures)
          if (catalog.measure(m) != null) m,
      ];
      final dropped = measures.length - kept.length;
      if (dropped > 0) notes.add(DefinitionNote.droppedMeasures(dropped));
      measures = kept;
    }
    measures = measures.take(kMaxExploreMeasures).toList();

    var dimensions = _parseAll(api.DimensionKey.values, query.facetValues('d'));
    if (catalog != null) {
      final kept = [
        for (final d in dimensions)
          if (_accepts(catalog, d, measures)) d,
      ];
      final dropped = dimensions.length - kept.length;
      if (dropped > 0) notes.add(DefinitionNote.droppedDimensions(dropped));
      dimensions = kept;
    }
    dimensions = dimensions.take(kMaxExploreDimensions).toList();

    final filters = <ExploreFilter>[];
    var droppedFilters = 0;
    // A repeated filter is one filter: it is never counted twice.
    for (final f in query.facetValues('f').toSet()) {
      final i = f.indexOf(':');
      final dimension = i < 0
          ? null
          : _parse(api.DimensionKey.values, f.substring(0, i));
      if (dimension != null && _accepts(catalog, dimension, measures)) {
        filters.add(
          ExploreFilter(dimension: dimension, value: f.substring(i + 1)),
        );
      } else {
        droppedFilters++;
      }
    }
    if (droppedFilters > 0) {
      notes.add(DefinitionNote.droppedFilters(droppedFilters));
    }

    final vs = query.facet('vs');
    final def = ExploreDefinition(
      period: period,
      facility: choice.facilityId,
      comparison: switch (vs) {
        'ly' => ExploreComparison.lastYear,
        'none' => ExploreComparison.none,
        _ => ExploreComparison.previous,
      },
      measures: measures,
      dimensions: dimensions,
      grain:
          _parse(api.Grain.values, query.facet('g') ?? '') ?? api.Grain.month,
      filters: filters,
      top: int.tryParse(query.facet('top') ?? ''),
      showOthers: query.facet('others') != '0',
      vatIncluded: query.facet('vat') == '1',
      sort: ExploreSort.fromWire(query.facet('sort')),
      stock: StockOptionsChoice(
        velocityDays: int.tryParse(query.facet('velocity') ?? ''),
        deadDays: int.tryParse(query.facet('dead') ?? ''),
        slowCoverDays: int.tryParse(query.facet('slow') ?? ''),
        leadDays: int.tryParse(query.facet('lead') ?? ''),
        coverDays: int.tryParse(query.facet('cover') ?? ''),
      ),
      view:
          ExploreView.values
              .where(
                (v) => v.urlValue != null && v.urlValue == query.facet('show'),
              )
              .firstOrNull ??
          ExploreView.chartAndTable,
      needs: {
        for (final part in (query.facet('need') ?? '').split('|'))
          ...NeedChoice.values.where((n) => n.urlValue == part),
      },
    );
    return (def.normalized(catalog), notes);
  }

  /// URL keys per research R3, in a fixed order; defaults are left out. The
  /// hidden measures are never written.
  ListQuery toQuery() {
    final base = DashboardChoice(
      period: period,
      facilityId: facility,
    ).toQuery();
    return base
        .withFacet('vs', switch (comparison) {
          ExploreComparison.previous => null,
          ExploreComparison.lastYear => 'ly',
          ExploreComparison.none => 'none',
        })
        .withFacetValues('m', [for (final m in measures) wireOf(m)])
        .withFacetValues('d', [for (final d in dimensions) wireOf(d)])
        .withFacet(
          'g',
          hasDate && grain != api.Grain.month ? wireOf(grain) : null,
        )
        .withFacetValues('f', [
          for (final f in filters) '${wireOf(f.dimension)}:${f.value}',
        ])
        .withFacet('top', top?.toString())
        .withFacet('others', showOthers ? null : '0')
        .withFacet('vat', vatIncluded ? '1' : null)
        .withFacet('sort', sort?.wire)
        .withFacet('velocity', stock.velocityDays?.toString())
        .withFacet('dead', stock.deadDays?.toString())
        .withFacet('slow', stock.slowCoverDays?.toString())
        .withFacet('lead', stock.leadDays?.toString())
        .withFacet('cover', stock.coverDays?.toString())
        .withFacet('show', view.urlValue)
        .withFacet(
          'need',
          needs.isEmpty
              ? null
              : [
                  for (final n in NeedChoice.values)
                    if (needs.contains(n)) n.urlValue,
                ].join('|'),
        );
  }

  /// The remembered form: the URL keys, each with its list of values.
  Map<String, Object?> toJson() => toQuery().facets;

  /// The keys and values written before addresses were in English (#526),
  /// still read from a remembered definition.
  static const _formerKeys = {
    'otros': 'others',
    'vel': 'velocity',
    'vista': 'show',
  };
  static const _formerValues = {
    'period': kFormerPeriodValues,
    'vista': {'tabla': 'table', 'calor': 'heatmap'},
  };

  /// Total, like [fromQuery]; unreadable input gives the default definition.
  /// A remembered definition is restored silently, but for the filters it
  /// lost: without them it covers more than the user left there (#536).
  static (ExploreDefinition, List<DefinitionNote>) fromJson(
    Object? json,
    ExploreCatalog? catalog,
    DateTime today,
  ) {
    if (json is! Map) return (const ExploreDefinition(), const []);
    final facets = <String, List<String>>{
      for (final e in json.entries)
        if (e.key is String && e.value is List)
          _formerKeys[e.key] ?? e.key as String: [
            for (final v in e.value as List)
              if (v is String) _formerValues[e.key]?[v] ?? v,
          ],
    };
    final (definition, notes) = fromQuery(
      ListQuery(facets: facets),
      catalog,
      today,
    );
    return (definition, [...notes.whereType<DroppedFilters>()]);
  }

  /// A saved report's request read back (spec 092): measures, dimensions,
  /// grain, filters, comparison, VAT, sort, top, stock options and facility,
  /// with the request's dates as a custom period. The screen-only settings
  /// ([kExploreScreenKeys]) are not in the request and take their defaults;
  /// a saved view keeps them beside it. The hidden cost-coverage measure is whatever the request held.
  static ExploreDefinition fromRequest(api.AnalyticsQueryRequest r) {
    final stock = r.stockOptions;
    return ExploreDefinition(
      period: CustomPeriod(r.start.toDateTime(), r.end.toDateTime()),
      facility: r.facility,
      comparison: switch (r.comparison) {
        null ||
        api.AnalyticsQueryRequestComparisonEnum.none => ExploreComparison.none,
        api.AnalyticsQueryRequestComparisonEnum.samePeriodLastYear =>
          ExploreComparison.lastYear,
        _ => ExploreComparison.previous,
      },
      measures: r.measures.toList(),
      dimensions: r.dimensions?.toList() ?? const [],
      grain: r.grain ?? api.Grain.month,
      filters: [
        for (final f in r.filters ?? const <api.AnalyticsFilter>[])
          for (final v in f.values)
            ExploreFilter(dimension: f.dimension, value: v),
      ],
      top: r.top,
      vatIncluded: r.vat == api.VatTreatment.included,
      sort: ExploreSort.fromWire(r.sort),
      stock: stock == null
          ? const StockOptionsChoice()
          : StockOptionsChoice(
              velocityDays: stock.velocityDays,
              deadDays: stock.deadDays,
              slowCoverDays: stock.slowCoverDays,
              leadDays: stock.leadDays,
              coverDays: stock.coverDays,
            ),
    ).normalized();
  }

  /// The server request; null for a scoped user with no facility, where
  /// there is nothing to scope it to (as Tablero, research R6). A wide user's
  /// request carries the chosen facility, a scoped user's always their own.
  /// [catalog] decides whether `cost_coverage` is added ([hiddenMeasures]).
  api.AnalyticsQueryRequest? toRequest(
    DateTime today,
    AccountsScope scope, {
    ExploreCatalog? catalog,
  }) {
    final int? facilityId = switch (scope) {
      WideAccountsScope() => facility,
      ScopedAccountsScope(:final facilityId) => facilityId,
      NoFacilityScope() => null,
    };
    if (scope is NoFacilityScope) return null;
    final (start, end) = DashboardChoice(period: period).resolve(today);
    final hidden = hiddenMeasures(catalog);
    return api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace([...measures, ...hidden])
        ..dimensions.replace(dimensions)
        ..grain = hasDate ? grain : null
        ..start = start.toDate()
        ..end = end.toDate()
        // The dates without activity too (mbe-api#402). Only when the date is
        // the one dimension: with another, every combination would get every
        // date (a month by day and product: 4,168 rows become 57,030).
        ..fillDates =
            dimensions.length == 1 && dimensions.single == api.DimensionKey.date
        ..facility = facilityId
        // One filter per dimension holding all its values: separate
        // single-value filters on one dimension would narrow the rows
        // instead of matching any of the values.
        ..filters.replace([
          for (final d in {for (final f in filters) f.dimension})
            api.AnalyticsFilter(
              (x) => x
                ..dimension = d
                ..values.replace([
                  for (final f in filters)
                    if (f.dimension == d) f.value,
                ]),
            ),
        ])
        ..comparison = switch (comparison) {
          ExploreComparison.previous =>
            api.AnalyticsQueryRequestComparisonEnum.previousPeriod,
          ExploreComparison.lastYear =>
            api.AnalyticsQueryRequestComparisonEnum.samePeriodLastYear,
          ExploreComparison.none => null,
        }
        ..vat = vatIncluded
            ? api.VatTreatment.included
            : api.VatTreatment.excluded
        ..sort = sort?.wire
        ..top = top
        ..stockOptions = stock.isEmpty
            ? null
            : (api.StockOptionsBuilder()
                ..velocityDays = stock.velocityDays
                ..deadDays = stock.deadDays
                ..slowCoverDays = stock.slowCoverDays
                ..leadDays = stock.leadDays
                ..coverDays = stock.coverDays),
    );
  }
}

/// A custom period outside the history, after [today] or too long, pulled
/// back inside; the flag says whether anything changed. Presets never change.
(PeriodChoice, bool) _clamp(PeriodChoice period, DateTime today) {
  if (period is! CustomPeriod) return (period, false);
  var start = period.start;
  var end = period.end;
  if (end.isAfter(today)) end = today;
  if (start.isAfter(today)) start = today;
  if (start.isBefore(kExploreHistoryStart)) start = kExploreHistoryStart;
  if (end.isBefore(start)) end = start;
  if (end.difference(start).inDays >= kMaxPeriodDays) {
    start = DateTime(end.year, end.month, end.day - (kMaxPeriodDays - 1));
  }
  final changed = start != period.start || end != period.end;
  return (changed ? CustomPeriod(start, end) : period, changed);
}

T? _parse<T extends EnumClass>(Iterable<T> values, String wire) =>
    values.where((e) => wireOf(e) == wire).firstOrNull;

List<T> _parseAll<T extends EnumClass>(Iterable<T> values, List<String> wires) {
  final out = <T>[];
  for (final w in wires) {
    final v = _parse(values, w);
    if (v != null && !out.contains(v)) out.add(v);
  }
  return out;
}
