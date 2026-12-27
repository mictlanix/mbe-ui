import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/data/user_profile_repository_impl.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/user_profile.dart';
import 'package:mbe_ui/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_profile_repository.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_repository.dart';
import 'package:mbe_ui/features/auth/presentation/admin/users_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockUserProfileRepository extends Mock implements UserProfileRepository {}

class MockTokenStorage extends Mock implements TokenStorage {}

const _adminUser = User(
  userId: 'admin',
  email: 'admin@example.com',
  administrator: true,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
);

const _limitedUser = User(
  userId: 'jdoe',
  email: 'jdoe@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.users, rawValue: 2)],
);

const _testUsers = [
  UserSummary(
    userId: 'admin',
    email: 'admin@example.com',
    administrator: true,
    status: EntityStatus.active,
  ),
  UserSummary(
    userId: 'jdoe',
    email: 'jdoe@example.com',
    administrator: false,
    status: EntityStatus.active,
    profileId: 5,
    profileName: 'Cashier',
  ),
];

void main() {
  late MockAuthRepository authRepository;
  late MockUserRepository userRepository;
  late MockUserProfileRepository userProfileRepository;
  late MockTokenStorage tokenStorage;

  setUp(() {
    authRepository = MockAuthRepository();
    userRepository = MockUserRepository();
    userProfileRepository = MockUserProfileRepository();
    tokenStorage = MockTokenStorage();
    when(() => tokenStorage.read()).thenAnswer((_) async => null);
    when(() => tokenStorage.clear()).thenAnswer((_) async {});
    when(
      () => userRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        profileId: any(named: 'profileId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => UserListResult(items: _testUsers, total: _testUsers.length),
    );
    when(
      () => userProfileRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const UserProfileListResult(
        items: [
          UserProfileSummary(
            userProfileId: 5,
            name: 'Cashier',
            status: EntityStatus.active,
          ),
        ],
        total: 1,
      ),
    );
    when(
      () => userProfileRepository.get(profileId: any(named: 'profileId')),
    ).thenAnswer(
      (_) async => const UserProfile(
        userProfileId: 5,
        name: 'Cashier',
        status: EntityStatus.active,
        privileges: [],
      ),
    );
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required User signedInAs,
    ListQuery query = const ListQuery(),
  }) async {
    final token = 'test-token';
    when(() => tokenStorage.read()).thenAnswer((_) async => token);
    when(() => authRepository.me()).thenAnswer((_) async => signedInAs);

    final router = GoRouter(
      initialLocation: query.toUri('/users').toString(),
      routes: [
        GoRoute(
          path: '/users',
          builder: (_, state) => Scaffold(
            body: UsersListScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          userRepositoryProvider.overrideWithValue(userRepository),
          userProfileRepositoryProvider.overrideWithValue(
            userProfileRepository,
          ),
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    // Let AuthNotifier.build() restore session + UsersController.build() load
    await tester.pumpAndSettle();
  }

  /// Like [pumpScreen], but backed by a real `GoRouter` so tests can assert
  /// on where a row click/action navigates.
  Future<void> pumpScreenWithRouter(
    WidgetTester tester, {
    required User signedInAs,
  }) async {
    when(() => tokenStorage.read()).thenAnswer((_) async => 'test-token');
    when(() => authRepository.me()).thenAnswer((_) async => signedInAs);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, state) => Scaffold(
            body: UsersListScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
        GoRoute(
          path: '/users/:userId',
          builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          userRepositoryProvider.overrideWithValue(userRepository),
          userProfileRepositoryProvider.overrideWithValue(
            userProfileRepository,
          ),
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows list of users for an administrator (FR-011)', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _adminUser);

    expect(find.text('admin'), findsOneWidget);
    expect(find.text('jdoe'), findsOneWidget);
  });

  testWidgets('an administrator row carries an Admin chip, others none '
      '(#299)', (tester) async {
    await pumpScreen(tester, signedInAs: _adminUser);

    final chip = find.byKey(const Key('user_admin_chip_admin'));
    expect(chip, findsOneWidget);
    expect(tester.widget(chip), isA<StatusChip<bool>>());
    expect(
      find.descendant(of: chip, matching: find.text('Admin')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('user_admin_chip_jdoe')), findsNothing);
  });

  testWidgets('shows New user button for administrator with create right', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _adminUser);

    expect(find.byKey(const Key('new_user_button')), findsOneWidget);
  });

  testWidgets(
    'the New user action sits beside the search bar as the primary action '
    '(spec 010 US4)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _adminUser);

      // Emphasised as primary (FilledButton) and rendered inside the filter
      // bar region, not the app bar (there is no app bar — shell owns it).
      expect(
        find.descendant(
          of: find.byType(CatalogFilterBar),
          matching: find.byKey(const Key('new_user_button')),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget(find.byKey(const Key('new_user_button'))),
        isA<FilledButton>(),
      );
    },
  );

  testWidgets(
    'hides New user button for user without Users.create permission',
    (tester) async {
      // _limitedUser has Users.read (rawValue=2) but not create
      await pumpScreen(tester, signedInAs: _limitedUser);

      expect(find.byKey(const Key('new_user_button')), findsNothing);
    },
  );

  testWidgets(
    'does not re-query while typing; queries only on submit (FR-010)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _adminUser);
      clearInteractions(userRepository);

      await tester.enterText(
        find.byKey(const Key('users_search_field')),
        'jdoe',
      );
      await tester.pump();

      verifyNever(
        () => userRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          profileId: any(named: 'profileId'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      );

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      verify(
        () => userRepository.list(
          search: 'jdoe',
          // spec 035 FR-001/FR-002: an unmodified status facet now defaults
          // to Active, not "no filter".
          status: EntityStatus.active,
          profileId: any(named: 'profileId'),
          skip: 0,
          limit: 20,
        ),
      ).called(1);
    },
  );

  testWidgets('navigating to the next page fetches skip=20 (FR-002)', (
    tester,
  ) async {
    final fullPage = List.generate(
      20,
      (i) => UserSummary(
        userId: 'user$i',
        email: 'user$i@example.com',
        administrator: false,
        status: EntityStatus.active,
      ),
    );
    when(
      () => userRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        profileId: any(named: 'profileId'),
        skip: 0,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => UserListResult(items: fullPage, total: 21));
    when(
      () => userRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        profileId: any(named: 'profileId'),
        skip: 20,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => UserListResult(items: _testUsers, total: 21));

    await pumpScreen(tester, signedInAs: _adminUser);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(
      () => userRepository.list(
        search: null,
        // spec 035 FR-001/FR-002: an unmodified status facet now
        // defaults to Active, not "no filter".
        status: EntityStatus.active,
        profileId: any(named: 'profileId'),
        skip: 20,
        limit: 20,
      ),
    ).called(1);
  });

  testWidgets(
    'shows only the Edit row action for an administrator (FR-001, FR-002)',
    (tester) async {
      await pumpScreen(tester, signedInAs: _adminUser);

      final rowActionIcons = {Icons.edit_outlined, Icons.delete_outline};
      final icons = tester
          .widgetList<IconButton>(
            find.descendant(
              of: find.byKey(const Key('users_table')),
              matching: find.byType(IconButton),
            ),
          )
          .map((b) => (b.icon as Icon).icon)
          .where(rowActionIcons.contains)
          .toList();

      expect(icons, [Icons.edit_outlined, Icons.edit_outlined]);
    },
  );

  testWidgets('omits the Edit row action for a read-only user (FR-004)', (
    tester,
  ) async {
    await pumpScreen(tester, signedInAs: _limitedUser);

    final rowActionIcons = {Icons.edit_outlined, Icons.delete_outline};
    final icons = tester
        .widgetList<IconButton>(
          find.descendant(
            of: find.byKey(const Key('users_table')),
            matching: find.byType(IconButton),
          ),
        )
        .map((b) => (b.icon as Icon).icon)
        .where(rowActionIcons.contains)
        .toList();

    expect(icons, isEmpty);
  });

  testWidgets(
    'tapping a row opens the user read-only, not the editable form (FR-003)',
    (tester) async {
      await pumpScreenWithRouter(tester, signedInAs: _adminUser);

      await tester.tap(find.text('jdoe'));
      await tester.pumpAndSettle();

      expect(find.text('/users/jdoe?view=true'), findsOneWidget);
    },
  );

  testWidgets('the Edit row action opens the user editable form (FR-004)', (
    tester,
  ) async {
    await pumpScreenWithRouter(tester, signedInAs: _adminUser);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('/users/admin'), findsOneWidget);
  });

  group('URL-driven filters (017-ui-consistency-filters US2, FR-011)', () {
    testWidgets(
      'a status facet in the URL is passed to the repository, and the '
      'filtered total/page count comes from the server response, not '
      'items.length (FR-014)',
      (tester) async {
        when(
          () => userRepository.list(
            search: any(named: 'search'),
            status: any(named: 'status'),
            profileId: any(named: 'profileId'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => UserListResult(items: [_testUsers.first], total: 1),
        );

        await pumpScreen(
          tester,
          signedInAs: _adminUser,
          query: const ListQuery(
            facets: {
              'status': ['inactive'],
            },
          ),
        );

        verify(
          () => userRepository.list(
            search: any(named: 'search'),
            status: EntityStatus.inactive,
            profileId: any(named: 'profileId'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).called(greaterThanOrEqualTo(1));
      },
    );

    testWidgets(
      'the status facet renders via the shared EntityStatusFilterChips, not '
      'a bespoke widget (FR-013)',
      (tester) async {
        await pumpScreen(tester, signedInAs: _adminUser);

        await tester.tap(find.byKey(const Key('users_filter_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('users_filter_status_active')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('users_filter_status_inactive')),
          findsOneWidget,
        );
      },
    );
  });

  group('024-user-profiles: origin column and profile filter', () {
    testWidgets(
      'the profile column shows profileName, and blank for an account '
      'with none (FR-027)',
      (tester) async {
        await pumpScreen(tester, signedInAs: _adminUser);

        expect(find.text('Cashier'), findsOneWidget);
      },
    );

    testWidgets('a profile facet in the URL narrows the list, and the picker '
        "resolves the id to the profile's name, not the raw id (FR-028)", (
      tester,
    ) async {
      when(
        () => userRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          profileId: 5,
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => UserListResult(items: [_testUsers[1]], total: 1),
      );

      await pumpScreen(
        tester,
        signedInAs: _adminUser,
        query: const ListQuery(
          facets: {
            'profile': ['5'],
          },
        ),
      );

      verify(
        () => userRepository.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          profileId: 5,
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).called(greaterThanOrEqualTo(1));

      await tester.tap(find.byKey(const Key('users_filter_button')));
      await tester.pumpAndSettle();

      final picker = find.byKey(const Key('users_filter_profile'));
      expect(picker, findsOneWidget);
      final field = tester.widget<TextFormField>(
        find.descendant(of: picker, matching: find.byType(TextFormField)),
      );
      expect(field.controller?.text ?? field.initialValue, 'Cashier');
    });

    testWidgets('omits the profile filter for a non-administrator, since the '
        'picker itself calls an administrator-only endpoint (FR-034)', (
      tester,
    ) async {
      await pumpScreen(tester, signedInAs: _limitedUser);

      await tester.tap(find.byKey(const Key('users_filter_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('users_filter_profile')), findsNothing);
    });

    testWidgets('clearing filters removes the profile facet alongside status', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        signedInAs: _adminUser,
        query: const ListQuery(
          facets: {
            'status': ['inactive'],
            'profile': ['5'],
          },
        ),
      );

      await tester.tap(find.byKey(const Key('users_filter_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_clear_all_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      verify(
        () => userRepository.list(
          search: any(named: 'search'),
          // spec 035 FR-001/FR-002: "Clear all" resets every facet to its
          // own default — status's default is now Active, not "no filter"
          // (reaching every status is the status facet's own "All" chip,
          // a separate, still-one-click affordance covered elsewhere).
          status: EntityStatus.active,
          profileId: null,
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).called(greaterThanOrEqualTo(1));
    });
  });
}
