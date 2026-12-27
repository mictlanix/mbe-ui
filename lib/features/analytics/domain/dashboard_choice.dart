import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';

part 'dashboard_choice.freezed.dart';

/// The most days a period may span, exclusive: the server's `MAX_DAYS`
/// (5 x 365 + 1), refused before any request (FR-007).
const kMaxPeriodDays = 5 * 365 + 1;

/// Today's date for resolving presets. The device's wall clock is business
/// time (spec 043); tests override it.
final analyticsTodayProvider = Provider<DateTime>(
  (ref) => DateUtils.dateOnly(DateTime.now()),
);

/// The period chips. [urlValue] is the `period` query value.
enum PeriodPreset {
  today('today'),
  thisWeek('this-week'),
  thisMonth('this-month'),
  lastMonth('last-month'),
  thisYear('this-year');

  const PeriodPreset(this.urlValue);

  final String urlValue;
}

/// The preset values written before addresses were in English (#526). Only
/// remembered choices are read through it, so an update keeps them; an
/// address with an old value falls back to the default period.
const kFormerPeriodValues = {
  'hoy': 'today',
  'semana': 'this-week',
  'este-mes': 'this-month',
  'mes-pasado': 'last-month',
  'año': 'this-year',
};

/// Why a custom period is refused (FR-007).
enum PeriodProblem { endBeforeStart, tooLong }

/// What the second period is: the one just before, or the same dates a year
/// earlier (URL `vs=ly`).
enum DashboardComparison { previousPeriod, samePeriodLastYear }

/// A preset, or a custom range of calendar dates.
sealed class PeriodChoice {
  const PeriodChoice();
}

class PresetPeriod extends PeriodChoice {
  const PresetPeriod(this.preset);

  final PeriodPreset preset;

  @override
  bool operator ==(Object other) =>
      other is PresetPeriod && other.preset == preset;

  @override
  int get hashCode => preset.hashCode;
}

class CustomPeriod extends PeriodChoice {
  const CustomPeriod(this.start, this.end);

  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is CustomPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

const _defaultPeriod = PresetPeriod(PeriodPreset.thisMonth);
final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Strict `YYYY-MM-DD` (also the URL and file-name form); null for anything else, including 2026-02-31.
DateTime? parseIsoDate(Object? value) {
  if (value is! String || !_isoDate.hasMatch(value)) return null;
  final d = DateTime.tryParse(value);
  if (d == null || formatIsoDate(d) != value) return null;
  return DateTime(d.year, d.month, d.day);
}

String formatIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// What Tablero shows: the period, the comparison and the branch
/// (research R5). The URL is the source of truth on the screen; the last
/// choice is remembered per user as JSON.
@freezed
abstract class DashboardChoice with _$DashboardChoice {
  const DashboardChoice._();

  const factory DashboardChoice({
    @Default(_defaultPeriod) PeriodChoice period,
    @Default(DashboardComparison.previousPeriod) DashboardComparison comparison,

    /// Null means every facility the user may see; ignored for scoped users.
    int? facilityId,
  }) = _DashboardChoice;

  /// The dates this choice covers, against [today] (the caller passes
  /// `analyticsTodayProvider`'s date). Weeks start on Monday.
  (DateTime start, DateTime end) resolve(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return switch (period) {
      CustomPeriod(:final start, :final end) => (start, end),
      PresetPeriod(:final preset) => switch (preset) {
        PeriodPreset.today => (day, day),
        PeriodPreset.thisWeek => (
          DateTime(day.year, day.month, day.day - (day.weekday - 1)),
          day,
        ),
        PeriodPreset.thisMonth => (DateTime(day.year, day.month, 1), day),
        PeriodPreset.lastMonth => (
          DateTime(day.year, day.month - 1, 1),
          DateTime(day.year, day.month, 0),
        ),
        PeriodPreset.thisYear => (DateTime(day.year, 1, 1), day),
      },
    };
  }

  /// Null when the choice may be requested. Presets are always valid.
  PeriodProblem? validate() {
    final p = period;
    if (p is! CustomPeriod) return null;
    if (p.end.isBefore(p.start)) return PeriodProblem.endBeforeStart;
    final days = DateTime.utc(
      p.end.year,
      p.end.month,
      p.end.day,
    ).difference(DateTime.utc(p.start.year, p.start.month, p.start.day)).inDays;
    return days >= kMaxPeriodDays ? PeriodProblem.tooLong : null;
  }

  /// Total: unparseable values fall back to the defaults, a custom period
  /// with a missing or invalid date drops to the default period.
  factory DashboardChoice.fromQuery(ListQuery query) => _decode(
    period: query.facet('period'),
    from: query.facet('from'),
    to: query.facet('to'),
    vs: query.facet('vs'),
    facility: query.facet('facility'),
  );

  /// URL keys `period`, `from`, `to`, `vs`, `facility`; defaults omitted.
  ListQuery toQuery() {
    final p = period;
    return const ListQuery()
        .withFacet('period', switch (p) {
          PresetPeriod(:final preset) when preset != PeriodPreset.thisMonth =>
            preset.urlValue,
          PresetPeriod() => null,
          CustomPeriod() => 'custom',
        })
        .withFacet('from', p is CustomPeriod ? formatIsoDate(p.start) : null)
        .withFacet('to', p is CustomPeriod ? formatIsoDate(p.end) : null)
        .withFacet(
          'vs',
          comparison == DashboardComparison.samePeriodLastYear ? 'ly' : null,
        )
        .withFacet('facility', facilityId?.toString());
  }

  Map<String, Object?> toJson() {
    final p = period;
    return {
      'period': switch (p) {
        PresetPeriod(:final preset) => preset.urlValue,
        CustomPeriod() => 'custom',
      },
      if (p is CustomPeriod) 'from': formatIsoDate(p.start),
      if (p is CustomPeriod) 'to': formatIsoDate(p.end),
      'vs': comparison == DashboardComparison.samePeriodLastYear ? 'ly' : null,
      'facility': facilityId,
    };
  }

  /// Total, like [DashboardChoice.fromQuery]: unreadable input gives the
  /// default.
  factory DashboardChoice.fromJson(Object? json) {
    if (json is! Map) return const DashboardChoice();
    final facility = json['facility'];
    return _decode(
      period: kFormerPeriodValues[json['period']] ?? json['period'] as Object?,
      from: json['from'],
      to: json['to'],
      vs: json['vs'],
      facility: facility is int ? facility.toString() : null,
    );
  }

  /// The provider key for the resolved choice.
  DashboardRequest toRequest(DateTime today) {
    final (start, end) = resolve(today);
    return DashboardRequest(
      start: start,
      end: end,
      comparison: comparison,
      facilityId: facilityId,
    );
  }
}

DashboardChoice _decode({
  required Object? period,
  required Object? from,
  required Object? to,
  required Object? vs,
  required Object? facility,
}) {
  PeriodChoice choice = _defaultPeriod;
  if (period == 'custom') {
    final start = parseIsoDate(from);
    final end = parseIsoDate(to);
    if (start != null && end != null) choice = CustomPeriod(start, end);
  } else {
    for (final preset in PeriodPreset.values) {
      if (preset.urlValue == period) choice = PresetPeriod(preset);
    }
  }
  return DashboardChoice(
    period: choice,
    comparison: vs == 'ly'
        ? DashboardComparison.samePeriodLastYear
        : DashboardComparison.previousPeriod,
    facilityId: facility is String ? int.tryParse(facility) : null,
  );
}

/// A resolved choice: the key of a family's dashboard provider.
@freezed
abstract class DashboardRequest with _$DashboardRequest {
  const factory DashboardRequest({
    required DateTime start,
    required DateTime end,
    required DashboardComparison comparison,
    int? facilityId,
  }) = _DashboardRequest;
}
