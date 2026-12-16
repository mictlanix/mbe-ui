import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_link.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    TextDirection direction = TextDirection.ltr,
  }) async {
    final base = AppTheme.of(const BrandConfig(displayName: 'X')).light;
    await tester.pumpWidget(
      MaterialApp(
        theme: base,
        builder: (context, child) => Theme(
          data: DesignTheme.forTier(Theme.of(context), LayoutTier.expanded),
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: Scaffold(body: child),
      ),
    );
  }

  Widget leading(Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    child: Padding(padding: const EdgeInsets.all(40), child: child),
  );

  testWidgets('the highlight hugs the label with an even gap (#461)', (
    tester,
  ) async {
    await pump(tester, leading(RecordLink(label: '60', onPressed: () {})));

    final button = tester.getRect(find.byType(TextButton));
    final text = tester.getRect(find.text('60'));
    // Not Material's 64-wide minimum: the label plus the small gap.
    expect(button.width, lessThan(64));
    expect(button.width, closeTo(text.width + 2 * 4, 0.5));
    expect(text.left - button.left, closeTo(button.right - text.right, 0.5));
    expect(text.left - button.left, greaterThan(0));
  });

  testWidgets('the label sits where plain text would, not shifted by the '
      'gap', (tester) async {
    await pump(
      tester,
      leading(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('11097', key: Key('plain')),
            RecordLink(label: '11097', onPressed: () {}),
          ],
        ),
      ),
    );

    final plain = tester.getTopLeft(find.byKey(const Key('plain'))).dx;
    final link = tester.getTopLeft(
      find.descendant(
        of: find.byType(RecordLink),
        matching: find.text('11097'),
      ),
    );
    expect(link.dx, closeTo(plain, 0.5));
  });

  testWidgets('right-to-left keeps the label on the leading edge', (
    tester,
  ) async {
    await pump(
      tester,
      leading(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('11097', key: Key('plain')),
            RecordLink(label: '11097', onPressed: () {}),
          ],
        ),
      ),
      direction: TextDirection.rtl,
    );

    final plain = tester.getTopRight(find.byKey(const Key('plain'))).dx;
    final link = tester.getTopRight(
      find.descendant(
        of: find.byType(RecordLink),
        matching: find.text('11097'),
      ),
    );
    expect(link.dx, closeTo(plain, 0.5));
  });

  testWidgets('in a table the number lines up with its column header', (
    tester,
  ) async {
    await pump(
      tester,
      DataTableView<int>(
        shrinkWrap: true,
        rows: const [11097],
        columns: [
          DataTableColumn<int>(
            label: 'Order',
            cellBuilder: (context, id) =>
                RecordLink(label: '$id', onPressed: () {}),
          ),
          DataTableColumn<int>.text(label: 'Other', text: (_) => 'x'),
        ],
      ),
    );

    final header = tester.getTopLeft(find.text('Order')).dx;
    final number = tester.getTopLeft(find.text('11097')).dx;
    expect(number, closeTo(header, 0.5));
  });

  testWidgets('mono sets the recordId font and keeps the link color', (
    tester,
  ) async {
    await pump(
      tester,
      leading(
        RecordLink(
          label: '60',
          mono: true,
          labelKey: const Key('label'),
          onPressed: () {},
        ),
      ),
    );

    final label = find.descendant(
      of: find.byKey(const Key('label')),
      matching: find.byType(Text),
    );
    final style = tester.widget<Text>(label).style!;
    expect(style.fontFamily, TypeRoles.monoFamily);
    // The button's link color, as for a plain label.
    final inherited = DefaultTextStyle.of(tester.element(label)).style;
    expect(style.color, inherited.color);
    expect(style.fontSize, inherited.fontSize);
  });

  testWidgets('a color override reaches the label', (tester) async {
    await pump(
      tester,
      leading(
        RecordLink(
          label: '#7',
          color: const Color(0xFF123456),
          onPressed: () {},
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('#7'));
    expect(text.style!.color, const Color(0xFF123456));
  });

  testWidgets('a tap calls onPressed', (tester) async {
    var taps = 0;
    await pump(
      tester,
      leading(
        RecordLink(
          key: const Key('link'),
          label: '60',
          onPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('link')));
    expect(taps, 1);
  });
}
