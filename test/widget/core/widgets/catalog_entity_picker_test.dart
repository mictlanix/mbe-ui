import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/product_photo.dart';

class _Item {
  const _Item(this.id, this.name, {this.photo, this.subtitle});

  final int id;
  final String name;
  final String? photo;
  final String? subtitle;
}

void main() {
  Future<void> pumpPicker(
    WidgetTester tester, {
    String? Function(_Item)? optionImageUrl,
    String? Function(_Item)? optionSubtitle,
    required Future<Iterable<_Item>> Function(String) optionsBuilder,
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides,
        child: MaterialApp(
          home: Scaffold(
            body: CatalogEntityPicker<_Item>(
              label: 'Item',
              displayStringForOption: (item) => item.name,
              optionsBuilder: optionsBuilder,
              onSelected: (_) {},
              optionImageUrl: optionImageUrl,
              optionSubtitle: optionSubtitle,
            ),
          ),
        ),
      ),
    );
  }

  // The picker debounces optionsBuilder by `inputDebounceProvider`
  // (default 300ms, catalog_entity_picker.dart) — waiting a little past
  // whatever that resolves to in this test's container proves the options
  // arrive on the *configured* delay rather than a hardcoded one (spec 036
  // SC-008).
  Future<void> typeAndWaitForOptions(
    WidgetTester tester,
    String text, {
    Duration debounce = const Duration(milliseconds: 300),
  }) async {
    await tester.enterText(find.byType(TextFormField), text);
    await tester.pump(debounce + const Duration(milliseconds: 50));
    await tester.pump();
  }

  group('where the options open (#514)', () {
    final branches = [for (var i = 1; i <= 8; i++) _Item(i, 'Sucursal $i')];

    Widget picker() => CatalogEntityPicker<_Item>(
      label: 'Item',
      displayStringForOption: (item) => item.name,
      optionsBuilder: (_) async => branches,
      onSelected: (_) {},
    );

    /// A phone with [gap] above the field.
    Future<void> pumpAt(
      WidgetTester tester,
      double gap, {
      bool inDialog = false,
      double keyboard = 0,
    }) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1
        ..viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.reset);
      final body = Column(
        children: [
          SizedBox(height: gap),
          picker(),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              resizeToAvoidBottomInset: false,
              body: inDialog ? Dialog.fullscreen(child: body) : body,
            ),
          ),
        ),
      );
    }

    int wholeOptions(WidgetTester tester, {double bottom = 844}) => [
      for (final b in branches)
        if (find.text(b.name).hitTestable().evaluate().isNotEmpty &&
            tester.getRect(find.text(b.name)).top >= 0 &&
            tester.getRect(find.text(b.name)).bottom <= bottom)
          b,
    ].length;

    testWidgets('under the field when there is room there', (tester) async {
      await pumpAt(tester, 480);
      await typeAndWaitForOptions(tester, 'suc');
      expect(
        tester.getTopLeft(find.text('Sucursal 1')).dy,
        greaterThan(tester.getBottomLeft(find.byType(TextFormField)).dy - 1),
      );
      expect(wholeOptions(tester), greaterThanOrEqualTo(4));
    });

    testWidgets('the first option shows, and the arrow keys keep the '
        'highlighted one in view', (tester) async {
      await pumpAt(tester, 480);
      await typeAndWaitForOptions(tester, 'suc');
      await tester.pump();
      expect(find.text('Sucursal 1').hitTestable(), findsOneWidget);

      for (var i = 0; i < 7; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.pump();
      }
      expect(find.text('Sucursal 8').hitTestable(), findsOneWidget);
      expect(find.text('Sucursal 1').hitTestable(), findsNothing);
    });

    testWidgets('over the field near the bottom edge', (tester) async {
      await pumpAt(tester, 740);
      await typeAndWaitForOptions(tester, 'suc');
      final field = tester.getRect(find.byType(TextFormField));
      final first = tester.getRect(find.text('Sucursal 1'));
      expect(first.bottom, lessThan(field.top));
      // Clear of the field's floating label (#589).
      expect(
        tester.getRect(find.byType(ListView)).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Item')).top),
      );
      expect(first.top, greaterThan(field.top - 340));
      expect(wholeOptions(tester), greaterThanOrEqualTo(4));
    });

    testWidgets('over the field when the keyboard takes the room below, in a '
        'dialog too', (tester) async {
      await pumpAt(tester, 400, inDialog: true, keyboard: 336);
      await typeAndWaitForOptions(tester, 'suc');
      expect(
        tester.getRect(find.text('Sucursal 1')).bottom,
        lessThan(tester.getRect(find.byType(TextFormField)).top),
      );
      expect(wholeOptions(tester), greaterThanOrEqualTo(4));
    });

    testWidgets('a list under the field ends above the keyboard', (
      tester,
    ) async {
      await pumpAt(tester, 190, inDialog: true, keyboard: 336);
      await typeAndWaitForOptions(tester, 'suc');
      final list = tester.getRect(
        find.ancestor(
          of: find.text('Sucursal 1'),
          matching: find.byType(ListView),
        ),
      );
      expect(
        list.top,
        greaterThan(tester.getRect(find.byType(TextFormField)).top),
      );
      expect(list.bottom, lessThanOrEqualTo(844 - 336));
    });
  });

  testWidgets('renders text-only options when neither optionImageUrl nor '
      'optionSubtitle is provided (unchanged existing behavior)', (
    tester,
  ) async {
    await pumpPicker(
      tester,
      optionsBuilder: (query) async => const [_Item(1, 'Widget')],
    );

    await typeAndWaitForOptions(tester, 'wid');

    expect(find.text('Widget'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    expect(find.byType(ProductPhoto), findsNothing);
  });

  testWidgets('a long suggestion stays on one line, with an ellipsis and a '
      'tooltip giving the whole name (#406)', (tester) async {
    const long =
        'ESMALTE ALQUIDALICO X-TRONG AMARILLO SOL 4LT EX-0777.40 '
        'ESMALTE ALQUIDALICO X-TRONG AMARILLO SOL 4LT EX-0777.40';
    await pumpPicker(
      tester,
      optionsBuilder: (query) async => const [_Item(1, long)],
    );

    await typeAndWaitForOptions(tester, 'esm');

    final text = tester.widget<Text>(find.text(long));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(
      find.ancestor(of: find.text(long), matching: find.byType(Tooltip)),
      findsOneWidget,
    );
    expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, long);
  });

  testWidgets('renders a ListTile with a thumbnail and subtitle when both '
      'optionImageUrl and optionSubtitle are provided', (tester) async {
    await pumpPicker(
      tester,
      optionsBuilder: (query) async => const [
        _Item(1, 'Widget', photo: 'http://test/widget.png', subtitle: 'SKU-1'),
      ],
      optionImageUrl: (item) => item.photo,
      optionSubtitle: (item) => item.subtitle,
    );

    await typeAndWaitForOptions(tester, 'wid');

    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Widget'), findsOneWidget);
    expect(find.text('SKU-1'), findsOneWidget);
    final photo = tester.widget<ProductPhoto>(find.byType(ProductPhoto));
    expect(photo.photoUrl, 'http://test/widget.png');
  });

  testWidgets(
    'renders the placeholder thumbnail for an option with no photo URL',
    (tester) async {
      await pumpPicker(
        tester,
        optionsBuilder: (query) async => const [
          _Item(1, 'Widget', subtitle: 'SKU-1'),
        ],
        optionSubtitle: (item) => item.subtitle,
      );

      await typeAndWaitForOptions(tester, 'wid');

      expect(find.byType(ListTile), findsOneWidget);
      final photo = tester.widget<ProductPhoto>(find.byType(ProductPhoto));
      expect(photo.photoUrl, isNull);
    },
  );

  testWidgets('selecting a rich option invokes onSelected with that option', (
    tester,
  ) async {
    _Item? selected;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        child: MaterialApp(
          home: Scaffold(
            body: CatalogEntityPicker<_Item>(
              label: 'Item',
              displayStringForOption: (item) => item.name,
              optionsBuilder: (query) async => const [
                _Item(1, 'Widget', subtitle: 'SKU-1'),
              ],
              onSelected: (item) => selected = item,
              optionSubtitle: (item) => item.subtitle,
            ),
          ),
        ),
      ),
    );

    await typeAndWaitForOptions(tester, 'wid');
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();

    expect(selected?.id, 1);
  });

  // spec 036 SC-008: changing the search-debounce setting changes this
  // picker's delay, from one place, with no field left on its own hardcoded
  // literal.
  testWidgets(
    'overriding inputDebounceProvider changes when options actually appear',
    (tester) async {
      const overriddenDebounce = Duration(milliseconds: 900);

      await pumpPicker(
        tester,
        overrides: [
          inputDebounceProvider.overrideWithValue(overriddenDebounce),
        ],
        optionsBuilder: (query) async => const [_Item(1, 'Widget')],
      );

      await tester.enterText(find.byType(TextFormField), 'wid');
      // Still short of the overridden (longer) delay: options must not have
      // arrived yet, proving the default 300ms is no longer in effect.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Widget'), findsNothing);

      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      expect(find.text('Widget'), findsOneWidget);
    },
  );
}
