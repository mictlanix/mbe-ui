import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/analytics/fake_analytics_repository.dart';
import 'analytics_harness.dart';

const _title = 'Pedidos a crédito vencidos';

AppError _refusal(String code, [Map<String, Object?> params = const {}]) =>
    AppError.server(
      statusCode: 400,
      message: 'English detail',
      problem: ApiProblem.fromBody({
        'detail': 'English detail',
        'code': code,
        'params': params,
      }),
    );

void main() {
  late AnalyticsHarness harness;
  late FakeFileSaver saver;

  setUp(() {
    harness = AnalyticsHarness();
    saver = FakeFileSaver();
  });

  /// A screen with an Open button that opens the dialog for a drill-down of
  /// [total] rows, on page 2 (the export covers the whole list).
  Future<void> pump(
    WidgetTester tester, {
    int total = 41,
    Size surface = AnalyticsHarness.desktop,
    ExportSource? source,
  }) => harness.pumpChild(
    tester,
    surface: surface,
    extraOverrides: [fileSaverProvider.overrideWithValue(saver)],
    Builder(
      builder: (context) => TextButton(
        key: const Key('open'),
        onPressed: () => showAnalyticsExportDialog(
          context,
          source:
              source ?? DetailExportSource(detailQueryFixture(pageIndex: 1)),
          title: _title,
          total: total,
          scope: 'Al 2026-12-16 · Todas las sucursales · Sin IVA',
        ),
        child: const Text('Abrir'),
      ),
    ),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(key('analytics_export_confirm'));
    await tester.pumpAndSettle();
  }

  VoidCallback? confirmPressed(WidgetTester tester) =>
      tester.widget<FilledButton>(key('analytics_export_confirm')).onPressed;

  testWidgets('choose: the formats, Excel first, and the list\'s scope', (
    tester,
  ) async {
    await pump(tester);
    await open(tester);

    expect(key('analytics_export_choose'), findsOne);
    expect(find.text('Exportar «$_title»'), findsOne);
    expect(
      find.text(
        '41 pedidos · Al 2026-12-16 · Todas las sucursales · '
        'Sin IVA',
      ),
      findsOne,
    );
    for (final f in ExportFormat.values) {
      expect(key('analytics_export_format_${f.name}'), findsOne);
    }
    expect(
      tester.widget<ChoiceChip>(key('analytics_export_format_xlsx')).selected,
      isTrue,
    );
    expect(key('analytics_export_pdf_limit'), findsNothing);
    expect(confirmPressed(tester), isNotNull);
  });

  testWidgets('a job ready at once downloads, says so and closes', (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    await tester.tap(key('analytics_export_format_csv'));
    await tester.pumpAndSettle();
    harness.repository.exportResult = exportJobFixture(
      format: ExportFormat.csv,
    );
    await confirm(tester);

    final call = harness.repository.createExportCalls.single;
    expect(call.format, ExportFormat.csv);
    expect((call.source as DetailExportSource).query.pageIndex, 0);
    expect(harness.repository.downloadCalls, [42]);
    expect(
      saver.saved.single.filename,
      'pedidos-a-credito-vencidos_2026-12-16.csv',
    );
    expect(find.text('Archivo guardado.'), findsOne);
    expect(key('analytics_export_choose'), findsNothing);
    expect(
      harness.container.read(exportTrackerProvider)[42]!.downloaded,
      isTrue,
    );

    // Reopening starts afresh.
    await open(tester);
    expect(key('analytics_export_choose'), findsOne);
  });

  testWidgets('a cancelled save keeps the dialog in its ready state', (
    tester,
  ) async {
    saver.answer = false;
    await pump(tester);
    await open(tester);
    await confirm(tester);

    expect(find.text('Archivo guardado.'), findsNothing);
    expect(key('analytics_export_ready'), findsOne);
    expect(find.text('Archivo listo · 41 renglones'), findsOne);
    expect(key('analytics_export_download'), findsOne);
  });

  group('the PDF limit', () {
    testWidgets('over 2,000 rows: the note, and Exportar disabled', (
      tester,
    ) async {
      await pump(tester, total: 2001);
      await open(tester);
      await tester.tap(key('analytics_export_format_pdf'));
      await tester.pumpAndSettle();

      expect(key('analytics_export_pdf_limit'), findsOne);
      expect(
        find.text(
          'Un PDF admite hasta 2,000 renglones; este listado tiene 2,001. '
          'Usa Excel o CSV.',
        ),
        findsOne,
      );
      expect(confirmPressed(tester), isNull);

      // Another format lifts it.
      await tester.tap(key('analytics_export_format_xlsx'));
      await tester.pumpAndSettle();
      expect(key('analytics_export_pdf_limit'), findsNothing);
      expect(confirmPressed(tester), isNotNull);
    });

    testWidgets('at 2,000 rows: no note, Exportar enabled', (tester) async {
      await pump(tester, total: 2000);
      await open(tester);
      await tester.tap(key('analytics_export_format_pdf'));
      await tester.pumpAndSettle();

      expect(key('analytics_export_pdf_limit'), findsNothing);
      expect(confirmPressed(tester), isNotNull);
    });
  });

  testWidgets('an Explorar result: rows, the PDF limit, the query and its '
      'file name', (tester) async {
    final request = api.AnalyticsQueryRequest(
      (b) => b
        ..measures.add(api.MeasureKey.netSales)
        ..start = api.Date(2026, 12, 1)
        ..end = api.Date(2026, 12, 16),
    );
    await pump(tester, total: 2001, source: QueryExportSource(request));
    await open(tester);

    expect(
      find.text(
        '2,001 renglones · Al 2026-12-16 · Todas las sucursales · Sin IVA',
      ),
      findsOne,
    );
    await tester.tap(key('analytics_export_format_pdf'));
    await tester.pumpAndSettle();
    expect(key('analytics_export_pdf_limit'), findsOne);
    expect(confirmPressed(tester), isNull);

    await tester.tap(key('analytics_export_format_csv'));
    await tester.pumpAndSettle();
    harness.repository.exportResult = exportJobFixture(
      format: ExportFormat.csv,
    );
    await confirm(tester);

    final call = harness.repository.createExportCalls.single;
    expect(call.source, QueryExportSource(request));
    expect(
      saver.saved.single.filename,
      'pedidos-a-credito-vencidos-2026-12-16.csv',
    );
  });

  testWidgets('a running job shows preparing, still after reopening, then '
      'ready without a notice', (tester) async {
    // The preparing state's progress bar never settles, and settling would
    // run the tracker's timers on: move the clock by hand.
    Future<void> step() => tester.pump(const Duration(milliseconds: 500));
    await pump(tester);
    harness.repository.exportResult = exportJobFixture(
      status: ExportJobStatus.running,
    );
    var ready = false;
    harness.repository.statusHandler = (_) async => exportJobFixture(
      status: ready ? ExportJobStatus.ready : ExportJobStatus.running,
    ).copyWith(title: '', filename: '');
    await open(tester);
    await tester.tap(key('analytics_export_confirm'));
    await step();

    expect(key('analytics_export_preparing'), findsOne);
    expect(find.text('Preparando archivo Excel (XLSX)…'), findsOne);
    expect(harness.repository.downloadCalls, isEmpty);

    await tester.tap(key('analytics_export_close'));
    await step();
    await step();
    expect(key('analytics_export_preparing'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(harness.repository.statusCalls, [42]);
    await tester.tap(key('open'));
    await step();
    expect(key('analytics_export_preparing'), findsOne);

    ready = true;
    await tester.pump(const Duration(seconds: 2));
    await step();
    expect(key('analytics_export_ready'), findsOne);
    expect(find.text('Archivo listo: «$_title»'), findsNothing);

    await tester.tap(key('analytics_export_download'));
    await tester.pumpAndSettle();
    expect(harness.repository.downloadCalls, [42]);
    expect(find.text('Archivo guardado.'), findsOne);
    expect(key('analytics_export_ready'), findsNothing);
  });

  testWidgets('a failed job shows failed; Exportar de nuevo starts over', (
    tester,
  ) async {
    await pump(tester);
    harness.repository.exportResult = exportJobFixture(
      status: ExportJobStatus.failed,
    );
    await open(tester);
    await confirm(tester);

    expect(key('analytics_export_failed'), findsOne);
    expect(find.text('No se pudo generar el archivo.'), findsOne);

    await tester.tap(key('analytics_export_again'));
    await tester.pumpAndSettle();
    expect(key('analytics_export_choose'), findsOne);
  });

  group('each refusal shows its localized text, never the server\'s', () {
    for (final (code, params, expected) in [
      // A bulk export a user may not take (spec story 4 scenario 5). No alert
      // drill-down in 085 is one, so this is that scenario's only coverage
      // until Explorar.
      ('auth.forbidden', <String, Object?>{}, 'No tienes permiso'),
      (
        'analytics.pdf_too_large',
        <String, Object?>{'rows': 3482, 'max_rows': 2000},
        'Un PDF admite hasta 2,000 renglones y este listado tiene 3,482',
      ),
      (
        'analytics.export_expired',
        <String, Object?>{'expiry_time': '2026-12-15T10:42:00'},
        'El archivo expiró el 2026-12-15',
      ),
      (
        'analytics.export_not_ready',
        <String, Object?>{'status': 'running'},
        'El archivo aún no está listo.',
      ),
      (
        'analytics.export_source_invalid',
        <String, Object?>{},
        'No se pudo preparar la exportación.',
      ),
    ]) {
      testWidgets(code, (tester) async {
        await pump(tester);
        harness.repository.createExportHandler = (_, _) async =>
            throw _refusal(code, params);
        await open(tester);
        await confirm(tester);

        expect(key('analytics_export_failed'), findsOne);
        expect(find.textContaining(expected), findsOne);
        expect(find.textContaining('English detail'), findsNothing);
        expect(key('analytics_export_again'), findsOne);
      });
    }

    testWidgets('a download refused as expired', (tester) async {
      saver.answer = true;
      await pump(tester);
      harness.repository.downloadHandler = (_) async => throw _refusal(
        'analytics.export_expired',
        {'expiry_time': '2026-12-15T10:42:00'},
      );
      await open(tester);
      await confirm(tester);

      expect(find.textContaining('El archivo expiró el 2026-12-15'), findsOne);
      expect(saver.saved, isEmpty);
    });

    testWidgets('an uncoded failure shows the generic text', (tester) async {
      await pump(tester);
      harness.repository.createExportHandler = (_, _) async =>
          throw const AppError.network('socket closed');
      await open(tester);
      await confirm(tester);

      expect(find.text('No se pudo generar el archivo.'), findsOne);
      expect(find.textContaining('socket'), findsNothing);
    });
  });
}
