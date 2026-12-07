import 'package:flutter/material.dart';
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
}
