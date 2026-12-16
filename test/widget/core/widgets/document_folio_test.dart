import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/document_folio.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// #337: a document's folio in a list — its serial, or a draft's marker and
/// internal number, or just the number when cancelled before a folio.
void main() {
  Future<void> pump(WidgetTester tester, DocumentFolio folio) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Center(child: folio)),
        ),
      );

  String text(WidgetTester tester) =>
      tester.widget<RecordIdText>(find.byKey(const Key('folio'))).text;

  testWidgets('a numbered document reads its serial, with no marker', (
    tester,
  ) async {
    await pump(
      tester,
      const DocumentFolio(
        id: 318,
        serial: 1043,
        isDraft: false,
        textKey: Key('folio'),
      ),
    );

    expect(text(tester), '1043');
    expect(find.byIcon(Icons.edit_note), findsNothing);
  });

  testWidgets('a draft that kept its folio reads the folio, with no marker', (
    tester,
  ) async {
    await pump(
      tester,
      const DocumentFolio(
        id: 228,
        serial: 569,
        isDraft: true,
        textKey: Key('folio'),
      ),
    );

    expect(text(tester), '569');
    expect(find.byIcon(Icons.edit_note), findsNothing);
  });

  testWidgets('a draft reads the marker and #id, and says "Borrador" on '
      'hover and to screen readers', (tester) async {
    await pump(
      tester,
      const DocumentFolio(
        id: 32086,
        serial: null,
        isDraft: true,
        textKey: Key('folio'),
      ),
    );

    expect(text(tester), '#32086');
    expect(find.byIcon(Icons.edit_note), findsOneWidget);
    expect(find.byTooltip('Borrador'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.edit_note)).semanticLabel,
      'Borrador',
    );
  });

  testWidgets('cancelled before a folio reads just #id', (tester) async {
    await pump(
      tester,
      const DocumentFolio(
        id: 32083,
        serial: null,
        isDraft: false,
        textKey: Key('folio'),
      ),
    );

    expect(text(tester), '#32083');
    expect(find.byIcon(Icons.edit_note), findsNothing);
  });

  // An identifier is not a figure: it starts at the cell's leading edge,
  // like the sales lists' numbers (constitution §VI, #469).
  for (final (name, serial, isDraft) in [
    ('a folio', 1043, false),
    ('a draft', null, true),
  ]) {
    testWidgets('$name starts at the leading edge of a wide cell (#469)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                key: const Key('cell'),
                width: 300,
                child: DocumentFolio(
                  id: 32086,
                  serial: serial,
                  isDraft: isDraft,
                  textKey: const Key('folio'),
                ),
              ),
            ),
          ),
        ),
      );

      final cell = tester.getRect(find.byKey(const Key('cell')));
      final shown = isDraft
          ? find.byIcon(Icons.edit_note)
          : find.descendant(
              of: find.byKey(const Key('folio')),
              matching: find.byType(RichText),
            );
      final paragraph = isDraft
          ? null
          : tester.renderObject<RenderParagraph>(shown);
      // The text's first glyph, or the draft marker, sits at the cell's start.
      final left = paragraph == null
          ? tester.getRect(shown).left
          : tester.getTopLeft(shown).dx +
                paragraph
                    .getBoxesForSelection(
                      const TextSelection(baseOffset: 0, extentOffset: 1),
                    )
                    .first
                    .left;
      expect(left, closeTo(cell.left, 1));
    });
  }
}
