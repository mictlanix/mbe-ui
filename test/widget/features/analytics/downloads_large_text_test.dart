import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/csv_download.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/downloads_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 089 T033 (constitution §V): Descargas CSV at the largest text size,
/// at 390 × 844 and 1280 × 800, with the three cards, a recent job of each
/// status and long file names. Nothing overflows, nothing outside the table
/// is cut, the page is one vertical scroll and every button is reachable by
/// scrolling. Real fonts are loaded, as in the other large-text tests.
///
/// Truncated cells inside Exportaciones recientes are accepted at phone
/// width (the table scrolls sideways inside itself), so the cut check skips
/// it.
void main() {
  late AnalyticsHarness harness;

  setUpAll(loadGoldenFonts);

  setUp(() => harness = AnalyticsHarness());

  ExportJob job(int id, ExportJobStatus status, {bool expired = false}) =>
      exportJobFixture(
        status: status,
        id: id,
        format: ExportFormat.csv,
      ).copyWith(
        title: 'Pagos',
        filename:
            'pagos-de-clientes-de-todas-las-sucursales_2026-11-01_'
            '2026-11-30.csv',
        expiryTime: status == ExportJobStatus.ready
            ? (expired ? DateTime.utc(2000) : DateTime.utc(2099))
            : null,
      );

  Future<void> pump(WidgetTester tester, Size surface) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await harness.pumpRouter(
      tester,
      location: analyticsDownloadsPath,
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
      routes: [
        GoRoute(
          path: analyticsDownloadsPath,
          builder: (_, state) => Scaffold(
            appBar: AppBar(title: const Text('Descargas CSV')),
            body: DownloadsScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
      ],
    );
    final source = CsvFile.pagos.source(
      DownloadsRange(start: DateTime(2026, 11, 1), end: DateTime(2026, 11, 30)),
    );
    harness.container.read(exportTrackerProvider.notifier)
      ..start(job(1, ExportJobStatus.ready), source: source)
      ..start(job(2, ExportJobStatus.ready, expired: true), source: source)
      ..start(job(3, ExportJobStatus.failed), source: source);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  /// Every text outside Exportaciones recientes and the app bar shows whole.
  void expectNothingCut(WidgetTester tester) {
    bool inSkipped(Element e) {
      var found = false;
      e.visitAncestorElements((a) {
        found =
            a.widget.key == const Key('downloads_recent_table') ||
            a.widget is AppBar;
        return !found;
      });
      return found;
    }

    final cut = [
      for (final e in find.byType(RichText).evaluate())
        if (!inSkipped(e) &&
            (e.renderObject! as RenderParagraph).didExceedMaxLines)
          (e.widget as RichText).text.toPlainText(),
    ];
    expect(cut, isEmpty);
  }

  Finder scrollable() => find
      .descendant(
        of: find.byKey(const Key('downloads_scroll')),
        matching: find.byType(Scrollable),
      )
      .first;

  for (final (tier, surface) in [
    ('phone', AnalyticsHarness.phone),
    ('desktop', AnalyticsHarness.desktop),
  ]) {
    testWidgets('$tier at the largest text size: nothing overflows, nothing '
        'is cut and every button is reachable by scrolling', (tester) async {
      await pump(tester, surface);
      expectNothingCut(tester);

      // One vertical scroll holds everything; nothing leaves the sides.
      for (final f in CsvFile.values) {
        final button = key('downloads_button_${f.name}');
        await tester.scrollUntilVisible(button, 200, scrollable: scrollable());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: f.name);
        final rect = tester.getRect(button);
        expect(rect.left, greaterThanOrEqualTo(0), reason: f.name);
        expect(rect.right, lessThanOrEqualTo(surface.width), reason: f.name);
        expectNothingCut(tester);
      }

      for (final id in [
        'downloads_recent_download_1',
        'downloads_recent_repeat_2',
      ]) {
        await tester.scrollUntilVisible(key(id), 200, scrollable: scrollable());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: id);
        expect(key(id), findsOne);
      }
      expect(tester.getRect(find.byType(AppBar)).width, surface.width);
    });
  }

  testWidgets('phone: the cards stack, one under the other', (tester) async {
    await pump(tester, AnalyticsHarness.phone);

    final ventas = tester.getRect(key('downloads_card_ventas'));
    await tester.scrollUntilVisible(
      key('downloads_card_pagos'),
      200,
      scrollable: scrollable(),
    );
    final pagos = tester.getRect(key('downloads_card_pagos'));
    expect(pagos.width, ventas.width);
    expect(pagos.left, ventas.left);
    expect(pagos.top, isNot(ventas.top));
  });
}
