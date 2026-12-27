import 'package:mbe_api_client/mbe_api_client.dart' as api;

/// The receivable month-ends an `analytics.history_missing` warning names
/// (mbe-api#414): never recorded, so the figures read at them are null and the
/// lists empty, which is not zero. Empty without the warning.
List<DateTime> missingMonthEnds(Iterable<api.WarningPart>? warnings) => [
  for (final w in warnings ?? const <api.WarningPart>[])
    if (w.code == api.ErrorCode.analyticsPeriodHistoryMissing)
      if (w.params['month_ends']?.value case final List<Object?> days)
        for (final day in days) ?DateTime.tryParse('$day'),
];
