import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/document_folio.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_request.dart';
import 'package:mbe_ui/features/purchases/presentation/approval/purchase_request_approval_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/purchases/purchase_request_fixtures.dart';
import 'purchases_harness.dart';

/// Spec 079 US2 (T021, T023, T025): Aprobación de solicitudes.
void main() {
  late PurchasesHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() => h = PurchasesHarness());

  PurchaseRequestSummary row(int id, int serial, {int facilityId = 2}) =>
      aRequestSummary(
        id: id,
        serial: serial,
        status: PurchaseRequestStatus.submitted,
        facilityId: facilityId,
        comment: id == 1 ? 'Urgente para el fin de semana' : null,
      );

  final rows = [row(3, 318, facilityId: 5), row(1, 571), row(2, 92)];

  /// 96 read + update and 86 read, unless told otherwise.
  Future<GoRouter> pumpQueue(
    WidgetTester tester, {
    int approvalRights = 6,
    int requestRights = 2,
    bool facilitiesRead = true,
    String location = purchaseRequestApprovalPath,
    Size surface = const Size(1400, 1000),
  }) => h.pump(
    tester,
    who: PurchasesHarness.user(
      approvalRights: approvalRights,
      requestRights: requestRights,
      facilitiesRead: facilitiesRead,
    ),
    location: location,
    surface: surface,
  );

  const phone = Size(390, 844);
  const rejection = (
    reason: 'Falta la cotización',
    rejectedById: 9,
    rejectedAt: null,
    rejectedByName: null,
  );

  group('the table', () {
    testWidgets("rows come in the server's order, with no Estado column", (
      tester,
    ) async {
      h.serveQueue(rows);
      await pumpQueue(tester);

      final ys = [
        for (final id in [3, 1, 2])
          tester.getTopLeft(key('purchase_request_folio_$id')).dy,
      ];
      expect(ys, [...ys]..sort());
      expect(find.text(l10n.purchaseRequestColStatus), findsNothing);
      expect(find.text('Urgente para el fin de semana'), findsOneWidget);
      expect(h.queueCalls.single, (facilityId: null, skip: 0, limit: 20));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a request rejected before shows the reason on its icon '
        '(mbe-api#352)', (tester) async {
      h.serveQueue([
        aRequestSummary(
          id: 4,
          serial: 600,
          status: PurchaseRequestStatus.submitted,
          lastRejection: (
            reason: 'Falta la cotización',
            rejectedById: 9,
            rejectedAt: null,
            rejectedByName: null,
          ),
        ),
        row(1, 571),
      ]);
      await pumpQueue(tester);

      final icon = tester.widget<Tooltip>(key('purchase_request_rejected_4'));
      expect(
        icon.message,
        l10n.purchaseRequestRejectedTooltip('Falta la cotización'),
      );
      expect(key('purchase_request_rejected_1'), findsNothing);
    });

    testWidgets('96 update and 86 read: checkboxes, ✓ and rows that open the '
        'detail', (tester) async {
      h.serveQueue(rows);
      h.stubRequest(
        aRequest(id: 1, serial: 571, status: PurchaseRequestStatus.submitted),
      );
      final router = await pumpQueue(tester);

      expect(key('purchase_request_select_all'), findsOneWidget);
      expect(key('purchase_request_select_1'), findsOneWidget);
      expect(key('purchase_request_approve_1'), findsOneWidget);
      expect(key('purchase_request_approve_selected'), findsOneWidget);

      await tester.tap(key('purchase_request_folio_1'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/purchases/requests/1');
    });

    testWidgets('96 update without 86 read: checkboxes and ✓, and rows '
        'open the detail (mbe-api#381)', (tester) async {
      h.serveQueue(rows);
      final router = await pumpQueue(tester, requestRights: 0);

      expect(key('purchase_request_select_1'), findsOneWidget);
      expect(key('purchase_request_approve_1'), findsOneWidget);

      await tester.tap(key('purchase_request_folio_1'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/purchases/requests/1');
    });

    testWidgets('a legacy submitted request with no folio shows its #id, '
        'not the draft marker (#410)', (tester) async {
      h.serveQueue([
        aRequestSummary(
          id: 4,
          serial: null,
          status: PurchaseRequestStatus.submitted,
          facilityId: 2,
        ),
      ]);
      await pumpQueue(tester);

      expect(
        find.descendant(
          of: key('purchase_request_folio_4'),
          matching: find.text('#4'),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.edit_note), findsNothing);
    });

    testWidgets('96 read only: no checkboxes, no ✓, no bulk button', (
      tester,
    ) async {
      h.serveQueue(rows);
      await pumpQueue(tester, approvalRights: 2);

      expect(key('purchase_request_folio_1'), findsOneWidget);
      expect(key('purchase_request_select_all'), findsNothing);
      expect(key('purchase_request_select_1'), findsNothing);
      expect(key('purchase_request_approve_1'), findsNothing);
      expect(key('purchase_request_approve_selected'), findsNothing);
    });

    testWidgets('the empty queue says so', (tester) async {
      h.serveQueue(const []);
      await pumpQueue(tester);

      expect(find.text(l10n.purchaseRequestQueueEmpty), findsOneWidget);
    });
  });

  group('compact (#408)', () {
    testWidgets('a two-line list with no selection and no ✓; a row opens '
        'the detail', (tester) async {
      h.serveQueue(rows);
      h.stubRequest(
        aRequest(id: 1, serial: 571, status: PurchaseRequestStatus.submitted),
      );
      final router = await pumpQueue(tester, surface: phone);

      expect(key('purchase_request_approval_list'), findsOneWidget);
      expect(key('purchase_request_approval_table'), findsNothing);
      expect(key('purchase_request_select_all'), findsNothing);
      expect(key('purchase_request_select_1'), findsNothing);
      expect(key('purchase_request_approve_selected'), findsNothing);
      expect(key('purchase_request_approve_1'), findsNothing);
      expect(find.text(l10n.purchaseRequestQueueHintOpen), findsOneWidget);
      // Line 1: folio, warehouse, date; line 2: requester and line count.
      final row = key('purchase_request_queue_row_1');
      for (final text in ['571', 'Almacén 3', '2026-11-26']) {
        expect(
          find.descendant(of: row, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: row,
          matching: find.text('· ${l10n.toPurchaseLineCount(1)}'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/purchases/requests/1');
    });

    testWidgets('a request rejected before carries the marker; a legacy one '
        'shows its #id', (tester) async {
      h.serveQueue([
        aRequestSummary(
          id: 4,
          serial: 600,
          status: PurchaseRequestStatus.submitted,
          lastRejection: rejection,
        ),
        aRequestSummary(id: 7, status: PurchaseRequestStatus.submitted),
      ]);
      await pumpQueue(tester, surface: phone);

      expect(
        find.descendant(
          of: key('purchase_request_rejected_4'),
          matching: find.text(l10n.purchaseRequestRejectedBefore),
        ),
        findsOneWidget,
      );
      expect(key('purchase_request_rejected_7'), findsNothing);
      expect(
        find.descendant(
          of: key('purchase_request_folio_7'),
          matching: find.text('#7'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('96 update without 86 read: a row opens the detail, with '
        'no row ✓ (mbe-api#381)', (tester) async {
      h.serveQueue([
        aRequestSummary(
          id: 4,
          serial: 600,
          status: PurchaseRequestStatus.submitted,
        ),
      ]);
      final router = await pumpQueue(tester, requestRights: 0, surface: phone);

      expect(find.text(l10n.purchaseRequestQueueHintOpen), findsOneWidget);
      expect(key('purchase_request_approve_4'), findsNothing);
      await tester.tap(key('purchase_request_queue_row_4'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/purchases/requests/4');
    });

    testWidgets('fits at the largest text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue =
          TextSizeLevel.extraLarge.factor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      h.serveQueue([
        aRequestSummary(
          id: 4,
          serial: 600,
          status: PurchaseRequestStatus.submitted,
          lineCount: 12,
          lastRejection: rejection,
        ),
      ]);
      await pumpQueue(tester, requestRights: 0, surface: phone);

      expect(key('purchase_request_queue_row_4'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the hint and the rows line up with the bar (#573)', (
      tester,
    ) async {
      h.serveQueue(rows);
      await pumpQueue(tester, surface: phone);

      final hint = tester.getRect(key('purchase_request_queue_hint'));
      final folio = tester.getRect(
        find
            .descendant(
              of: key('purchase_request_queue_row_1'),
              matching: find.byType(DocumentFolio),
            )
            .first,
      );
      final bar = tester.getRect(
        find
            .descendant(
              of: find.byType(CatalogFilterBar),
              matching: find.byType(LayoutBuilder),
            )
            .first,
      );
      expect(hint.left, bar.left);
      expect(folio.left, bar.left);
    });

    testWidgets('96 read only: rows open, no ✓ and no hint', (tester) async {
      h.serveQueue(rows);
      await pumpQueue(tester, approvalRights: 2, surface: phone);

      expect(key('purchase_request_approve_1'), findsNothing);
      expect(key('purchase_request_queue_hint'), findsNothing);
    });
  });

  group('selection', () {
    FilledButton bulk(WidgetTester tester) =>
        tester.widget<FilledButton>(key('purchase_request_approve_selected'));

    testWidgets('the bulk button is disabled until rows are picked, then '
        'counts them', (tester) async {
      h.serveQueue(rows);
      await pumpQueue(tester);

      expect(bulk(tester).onPressed, isNull);
      expect(find.text(l10n.purchaseRequestApproveSelected('0')), findsOne);

      await tester.tap(key('purchase_request_select_1'));
      await tester.tap(key('purchase_request_select_2'));
      await tester.pumpAndSettle();

      expect(bulk(tester).onPressed, isNotNull);
      expect(find.text(l10n.purchaseRequestApproveSelected('2')), findsOne);
    });

    testWidgets('tapping a checkbox does not open the detail', (tester) async {
      h.serveQueue(rows);
      final router = await pumpQueue(tester);

      await tester.tap(key('purchase_request_select_1'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, purchaseRequestApprovalPath);
      expect(
        tester.widget<Checkbox>(key('purchase_request_select_1')).value,
        isTrue,
      );
    });

    testWidgets('select-all picks the page, and again clears it', (
      tester,
    ) async {
      h.serveQueue(rows);
      await pumpQueue(tester);

      await tester.tap(key('purchase_request_select_all'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.purchaseRequestApproveSelected('3')), findsOne);
      expect(
        tester.widget<Checkbox>(key('purchase_request_select_all')).value,
        isTrue,
      );

      await tester.tap(key('purchase_request_select_all'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.purchaseRequestApproveSelected('0')), findsOne);
    });

    testWidgets('changing page clears the selection', (tester) async {
      h.serveQueue([...rows, for (var id = 10; id < 32; id++) row(id, id)]);
      final router = await pumpQueue(tester);

      await tester.tap(key('purchase_request_select_1'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.purchaseRequestApproveSelected('1')), findsOne);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();

      expect(router.state.uri.queryParameters['page'], isNotNull);
      expect(h.queueCalls.last.skip, 20);
      expect(find.text(l10n.purchaseRequestApproveSelected('0')), findsOne);
    });
  });

  group('the facility facet', () {
    testWidgets('lives in the filter sheet, not in the row', (tester) async {
      h.serveQueue(rows);
      await pumpQueue(tester);

      expect(key('purchase_request_approval_filter_facility'), findsNothing);

      await tester.tap(key('purchase_request_approval_filter_button'));
      await tester.pumpAndSettle();

      expect(key('purchase_request_approval_filter_facility'), findsOneWidget);
    });

    testWidgets('a chosen facility reaches the server and counts in the '
        'badge', (tester) async {
      h.serveQueue(rows);
      await pumpQueue(
        tester,
        location: '$purchaseRequestApprovalPath?facility=4',
      );

      expect(h.queueCalls.single.facilityId, 4);
      final badge = tester.widget<Badge>(
        find.ancestor(
          of: key('purchase_request_approval_filter_button'),
          matching: find.byType(Badge),
        ),
      );
      expect(badge.isLabelVisible, isTrue);
      expect(
        find.descendant(of: find.byWidget(badge), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('without Facilities read there is no filters button', (
      tester,
    ) async {
      h.serveQueue(rows);
      await pumpQueue(tester, facilitiesRead: false);

      expect(key('purchase_request_approval_filter_button'), findsNothing);
      expect(key('purchase_request_folio_1'), findsOneWidget);
    });

    testWidgets('an empty filtered queue offers "Limpiar filtros"', (
      tester,
    ) async {
      h.serveQueue(const []);
      final router = await pumpQueue(
        tester,
        location: '$purchaseRequestApprovalPath?facility=4',
      );

      await tester.tap(key('list_state_clear_filters_button'));
      await tester.pumpAndSettle();

      expect(router.state.uri.queryParameters, isEmpty);
      expect(h.queueCalls.last.facilityId, isNull);
    });
  });

  group('approving', () {
    testWidgets('the row ✓ asks, approves, says so and reloads the queue', (
      tester,
    ) async {
      h.serveQueue(rows);
      when(() => h.requests.approve(1)).thenAnswer(
        (_) async => aRequest(
          id: 1,
          serial: 571,
          status: PurchaseRequestStatus.approved,
        ),
      );
      await pumpQueue(tester);

      await tester.tap(key('purchase_request_approve_1'));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.purchaseRequestApproveTitle('571')),
        findsOneWidget,
      );
      expect(
        find.text(
          l10n.purchaseRequestApproveSummary('Sucursal 2', 'Almacén 3', 1),
        ),
        findsOneWidget,
      );

      h.serveQueue([rows[0], rows[2]]);
      await tester.tap(key('purchase_request_approve_submit'));
      await tester.pumpAndSettle();

      verify(() => h.requests.approve(1)).called(1);
      expect(find.text(l10n.purchaseRequestApprovedSnack('571')), findsOne);
      expect(h.queueCalls, hasLength(2));
      expect(key('purchase_request_folio_1'), findsNothing);
    });

    testWidgets('bulk: all approved gives the SnackBar, and the queue reloads '
        'with nothing selected', (tester) async {
      h.serveQueue(rows);
      when(() => h.requests.approveMany(any())).thenAnswer(
        (_) async => const [
          BulkApproveOutcome(requestId: 1, approved: true),
          BulkApproveOutcome(requestId: 2, approved: true),
        ],
      );
      await pumpQueue(tester);

      await tester.tap(key('purchase_request_select_1'));
      await tester.tap(key('purchase_request_select_2'));
      await tester.pumpAndSettle();
      h.serveQueue([rows[0]]);
      await tester.tap(key('purchase_request_approve_selected'));
      await tester.pumpAndSettle();

      final ids =
          verify(() => h.requests.approveMany(captureAny())).captured.single
              as List<int>;
      expect(ids.toSet(), {1, 2});
      expect(find.text(l10n.purchaseRequestBulkApprovedSnack('2')), findsOne);
      expect(key('purchase_request_bulk_result_dialog'), findsNothing);
      expect(h.queueCalls, hasLength(2));
      expect(find.text(l10n.purchaseRequestApproveSelected('0')), findsOne);
    });

    testWidgets('bulk: a refused one gives the result dialog naming its '
        'folio, facility and Spanish reason', (tester) async {
      h.serveQueue(rows);
      when(() => h.requests.approveMany(any())).thenAnswer(
        (_) async => [
          const BulkApproveOutcome(requestId: 1, approved: true),
          const BulkApproveOutcome(requestId: 2, approved: true),
          BulkApproveOutcome(
            requestId: 3,
            approved: false,
            problem: ApiProblem(
              codeName: 'purchase_request.not_submitted',
              code: api.ErrorCode.purchaseRequestPeriodNotSubmitted,
              detail: 'SERVER TEXT',
            ),
          ),
        ],
      );
      await pumpQueue(tester);

      await tester.tap(key('purchase_request_select_all'));
      await tester.pumpAndSettle();
      h.serveQueue(const []);
      await tester.tap(key('purchase_request_approve_selected'));
      await tester.pumpAndSettle();

      expect(key('purchase_request_bulk_result_dialog'), findsOneWidget);
      expect(
        find.text(l10n.purchaseRequestBulkResultSummary('2', '3')),
        findsOneWidget,
      );
      expect(
        find.text(
          l10n.purchaseRequestBulkResultRefusedItem(
            '318',
            'Sucursal 5',
            l10n.apiErrorPurchaseRequestNotSubmitted,
          ),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(h.queueCalls, hasLength(2));

      await tester.tap(key('purchase_request_bulk_result_close'));
      await tester.pumpAndSettle();
      expect(key('purchase_request_bulk_result_dialog'), findsNothing);
    });
  });
}
