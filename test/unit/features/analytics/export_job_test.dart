import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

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
}
