import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/branding/semantic_colors.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';

import '../../../golden/golden_harness.dart';

const _closeKey = Key('responsive_dialog_close');
const _primaryKey = Key('primary');
const _secondaryKey = Key('secondary');

/// A spinner animates forever, so `pumpAndSettle` would time out while busy.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Pumps a page with an "Open" button that shows a [ResponsiveDialog] through
/// [showResponsiveDialog], then opens it, so the real route and barrier
/// behaviour is exercised.
Future<void> _open(
  WidgetTester tester, {
  required double width,
  bool dismissible = true,
  bool busy = false,
  VoidCallback? onPrimary,
  bool withSecondary = true,
  String title = 'Send quote',
  bool compactActionBelow = false,
  bool destructive = false,
}) async {
  await pumpGoldenScenario(
    tester,
    Builder(
      builder: (context) => ElevatedButton(
        onPressed: () => showResponsiveDialog<void>(
          context,
          builder: (_) => ResponsiveDialog(
            title: title,
            body: const Text('Dialog body'),
            dismissible: dismissible,
            compactActionBelow: compactActionBelow,
            primaryAction: ResponsiveDialogAction(
              key: _primaryKey,
              label: 'Send',
              busy: busy,
              destructive: destructive,
              onPressed: onPrimary,
            ),
            secondaryAction: withSecondary
                ? ResponsiveDialogAction(
                    key: _secondaryKey,
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
          ),
        ),
        child: const Text('Open'),
      ),
    ),
    brightness: Brightness.light,
    width: width,
  );
  await tester.tap(find.text('Open'));
  await _settle(tester);
}

bool Function() _isOpen(WidgetTester tester) =>
    () => find.byType(ResponsiveDialog).evaluate().isNotEmpty;

void main() {
  setUpAll(loadGoldenFonts);

  group('wide surface', () {
    testWidgets('renders a plain Dialog with title, body and action row', (
      tester,
    ) async {
      await _open(tester, width: 1024, onPrimary: () {});

      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(dialog.insetPadding, isNot(EdgeInsets.zero));
      expect(find.byKey(const Key('responsive_dialog_title')), findsOneWidget);
      expect(find.text('Send quote'), findsOneWidget);
      expect(find.text('Dialog body'), findsOneWidget);
      expect(find.byKey(_closeKey), findsNothing);

      final secondary = tester.getTopLeft(find.byKey(_secondaryKey));
      final primary = tester.getTopLeft(find.byKey(_primaryKey));
      expect(secondary.dx, lessThan(primary.dx));
      expect(secondary.dy, primary.dy);
    });
  });

  group('compact surface', () {
    testWidgets('a long title wraps over as many lines as it needs instead '
        'of cutting the folio at its end, at the largest text size (#330)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Too long for two lines beside the action at 360 px.
      const title = 'Rechazar orden de entrega 12005 · CASA MAESTRA ZUMPANGO';
      await _open(tester, width: 360, title: title);

      final paragraph = tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: find.byKey(const Key('responsive_dialog_title')),
              matching: find.byType(RichText),
            )
            .first,
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      // It needed the second line: one line would have cut it.
      expect(
        paragraph.size.height,
        greaterThan(paragraph.getMinIntrinsicHeight(double.infinity) * 1.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('compactActionBelow puts the primary action under the body '
        'as a full-width button, and leaves the bar to the title', (
      tester,
    ) async {
      var taps = 0;
      await _open(
        tester,
        width: 500,
        compactActionBelow: true,
        onPrimary: () => taps++,
      );

      expect(tester.widget(find.byKey(_primaryKey)), isA<FilledButton>());
      expect(find.byType(TextButton), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(_primaryKey)).dy,
        greaterThan(tester.getBottomLeft(find.text('Dialog body')).dy),
      );
      expect(
        tester.getSize(find.byKey(_primaryKey)).width,
        tester.getSize(find.text('Dialog body')).width,
      );
      await tester.tap(find.byKey(_primaryKey));
      expect(taps, 1);
    });

    testWidgets('a destructive primary action is filled in the error '
        'colour', (tester) async {
      await _open(
        tester,
        width: 500,
        compactActionBelow: true,
        destructive: true,
        onPrimary: () {},
      );
      final context = tester.element(find.byKey(_primaryKey));
      final error = Theme.of(context).colorScheme.error;
      final onError = Theme.of(context).colorScheme.onError;
      final button = tester.widget<FilledButton>(find.byKey(_primaryKey));
      expect(button.style!.backgroundColor!.resolve({}), error);
      expect(button.style!.foregroundColor!.resolve({}), onError);
    });

    testWidgets('a disabled destructive action is not pressable', (
      tester,
    ) async {
      await _open(
        tester,
        width: 500,
        compactActionBelow: true,
        destructive: true,
      );
      final disabled = tester.widget<FilledButton>(find.byKey(_primaryKey));
      expect(disabled.onPressed, isNull);
    });

    testWidgets('its background covers the bars, its content stays between '
        'them, and the keyboard pushes it up (#520)', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      await _open(tester, width: 500, onPrimary: () {});

      final background = find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first;
      final ratio = tester.view.devicePixelRatio;
      expect(tester.getRect(background), const Rect.fromLTWH(0, 0, 500, 900));
      expect(
        tester.getTopLeft(find.byKey(_closeKey)).dy,
        greaterThanOrEqualTo(47 / ratio),
      );

      tester.view.viewInsets = FakeViewPadding(bottom: 300 * ratio);
      await _settle(tester);
      expect(
        tester.getBottomLeft(find.text('Dialog body')).dy,
        lessThanOrEqualTo(600),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders full screen with the primary action in the top bar', (
      tester,
    ) async {
      await _open(tester, width: 500, onPrimary: () {});

      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(dialog.insetPadding, EdgeInsets.zero);
      expect(tester.getSize(find.byType(Dialog)), const Size(500, 900));

      final close = tester.getCenter(find.byKey(_closeKey));
      final title = tester.getCenter(find.text('Send quote'));
      final primary = tester.getCenter(find.byKey(_primaryKey));
      expect(close.dx, lessThan(title.dx));
      expect(title.dx, lessThan(primary.dx));
      // All three share the top bar, well above the body's bottom.
      expect(primary.dy, lessThan(100));
      expect(close.dy, primary.dy);
      expect(find.byType(TextButton), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byKey(_secondaryKey), findsNothing);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Dialog body'), findsOneWidget);
    });

    testWidgets('draws the 3px accent rule under the header (spec 077 '
        'FR-017); the wide dialog has none', (tester) async {
      await _open(tester, width: 500, onPrimary: () {});
      final rule = find.byKey(const Key('responsive_dialog_header_rule'));
      expect(rule, findsOneWidget);
      expect(tester.getSize(rule).height, 3);
      expect(
        tester.widget<Container>(rule).color,
        Theme.of(tester.element(rule)).extension<SemanticColors>()!.accent,
      );

      await _open(tester, width: 1000, onPrimary: () {});
      expect(rule, findsNothing);
    });

    testWidgets('the close control closes the dialog', (tester) async {
      await _open(tester, width: 500, onPrimary: () {});

      await tester.tap(find.byKey(_closeKey));
      await _settle(tester);

      expect(_isOpen(tester)(), isFalse);
    });
  });

  group('primary action', () {
    for (final width in [1024.0, 500.0]) {
      final label = width > 600 ? 'wide' : 'compact';

      testWidgets('busy shows a spinner and disables it ($label)', (
        tester,
      ) async {
        var pressed = 0;
        await _open(
          tester,
          width: width,
          busy: true,
          onPrimary: () => pressed++,
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Send'), findsOneWidget);
        final button = tester.widget<ButtonStyleButton>(
          find.byKey(_primaryKey),
        );
        expect(button.onPressed, isNull);
        await tester.tap(find.byKey(_primaryKey), warnIfMissed: false);
        expect(pressed, 0);
      });

      testWidgets('not busy shows no spinner and fires onPressed ($label)', (
        tester,
      ) async {
        var pressed = 0;
        await _open(tester, width: width, onPrimary: () => pressed++);

        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.tap(find.byKey(_primaryKey));
        expect(pressed, 1);
      });

      testWidgets('a null onPressed disables it ($label)', (tester) async {
        await _open(tester, width: width);

        final button = tester.widget<ButtonStyleButton>(
          find.byKey(_primaryKey),
        );
        expect(button.onPressed, isNull);
      });
    }
  });

  group('dismissible: false', () {
    for (final width in [1024.0, 500.0]) {
      final label = width > 600 ? 'wide' : 'compact';

      testWidgets('Escape, back and the barrier do not pop ($label)', (
        tester,
      ) async {
        await _open(tester, width: width, dismissible: false, busy: true);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _settle(tester);
        expect(_isOpen(tester)(), isTrue, reason: 'Escape');

        await tester.binding.handlePopRoute();
        await _settle(tester);
        expect(_isOpen(tester)(), isTrue, reason: 'back');

        await tester.tapAt(const Offset(2, 2));
        await _settle(tester);
        expect(_isOpen(tester)(), isTrue, reason: 'barrier');
      });
    }

    testWidgets('disables the compact close control', (tester) async {
      await _open(tester, width: 500, dismissible: false, busy: true);

      final close = tester.widget<IconButton>(find.byKey(_closeKey));
      expect(close.onPressed, isNull);
    });

    testWidgets('disables the wide secondary action', (tester) async {
      await _open(tester, width: 1024, dismissible: false, busy: true);

      final secondary = tester.widget<ButtonStyleButton>(
        find.byKey(_secondaryKey),
      );
      expect(secondary.onPressed, isNull);
      await tester.tap(find.byKey(_secondaryKey), warnIfMissed: false);
      await _settle(tester);
      expect(_isOpen(tester)(), isTrue);
    });
  });

  group('dismissible: true', () {
    for (final width in [1024.0, 500.0]) {
      final label = width > 600 ? 'wide' : 'compact';

      testWidgets('Escape closes it ($label)', (tester) async {
        await _open(tester, width: width, onPrimary: () {});

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _settle(tester);

        expect(_isOpen(tester)(), isFalse);
      });

      testWidgets('back closes it ($label)', (tester) async {
        await _open(tester, width: width, onPrimary: () {});

        await tester.binding.handlePopRoute();
        await _settle(tester);

        expect(_isOpen(tester)(), isFalse);
      });
    }

    testWidgets('a tap on the barrier closes the wide dialog', (tester) async {
      await _open(tester, width: 1024, onPrimary: () {});

      await tester.tapAt(const Offset(2, 2));
      await _settle(tester);

      expect(_isOpen(tester)(), isFalse);
    });

    testWidgets('the wide secondary action closes it', (tester) async {
      await _open(tester, width: 1024, onPrimary: () {});

      await tester.tap(find.byKey(_secondaryKey));
      await _settle(tester);

      expect(_isOpen(tester)(), isFalse);
    });
  });
}
