import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/payments_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'payments_list_screen_test.dart';

/// Spec 089 US4 (T021): Exportar… on Pagos, through 085's export.
void main() {
  late PaymentsMocks mocks;
  late SummaryFakes fakes;

  setUp(() {
    mocks = PaymentsMocks();
    fakes = SummaryFakes();
    stubPayments(mocks.payments, [testPayment()]);
  });

  Finder byKey(String k) => find.byKey(Key(k));
  const march = '/sales/payments?date-from=2025-03-01&date-to=2025-03-31';

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    String location = march,
    Size surface = const Size(1400, 1000),
    User? user,
  }) async {
    final (_, container) = await pumpPaymentsSummary(
      tester,
      mocks,
      fakes,
      user: user,
      initialLocation: location,
      surface: surface,
    );
    return container;
  }

  group('presence', () {
    testWidgets('with a period, the family and Customer Payments read', (
      tester,
    ) async {
      await pump(tester);

      expect(byKey('payments_export'), findsOneWidget);
      expect(find.text('Exportar…'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(byKey('payments_export')).onPressed,
        isNotNull,
      );
    });

    testWidgets('absent without a period', (tester) async {
      await pump(tester, location: '/sales/payments');
      expect(byKey('payments_export'), findsNothing);
    });

    testWidgets('absent with Verificación active', (tester) async {
      await pump(tester, location: '$march&verified=false');
      expect(byKey('payments_export'), findsNothing);
    });

    testWidgets('absent with a search', (tester) async {
      await pump(tester, location: '$march&search=ace');
      expect(byKey('payments_export'), findsNothing);
    });

    testWidgets('absent without the payments family', (tester) async {
      await pump(tester, user: paymentsUser());
      expect(byKey('payments_export'), findsNothing);
    });

    testWidgets('absent without Customer Payments (8) read', (tester) async {
      await pump(
        tester,
        user: paymentsUser(
          customerPaymentsRead: false,
          extraRights: {SystemObject.receivedPayments: 2},
        ),
      );
      expect(byKey('payments_export'), findsNothing);
    });

    testWidgets('an icon button with the same name on a phone', (tester) async {
      await pump(tester, surface: const Size(390, 844));

      expect(byKey('payments_export'), findsOneWidget);
      expect(byKey('payments_compact_scroll'), findsOneWidget);
      expect(find.byTooltip('Exportar…'), findsOneWidget);
    });
  });

  group('the count', () {
    testWidgets('asks the payments detail with no flag, over the period and '
        'branch', (tester) async {
      await pump(tester);

      final asked = fakes.analytics.detailCalls.single;
      expect(
        asked,
        paymentsExportSource(
          start: DateTime(2025, 3, 1),
          end: DateTime(2025, 3, 31),
          facilityId: 9,
        ).query,
      );
      expect(asked.kind, api.DetailKind.payments);
      expect(asked.flag, isNull);
    });

    testWidgets('is off for an empty list', (tester) async {
      fakes.analytics.detailHandler = (_) async => detailPageFixture(total: 0);
      await pump(tester);

      expect(byKey('payments_export'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(byKey('payments_export')).onPressed,
        isNull,
      );
    });

    testWidgets('is off while the count is on its way', (tester) async {
      fakes.analytics.detailHandler = (_) =>
          Future<DetailPage>.delayed(const Duration(seconds: 30), () {
            return detailPageFixture();
          });
      await pump(tester);

      expect(
        tester.widget<OutlinedButton>(byKey('payments_export')).onPressed,
        isNull,
      );
      await tester.pump(const Duration(seconds: 31));
    });
  });

  group('the dialog', () {
    Future<void> open(WidgetTester tester) async {
      await tester.tap(byKey('payments_export'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens with the payments source and the count', (tester) async {
      await pump(tester, location: '$march&customer=7');
      await open(tester);

      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      expect(
        dialog.source,
        paymentsExportSource(
          start: DateTime(2025, 3, 1),
          end: DateTime(2025, 3, 31),
          facilityId: 9,
          customerId: 7,
        ),
      );
      expect(dialog.total, fakes.analytics.paymentsDetailResult.page.total);
      expect(dialog.title, 'Pagos');
      expect(byKey('analytics_export_choose'), findsOneWidget);
    });

    testWidgets('a refusal shows its localized text, not the server\'s', (
      tester,
    ) async {
      await pump(tester);
      fakes.analytics.createExportHandler = (_, _) async =>
          throw AppError.server(
            statusCode: 403,
            message: 'English detail',
            problem: ApiProblem.fromBody({
              'detail': 'English detail',
              'code': 'auth.forbidden',
              'params': <String, Object?>{},
            }),
          );
      await open(tester);
      await tester.tap(byKey('analytics_export_confirm'));
      await tester.pumpAndSettle();

      expect(byKey('analytics_export_failed'), findsOneWidget);
      expect(find.textContaining('No tienes permiso'), findsOneWidget);
      expect(find.textContaining('English detail'), findsNothing);
    });

    testWidgets('a large export starts a tracker job', (tester) async {
      final container = await pump(tester);
      fakes.analytics.exportResult = exportJobFixture(
        status: ExportJobStatus.running,
      );
      await open(tester);

      await tester.tap(byKey('analytics_export_confirm'));
      await tester.pump(const Duration(milliseconds: 500));

      final call = fakes.analytics.createExportCalls.single;
      expect(call.source, isA<DetailExportSource>());
      expect(
        (call.source as DetailExportSource).query.kind,
        api.DetailKind.payments,
      );
      expect(container.read(exportTrackerProvider).keys, contains(42));
      expect(byKey('analytics_export_preparing'), findsOneWidget);

      // Let the job finish so no poll is left pending.
      fakes.analytics.statusHandler = (_) async => exportJobFixture();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
    });
  });
}
