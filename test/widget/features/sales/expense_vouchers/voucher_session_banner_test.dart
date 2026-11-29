import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_session_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

Widget _wrap(Widget banner) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: banner),
      ),
      GoRoute(
        path: '/sales/cash-sessions/:cashSessionId',
        builder: (_, state) => Scaffold(
          body: Text('session ${state.pathParameters['cashSessionId']}'),
        ),
      ),
    ],
  );
  return MaterialApp.router(
    routerConfig: router,
    locale: const Locale('es', 'MX'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
  );
}

/// Spec 081 research R5.
void main() {
  testWidgets('list, no session: the register message and no link', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const VoucherSessionBanner(kind: VoucherSessionBannerKind.noSession),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Abre una sesión de caja para registrar tickets de gasto.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('voucher_session_banner_view')), findsNothing);
  });

  testWidgets('draft, no session: the confirm message', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const VoucherSessionBanner(
          kind: VoucherSessionBannerKind.noSession,
          forDraft: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Abre una sesión de caja para confirmar este ticket.'),
      findsOneWidget,
    );
  });

  testWidgets('list, stale: names the session and links to it', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const VoucherSessionBanner(
          kind: VoucherSessionBannerKind.stale,
          sessionId: 870,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Tu sesión de caja 870 es de un día anterior. '
        'Ciérrala para registrar tickets de gasto.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('voucher_session_banner_view')));
    await tester.pumpAndSettle();
    expect(find.text('session 870'), findsOneWidget);
  });

  testWidgets('draft, stale: the confirm wording and the same link', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const VoucherSessionBanner(
          kind: VoucherSessionBannerKind.stale,
          sessionId: 870,
          forDraft: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Tu sesión de caja 870 es de un día anterior. '
        'Ciérrala para confirmar este ticket.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('voucher_session_banner_view')),
      findsOneWidget,
    );
  });

  testWidgets('moves: names the session the draft will land in, no link', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const VoucherSessionBanner(
          kind: VoucherSessionBannerKind.moves,
          sessionId: 881,
          forDraft: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Al confirmarlo pasará a tu sesión actual 881.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('voucher_session_banner_view')), findsNothing);
  });

  group('for a supplier payment (spec 082)', () {
    testWidgets(
      'no session: the cash wording and a link to the cash sessions',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const VoucherSessionBanner(
              kind: VoucherSessionBannerKind.noSession,
              purpose: VoucherSessionPurpose.supplierPayment,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Para pagar en efectivo necesitas una sesión de caja abierta hoy.',
          ),
          findsOneWidget,
        );
        expect(find.text('Ir a cajas'), findsOneWidget);
        expect(find.textContaining('tickets de gasto'), findsNothing);
      },
    );

    testWidgets('stale: names the session, says to close it, links to it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const VoucherSessionBanner(
            kind: VoucherSessionBannerKind.stale,
            sessionId: 881,
            purpose: VoucherSessionPurpose.supplierPayment,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tu sesión de caja 881 es de un día anterior. Ciérrala para pagar '
          'en efectivo.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('voucher_session_banner_view')));
      await tester.pumpAndSettle();
      expect(find.text('session 881'), findsOneWidget);
    });

    testWidgets(
      'the default purpose keeps the voucher texts and no cash link',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const VoucherSessionBanner(
              kind: VoucherSessionBannerKind.noSession,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('voucher_session_banner_open')),
          findsNothing,
        );
      },
    );
  });
}
