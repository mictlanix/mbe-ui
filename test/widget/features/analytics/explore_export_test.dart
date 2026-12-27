import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/analytics/fake_analytics_repository.dart';
import 'analytics_harness.dart';

/// Explorar's Exportar (spec 086 T029, FR-022, research R15).
void main() {
  late AnalyticsHarness harness;
  late FakeFileSaver saver;

  setUp(() {
    harness = AnalyticsHarness();
    saver = FakeFileSaver();
  });

  const salesBySalesperson =
      '$analyticsExplorePath?m=net_sales&d=salesperson&show=table';

  Future<void> pump(
    WidgetTester tester, {
    String location = salesBySalesperson,
    bool settle = true,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: AnalyticsHarness.admin(),
    surface: const Size(1280, 2400),
    settle: settle,
    extraOverrides: [fileSaverProvider.overrideWithValue(saver)],
    routes: [
      GoRoute(
        path: analyticsExplorePath,
        builder: (_, state) =>
            Scaffold(body: ExploreScreen(query: ListQuery.fromUri(state.uri))),
      ),
    ],
  );

  /// A result of [count] rows, copies of the fixture's first.
  ExploreResult rows(int count) {
    final base = exploreResultFixture(comparison: false, others: false);
    return ExploreResult(
      asOf: base.asOf,
      rows: List.filled(count, base.rows.first),
      totals: base.totals,
    );
  }

  VoidCallback? exportPressed(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(key('explore_export')).onPressed;

  VoidCallback? confirmPressed(WidgetTester tester) =>
      tester.widget<FilledButton>(key('analytics_export_confirm')).onPressed;

  Future<void> openExport(WidgetTester tester) async {
    await tester.tap(key('explore_export'));
    await tester.pumpAndSettle();
  }

  testWidgets('the dialog offers the three formats and the result\'s scope', (
    tester,
  ) async {
    await pump(tester);
    expect(exportPressed(tester), isNotNull);
    await openExport(tester);

    expect(find.text('Exportar «Explorar»'), findsOne);
    for (final f in ExportFormat.values) {
      expect(key('analytics_export_format_${f.name}'), findsOne);
    }
    final count = harness.repository.queryResult.rows.length;
    final summary = find.descendant(
      of: key('analytics_export_choose'),
      matching: find.textContaining('$count renglones · '),
    );
    expect(summary, findsOne);
    final text = tester.widget<Text>(summary).data!;
    expect(text, contains('Todas las sucursales'));
    expect(text, contains('Sin IVA'));
    expect(text, contains('Calculado'));
  });

  testWidgets('the scope names the filters (#562)', (tester) async {
    await pump(tester, location: '$salesBySalesperson&f=brand:Fortaleza');
    await openExport(tester);

    expect(
      find.descendant(
        of: key('analytics_export_choose'),
        matching: find.textContaining('Todas las sucursales · Fortaleza · '),
      ),
      findsOne,
    );
  });

  testWidgets('disabled while the result loads', (tester) async {
    final answer = Completer<ExploreResult>();
    harness.repository.queryHandler = (_) => answer.future;
    await pump(tester, settle: false);
    await tester.pump();
    await tester.pump();

    expect(exportPressed(tester), isNull);

    answer.complete(harness.repository.queryResult);
    await tester.pumpAndSettle();
    expect(exportPressed(tester), isNotNull);
  });

  testWidgets('disabled when the query fails', (tester) async {
    harness.repository.queryHandler = (_) async => throw Exception('down');
    await pump(tester);

    expect(key('explore_error'), findsOne);
    expect(exportPressed(tester), isNull);
  });

  testWidgets('PDF is disabled above 2,000 rows', (tester) async {
    harness.repository.queryResult = rows(2001);
    await pump(tester);
    await openExport(tester);
    await tester.tap(key('analytics_export_format_pdf'));
    await tester.pumpAndSettle();

    expect(key('analytics_export_pdf_limit'), findsOne);
    expect(confirmPressed(tester), isNull);
  });

  testWidgets('PDF is allowed at 2,000 rows', (tester) async {
    harness.repository.queryResult = rows(2000);
    await pump(tester);
    await openExport(tester);
    await tester.tap(key('analytics_export_format_pdf'));
    await tester.pumpAndSettle();

    expect(key('analytics_export_pdf_limit'), findsNothing);
    expect(confirmPressed(tester), isNotNull);
  });

  testWidgets('a small export saves at once, and the request carries the '
      'definition', (tester) async {
    await pump(tester);
    await openExport(tester);
    await tester.tap(key('analytics_export_format_csv'));
    await tester.pumpAndSettle();
    harness.repository.exportResult = exportJobFixture(
      format: ExportFormat.csv,
    );
    await tester.tap(key('analytics_export_confirm'));
    await tester.pumpAndSettle();

    final call = harness.repository.createExportCalls.single;
    expect(call.format, ExportFormat.csv);
    final source = call.source as QueryExportSource;
    expect(source.request, harness.repository.queryCalls.last);
    expect(source.request.measures, [api.MeasureKey.netSales]);
    expect(source.request.dimensions, [api.DimensionKey.salesperson]);
    final body = source.toRequest(ExportFormat.csv);
    expect(body.query, source.request);
    expect(body.detail, isNull);
    expect(saver.saved.single.filename, 'explorar-2026-12-16.csv');
    expect(find.text('Archivo guardado.'), findsOne);
  });

  testWidgets('a large export runs in the background and notifies when '
      'ready', (tester) async {
    // The preparing state's progress bar never settles: move the clock by
    // hand.
    Future<void> step() => tester.pump(const Duration(milliseconds: 500));
    await pump(tester);
    harness.repository.createExportHandler = (_, _) async =>
        exportJobFixture(status: ExportJobStatus.running);
    var ready = false;
    harness.repository.statusHandler = (_) async => exportJobFixture(
      status: ready ? ExportJobStatus.ready : ExportJobStatus.running,
    ).copyWith(title: '', filename: '');
    await openExport(tester);
    await tester.tap(key('analytics_export_confirm'));
    await step();

    expect(key('analytics_export_preparing'), findsOne);
    expect(
      find.text('Puedes cerrar esta ventana; te avisaremos cuando esté listo.'),
      findsOne,
    );

    // Closed, the job keeps running in the tracker, which notifies when it
    // is ready (the notice itself is export_tracker_test's).
    await tester.tap(key('analytics_export_close'));
    await step();
    await step();
    expect(key('analytics_export_preparing'), findsNothing);
    ready = true;
    await tester.pump(const Duration(seconds: 2));
    await step();

    expect(harness.repository.statusCalls, isNotEmpty);
    final job = harness.container.read(exportTrackerProvider)[42]!;
    expect(job.status, ExportJobStatus.ready);
    expect(job.title, 'Explorar');
  });
}
