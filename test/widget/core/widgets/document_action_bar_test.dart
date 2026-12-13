import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/document_action_bar.dart';

void main() {
  // Constitution §VI / DESIGN.md §4.2.5; #416, #417.
  Future<void> pump(
    WidgetTester tester, {
    required double width,
    List<Widget>? destructive,
    List<Widget>? actions,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.physicalSize = const Size(2400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: DocumentActionBar(
                  key: const Key('bar'),
                  destructive:
                      destructive ??
                      [
                        DestructiveActionButton(
                          key: const Key('cancel'),
                          label: 'Cancelar vale',
                          onPressed: () {},
                        ),
                      ],
                  actions:
                      actions ??
                      [
                        OutlinedButton(
                          key: const Key('add'),
                          onPressed: () {},
                          child: const Text('Agregar gasto'),
                        ),
                        FilledButton(
                          key: const Key('confirm'),
                          onPressed: () {},
                          child: const Text('Confirmar'),
                        ),
                      ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Rect rect(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(Key(key)));

  testWidgets('wide: destructive at the start, the actions flush with the '
      'end on the same line, primary last (#416)', (tester) async {
    await pump(tester, width: 2380);

    expect(rect(tester, 'cancel').left, 0);
    expect(rect(tester, 'confirm').right, 2380);
    expect(rect(tester, 'add').right, lessThan(rect(tester, 'confirm').left));
    expect(rect(tester, 'cancel').center.dy, rect(tester, 'confirm').center.dy);
  });

  testWidgets('narrow: the actions move under the destructive group, still '
      'flush with the end, and nothing overflows', (tester) async {
    await pump(tester, width: 300);

    expect(tester.takeException(), isNull);
    expect(rect(tester, 'cancel').left, 0);
    expect(rect(tester, 'confirm').right, 300);
    expect(
      rect(tester, 'confirm').top,
      greaterThan(rect(tester, 'cancel').top),
    );
  });

  testWidgets('only actions: they hug the end; only destructive: it sits at '
      'the start', (tester) async {
    await pump(tester, width: 800, destructive: const []);
    expect(rect(tester, 'confirm').right, 800);
    expect(
      tester.getSize(find.byKey(const Key('bar'))).height,
      rect(tester, 'confirm').height,
    );

    await pump(tester, width: 800, actions: const []);
    expect(rect(tester, 'cancel').left, 0);
  });

  testWidgets('right-to-left mirrors the groups', (tester) async {
    await pump(tester, width: 1000, direction: TextDirection.rtl);

    expect(rect(tester, 'cancel').right, 1000);
    expect(rect(tester, 'confirm').left, 0);
  });

  testWidgets('a destructive button is outlined in the error colour', (
    tester,
  ) async {
    await pump(tester, width: 800);

    final button = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const Key('cancel')),
        matching: find.byType(OutlinedButton),
      ),
    );
    final context = tester.element(find.byKey(const Key('cancel')));
    final error = Theme.of(context).colorScheme.error;
    expect(button.style!.foregroundColor!.resolve({}), error);
    expect(button.style!.side!.resolve({})!.color, error);
  });

  testWidgets('empty: renders nothing', (tester) async {
    await pump(tester, width: 800, destructive: const [], actions: const []);
    expect(find.byType(Wrap), findsNothing);
  });
}
