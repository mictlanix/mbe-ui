import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/widgets/entity_status_controls.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  // A brand whose title face differs from its body face, as Casa Maestra's
  // Bitter titles do. Left to the dropdown's own default, the picked value
  // would render in the title face (#380).
  final theme = ThemeData(
    textTheme: const TextTheme(
      titleMedium: TextStyle(fontFamily: 'TitleFace'),
      bodyLarge: TextStyle(fontFamily: 'BodyFace'),
    ),
  );

  Widget host(Widget child) => MaterialApp(
    theme: theme,
    locale: const Locale('es', 'MX'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Column(
        children: [
          child,
          const TextField(key: Key('typed')),
        ],
      ),
    ),
  );

  testWidgets('the picked status renders in the body face, not the title '
      'face (#380)', (tester) async {
    await tester.pumpWidget(
      host(
        EntityStatusFormField(value: EntityStatus.active, onChanged: (_) {}),
      ),
    );

    final picked = tester.renderObject<RenderParagraph>(find.text('Activo'));
    expect(picked.text.style?.fontFamily, 'BodyFace');

    // The same face a typed value gets in the boxed field beside it.
    final typed = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('typed')),
        matching: find.byType(EditableText),
      ),
    );
    expect(typed.style.fontFamily, picked.text.style?.fontFamily);
  });
}
