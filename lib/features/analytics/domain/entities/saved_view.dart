import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

part 'saved_view.freezed.dart';

/// What a saved view stores (spec 092, data-model.md). The wire value is the
/// server's `ViewKind`; a report is the server's `query`.
enum SavedViewKind {
  report('query'),
  dashboard('dashboard'),
  detail('detail'),
  customer('customer');

  const SavedViewKind(this.wire);

  final String wire;

  /// Throws [ArgumentError] on a value the server never sends.
  static SavedViewKind fromWire(String wire) => values.firstWhere(
    (k) => k.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'unknown view kind'),
  );
}

/// The twelve period keys the server accepts (research R4).
enum ViewPeriodKey {
  today('today'),
  yesterday('yesterday'),
  thisWeek('this_week'),
  thisMonth('this_month'),
  thisQuarter('this_quarter'),
  thisYear('this_year'),
  lastWeek('last_week'),
  lastMonth('last_month'),
  lastQuarter('last_quarter'),
  lastYear('last_year'),
  lastNDays('last_n_days'),
  fixed('fixed');

  const ViewPeriodKey(this.wire);

  final String wire;

  static ViewPeriodKey fromWire(String wire) => values.firstWhere(
    (k) => k.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'unknown period key'),
  );
}

/// The most days "Últimos N días" accepts.
const kMaxViewPeriodDays = 3650;

/// Why a [ViewPeriod] cannot be sent.
enum ViewPeriodProblem { daysOutOfRange, rangeMissing, endBeforeStart }

/// A relative period, or a fixed range.
@freezed
abstract class ViewPeriod with _$ViewPeriod {
  const ViewPeriod._();

  const factory ViewPeriod({
    required ViewPeriodKey key,

    /// `lastNDays` only.
    int? days,

    /// `fixed` only.
    DateTime? start,
    DateTime? end,
  }) = _ViewPeriod;

  /// The screen's period as a view's: a preset maps to its key (research R4),
  /// a custom range keeps its exact dates.
  factory ViewPeriod.fromScreen(PeriodChoice choice) => switch (choice) {
    PresetPeriod(:final preset) => ViewPeriod(
      key: switch (preset) {
        PeriodPreset.today => ViewPeriodKey.today,
        PeriodPreset.thisWeek => ViewPeriodKey.thisWeek,
        PeriodPreset.thisMonth => ViewPeriodKey.thisMonth,
        PeriodPreset.lastMonth => ViewPeriodKey.lastMonth,
        PeriodPreset.thisYear => ViewPeriodKey.thisYear,
      },
    ),
    CustomPeriod(:final start, :final end) => ViewPeriod(
      key: ViewPeriodKey.fixed,
      start: start,
      end: end,
    ),
  };

  /// A range from a drill-down or Cliente 360, which carry dates only: when
  /// the dates are exactly what a screen preset covers on [today], the view
  /// keeps the relative key (research R4); anything else keeps its dates.
  factory ViewPeriod.fromRange(DateTime start, DateTime end, DateTime today) {
    for (final preset in PeriodPreset.values) {
      final (s, e) = DashboardChoice(
        period: PresetPeriod(preset),
      ).resolve(today);
      if (s == start && e == end) {
        return ViewPeriod.fromScreen(PresetPeriod(preset));
      }
    }
    return ViewPeriod.fromScreen(CustomPeriod(start, end));
  }

  /// Null when the period may be sent. The server answers a reversed range
  /// with an uncoded refusal, so this is checked first (research R1).
  ViewPeriodProblem? validate() {
    switch (key) {
      case ViewPeriodKey.lastNDays:
        final n = days;
        return n == null || n < 1 || n > kMaxViewPeriodDays
            ? ViewPeriodProblem.daysOutOfRange
            : null;
      case ViewPeriodKey.fixed:
        final s = start, e = end;
        if (s == null || e == null) return ViewPeriodProblem.rangeMissing;
        return e.isBefore(s) ? ViewPeriodProblem.endBeforeStart : null;
      default:
        return null;
    }
  }

  /// The dates this period covers on [today], weeks starting on Monday and
  /// "last N days" counting today. It matches what the server resolves
  /// (probed 2026-12-21).
  ///
  /// simplified: only the detail view needs it, because its `run` answer has
  /// no dates; remove it when mbe-api#400 point 1 ships.
  (DateTime start, DateTime end) resolveForDetail(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final monday = DateTime(day.year, day.month, day.day - (day.weekday - 1));
    final quarterStartMonth = ((day.month - 1) ~/ 3) * 3 + 1;
    return switch (key) {
      ViewPeriodKey.today => (day, day),
      ViewPeriodKey.yesterday => () {
        final y = DateTime(day.year, day.month, day.day - 1);
        return (y, y);
      }(),
      ViewPeriodKey.thisWeek => (monday, day),
      ViewPeriodKey.lastWeek => (
        DateTime(monday.year, monday.month, monday.day - 7),
        DateTime(monday.year, monday.month, monday.day - 1),
      ),
      ViewPeriodKey.thisMonth => (DateTime(day.year, day.month, 1), day),
      ViewPeriodKey.lastMonth => (
        DateTime(day.year, day.month - 1, 1),
        DateTime(day.year, day.month, 0),
      ),
      ViewPeriodKey.thisQuarter => (
        DateTime(day.year, quarterStartMonth, 1),
        day,
      ),
      ViewPeriodKey.lastQuarter => (
        DateTime(day.year, quarterStartMonth - 3, 1),
        DateTime(day.year, quarterStartMonth, 0),
      ),
      ViewPeriodKey.thisYear => (DateTime(day.year, 1, 1), day),
      ViewPeriodKey.lastYear => (
        DateTime(day.year - 1, 1, 1),
        DateTime(day.year - 1, 12, 31),
      ),
      ViewPeriodKey.lastNDays => (
        DateTime(day.year, day.month, day.day - ((days ?? 1) - 1)),
        day,
      ),
      ViewPeriodKey.fixed => (start ?? day, end ?? day),
    };
  }
}

/// A saved view: a screen's choices under a name, with a relative period.
@freezed
abstract class SavedView with _$SavedView {
  const SavedView._();

  const factory SavedView({
    required int id,
    required String name,
    required SavedViewKind kind,

    /// A user id.
    required String owner,

    /// The kind's request without dates, as plain JSON. Only
    /// `SavedViewTarget` reads it.
    required Map<String, Object?> definition,
    required ViewPeriod period,

    /// Shown to the owner only; empty for everyone else.
    @Default(<String>[]) List<String> sharedWith,
    required DateTime modifiedAt,
  }) = _SavedView;

  bool isMine(String userId) => owner == userId;
}

/// What the save and edit dialogs produce.
@freezed
abstract class SavedViewDraft with _$SavedViewDraft {
  const factory SavedViewDraft({
    required String name,
    required ViewPeriod period,

    /// Administrators only (FR-008); empty on create for everyone else.
    @Default(<String>[]) List<String> sharedWith,
  }) = _SavedViewDraft;
}
