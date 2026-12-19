import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/notifications/app_messenger.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import 'analytics_fixtures.dart';
import 'fake_analytics_repository.dart';

class _Session extends Notifier<String?> {
  @override
  String? build() => 'token-a';

  void set(String? token) => state = token;
}

final _session = NotifierProvider<_Session, String?>(_Session.new);

/// The tracker runs on `Timer`s, so every test runs in `testWidgets`'s fake
/// clock (the `fakeAsync` zone flutter_test provides) and moves it with
/// `pump(Duration)`.
void main() {
  late FakeAnalyticsRepository repository;
  late FakeFileSaver saver;
  late ProviderContainer container;

  final pendingJob = exportJobFixture(status: ExportJobStatus.pending);
  final running = exportJobFixture(status: ExportJobStatus.running);
  final ready = exportJobFixture();
  final failed = exportJobFixture(status: ExportJobStatus.failed);

  ExportTracker tracker() => container.read(exportTrackerProvider.notifier);
  Map<int, ExportJob> jobs() => container.read(exportTrackerProvider);

  Future<void> pumpApp(WidgetTester tester) async {
    repository = FakeAnalyticsRepository();
    saver = FakeFileSaver();
    container = ProviderContainer(
      overrides: [
        sessionKeyProvider.overrideWith((ref) => ref.watch(_session)),
        analyticsRepositoryProvider.overrideWithValue(repository),
        fileSaverProvider.overrideWithValue(saver),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          scaffoldMessengerKey: container.read(appMessengerKeyProvider),
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('otra pantalla')),
        ),
      ),
    );
  }

  /// Moves the clock [seconds] one second at a time, so each poll's call
  /// completes before the next timer is due.
  Future<void> advance(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  const readyNotice = 'Archivo listo: «Pedidos a crédito vencidos»';
  const failedNotice = 'No se pudo generar «Pedidos a crédito vencidos»';

  testWidgets('polls every 2 s for 20 s, then every 5 s', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => running;
    tracker().start(pendingJob);

    await advance(tester, 1);
    expect(repository.statusCalls, isEmpty);
    await advance(tester, 1);
    expect(repository.statusCalls, [42]);
    await advance(tester, 18);
    expect(repository.statusCalls, hasLength(10));
    await advance(tester, 4);
    expect(repository.statusCalls, hasLength(10));
    await advance(tester, 1);
    expect(repository.statusCalls, hasLength(11));
    await advance(tester, 5);
    expect(repository.statusCalls, hasLength(12));
    expect(jobs()[42]!.status, ExportJobStatus.running);
    // Its timer is still due: dispose before the test's pending-timer check.
    container.dispose();
  });

  testWidgets('a job ready at start is not polled', (tester) async {
    await pumpApp(tester);
    tracker().start(ready);

    await advance(tester, 30);
    expect(repository.statusCalls, isEmpty);
    expect(find.text(readyNotice), findsNothing);
  });

  testWidgets('stops at ready, keeps the title and file name, and shows the '
      'ready notice whose action downloads', (tester) async {
    await pumpApp(tester);
    var calls = 0;
    // The status call carries no title or file name.
    repository.statusHandler = (_) async =>
        (++calls < 3 ? running : ready).copyWith(title: '', filename: '');
    tracker().start(pendingJob);

    await advance(tester, 6);
    expect(repository.statusCalls, hasLength(3));
    expect(jobs()[42]!.status, ExportJobStatus.ready);
    expect(jobs()[42]!.title, 'Pedidos a crédito vencidos');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(readyNotice), findsOne);

    await tester.tap(find.byKey(const Key('analytics_export_notice_download')));
    await tester.pump();
    expect(repository.downloadCalls, [42]);
    expect(
      saver.saved.single.filename,
      'pedidos-a-credito-vencidos_2026-12-01_2026-12-16.xlsx',
    );
    expect(jobs()[42]!.downloaded, isTrue);

    // Nothing polls or repeats the notice afterwards.
    await tester.pumpAndSettle();
    await advance(tester, 60);
    expect(repository.statusCalls, hasLength(3));
    expect(find.text(readyNotice), findsNothing);
  });

  testWidgets('the ready notice stays 10 s', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => ready;
    tracker().start(pendingJob);
    await advance(tester, 3);
    expect(find.text(readyNotice), findsOne);

    await advance(tester, 8);
    expect(find.text(readyNotice), findsOne);
    await advance(tester, 4);
    await tester.pumpAndSettle();
    expect(find.text(readyNotice), findsNothing);
  });

  testWidgets('stops at failed and shows the failed notice', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => failed;
    tracker().start(pendingJob);

    await advance(tester, 3);
    expect(jobs()[42]!.status, ExportJobStatus.failed);
    expect(find.text(failedNotice), findsOne);
    expect(
      find.byKey(const Key('analytics_export_notice_download')),
      findsNothing,
    );
    await advance(tester, 30);
    expect(repository.statusCalls, hasLength(1));
  });

  testWidgets('no notice while the dialog shows the job', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => ready;
    tracker()
      ..start(pendingJob)
      ..dialogOpened(42);

    await advance(tester, 3);
    expect(jobs()[42]!.status, ExportJobStatus.ready);
    expect(find.text(readyNotice), findsNothing);
  });

  testWidgets('a closed dialog no longer holds the notice back', (
    tester,
  ) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => ready;
    tracker()
      ..start(pendingJob)
      ..dialogOpened(42)
      ..dialogClosed(42);

    await advance(tester, 3);
    expect(find.text(readyNotice), findsOne);
  });

  testWidgets('no notice for a job already downloaded', (tester) async {
    await pumpApp(tester);
    // Downloaded (from the dialog) while its last poll was in flight.
    repository.statusHandler = (_) async {
      tracker().start(ready.copyWith(downloaded: true));
      return ready.copyWith(downloaded: true);
    };
    tracker().start(pendingJob);

    await advance(tester, 3);
    expect(find.text(readyNotice), findsNothing);
  });

  for (final (name, error) in [
    ('404', const AppError.notFound()),
    ('410', const AppError.server(statusCode: 410)),
  ]) {
    testWidgets('a $name removes the job as expired', (tester) async {
      await pumpApp(tester);
      repository.statusHandler = (_) async => throw error;
      tracker().start(
        pendingJob,
        source: DetailExportSource(detailQueryFixture()),
      );

      await advance(tester, 3);
      expect(jobs(), isEmpty);
      expect(
        tracker().jobFor(DetailExportSource(detailQueryFixture())),
        isNull,
      );
      await advance(tester, 30);
      expect(repository.statusCalls, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('any other failure is retried on the cadence', (tester) async {
    await pumpApp(tester);
    var calls = 0;
    repository.statusHandler = (_) async {
      if (++calls == 1) throw const AppError.network();
      return ready;
    };
    tracker().start(pendingJob);

    await advance(tester, 5);
    expect(repository.statusCalls, hasLength(2));
    expect(jobs()[42]!.status, ExportJobStatus.ready);
  });

  testWidgets('gives up as failed after 10 minutes', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => running;
    tracker().start(pendingJob);

    await advance(tester, 600);
    expect(jobs()[42]!.status, ExportJobStatus.failed);
    // 10 polls in the first 20 s, then one every 5 s up to 600 s.
    expect(repository.statusCalls, hasLength(10 + 116));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(failedNotice), findsOne);
    await advance(tester, 60);
    expect(repository.statusCalls, hasLength(126));
  });

  testWidgets('signing out cancels every timer and forgets every job', (
    tester,
  ) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => ready;
    tracker()
      ..start(pendingJob, source: DetailExportSource(detailQueryFixture()))
      ..start(exportJobFixture(id: 43, status: ExportJobStatus.running));
    expect(jobs(), hasLength(2));

    container.read(_session.notifier).set(null);
    expect(jobs(), isEmpty);
    expect(tracker().jobFor(DetailExportSource(detailQueryFixture())), isNull);
    await advance(tester, 60);
    expect(repository.statusCalls, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('download answers false and leaves the job when the save is '
      'cancelled', (tester) async {
    await pumpApp(tester);
    saver.answer = false;
    tracker().start(ready);

    expect(await tracker().download(42), isFalse);
    expect(jobs()[42]!.downloaded, isFalse);
  });

  testWidgets('sourceOf answers the source a job was started from, kept '
      'after detach (spec 089)', (tester) async {
    await pumpApp(tester);
    final source = DetailExportSource(detailQueryFixture());
    tracker().start(ready, source: source);

    expect(tracker().sourceOf(42), source);
    tracker().detach(source);
    expect(tracker().jobFor(source), isNull);
    expect(tracker().sourceOf(42), source);
  });

  testWidgets('sourceOf is null for an unknown job or one started without a '
      'source', (tester) async {
    await pumpApp(tester);
    tracker().start(exportJobFixture(id: 43));

    expect(tracker().sourceOf(43), isNull);
    expect(tracker().sourceOf(999), isNull);
  });

  testWidgets('sourceOf forgets a job the server removed, and every job on '
      'sign-out', (tester) async {
    await pumpApp(tester);
    repository.statusHandler = (_) async => throw const AppError.notFound();
    tracker()
      ..start(pendingJob, source: DetailExportSource(detailQueryFixture()))
      ..start(
        exportJobFixture(id: 50),
        source: DetailExportSource(detailQueryFixture(alertKey: 'other')),
      );
    await advance(tester, 3);
    expect(tracker().sourceOf(42), isNull);
    expect(tracker().sourceOf(50), isNotNull);

    container.read(_session.notifier).set(null);
    expect(tracker().sourceOf(50), isNull);
  });
}
