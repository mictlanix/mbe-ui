import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/config/app_settings.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/config/formatting_settings.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/user_menu_button.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbe_ui/features/auth/presentation/login/login_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockTokenStorage extends Mock implements TokenStorage {}

const _user = User(
  userId: 'admin',
  email: 'admin@example.com',
  administrator: true,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required String version,
    String? token,
  }) async {
    final auth = _MockAuthRepository();
    final storage = _MockTokenStorage();
    when(() => storage.read()).thenAnswer((_) async => token);
    when(() => auth.me()).thenAnswer((_) async => _user);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          tokenStorageProvider.overrideWithValue(storage),
          appSettingsProvider.overrideWithValue(
            AppSettings(
              apiBaseUrl: 'https://api.test',
              photosBaseUrl: 'https://api.test',
              posDefaultCustomerId: 1,
              brand: BrandConfig.fromEnvironment(),
              defaultLocale: const Locale('es', 'MX'),
              formatting: FormattingSettings.fromEnvironment(),
              appVersion: version,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the sign-in screen shows the version', (tester) async {
    await pump(tester, const LoginScreen(), version: '1.0.0 (521933)');
    expect(find.text('Versión 1.0.0 (521933)'), findsOneWidget);
  });

  testWidgets('the user menu shows the version', (tester) async {
    await pump(
      tester,
      const Scaffold(body: UserMenuButton()),
      version: '1.0.0 (521933)',
      token: 'token',
    );
    await tester.tap(find.byKey(const Key('user_menu_button')));
    await tester.pumpAndSettle();
    expect(find.text('Versión 1.0.0 (521933)'), findsOneWidget);
  });

  testWidgets('a build without a version shows nothing', (tester) async {
    await pump(tester, const LoginScreen(), version: '');
    expect(find.byKey(const Key('app_version_text')), findsNothing);
  });
}
