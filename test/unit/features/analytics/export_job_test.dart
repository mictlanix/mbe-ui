import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

import 'analytics_fixtures.dart';

String _name(String title, [ExportFormat f = ExportFormat.xlsx]) =>
    exportFileName(
      title: title,
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 16),
      format: f,
    );

void main() {
  group('exportFileName', () {
    test('slug, dates and extension', () {
      expect(
        _name('Pedidos a crédito vencidos'),
        'pedidos-a-credito-vencidos_2026-12-01_2026-12-16.xlsx',
      );
    });

    test('extensions follow the format', () {
      expect(
        _name('Ventas', ExportFormat.pdf),
        'ventas_2026-12-01_2026-12-16.pdf',
      );
      expect(
        _name('Ventas', ExportFormat.csv),
        'ventas_2026-12-01_2026-12-16.csv',
      );
    });

    test('accents, punctuation and edges', () {
      expect(_name('  ¡Año / Niño: Ñandú! '), startsWith('ano-nino-nandu_'));
      expect(_name('Crédito (>30 días)'), startsWith('credito-30-dias_'));
    });

    test('single digit months and days are padded', () {
      expect(
        exportFileName(
          title: 'x',
          start: DateTime(2026, 1, 2),
          end: DateTime(2026, 3, 4),
          format: ExportFormat.csv,
        ),
        'x_2026-01-02_2026-03-04.csv',
      );
    });
  });

  group('ExportSource', () {
    api.AnalyticsQueryRequest request({int top = 5}) =>
        api.AnalyticsQueryRequest(
          (b) => b
            ..measures.add(api.MeasureKey.netSales)
            ..dimensions.add(api.DimensionKey.salesperson)
            ..start = api.Date(2026, 12, 1)
            ..end = api.Date(2026, 12, 16)
            ..top = top,
        );
    api.AnalyticsKardexRequest kardexRequest() => api.AnalyticsKardexRequest(
      (b) => b
        ..product = 7
        ..warehouse = 3
        ..start = api.Date(2026, 12, 1)
        ..end = api.Date(2026, 12, 16),
    );
    api.AnalyticsCustomerRequest customerRequest() =>
        api.AnalyticsCustomerRequest(
          (b) => b
            ..customer = 42
            ..start = api.Date(2026, 12, 1)
            ..end = api.Date(2026, 12, 16),
        );
    final today = DateTime(2026, 12, 17);

    test('a drill-down source is the first page, by value', () {
      final a = DetailExportSource(detailQueryFixture(pageIndex: 2));
      final b = DetailExportSource(detailQueryFixture());
      expect(a.query.pageIndex, 0);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(DetailExportSource(detailQueryFixture(alertKey: 'other'))),
      );
    });

    test('a query source is equal by request', () {
      expect(QueryExportSource(request()), QueryExportSource(request()));
      expect(
        QueryExportSource(request()).hashCode,
        QueryExportSource(request()).hashCode,
      );
      expect(
        QueryExportSource(request()),
        isNot(QueryExportSource(request(top: 6))),
      );
      expect(
        QueryExportSource(request()),
        isNot(DetailExportSource(detailQueryFixture())),
      );
    });

    test('toRequest fills detail for a drill-down', () {
      final source = DetailExportSource(detailQueryFixture());
      final body = source.toRequest(ExportFormat.pdf);
      expect(body.format, api.ExportFormat.pdf);
      expect(body.detail, detailQueryFixture().toRequest());
      expect(body.query, isNull);
    });

    test('toRequest fills query for an Explorar result', () {
      final body = QueryExportSource(request()).toRequest(ExportFormat.csv);
      expect(body.format, api.ExportFormat.csv);
      expect(body.query, request());
      expect(body.detail, isNull);
    });

    test('toRequest fills kardex for a kardex export', () {
      final source = KardexExportSource(kardexRequest(), productCode: 'A-100');
      final body = source.toRequest(ExportFormat.xlsx);
      expect(body.format, api.ExportFormat.xlsx);
      expect(body.kardex, kardexRequest());
      expect(body.query, isNull);
      expect(body.detail, isNull);
    });

    test('a kardex source is equal by request and code', () {
      expect(
        KardexExportSource(kardexRequest(), productCode: 'A-100'),
        KardexExportSource(kardexRequest(), productCode: 'A-100'),
      );
      expect(
        KardexExportSource(kardexRequest(), productCode: 'A-100').hashCode,
        KardexExportSource(kardexRequest(), productCode: 'A-100').hashCode,
      );
      expect(
        KardexExportSource(kardexRequest(), productCode: 'A-100'),
        isNot(KardexExportSource(kardexRequest(), productCode: 'B-1')),
      );
      expect(
        KardexExportSource(kardexRequest(), productCode: 'A-100'),
        isNot(QueryExportSource(request())),
      );
    });

    test('a kardex file is named by the code and the range', () {
      expect(
        KardexExportSource(
          kardexRequest(),
          productCode: 'Tornillo/Ñ 1',
        ).fileName(title: 'Kardex', format: ExportFormat.pdf, today: today),
        'kardex-tornillo-n-1-2026-12-01-2026-12-16.pdf',
      );
    });

    test('toRequest fills customer for a Cliente 360 export', () {
      final source = CustomerExportSource(
        customerRequest(),
        noun: 'Cliente',
        customerCode: 'C-1',
      );
      final body = source.toRequest(ExportFormat.pdf);
      expect(body.format, api.ExportFormat.pdf);
      expect(body.customer, customerRequest());
      expect(body.kardex, isNull);
      expect(body.query, isNull);
      expect(body.detail, isNull);
    });

    test('a customer source is equal by request and code', () {
      expect(
        CustomerExportSource(
          customerRequest(),
          noun: 'Cliente',
          customerCode: 'C-1',
        ),
        CustomerExportSource(
          customerRequest(),
          noun: 'Cliente',
          customerCode: 'C-1',
        ),
      );
      expect(
        CustomerExportSource(
          customerRequest(),
          noun: 'Cliente',
          customerCode: 'C-1',
        ),
        isNot(
          CustomerExportSource(
            customerRequest(),
            noun: 'Cliente',
            customerCode: 'C-2',
          ),
        ),
      );
      expect(
        CustomerExportSource(customerRequest(), noun: 'Cliente'),
        isNot(QueryExportSource(request())),
      );
    });

    test('a customer file is named by the code or the id, and the range', () {
      expect(
        CustomerExportSource(
          customerRequest(),
          noun: 'Cliente',
          customerCode: 'Peña/Ñ 1',
        ).fileName(title: 'x', format: ExportFormat.xlsx, today: today),
        'cliente-pena-n-1-2026-12-01-2026-12-16.xlsx',
      );
      expect(
        CustomerExportSource(
          customerRequest(),
          noun: 'Customer',
        ).fileName(title: 'x', format: ExportFormat.csv, today: today),
        'customer-42-2026-12-01-2026-12-16.csv',
      );
    });

    test('file names', () {
      expect(
        DetailExportSource(
          detailQueryFixture().copyWith(flag: null),
        ).fileName(title: 'Pedidos', format: ExportFormat.xlsx, today: today),
        'pedidos_2026-12-01_2026-12-16.xlsx',
      );
      // "As of" lists carry their one date (#517): overdue ignores the
      // period, receivables are a balance at its end.
      expect(
        DetailExportSource(detailQueryFixture()).fileName(
          title: 'Pedidos a crédito vencidos',
          format: ExportFormat.xlsx,
          today: today,
        ),
        'pedidos-a-credito-vencidos_2026-12-17.xlsx',
      );
      expect(
        DetailExportSource(
          detailQueryFixture().copyWith(kind: api.DetailKind.receivables),
        ).fileName(title: 'Cartera', format: ExportFormat.xlsx, today: today),
        'cartera_2026-12-16.xlsx',
      );
      expect(
        QueryExportSource(
          request(),
        ).fileName(title: 'Explorar', format: ExportFormat.xlsx, today: today),
        'explorar-2026-12-17.xlsx',
      );
      expect(
        queryExportFileName(
          title: 'Explore',
          today: DateTime(2027, 1, 2),
          format: ExportFormat.pdf,
        ),
        'explore-2027-01-02.pdf',
      );
    });
  });

  test('ExportJob.copyWith keeps identity fields', () {
    const job = ExportJob(
      id: 1,
      format: ExportFormat.pdf,
      status: ExportJobStatus.pending,
      title: 't',
      filename: 'f.pdf',
    );
    final done = job.copyWith(
      status: ExportJobStatus.ready,
      rowCount: 5,
      downloaded: true,
    );
    expect(done.id, 1);
    expect(done.title, 't');
    expect(done.status, ExportJobStatus.ready);
    expect(done.rowCount, 5);
    expect(done.downloaded, isTrue);
    expect(job.downloaded, isFalse);
  });

  group('figures', () {
    FamilyDashboard fam({
      List<KpiFigure> kpis = const [],
      List<SeriesFigure> series = const [],
      List<AlertFigure> alerts = const [],
    }) => FamilyDashboard(
      family: AnalyticsFamily.payables,
      asOf: DateTime(2026),
      start: DateTime(2026),
      end: DateTime(2026),
      comparisonStart: DateTime(2025),
      comparisonEnd: DateTime(2025),
      kpis: kpis,
      series: series,
      alerts: alerts,
    );

    test('hasSection and isEmpty', () {
      expect(fam().hasSection, isFalse);
      expect(fam().isEmpty, isTrue);
      final alert = fam(
        alerts: const [AlertFigure(key: 'payables_overdue', count: 2)],
      );
      expect(alert.hasSection, isFalse);
      expect(alert.isEmpty, isFalse);
      expect(fam(kpis: const [KpiFigure(key: 'k')]).hasSection, isTrue);
      expect(
        fam(
          series: const [
            SeriesFigure(key: 's', chart: ChartKind.line, data: SeriesData()),
          ],
        ).hasSection,
        isTrue,
      );
    });

    test('wire parsing never throws', () {
      expect(ChartKind.fromWire('donut'), ChartKind.donut);
      expect(ChartKind.fromWire('sankey'), ChartKind.unknown);
      expect(ChartKind.fromWire(null), ChartKind.unknown);
      expect(MeasureUnit.fromWire('ratio'), MeasureUnit.ratio);
      expect(MeasureUnit.fromWire('furlongs'), MeasureUnit.unknown);
    });
  });

  group('exportDisplayStatus (spec 089 data-model)', () {
    final now = DateTime.utc(2026, 12, 18, 12);

    test('pending and running are preparing', () {
      for (final status in [ExportJobStatus.pending, ExportJobStatus.running]) {
        expect(
          exportDisplayStatus(exportJobFixture(status: status), now),
          ExportDisplayStatus.preparing,
          reason: '$status',
        );
      }
    });

    test('ready before its expiry is ready', () {
      final job = exportJobFixture().copyWith(
        expiryTime: now.add(const Duration(minutes: 1)),
      );
      expect(exportDisplayStatus(job, now), ExportDisplayStatus.ready);
    });

    test('ready at or past its expiry is expired', () {
      final job = exportJobFixture();
      expect(
        exportDisplayStatus(job.copyWith(expiryTime: now), now),
        ExportDisplayStatus.expired,
      );
      expect(
        exportDisplayStatus(
          job.copyWith(expiryTime: now.subtract(const Duration(hours: 1))),
          now,
        ),
        ExportDisplayStatus.expired,
      );
    });

    test('failed is failed, even past an expiry', () {
      expect(
        exportDisplayStatus(
          exportJobFixture(status: ExportJobStatus.failed),
          now,
        ),
        ExportDisplayStatus.failed,
      );
    });
  });
}
