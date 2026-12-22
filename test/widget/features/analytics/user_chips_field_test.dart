import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/analytics/presentation/views/user_chips_field.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_repository.dart';

import 'analytics_harness.dart';

class _MockUsers extends Mock implements UserRepository {}

UserSummary _u(String id) => UserSummary(
  userId: id,
  email: '$id@example.com',
  administrator: false,
  status: EntityStatus.active,
);

/// Spec 092 T022: the administrators-only user picker.
void main() {
  late AnalyticsHarness harness;
  late _MockUsers users;
  late List<String> value;

  setUp(() {
    harness = AnalyticsHarness();
    users = _MockUsers();
    value = const [];
    when(
      () => users.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
      ),
    ).thenAnswer(
      (_) async => UserListResult(
        items: [_u('analyst'), _u('ana'), _u('beto')],
        total: 3,
      ),
    );
  });

  Future<void> pump(WidgetTester tester, {required bool admin}) =>
      harness.pumpChild(
        tester,
        StatefulBuilder(
          builder: (context, setState) => UserChipsField(
            key: const Key('field'),
            label: 'Compartir con',
            value: value,
            keyPrefix: 'share',
            onChanged: (v) => setState(() => value = v),
          ),
        ),
        who: admin ? AnalyticsHarness.admin() : AnalyticsHarness.user(),
        extraOverrides: [userRepositoryProvider.overrideWithValue(users)],
      );

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextFormField), text);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  testWidgets('absent, not disabled, for a non-administrator', (tester) async {
    await pump(tester, admin: false);
    expect(find.text('Compartir con'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('search and select adds a chip; the signed-in user is never '
      'offered; the chip removes', (tester) async {
    await pump(tester, admin: true);
    await type(tester, 'a');
    verify(
      () => users.list(search: 'a', status: EntityStatus.active),
    ).called(1);
    expect(find.text('analyst'), findsNothing); // the signed-in user
    await tester.tap(find.text('ana'));
    await tester.pumpAndSettle();
    expect(value, ['ana']);
    expect(key('share_ana'), findsOneWidget);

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
