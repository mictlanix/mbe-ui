import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/app.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/auth/presentation/login/login_screen.dart';

class _PendingAuth extends AuthNotifier {
  _PendingAuth(this.session);

  final Completer<AuthState> session;

  @override
  Future<AuthState> build() => session.future;
}

void main() {
  testWidgets('App renders a redirect-only shell', (WidgetTester tester) async {
    // App reads UserDisplayPreferencesController (spec 027), which reads
    // sharedPreferencesProvider — unimplemented by default (main.dart seeds
    // it before runApp), so every test pumping the real App must override
    // it, matching main.dart's own setup.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const App(),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);

    // Flutter's own texts, such as a table's counter, group numbers as the
    // app's formatters do: es-MX, not Spain's "10.978" (#581).
    final context = tester.element(find.byType(Scaffold).first);
    expect(MaterialLocalizations.of(context).formatDecimal(10978), '10,978');
  });

  // #503: with the session still loading no facility or right is known, and a
  // screen took that for a user without one.
  testWidgets('no screen is built until the stored session is read', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final session = Completer<AuthState>();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(() => _PendingAuth(session)),
        ],
        child: const App(),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('session_restoring')), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    session.complete(const AuthState.unauthenticated());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session_restoring')), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
