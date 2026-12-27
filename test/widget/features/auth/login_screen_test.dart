import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbe_ui/features/auth/presentation/login/login_branding_pane.dart';
import 'package:mbe_ui/features/auth/presentation/login/login_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

const _user = User(
  userId: 'admin',
  email: 'admin@example.com',
  administrator: true,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
);

class MockAuthRepository extends Mock implements AuthRepository {}

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockAuthRepository authRepository;
  late MockTokenStorage tokenStorage;

  setUp(() {
    authRepository = MockAuthRepository();
    tokenStorage = MockTokenStorage();
    when(() => tokenStorage.read()).thenAnswer((_) async => null);
    when(() => tokenStorage.write(any())).thenAnswer((_) async {});
    when(() => tokenStorage.clear()).thenAnswer((_) async {});
  });

  Future<void> pumpLoginScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    // Let `AuthNotifier.build()`'s session restore resolve.
    await tester.pump();
  }

  testWidgets('shows a required-field error for each empty field', (
    tester,
  ) async {
    await pumpLoginScreen(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Required'), findsNWidgets(2));
    verifyNever(
      () => authRepository.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('shows a single generic error on invalid credentials (FR-008)', (
    tester,
  ) async {
    when(
      () => authRepository.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AppError.auth());

    await pumpLoginScreen(tester);

    await tester.enterText(
      find.byKey(const Key('login_username_field')),
      'jdoe',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrong',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Invalid username or password.'), findsOneWidget);
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('shows the same generic error on a 422 response', (tester) async {
    when(
      () => authRepository.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const AppError.validation([
        FieldError(
          loc: ['body', 'username'],
          msg: 'field required',
          type: 'missing',
        ),
      ]),
    );

    await pumpLoginScreen(tester);

    await tester.enterText(
      find.byKey(const Key('login_username_field')),
      'jdoe',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrong',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Invalid username or password.'), findsOneWidget);
    expect(find.text('field required'), findsNothing);
  });

  testWidgets(
    'shows the branding pane beside the form on wide layouts (spec 019 FR-014)',
    (tester) async {
      await pumpLoginScreen(tester);

      expect(find.byType(LoginBrandingPane), findsOneWidget);
      // The existing form is still present, unaffected by the new pane.
      expect(find.byKey(const Key('login_username_field')), findsOneWidget);
      expect(find.byKey(const Key('login_password_field')), findsOneWidget);
    },
  );

  group('password managers (#569)', () {
    List<Object?> autofillFinishes(WidgetTester tester) => [
      for (final call in tester.testTextInput.log)
        if (call.method == 'TextInput.finishAutofillContext') call.arguments,
    ];

    Future<void> signIn(WidgetTester tester) async {
      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'jdoe',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'secret',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('fills both fields in one step without signing in', (
      tester,
    ) async {
      when(
        () => authRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AppError.auth());
      await pumpLoginScreen(tester);
      await tester.showKeyboard(find.byKey(const Key('login_username_field')));

      final fields =
          (tester.testTextInput.setClientArgs!['fields'] as List<Object?>)
              .cast<Map<String, Object?>>()
              .map((f) => f['autofill']! as Map<String, Object?>)
              .toList();
      String idOf(String hint) =>
          fields.singleWhere(
                (f) => (f['hints']! as List<Object?>).contains(hint),
              )['uniqueIdentifier']!
              as String;
      Map<String, Object?> value(String text) =>
          TextEditingValue(text: text).toJSON();

      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.textInput.name,
        SystemChannels.textInput.codec.encodeMethodCall(
          MethodCall('TextInputClient.updateEditingStateWithTag', [
            -1,
            {
              idOf(AutofillHints.username): value('jdoe'),
              idOf(AutofillHints.password): value('secret'),
            },
          ]),
        ),
        (_) {},
      );
      await tester.pump();

      expect(find.text('jdoe'), findsOneWidget);
      verifyNever(
        () => authRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      verify(
        () => authRepository.login(username: 'jdoe', password: 'secret'),
      ).called(1);
    });

    testWidgets('a successful sign-in offers to save, once', (tester) async {
      when(
        () => authRepository.login(username: 'jdoe', password: 'secret'),
      ).thenAnswer((_) async => 'token');
      when(() => authRepository.me()).thenAnswer((_) async => _user);
      await pumpLoginScreen(tester);

      await signIn(tester);

      expect(autofillFinishes(tester), [true]);
    });

    testWidgets('a failed sign-in never offers to save, not even on leaving', (
      tester,
    ) async {
      when(
        () => authRepository.login(username: 'jdoe', password: 'secret'),
      ).thenThrow(const AppError.auth());
      await pumpLoginScreen(tester);

      await signIn(tester);
      expect(autofillFinishes(tester), isEmpty);

      await tester.pumpWidget(const SizedBox());
      expect(autofillFinishes(tester), [false]);
    });
  });
}
