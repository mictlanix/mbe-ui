import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/navigation/browser_history.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// #392: the record page's back arrow, pushed and opened directly.
void main() {
  Widget record() => Scaffold(
    appBar: AppBar(
      leading: const RecordBackButton(fallback: '/records'),
      title: const Text('Record 7'),
    ),
  );

  GoRouter router(String initial) => GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/records',
        builder: (_, _) => const Scaffold(body: Text('List')),
      ),
      GoRoute(path: '/records/7', builder: (_, _) => record()),
    ],
  );

  Future<GoRouter> pump(WidgetTester tester, GoRouter r) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: r));
    await tester.pumpAndSettle();
    return r;
  }

  testWidgets('opened directly, the arrow shows and goes to the list', (
    tester,
  ) async {
    final r = await pump(tester, router('/records/7'));

    expect(find.byKey(const Key('record_back_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('record_back_button')));
    await tester.pumpAndSettle();

    expect(r.state.uri.path, '/records');
    expect(find.text('List'), findsOneWidget);
  });

  testWidgets('pushed from the list, the arrow pops back to it', (
    tester,
  ) async {
    final r = await pump(tester, router('/records'));
    r.push('/records/7');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('record_back_button')));
    await tester.pumpAndSettle();

    expect(r.state.uri.path, '/records');
    expect(find.text('Record 7'), findsNothing);
  });

  testWidgets('a pop guard still gets its say', (tester) async {
    final r = GoRouter(
      initialLocation: '/records',
      routes: [
        GoRoute(
          path: '/records',
          builder: (_, _) => const Scaffold(body: Text('List')),
        ),
        GoRoute(
          path: '/records/7',
          builder: (_, _) => PopScope(canPop: false, child: record()),
        ),
      ],
    );
    await pump(tester, r);
    r.push('/records/7');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('record_back_button')));
    await tester.pumpAndSettle();

    expect(find.text('Record 7'), findsOneWidget);
  });

  group('on the web (#335)', () {
    late int historyBacks;
    setUp(() {
      historyBacks = 0;
      historyBack = () {
        historyBacks++;
        return true;
      };
    });
    tearDown(() => historyBack = platformHistoryBack);

    testWidgets('a pushed page goes back through the browser history and '
        'still completes its push', (tester) async {
      final r = await pump(tester, router('/records'));
      var completed = false;
      r.push<Object?>('/records/7').then((_) => completed = true);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('record_back_button')));
      await tester.pumpAndSettle();

      expect(historyBacks, 1);
      expect(completed, isTrue);
      // The browser, not the app, pops: the fake leaves the page in place.
      expect(find.text('Record 7'), findsOneWidget);
    });

    testWidgets('a page with a pop guard pops in the app, so the guard runs', (
      tester,
    ) async {
      final r = GoRouter(
        initialLocation: '/records',
        routes: [
          GoRoute(
            path: '/records',
            builder: (_, _) => const Scaffold(body: Text('List')),
          ),
          GoRoute(
            path: '/records/7',
            builder: (_, _) => PopScope(canPop: false, child: record()),
          ),
        ],
      );
      await pump(tester, r);
      r.push('/records/7');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('record_back_button')));
      await tester.pumpAndSettle();

      expect(historyBacks, 0);
      expect(find.text('Record 7'), findsOneWidget);
    });

    testWidgets('opened directly, the arrow still goes to the list', (
      tester,
    ) async {
      final r = await pump(tester, router('/records/7'));

      await tester.tap(find.byKey(const Key('record_back_button')));
      await tester.pumpAndSettle();

      expect(historyBacks, 0);
      expect(r.state.uri.path, '/records');
    });
  });
}
