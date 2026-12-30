import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/product_photo.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/views/user_chips_field.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import 'analytics_harness.dart';

/// Spec 092 T022: the user picker, for everyone since mbe-api#400.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  late List<String> value;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository();
    value = const [];
  });

  Future<void> pump(
    WidgetTester tester, {
    bool admin = false,
    bool offerMe = false,
  }) => harness.pumpChild(
    tester,
    StatefulBuilder(
      builder: (context, setState) => UserChipsField(
        key: const Key('field'),
        viewId: 7,
        label: 'Compartir con',
        value: value,
        keyPrefix: 'share',
        offerMe: offerMe,
        onChanged: (v) => setState(() => value = v),
      ),
    ),
    who: admin ? AnalyticsHarness.admin() : AnalyticsHarness.user(),
    extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
  );

  Future<void> type(WidgetTester tester, String text, {Finder? of}) async {
    final field = find.byType(TextFormField);
    await tester.enterText(
      of == null ? field : find.descendant(of: of, matching: field),
      text,
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  for (final admin in [true, false]) {
    testWidgets('search and select adds a chip; the signed-in user is not '
        'offered; the chip removes (administrator: $admin)', (tester) async {
      await pump(tester, admin: admin);
      await type(tester, 'a');
      // The server is asked who may receive this very view.
      expect(fake.calls.last, 'listRecipients 7 a');
      expect(find.text('Beto Díaz'), findsOneWidget);
      expect(find.text('analyst'), findsNothing); // the signed-in user
      await tester.tap(find.text('ana'));
      await tester.pumpAndSettle();
      expect(value, ['ana']);

      // A chosen user is not offered again.
      await type(tester, 'a');
      expect(
        find.descendant(of: find.byType(ListView), matching: find.text('ana')),
        findsNothing,
      );
      await tester.tap(find.text('beto'));
      await tester.pumpAndSettle();
      expect(value, ['ana', 'beto']);

      tester.widget<InputChip>(key('share_ana')).onDeleted!();
      await tester.pumpAndSettle();
      expect(value, ['beto']);
      expect(key('share_ana'), findsNothing);
    });
  }

  testWidgets('after a choice the focus stays in the field, not in the one '
      'before it (#640)', (tester) async {
    final name = FocusNode();
    addTearDown(name.dispose);
    await harness.pumpChild(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            TextField(key: const Key('name'), focusNode: name),
            UserChipsField(
              viewId: 7,
              label: 'Compartir con',
              value: value,
              keyPrefix: 'share',
              onChanged: (v) => setState(() => value = v),
            ),
          ],
        ),
      ),
      who: AnalyticsHarness.user(),
      extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    );
    EditableText field() => tester.widget(
      find.descendant(
        of: find.byType(UserChipsField),
        matching: find.byType(EditableText),
      ),
    );
    await tester.tap(key('name'));
    await tester.pump();
    for (final id in ['ana', 'beto']) {
      await type(tester, 'a', of: find.byType(UserChipsField));
      await tester.tap(find.text(id));
      await tester.pumpAndSettle();
      expect(name.hasFocus, isFalse);
      expect(field().focusNode.hasFocus, isTrue);
      expect(field().controller.text, isEmpty);
    }
    expect(value, ['ana', 'beto']);

    // Removing a user leaves the search as it is.
    await type(tester, 'xyz', of: find.byType(UserChipsField));
    tester.widget<InputChip>(key('share_ana')).onDeleted!();
    await tester.pumpAndSettle();
    expect(field().focusNode.hasFocus, isTrue);
    expect(field().controller.text, 'xyz');
  });

  testWidgets('a send may go to the signed-in user too', (tester) async {
    await pump(tester, offerMe: true);
    await type(tester, 'a');
    await tester.tap(find.text('analyst'));
    await tester.pumpAndSettle();
    expect(value, ['analyst']);
  });

  testWidgets('a failed search says so, and the next one clears it', (
    tester,
  ) async {
    fake.alwaysFail['listRecipients'] = const AppError.server();
    await pump(tester);
    await type(tester, 'a');
    expect(find.text('No se pudo buscar usuarios.'), findsOneWidget);
    fake.alwaysFail.clear();
    await type(tester, 'an');
    expect(find.text('No se pudo buscar usuarios.'), findsNothing);
  });

  testWidgets('each user leads with a person, not a product (#567)', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'a');
    final options = find.byType(ListTile);
    expect(options, findsWidgets);
    expect(
      find.descendant(of: options, matching: find.byIcon(Icons.person_outline)),
      findsNWidgets(options.evaluate().length),
    );
    expect(find.byType(ProductPhoto), findsNothing);
  });
}
