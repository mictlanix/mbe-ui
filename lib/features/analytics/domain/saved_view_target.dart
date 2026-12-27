import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

/// The bridge between a screen and a saved view (spec 092, data-model.md).
///
/// Saving: a target holds the kind, the request without dates (research R3)
/// and the screen's period as a view's. A wide user's definition keeps the
/// chosen facility; a branch-scoped user's leaves it out, so the server
/// scopes the view to whoever runs it. Each factory returns null when there
/// is nothing to save (a scoped user with no facility).
///
/// Opening: [openUri] builds the screen's own address from the server's run.
sealed class SavedViewTarget {
  const SavedViewTarget({
    required this.kind,
    required this.definition,
    required this.period,
    this.presentation,
  });

  final SavedViewKind kind;
  final Map<String, Object?> definition;
  final ViewPeriod period;

  /// The screen-only settings to keep with the view; null without any.
  final Map<String, Object?>? presentation;

  /// The address a saved [view] opens on, from its [run] (research R5). A
  /// detail view opens on its first page, a report with its [presentation].
  static Uri openUri(SavedView view, ViewRun run, DateTime today) {
    switch (view.kind) {
      case SavedViewKind.report:
        final query = run.query;
        if (query == null) throw const AppError.server();
        var address = ExploreDefinition.fromRequest(query).toQuery();
        for (final key in kExploreScreenKeys) {
          if (view.presentation?[key] case final String value) {
            address = address.withFacet(key, value);
          }
        }
        return address.toUri(analyticsExplorePath);
      case SavedViewKind.dashboard:
        final (start, end) = _dates(run);
        return DashboardChoice(
          period: CustomPeriod(start, end),
          comparison: run.comparison ?? DashboardComparison.previousPeriod,
          facilityId: run.facility,
        ).toQuery().toUri(analyticsPath);
      case SavedViewKind.detail:
        final (start, end) = _dates(run);
        return _detailQuery(
          view.definition,
          start,
          end,
        ).toUri(analyticsDetailPath);
      case SavedViewKind.customer:
        final (start, end) = _dates(run);
        final id = view.definition['customer'];
        if (id is! int) throw const AppError.server();
        final facility = view.definition['facility'];
        // In December this year is also the default range, the last 12
        // months: say which one the view keeps (#564).
        final fallback = Customer360Query.defaultRange(today);
        final year =
            view.period.key == ViewPeriodKey.thisYear &&
            start == fallback.start &&
            end == fallback.end;
        return Uri.parse(
          customer360Path(
            id,
            query: Customer360Query(
              customerId: id,
              start: start,
              end: end,
              period: year ? RangePeriod.year : null,
              facilityId: facility is int ? facility : null,
            ).toQuery(today),
          ),
        );
    }
  }
}

(DateTime, DateTime) _dates(ViewRun run) {
  final start = run.start, end = run.end;
  if (start == null || end == null) throw const AppError.server();
  return (start, end);
}

/// An Explorar report.
final class ReportTarget extends SavedViewTarget {
  const ReportTarget._({
    required super.definition,
    required super.period,
    super.presentation,
  }) : super(kind: SavedViewKind.report);

  /// The measures exactly as chosen: the hidden cost-coverage measure is not
  /// saved, so the stored definition reads back unchanged.
  static ReportTarget? from(
    ExploreDefinition definition, {
    required DateTime today,
    required AccountsScope scope,
  }) {
    final request = definition.toRequest(today, scope);
    if (request == null) return null;
    final address = definition.toQuery();
    final screen = {
      for (final key in kExploreScreenKeys) key: ?address.facet(key),
    };
    return ReportTarget._(
      presentation: screen.isEmpty ? null : screen,
      definition: _json(
        api.AnalyticsQueryRequest.serializer,
        request,
        drop: {'start', 'end', if (scope is! WideAccountsScope) 'facility'},
      ),
      period: ViewPeriod.fromScreen(definition.period),
    );
  }
}

/// The Tablero.
final class DashboardTarget extends SavedViewTarget {
  const DashboardTarget._({required super.definition, required super.period})
    : super(kind: SavedViewKind.dashboard);

  static DashboardTarget? from(
    DashboardChoice choice, {
    required AccountsScope scope,
  }) {
    if (scope is NoFacilityScope) return null;
    return DashboardTarget._(
      definition: {
        if (scope is WideAccountsScope && choice.facilityId != null)
          'facility': choice.facilityId,
        'comparison': switch (choice.comparison) {
          DashboardComparison.previousPeriod => 'previous_period',
          DashboardComparison.samePeriodLastYear => 'same_period_last_year',
        },
      },
      period: ViewPeriod.fromScreen(choice.period),
    );
  }
}

/// A drill-down.
final class DetailTarget extends SavedViewTarget {
  const DetailTarget._({required super.definition, required super.period})
    : super(kind: SavedViewKind.detail);

  /// The query's kind, facility, filters, flag, VAT, sort and search; its
  /// dates become the view's period, and its page and alert key are not kept.
  static DetailTarget? from(
    DetailQuery query, {
    required AccountsScope scope,
    required DateTime today,
  }) {
    if (scope is NoFacilityScope) return null;
    return DetailTarget._(
      definition: _json(
        api.AnalyticsDetailRequest.serializer,
        query.toRequest(),
        drop: {
          'start',
          'end',
          'skip',
          'limit',
          if (scope is! WideAccountsScope) 'facility',
        },
      ),
      period: ViewPeriod.fromRange(query.start, query.end, today),
    );
  }
}

/// Cliente 360.
final class CustomerTarget extends SavedViewTarget {
  const CustomerTarget._({required super.definition, required super.period})
    : super(kind: SavedViewKind.customer);

  static CustomerTarget? from(
    Customer360Query query, {
    required AccountsScope scope,
    required DateTime today,
  }) {
    if (scope is NoFacilityScope) return null;
    return CustomerTarget._(
      definition: {
        'customer': query.customerId,
        if (scope is WideAccountsScope && query.facilityId != null)
          'facility': query.facilityId,
      },
      // The default range is "Últimos 12 meses", which a view can only keep
      // as dates; in December it is also this year's (#564).
      period:
          query.period == null &&
              (start: query.start, end: query.end) ==
                  Customer360Query.defaultRange(today)
          ? ViewPeriod.fromScreen(CustomPeriod(query.start, query.end))
          : ViewPeriod.fromRange(query.start, query.end, today),
    );
  }
}

Map<String, Object?> _json<T>(
  dynamic serializer,
  T value, {
  required Set<String> drop,
}) {
  final raw = appSerializers.serializeWith(serializer, value);
  if (raw is! Map) throw StateError('A request serializes to an object');
  return {
    for (final e in raw.entries)
      if (!drop.contains(e.key)) e.key as String: e.value as Object?,
  };
}

DetailQuery _detailQuery(
  Map<String, Object?> definition,
  DateTime start,
  DateTime end,
) {
  final request = appSerializers
      .deserializeWith(api.AnalyticsDetailRequest.serializer, {
        ...definition,
        'start': formatIsoDate(start),
        'end': formatIsoDate(end),
        'skip': 0,
        'limit': kDetailPageSize,
      });
  if (request == null) throw const AppError.server();
  return DetailQuery(
    kind: request.kind,
    flag: request.flag,
    start: start,
    end: end,
    facilityId: request.facility,
    vat: request.vat ?? api.VatTreatment.excluded,
    filters: [
      for (final f in request.filters ?? const <api.AnalyticsFilter>[])
        for (final v in f.values) (dimension: f.dimension, value: v),
    ],
    sort: DetailSort.fromWire(request.sort) ?? DetailSort.dateDesc,
    search: request.search ?? '',
  );
}
