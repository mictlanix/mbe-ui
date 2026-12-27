import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';

/// The filter panel edits a draft and applies it only on Apply (#571), and on
/// phones it has a title and an X and clears the status bar (#568).
void main() {
  const field = Key('field');
  const close = Key('filter_sheet_close_button');
  const apply = Key('filter_sheet_apply_button');
  const clear = Key('filter_sheet_clear_all_button');

  /// Opens a panel over 'a', with 'cleared' as its cleared value, a text
  /// field and [extra] rows below it. What it applies goes to the list.
  Future<List<String>> open(
    WidgetTester tester,
    double width, {
    int extra = 0,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);
    final applied = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showCatalogFilterSheet<String>(
                  context,
                  title: 'Filtros',
                  clearAllLabel: 'Limpiar filtros',
                  applyLabel: 'Aplicar',
                  initial: 'a',
                  cleared: 'cleared',
                  onApply: applied.add,
                  builder: (draft, onChanged) => Column(
                    children: [
                      Text('draft: $draft'),
                      TextFormField(
                        key: field,
                        initialValue: draft,
                        onChanged: onChanged,
                      ),
                      for (var i = 0; i < extra; i++)
                        ListTile(title: Text('Row $i')),
                    ],
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return applied;
  }

  for (final width in [390.0, 1280.0]) {
    group('at $width', () {
      testWidgets('changes stay in the panel until Apply, which gives the '
          'last one once', (tester) async {
        final applied = await open(tester, width);
        await tester.enterText(find.byKey(field), 'b');
        await tester.enterText(find.byKey(field), 'c');
        await tester.pump();
        expect(find.text('draft: c'), findsOneWidget);
        expect(applied, isEmpty);

        await tester.tap(find.byKey(apply));
        await tester.pumpAndSettle();
        expect(applied, ['c']);
        expect(find.byKey(field), findsNothing);
      });

      testWidgets('the X, back and tapping outside discard the changes', (
        tester,
      ) async {
        final applied = await open(tester, width);
        final ways = <Future<void> Function()>[
          () => tester.tap(find.byKey(close)),
          () => tester.binding.handlePopRoute(),
          () => tester.tapAt(const Offset(4, 4)),
        ];
        for (final leave in ways) {
          await tester.enterText(find.byKey(field), 'b');
          await leave();
          await tester.pumpAndSettle();
          expect(find.byKey(field), findsNothing);
          expect(applied, isEmpty);

          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(find.text('draft: a'), findsOneWidget);
        }
      });

      testWidgets('Apply with nothing changed applies nothing', (tester) async {
        final applied = await open(tester, width);
        await tester.enterText(find.byKey(field), 'b');
        await tester.enterText(find.byKey(field), 'a');
        await tester.tap(find.byKey(apply));
        await tester.pumpAndSettle();
        expect(applied, isEmpty);
      });

      testWidgets('Clear all empties the fields, typed text included, and '
          'waits for Apply', (tester) async {
        final applied = await open(tester, width);
        await tester.enterText(find.byKey(field), 'typed');
        await tester.tap(find.byKey(clear));
        await tester.pump();
        expect(find.text('typed'), findsNothing);
        expect(find.text('cleared'), findsOneWidget);
        expect(applied, isEmpty);

        await tester.tap(find.byKey(apply));
        await tester.pumpAndSettle();
        expect(applied, ['cleared']);
      });
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('a tall phone panel starts below the status bar and keeps its '
        'title, X and buttons while it scrolls, at text $scale', (
      tester,
    ) async {
      await open(tester, 390, extra: 40, textScale: scale);
      expect(tester.takeException(), isNull);

      void expectFrame() {
        final sheet = tester.getRect(find.byType(BottomSheet));
        expect(sheet.top, greaterThanOrEqualTo(40));
        final title = tester.getRect(find.text('Filtros'));
        final x = tester.getRect(find.byKey(close));
        expect(title.top, greaterThan(sheet.top));
        expect(x.right, lessThanOrEqualTo(390));
        expect(
          tester.getRect(find.byKey(apply)).bottom,
          lessThanOrEqualTo(800),
        );
        expect(find.byKey(clear).hitTestable(), findsOneWidget);
        expect(find.byKey(close).hitTestable(), findsOneWidget);
      }

      expectFrame();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      expectFrame();

      // The keyboard opens.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(apply)).bottom, lessThanOrEqualTo(500));
      expect(find.byKey(close).hitTestable(), findsOneWidget);
    });
  }
}
