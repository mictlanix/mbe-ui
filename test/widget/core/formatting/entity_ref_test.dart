import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// #429: a related record the user can't read is named by kind and number.
void main() {
  Future<void> pump(WidgetTester tester, Locale locale, EntityKind kind) =>
      tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) =>
                Text(entityRef(AppLocalizations.of(context)!, kind, 12)),
          ),
        ),
      );

  testWidgets('English names the kind before the number', (tester) async {
    await pump(tester, const Locale('en'), EntityKind.warehouse);
    expect(find.text('Warehouse #12'), findsOneWidget);
    await pump(tester, const Locale('en'), EntityKind.facility);
    expect(find.text('Facility #12'), findsOneWidget);
  });

  testWidgets('Spanish names the kind before the number', (tester) async {
    await pump(tester, const Locale('es'), EntityKind.warehouse);
    expect(find.text('Almacén #12'), findsOneWidget);
    await pump(tester, const Locale('es'), EntityKind.facility);
    expect(find.text('Instalación #12'), findsOneWidget);
  });

  test('every kind has its own word in both languages', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final other = l10n.entityRefLabel('other', '1');
      for (final kind in EntityKind.values) {
        expect(
          entityRef(l10n, kind, 1),
          isNot(other),
          reason: '${kind.name} falls through to "other" in $locale',
        );
      }
    }
  });
}
