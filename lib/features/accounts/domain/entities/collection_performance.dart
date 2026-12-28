import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection_performance.freezed.dart';

/// The period Cuentas por cobrar measures collection over: the value of the
/// `collection` URL key (spec 088 data-model.md). Every variant gives a range
/// the server accepts: from a 1st to a month-end or to today. [today] is
/// always passed in, never read from the clock.
@freezed
sealed class CollectionPeriod with _$CollectionPeriod {
  const CollectionPeriod._();

  /// The default: the previous calendar month. Left out of the URL.
  const factory CollectionPeriod.lastMonth() = LastMonthPeriod;

  /// One of the last 12 complete months (URL `AAAA-MM`).
  const factory CollectionPeriod.month(int year, int month) = MonthPeriod;

  /// The 1st of this month to [today] (URL `this-month`).
  const factory CollectionPeriod.thisMonth() = ThisMonthPeriod;

  /// The [months] complete months before this one: 3, 6 or 12 (URL `3m`,
  /// `6m`, `12m`).
  const factory CollectionPeriod.lastMonths(int months) = LastMonthsPeriod;

  /// The months [lastMonths] offers.
  static const lastMonthsChoices = [3, 6, 12];

  /// Total. Anything unknown, a month outside the last 12 complete months
  /// (given [today]) or a count other than 3, 6 or 12 gives [lastMonth].
  factory CollectionPeriod.fromUrl(String? value, DateTime today) {
    const fallback = CollectionPeriod.lastMonth();
    if (value == null) return fallback;
    if (value == 'this-month') return const CollectionPeriod.thisMonth();
    final months = RegExp(r'^(\d+)m$').firstMatch(value);
    if (months != null) {
      final n = int.parse(months[1]!);
      return lastMonthsChoices.contains(n)
          ? CollectionPeriod.lastMonths(n)
          : fallback;
    }
    final month = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
    if (month != null) {
      final y = int.parse(month[1]!);
      final m = int.parse(month[2]!);
      return _isRecentMonth(y, m, today)
          ? CollectionPeriod.month(y, m)
          : fallback;
    }
    return fallback;
  }

  /// The `collection` value; null for [lastMonth], which leaves the key out.
  String? toUrl() => switch (this) {
    LastMonthPeriod() => null,
    MonthPeriod(:final year, :final month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}',
    ThisMonthPeriod() => 'this-month',
    LastMonthsPeriod(:final months) => '${months}m',
  };

  /// The first and last day measured, as dates without a time.
  ({DateTime start, DateTime end}) range(DateTime today) {
    // Dart's DateTime(y, m + 1, 0) is the last day of month m, and it rolls
    // months outside 1..12 into the neighbouring year.
    DateTime lastDay(int y, int m) => DateTime(y, m + 1, 0);
    final prevEnd = lastDay(today.year, today.month - 1);
    return switch (this) {
      LastMonthPeriod() => (
        start: DateTime(today.year, today.month - 1, 1),
        end: prevEnd,
      ),
      MonthPeriod(:final year, :final month) => (
        start: DateTime(year, month, 1),
        end: lastDay(year, month),
      ),
      ThisMonthPeriod() => (
        start: DateTime(today.year, today.month, 1),
        end: DateTime(today.year, today.month, today.day),
      ),
      LastMonthsPeriod(:final months) => (
        start: DateTime(today.year, today.month - months, 1),
        end: prevEnd,
      ),
    };
  }

  /// The last 12 complete months, most recent first, for the picker.
  static List<CollectionPeriod> recentMonths(DateTime today) => [
    for (var i = 1; i <= 12; i++)
      () {
        final d = DateTime(today.year, today.month - i, 1);
        return CollectionPeriod.month(d.year, d.month);
      }(),
  ];

  static bool _isRecentMonth(int year, int month, DateTime today) {
    if (month < 1 || month > 12) return false;
    final ago = (today.year * 12 + today.month) - (year * 12 + month);
    return ago >= 1 && ago <= 12;
  }
}

/// What the collection provider is keyed on: the period, the branch, the
/// agent and the customer. Paging, sorting and "Solo vencidos" are not part of it, so they do
/// not ask again.
@freezed
abstract class CollectionKey with _$CollectionKey {
  const factory CollectionKey({
    @Default(CollectionPeriod.lastMonth()) CollectionPeriod collectionPeriod,
    int? facilityId,
    int? salesAgentId,
    int? customerId,
  }) = _CollectionKey;
}

/// One period's collection figures, mapped from one analytics query
/// (spec 088 data-model.md). Every figure is the server's decimal string and
/// is never derived on the client; null means the server has no value (DSO
/// without credit sales), shown as "—". Changes are against the previous
/// period: days for [dsoChange], a ratio difference for [ceiChange].
@freezed
abstract class CollectionPerformance with _$CollectionPerformance {
  const factory CollectionPerformance({
    required String? dso,
    required String? dsoChange,
    required String? cei,
    required String? ceiChange,
    required String? dueInPeriod,
    required String? dueCollected,
    required String? creditSales,

    /// The range the server used.
    required DateTime start,
    required DateTime end,

    /// Receivable month-ends never recorded: figures read there are null (#556).
    @Default(<DateTime>[]) List<DateTime> missingMonthEnds,
  }) = _CollectionPerformance;
}
