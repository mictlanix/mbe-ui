import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/csv_download.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/downloads_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/analytics/fake_analytics_repository.dart';
import 'analytics_harness.dart';

/// Spec 089 US5 (T028): Descargas CSV.

/// 113, CustomerPayments (8) and ReceivedPayments (33): `qa089downloads`,
/// which can take only the payments file.
const _downloadsPayments = {
  SystemObject.downloadCSVFiles: 2,
  SystemObject.customerPayments: 2,
  SystemObject.receivedPayments: 2,
};

const _tall = Size(1280, 2000);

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

/// A job as the tracker holds it, expiring far in the future or the past so
/// the status does not depend on the real clock.
ExportJob _job(
  int id, {
  ExportJobStatus status = ExportJobStatus.ready,
  bool expired = false,
  String filename = 'pagos_2026-11-01_2026-11-30.csv',
}) =>
    exportJobFixture(status: status, id: id, format: ExportFormat.csv).copyWith(
      title: 'Pagos',
      filename: filename,
      expiryTime: status == ExportJobStatus.ready
          ? (expired ? DateTime.utc(2000) : DateTime.utc(2099))
          : null,
    );

void main() {
  late AnalyticsHarness harness;
  late FakeFileSaver saver;

  setUp(() {
    harness = AnalyticsHarness();
    saver = FakeFileSaver();
  });

  ExportTracker tracker() =>
      harness.container.read(exportTrackerProvider.notifier);

  Future<GoRouter> pump(
    WidgetTester tester, {
    User? who,
    String location = analyticsDownloadsPath,
    Size surface = _tall,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    extraOverrides: [fileSaverProvider.overrideWithValue(saver)],
    routes: [
      GoRoute(
        path: analyticsDownloadsPath,
        builder: (_, state) => Scaffold(
          body: DownloadsScreen(query: ListQuery.fromUri(state.uri)),
        ),
      ),
    ],
  );

  /// Scrolls [k] into view and taps it.
  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.pumpAndSettle();
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  group('the cards (FR-008)', () {
    testWidgets('an administrator sees the five files and the note', (
      tester,
    ) async {
      await pump(tester);

      for (final f in CsvFile.values) {
        expect(key('downloads_card_${f.name}'), findsOne);
        expect(key('downloads_button_${f.name}'), findsOne);
      }
      expect(find.text('Ventas'), findsWidgets);
      expect(find.text('Descargar CSV'), findsNWidgets(5));
      expect(find.text('Facturas'), findsWidgets);
      expect(find.text('Comisiones'), findsWidgets);
      expect(find.textContaining('Partidas de comisión del periodo'), findsOne);
      expect(find.textContaining('Hasta 10,000 filas'), findsOne);
      expect(key('downloads_no_files'), findsNothing);
    });

    testWidgets('the cards of a row have one height and the page one leading '
        'edge (#620)', (tester) async {
      await pump(tester);

      final cards = [
        for (final f in CsvFile.values)
          tester.getRect(
            find
                .descendant(
                  of: key('downloads_card_${f.name}'),
                  matching: find.byType(Material),
                )
                .first,
          ),
      ];
      final firstRow = cards.where((r) => r.top == cards.first.top);
      expect(firstRow.length, greaterThan(1));
      expect(firstRow.map((r) => r.height).toSet(), hasLength(1));
      expect(
        tester.getRect(key('downloads_recent_empty')).left,
        cards.first.left,
      );
    });

    testWidgets('qa089downloads (113, 8, 33) sees Pagos only', (tester) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(rights: _downloadsPayments),
      );

      expect(key('downloads_card_pagos'), findsOne);
      expect(key('downloads_card_ventas'), findsNothing);
      expect(key('downloads_card_compras'), findsNothing);
    });

    testWidgets('113 with 23 sees Facturas only, and without 23 it is '
        'absent', (tester) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(
          rights: const {
            SystemObject.downloadCSVFiles: 2,
            SystemObject.fiscalDocuments: 2,
          },
        ),
      );
      expect(key('downloads_card_facturas'), findsOne);
      expect(key('downloads_card_comisiones'), findsNothing);
      expect(key('downloads_card_pagos'), findsNothing);
    });

    testWidgets('113 with 48 but not 23 has no Facturas card', (tester) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(
          rights: const {
            SystemObject.downloadCSVFiles: 2,
            SystemObject.fiscalDocumentsReport: 2,
          },
        ),
      );
      expect(key('downloads_card_facturas'), findsNothing);
    });

    testWidgets('113 with 112 sees Comisiones only', (tester) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(
          rights: const {
            SystemObject.downloadCSVFiles: 2,
            SystemObject.commissionsBySalesPerson: 2,
          },
        ),
      );

      expect(key('downloads_card_comisiones'), findsOne);
      expect(key('downloads_card_pagos'), findsNothing);
      expect(key('downloads_card_ventas'), findsNothing);
    });

    testWidgets('113 without any file right sees the message and no card', (
      tester,
    ) async {
      await pump(
        tester,
        who: AnalyticsHarness.user(
          rights: const {SystemObject.downloadCSVFiles: 2},
        ),
      );

      expect(key('downloads_no_files'), findsOne);
      expect(find.text('No tienes acceso a ningún archivo.'), findsOne);
      expect(find.byType(Card), findsNothing);
      expect(find.textContaining('Hasta 10,000 filas'), findsNothing);
    });
  });

  group('downloading (R7)', () {
    testWidgets('a small file is saved at once, with the range and branch '
        'sent and the SnackBar shown', (tester) async {
      await pump(tester);
      harness.repository.exportResult = _job(7);

      await tap(tester, 'downloads_button_pagos');

      final call = harness.repository.createExportCalls.single;
      expect(call.format, ExportFormat.csv);
      final q = (call.source as DetailExportSource).query;
      expect(q.kind, api.DetailKind.payments);
      expect(q.flag, isNull);
      expect(q.start, DateTime(2026, 11, 1));
      expect(q.end, DateTime(2026, 11, 30));
      expect(q.facilityId, isNull);
      expect(harness.repository.downloadCalls, [7]);
      expect(saver.saved.single.filename, 'pagos_2026-11-01_2026-11-30.csv');
      expect(find.text('Archivo guardado.'), findsOne);
    });

    testWidgets('Facturas sends the documents of every status', (tester) async {
      await pump(tester);
      harness.repository.exportResult = _job(8);

      await tap(tester, 'downloads_button_facturas');

      final q =
          (harness.repository.createExportCalls.single.source
                  as DetailExportSource)
              .query;
      expect(q.kind, api.DetailKind.invoices);
      expect(q.filters.map((f) => f.value), [
        'stamped',
        'cancelled',
        'pending',
      ]);
      expect(saver.saved.single.filename, 'facturas_2026-11-01_2026-11-30.csv');
    });

    testWidgets('a large file shows the preparing message and a Preparando '
        'row', (tester) async {
      await pump(tester);
      harness.repository.exportResult = _job(
        8,
        status: ExportJobStatus.pending,
      );
      // The poll never answers: no timer is left behind.
      harness.repository.statusHandler = (_) => Completer<ExportJob>().future;

      await tap(tester, 'downloads_button_ventas');

      expect(
        find.text('Se está preparando; aparecerá en Exportaciones recientes.'),
        findsOne,
      );
      expect(saver.saved, isEmpty);
      expect(key('downloads_recent_table'), findsOne);
      expect(find.text('ventas_2026-11-01_2026-11-30.csv'), findsOne);
      expect(find.text('Preparando'), findsOne);
      expect(key('downloads_recent_empty'), findsNothing);

      // Leave no poll timer behind.
      harness.container.invalidate(exportTrackerProvider);
      await tester.pump();
    });

    testWidgets('a refusal shows the localized message, never the server\'s '
        'text', (tester) async {
      await pump(tester);
      harness.repository.createExportHandler = (_, _) async =>
          throw _refusal('auth.forbidden');

      await tap(tester, 'downloads_button_pagos');

      expect(find.textContaining('No tienes permiso'), findsOne);
      expect(find.textContaining('English detail'), findsNothing);
      expect(saver.saved, isEmpty);
      // The button is usable again.
      expect(
        tester.widget<FilledButton>(key('downloads_button_pagos')).onPressed,
        isNotNull,
      );
    });
  });

  group('Exportaciones recientes (FR-012)', () {
    testWidgets('empty: says so', (tester) async {
      await pump(tester);

      expect(key('downloads_recent_empty'), findsOne);
      expect(find.text('Aún no hay exportaciones en esta sesión.'), findsOne);
      expect(
        find.text(
          'Se conservan 24 horas, solo para ti. Se muestran las de esta '
          'sesión.',
        ),
        findsOne,
      );
    });

    testWidgets('Listo downloads through the saver', (tester) async {
      await pump(tester);
      tracker().start(_job(21));
      await tester.pumpAndSettle();

      expect(find.text('Listo'), findsOne);
      await tap(tester, 'downloads_recent_download_21');

      expect(harness.repository.downloadCalls, [21]);
      expect(saver.saved.single.filename, 'pagos_2026-11-01_2026-11-30.csv');
      expect(find.text('Archivo guardado.'), findsOne);
    });

    testWidgets('Vencido and Falló have a status and Repetir; the rest '
        'none', (tester) async {
      await pump(tester);
      final source = CsvFile.pagos.source(
        DownloadsRange(
          start: DateTime(2026, 11, 1),
          end: DateTime(2026, 11, 30),
        ),
      );
      tracker()
        ..start(_job(31, expired: true), source: source)
        ..start(_job(32, status: ExportJobStatus.failed), source: source)
        ..start(_job(33));
      await tester.pumpAndSettle();

      expect(find.text('Vencido'), findsOne);
      expect(find.text('Falló'), findsOne);
      expect(key('downloads_recent_repeat_31'), findsOne);
      expect(key('downloads_recent_repeat_32'), findsOne);
      expect(key('downloads_recent_repeat_33'), findsNothing);
      expect(key('downloads_recent_download_31'), findsNothing);
      expect(key('downloads_recent_download_33'), findsOne);
    });

    testWidgets('newest first', (tester) async {
      await pump(tester);
      tracker()
        ..start(_job(41, filename: 'a_2026-11-01_2026-11-30.csv'))
        ..start(_job(42, filename: 'b_2026-11-01_2026-11-30.csv'));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('b_2026-11-01_2026-11-30.csv')).dy,
        lessThan(
          tester.getTopLeft(find.text('a_2026-11-01_2026-11-30.csv')).dy,
        ),
      );
    });

    testWidgets('Repetir starts the same source again', (tester) async {
      await pump(tester);
      final source = CsvFile.pagos.source(
        DownloadsRange(
          start: DateTime(2026, 10, 1),
          end: DateTime(2026, 10, 31),
          facilityId: 51,
        ),
      );
      tracker().start(
        _job(51, expired: true, filename: 'pagos_2026-10-01_2026-10-31.csv'),
        source: source,
      );
      await tester.pumpAndSettle();
      harness.repository.exportResult = _job(
        52,
        filename: 'pagos_2026-10-01_2026-10-31.csv',
      );

      await tap(tester, 'downloads_recent_repeat_51');

      final call = harness.repository.createExportCalls.single;
      expect(call.source, source);
      expect(call.format, ExportFormat.csv);
      expect(harness.repository.downloadCalls, [52]);
      expect(find.text('Archivo guardado.'), findsOne);
    });
  });

  group('range and branch (FR-009)', () {
    testWidgets('the default is the last complete month, for every branch', (
      tester,
    ) async {
      await pump(tester);

      expect(key('downloads_period'), findsOne);
      expect(key('downloads_facility'), findsOne);
      expect(key('downloads_facility_fixed'), findsNothing);
      expect(find.text('Todas las sucursales'), findsWidgets);
    });

    testWidgets('the address\'s range and branch are the files\'; Todas '
        'clears the branch and keeps the range in the address', (tester) async {
      final router = await pump(
        tester,
        location:
            '$analyticsDownloadsPath?from=2026-10-05&to=2026-10-20&facility=51',
      );

      await tap(tester, 'downloads_button_ventas');
      final q =
          (harness.repository.createExportCalls.single.source
                  as DetailExportSource)
              .query;
      expect(q.start, DateTime(2026, 10, 5));
      expect(q.end, DateTime(2026, 10, 20));
      expect(q.facilityId, 51);

      await tap(tester, 'downloads_facility_all');
      final uri = router.routeInformationProvider.value.uri;
      expect(uri.path, analyticsDownloadsPath);
      expect(uri.queryParameters['from'], '2026-10-05');
      expect(uri.queryParameters['to'], '2026-10-20');
      expect(uri.queryParameters.containsKey('facility'), isFalse);
      expect(key('downloads_facility_all'), findsNothing);
    });

    testWidgets('Back returns to the screen\'s previous range', (tester) async {
      final router = await pump(
        tester,
        location:
            '$analyticsDownloadsPath?from=2026-10-05&to=2026-10-20&facility=51',
      );
      router.push('$analyticsDownloadsPath?from=2026-09-01&to=2026-09-30');
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.queryParameters['from'],
        '2026-10-05',
      );
      expect(key('downloads_facility_all'), findsOne);
    });

    testWidgets('a user without 101 has their own branch, fixed and not '
        'in the address', (tester) async {
      final router = await pump(
        tester,
        who: AnalyticsHarness.user(rights: _downloadsPayments, facilityId: 51),
        // A branch in the address is ignored.
        location: '$analyticsDownloadsPath?facility=99',
      );

      expect(key('downloads_facility_fixed'), findsOne);
      expect(key('downloads_facility'), findsNothing);
      expect(key('downloads_facility_all'), findsNothing);

      harness.repository.exportResult = _job(61);
      await tap(tester, 'downloads_button_pagos');
      final q =
          (harness.repository.createExportCalls.single.source
                  as DetailExportSource)
              .query;
      expect(q.facilityId, 51);
      expect(
        router.routeInformationProvider.value.uri.queryParameters,
        contains('facility'),
        reason: 'the address was not rewritten by a download',
      );
    });
  });
}
