import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/errors/crash_panel.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class _Boom extends StatelessWidget {
  const _Boom();

  @override
  Widget build(BuildContext context) => throw StateError('boom');
}

void main() {
  late ErrorWidgetBuilder previousBuilder;

  setUp(() {
    // flutter_test checks the builder is restored after each test.
    previousBuilder = ErrorWidget.builder;
    ErrorWidget.builder = (details) => CrashPanel(details: details);
  });

  tearDown(() => ErrorWidget.builder = previousBuilder);

  GoRouter router() => GoRouter(
    initialLocation: '/boom',
    routes: [
      ShellRoute(
        builder: (context, state, child) => Scaffold(
          appBar: AppBar(title: const Text('shell')),
          body: child,
        ),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('home page')),
          GoRoute(path: '/boom', builder: (_, _) => const _Boom()),
        ],
      ),
    ],
  );

  Future<GoRouter> pump(WidgetTester tester) async {
    final r = router();
    addTearDown(r.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: r,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isStateError);
    return r;
  }

  testWidgets('a widget that throws during build shows the panel', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byKey(const Key('crash_panel')), findsOneWidget);
    expect(find.text('Algo salió mal'), findsOneWidget);
    expect(find.text('Ir al inicio'), findsOneWidget);
    // Reload is web only; tests run on the VM.
    expect(find.byKey(const Key('crash_panel_reload')), findsNothing);
    // Debug builds keep the error text visible.
    expect(find.textContaining('boom'), findsOneWidget);
  });

  testWidgets('Go to home lands on / with a working shell', (tester) async {
    final r = await pump(tester);

    await tester.tap(find.byKey(const Key('crash_panel_home')));
    await tester.pumpAndSettle();

    expect(r.state.uri.path, '/');
    expect(find.text('home page'), findsOneWidget);
    expect(find.text('shell'), findsOneWidget);
    expect(find.byKey(const Key('crash_panel')), findsNothing);
  });

  testWidgets('a slot too small for the panel shows an icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: SizedBox(width: 120, height: 40, child: _Boom())),
      ),
    );
    expect(tester.takeException(), isStateError);

    expect(find.byKey(const Key('crash_panel_compact')), findsOneWidget);
    expect(find.byKey(const Key('crash_panel_home')), findsNothing);
  });

  testWidgets('with no localizations or router above it, it still renders', (
    tester,
  ) async {
    await tester.pumpWidget(const _Boom());
    expect(tester.takeException(), isStateError);

    expect(find.text('Algo salió mal'), findsOneWidget);
    expect(find.byKey(const Key('crash_panel_home')), findsNothing);
  });
}
