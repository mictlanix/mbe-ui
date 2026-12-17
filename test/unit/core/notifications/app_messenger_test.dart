import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/notifications/app_messenger.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Future<GlobalKey<NavigatorState>> pumpApp(WidgetTester tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: container.read(appMessengerKeyProvider),
          home: const Scaffold(body: Text('first')),
        ),
      ),
    );
    return navigatorKey;
  }

  test('the key is the same for the life of the container', () {
    expect(
      container.read(appMessengerKeyProvider),
      same(container.read(appMessengerKeyProvider)),
    );
  });

  testWidgets('a SnackBar shown through the key appears on another screen', (
    tester,
  ) async {
    final navigator = await pumpApp(tester);
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('second')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);

    container
        .read(appMessengerKeyProvider)
        .currentState!
        .showSnackBar(const SnackBar(content: Text('Exportación lista')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(find.text('Exportación lista'), findsOneWidget);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets("a screen's own ScaffoldMessenger.of(context) still works", (
    tester,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          scaffoldMessengerKey: container.read(appMessengerKeyProvider),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Guardado'))),
                child: const Text('save'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(find.text('Guardado'), findsOneWidget);
  });
}
