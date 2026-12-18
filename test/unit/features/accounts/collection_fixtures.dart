import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';

/// A `POST /analytics/query` answer for the collection measures (spec 088):
/// [totals] by measure key, [change] against the previous period.
Map<String, Object?> collectionResponseJson({
  Map<String, String?>? totals,
  Map<String, String?>? change = const {'dso': '-2.0000', 'cei': '0.0310'},
}) => {
  'as_of': '2026-12-18T10:00:00Z',
  'definition': {
    'measures': [
      'dso',
      'cei',
      'due_in_period',
      'due_collected',
      'credit_sales',
    ],
    'start': '2026-11-01',
    'end': '2026-11-30',
  },
  'rows': <Object>[],
  'totals': {
    'keys': <Object>[],
    'values':
        totals ??
        {
          'dso': '41.2500',
          'cei': '0.8420',
          'due_in_period': '200000.00',
          'due_collected': '168400.00',
          'credit_sales': '310000.00',
        },
    'share': <String, String?>{},
    'change': ?change,
    'drill': <Object>[],
  },
  'overlapping': false,
};

/// A period with DSO and CEI.
CollectionPerformance aCollectionPerformance() => CollectionPerformance(
  dso: '41.2500',
  dsoChange: '-2.0000',
  cei: '0.8420',
  ceiChange: '0.0310',
  dueInPeriod: '200000.00',
  dueCollected: '168400.00',
  creditSales: '310000.00',
  start: DateTime(2026, 11, 1),
  end: DateTime(2026, 11, 30),
);

/// A period without credit sales: the server has no DSO.
CollectionPerformance aCollectionWithoutDso() => CollectionPerformance(
  dso: null,
  dsoChange: null,
  cei: '0.8420',
  ceiChange: '0.0310',
  dueInPeriod: '200000.00',
  dueCollected: '168400.00',
  creditSales: '0.00',
  start: DateTime(2026, 11, 1),
  end: DateTime(2026, 11, 30),
);
