import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/commission_detail_link.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

/// The request's filters as `dimension: values`.
Map<String, List<String>> _filters(DetailQuery q) => {
  for (final f in q.toRequest().filters!)
    wireOf(f.dimension): f.values.toList(),
};

/// Spec 090 T019, T031: the commission lines behind a figure, and their export.
void main() {
  final start = DateTime(2026, 8, 1);
  final end = DateTime(2026, 8, 31);

  group('commissionLinesDetailQuery', () {
    test('the month, nothing else', () {
      final q = commissionLinesDetailQuery(start: start, end: end);
      final r = q.toRequest();

      expect(r.kind, api.DetailKind.commissionLines);
      expect(r.start.toDateTime(), start);
      expect(r.end.toDateTime(), end);
      expect(r.facility, isNull);
      expect(r.flag, isNull);
      expect(r.filters, anyOf(isNull, isEmpty));
    });

    test('the chosen agent is the salesperson filter', () {
      final q = commissionLinesDetailQuery(start: start, end: end, agentId: 17);
      expect(_filters(q), {
        'salesperson': ['17'],
      });
    });

    test('a row\'s drill joins the agent; "" stays for no label', () {
      final q = commissionLinesDetailQuery(
        start: start,
        end: end,
        agentId: 17,
        filters: [(dimension: api.DimensionKey.label, value: '')],
      );
      expect(_filters(q), {
        'salesperson': ['17'],
        'label': [''],
      });
    });

    test('a row\'s own salesperson filter does not repeat the agent', () {
      final q = commissionLinesDetailQuery(
        start: start,
        end: end,
        agentId: 17,
        filters: [(dimension: api.DimensionKey.salesperson, value: '17')],
      );
      expect(_filters(q), {
        'salesperson': ['17'],
      });
    });

    test('a participation row is its own filter', () {
      final q = commissionLinesDetailQuery(
        start: start,
        end: end,
        filters: [
          (dimension: api.DimensionKey.commissionParticipation, value: '1'),
        ],
      );
      expect(_filters(q), {
        'commission_participation': ['1'],
      });
    });
  });

  group('commissionLinesDetailLocation', () {
    test('is the query under the drill-down path and round-trips', () {
      final location = commissionLinesDetailLocation(
        start: start,
        end: end,
        agentId: 17,
        filters: [(dimension: api.DimensionKey.label, value: '3')],
      );

      expect(
        location,
        '/analytics/detail?kind=commission_lines&from=2026-08-01'
        '&to=2026-08-31&f=salesperson%3A17&f=label%3A3',
      );
      final back = DetailQuery.fromUri(Uri.parse(location))!;
      expect(
        back,
        commissionLinesDetailQuery(
          start: start,
          end: end,
          agentId: 17,
          filters: [(dimension: api.DimensionKey.label, value: '3')],
        ),
      );
    });
  });

  group('commissionLinesExportSource', () {
    test('exports the first page of the same lines', () {
      final source = commissionLinesExportSource(
        start: start,
        end: end,
        agentId: 17,
      );
      final request = source.toRequest(ExportFormat.csv);

      expect(request.format, api.ExportFormat.csv);
      expect(request.detail!.kind, api.DetailKind.commissionLines);
      expect(request.detail!.skip, 0);
      expect(request.detail!.filters!.single.values.toList(), ['17']);
    });
  });
}
