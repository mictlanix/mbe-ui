import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/entity_status_controls.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/data/user_profile_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/password_policy.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';

part 'users_controller.freezed.dart';
part 'users_controller.g.dart';

const _pageSize = 20;

/// The Users list screen's addressable view state
/// (017-ui-consistency-filters FR-011, FR-017, data-model.md "UserFilter"):
/// search and a status facet. Derived from the route's [ListQuery] — the
/// URL, not a mutable notifier, is the source of truth.
@freezed
abstract class UserFilter with _$UserFilter {
  const factory UserFilter({
    @Default('') String search,
    EntityStatus? status,

    /// Narrows to accounts provisioned from this profile
    /// (024-user-profiles FR-028), decoded from the `profile` facet — the
    /// app's own vocabulary for the wire's `profile_id` query parameter,
    /// consistent with `cash-drawer`/`cashier` elsewhere in this file's
    /// counterparts.
    int? profileId,
    @Default(0) int pageIndex,
  }) = _UserFilter;

  factory UserFilter.fromQuery(ListQuery query) {
    final profileRaw = query.facet('profile');
    return UserFilter(
      search: query.search,
      status: decodeStatusFacet(query),
      profileId: profileRaw != null ? int.tryParse(profileRaw) : null,
      pageIndex: query.pageIndex,
    );
  }
}

/// Derived facet-filter summary for the Users list's Filters button badge,
/// mirroring `VehicleFilterBadge.activeFilterCount`. [search] has its own
/// always-visible box and is excluded.
extension UserFilterBadge on UserFilter {
  int get activeFilterCount =>
      (status != null ? 1 : 0) + (profileId != null ? 1 : 0);

  bool get hasActiveFilters => activeFilterCount > 0;
}

/// Error codes for [UserFormState.error], mapped to localized text in the
/// UI layer (`user_detail_screen.dart`) since this controller has no
/// `BuildContext`/`AppLocalizations` access. A [ValidationError]'s
/// server-provided `msg` is stored directly in `error` instead (it can't be
/// localized client-side either way), so it isn't one of these codes.
abstract final class UserFormErrorCode {
  static const emailRequired = 'emailRequired';
  static const usernameRequired = 'usernameRequired';
  static const employeeRequired = 'employeeRequired';

  /// The password misses [UserFormState.failedPasswordRules], from the
  /// policy check here or the server's `422 password_policy`.
  static const passwordPolicy = 'passwordPolicy';
  static const passwordMismatch = 'passwordMismatch';
  static const loadFailed = 'loadFailed';
  static const saveFailed = 'saveFailed';
  static const deleteFailed = 'deleteFailed';
  static const recoveryFailed = 'recoveryFailed';

  /// An `applyProfile` call was refused — the profile named does not exist,
  /// is inactive, or the account no longer exists (024-user-profiles
  /// FR-023).
  static const applyFailed = 'applyFailed';
}

/// Admin user-form state (data-model.md "Admin user-form state").
/// Supports both create and edit modes; local UI state, not persisted
/// (constitution §II).
@freezed
abstract class UserFormState with _$UserFormState {
  const factory UserFormState({
    @Default('') String userId,
    @Default('') String password,
    @Default('') String confirmPassword,
    @Default('') String email,
    int? employeeId,

    /// The selected employee's display name, shown in the employee picker.
    /// Pre-filled by [UserFormController.loadUser] (resolved via a lookup,
    /// since `UserResponse.employeeId` is a bare id with no expansion) and
    /// set directly by [UserFormController.employeeSelected] when the user
    /// picks a new one.
    @Default('') String employeeDisplayText,
    @Default(false) bool administrator,
    @Default(EntityStatus.active) EntityStatus status,
    @Default(<Privilege>[]) List<Privilege> privileges,
    UserSettings? settings,
    @Default(false) bool loading,
    @Default(false) bool submitting,
    @Default(false) bool saved,
    @Default(false) bool deleted,
    String? error,

    /// The server-provided detail behind [error] (e.g. mbe-api's `detail`
    /// string on a `404`/`5xx`), shown alongside the localized [error]
    /// message since it can't be localized client-side. `null` for
    /// client-side-only errors and for a [ValidationError]'s message
    /// (already raw server text stored directly in `error`).
    AppError? errorCause,

    /// The rules behind a [UserFormErrorCode.passwordPolicy] error.
    @Default(<PasswordRule>{}) Set<PasswordRule> failedPasswordRules,
    String? recoveryToken,
    String? recoveryExpiresAt,

    /// The profile chosen on the new-user form (create mode), or the
    /// profile this account was last provisioned from (edit mode) —
    /// (024-user-profiles data-model.md §3). `null` means no profile
    /// chosen/recorded.
    int? profileId,

    /// Display text for [profileId]: the picker's selection in create mode,
    /// or the provenance line's label in edit mode.
    @Default('') String profileName,
  }) = _UserFormState;
}

/// Resolves a profile id to its display name — for the users list's profile
/// filter picker on a cold load (a shared link/bookmark/refresh carrying
/// only `profile=<id>` in the URL, 024-user-profiles research.md §8,
/// mirroring `employeeDisplayNameProvider`'s pattern). `null` on any failure
/// (e.g. the profile no longer exists), so a caller falls back to
/// displaying the raw id rather than blocking the list.
final userProfileNameProvider = FutureProvider.family<String?, int>((
  ref,
  profileId,
) async {
  try {
    final profile = await ref
        .watch(userProfileRepositoryProvider)
        .get(profileId: profileId);
    return profile.name;
  } catch (_) {
    return null;
  }
});

/// Fetches and holds the admin users list (FR-001, FR-002, FR-011) for the
/// given [UserFilter]. A family keyed by the filter value: a different URL
/// is a different provider instance, and `ref.invalidate` after a mutation
/// re-fetches the *same* page rather than resetting to page 0 (FR-025,
/// research §3).
@riverpod
class UsersController extends _$UsersController {
  @override
  Future<CatalogPage<UserSummary>> build(UserFilter filter) {
    return fetchClampedPage(
      pageIndex: filter.pageIndex,
      pageSize: _pageSize,
      fetch: (pageIndex) => _fetch(filter.copyWith(pageIndex: pageIndex)),
    );
  }

  Future<CatalogPage<UserSummary>> _fetch(UserFilter filter) async {
    final result = await ref
        .read(userRepositoryProvider)
        .list(
          search: filter.search.isEmpty ? null : filter.search,
          status: filter.status,
          profileId: filter.profileId,
          skip: filter.pageIndex * _pageSize,
          limit: _pageSize,
        );
    return CatalogPage(
      items: result.items,
      total: result.total,
      pageIndex: filter.pageIndex,
      pageSize: _pageSize,
    );
  }
}

/// Manages the create/edit user form (FR-012/FR-013). Local UI state, not
/// persisted (constitution §II). Call [loadUser] on the detail screen's
/// `initState` when editing an existing user.
@riverpod
class UserFormController extends _$UserFormController {
  @override
  UserFormState build() => const UserFormState();

  /// Populates the form from an existing user (edit mode). If an
  /// `employeeId` is set, resolves it to a display name for the employee
  /// picker via a lookup — `UserResponse.employeeId` is a bare id with no
  /// server-side expansion. A stale/orphaned id (the referenced employee no
  /// longer exists) falls back to a raw `#id` label rather than failing the
  /// whole load.
  Future<void> loadUser(String userId) async {
    state = state.copyWith(loading: true, error: null, errorCause: null);
    try {
      final user = await ref.read(userRepositoryProvider).get(userId: userId);
      var employeeDisplayText = '';
      if (user.employeeId != null) {
        try {
          final employee = await ref
              .read(employeeRepositoryProvider)
              .get(employeeId: user.employeeId!);
          employeeDisplayText = '${employee.firstName} ${employee.lastName}';
        } on AppError {
          // Left empty: the screen names it by kind and number.
          employeeDisplayText = '';
        }
      }
      state = UserFormState(
        email: user.email,
        employeeId: user.employeeId,
        employeeDisplayText: employeeDisplayText,
        administrator: user.administrator,
        status: user.status,
        privileges: user.privileges,
        settings: user.settings,
        profileId: user.profileId,
        profileName: user.profileName ?? '',
      );
    } on AppError catch (e) {
      state = state.copyWith(
        loading: false,
        error: UserFormErrorCode.loadFailed,
        errorCause: e,
      );
    }
  }

  void userIdChanged(String v) =>
      state = state.copyWith(userId: v, error: null, errorCause: null);
  void passwordChanged(String v) => state = state.copyWith(
    password: v,
    error: null,
    errorCause: null,
    failedPasswordRules: const {},
  );
  void passwordConfirmChanged(String v) => state = state.copyWith(
    confirmPassword: v,
    error: null,
    errorCause: null,
    failedPasswordRules: const {},
  );
  void emailChanged(String v) =>
      state = state.copyWith(email: v, error: null, errorCause: null);

  /// Sets the employee picked from the `CatalogEntityPicker` (or clears the
  /// assignment when [id] is `null`).
  void employeeSelected(int? id, String displayText) {
    state = state.copyWith(
      employeeId: id,
      employeeDisplayText: displayText,
      error: null,
      errorCause: null,
    );
  }

  /// Sets the profile chosen from the `CatalogEntityPicker` on the
  /// new-user form (create mode only — clears the assignment when [id] is
  /// `null`, 024-user-profiles FR-016/FR-017).
  void profileSelected(int? id, String displayText) {
    state = state.copyWith(
      profileId: id,
      profileName: displayText,
      error: null,
      errorCause: null,
    );
  }

  void administratorChanged(bool v) =>
      state = state.copyWith(administrator: v, error: null, errorCause: null);

  void statusChanged(EntityStatus v) =>
      state = state.copyWith(status: v, error: null, errorCause: null);

  /// Updates the `rawValue` bitmask for one [SystemObject] in the form's
  /// privileges list. Removes the entry when [rawValue] is 0.
  void privilegeChanged(SystemObject obj, int rawValue) {
    final updated = state.privileges
        .where((p) => p.systemObject != obj)
        .toList();
    if (rawValue != 0) {
      updated.add(Privilege(systemObject: obj, rawValue: rawValue));
    }
    state = state.copyWith(privileges: updated, error: null, errorCause: null);
  }

  /// Drops every cached page of the users list so a create/update/delete is
  /// visible the moment the form pops back to it. The list is a family keyed
  /// by filter, and the list screen stays mounted underneath the pushed form
  /// — so without this its provider keeps its listener, serves the stale
  /// cached page, and the change appears to have been lost. `deleteUser` and
  /// `applyProfile` already did this; `save` did not, so a newly created
  /// account was missing from the list until the filter changed.
  void _invalidateCaches() {
    ref.invalidate(usersControllerProvider);
  }

  /// Creates or updates the user. Pass [existingUserId] for edit mode (null
  /// for create). On a successful update of the signed-in administrator's own
  /// account, refreshes the in-memory session (FR-014).
  Future<void> save({String? existingUserId}) async {
    if (state.email.isEmpty) {
      state = state.copyWith(
        error: UserFormErrorCode.emailRequired,
        errorCause: null,
      );
      return;
    }
    if (existingUserId == null) {
      if (state.userId.isEmpty) {
        state = state.copyWith(
          error: UserFormErrorCode.usernameRequired,
          errorCause: null,
        );
        return;
      }
      // Without a loaded policy the client doesn't block; the server does.
      final unmet =
          ref.read(passwordPolicyProvider).value?.unmet(state.password) ??
          const <PasswordRule>{};
      if (unmet.isNotEmpty) {
        state = state.copyWith(
          error: UserFormErrorCode.passwordPolicy,
          errorCause: null,
          failedPasswordRules: unmet,
        );
        return;
      }
      if (state.password != state.confirmPassword) {
        state = state.copyWith(
          error: UserFormErrorCode.passwordMismatch,
          errorCause: null,
        );
        return;
      }
      if (state.employeeId == null) {
        state = state.copyWith(
          error: UserFormErrorCode.employeeRequired,
          errorCause: null,
        );
        return;
      }
    }

    state = state.copyWith(
      submitting: true,
      error: null,
      errorCause: null,
      failedPasswordRules: const {},
      saved: false,
    );
    try {
      final repo = ref.read(userRepositoryProvider);
      if (existingUserId != null) {
        final updated = await repo.update(
          userId: existingUserId,
          email: state.email,
          employeeId: state.employeeId,
          administrator: state.administrator,
          status: state.status,
          privileges: state.privileges,
          settings: state.settings,
        );
        ref.read(authProvider.notifier).refreshCurrentUser(updated);
      } else {
        await repo.create(
          userId: state.userId,
          password: state.password,
          email: state.email,
          employeeId: state.employeeId!,
          administrator: state.administrator,
          status: state.status,
          profileId: state.profileId,
        );
        // Skipped whenever a profile was chosen: the profile already
        // applied its full permission set as part of creation, and a
        // follow-up partial-upsert PUT would layer hand-edits on top of it
        // (024-user-profiles research.md §7). The permission grid itself is
        // hidden by the form while a profile is selected, so
        // `state.privileges` is never non-empty in that case in practice —
        // this check is the defense against it anyway.
        if (state.profileId == null && state.privileges.isNotEmpty) {
          await repo.update(userId: state.userId, privileges: state.privileges);
        }
      }
      _invalidateCaches();
      state = state.copyWith(submitting: false, saved: true);
    } on AppError catch (e) {
      final rules = e is ValidationError
          ? e.errors.expand(rulesFromFieldError).toSet()
          : const <PasswordRule>{};
      if (rules.isNotEmpty) {
        // The raw message stays as the fallback when no policy is loaded to
        // localize the rules against.
        state = state.copyWith(
          submitting: false,
          error: UserFormErrorCode.passwordPolicy,
          errorCause: e,
          failedPasswordRules: rules,
        );
      } else if (e is ValidationError && e.errors.isNotEmpty) {
        state = state.copyWith(
          submitting: false,
          error: serverFieldValue(e.errors.first),
        );
      } else {
        state = state.copyWith(
          submitting: false,
          error: UserFormErrorCode.saveFailed,
          errorCause: e,
        );
      }
    }
  }

  /// Triggers admin-initiated password recovery (FR-010 admin path) and
  /// stores the result for display.
  Future<void> recoverPassword(String userId) async {
    state = state.copyWith(
      submitting: true,
      error: null,
      errorCause: null,
      recoveryToken: null,
      recoveryExpiresAt: null,
    );
    try {
      final result = await ref
          .read(userRepositoryProvider)
          .recoverPassword(userId: userId);
      state = state.copyWith(
        submitting: false,
        recoveryToken: result.recoveryToken,
        recoveryExpiresAt: result.expiresAt,
      );
    } on AppError catch (e) {
      state = state.copyWith(
        submitting: false,
        error: UserFormErrorCode.recoveryFailed,
        errorCause: e,
      );
    }
  }

  Future<void> deleteUser(String userId) async {
    state = state.copyWith(submitting: true, error: null, errorCause: null);
    try {
      await ref.read(userRepositoryProvider).delete(userId: userId);
      _invalidateCaches();
      state = state.copyWith(submitting: false, deleted: true);
    } on AppError catch (e) {
      if (e is ValidationError && e.errors.isNotEmpty) {
        state = state.copyWith(
          submitting: false,
          error: serverFieldValue(e.errors.first),
        );
      } else {
        state = state.copyWith(
          submitting: false,
          error: UserFormErrorCode.deleteFailed,
          errorCause: e,
        );
      }
    }
  }

  /// Applies [profileId] to [userId] (024-user-profiles FR-011), replacing
  /// every permission the account currently holds and invalidating its
  /// sessions server-side. On success, **replaces** the form state wholesale
  /// from the returned account — never merges — so the screen reflects the
  /// applied profile with no manual reload (FR-022). If the target is the
  /// signed-in administrator's own account, that replacement is moot: the
  /// account's session version just advanced, so the *next* request (not
  /// this one — the apply response itself is valid) returns 401 and the
  /// shared auth interceptor redirects to `/auth/login` on its own,
  /// handling the resulting sign-out as an ordinary session expiry
  /// (FR-024). On failure, prior state is left untouched (FR-023).
  Future<void> applyProfile({
    required String userId,
    required int profileId,
  }) async {
    state = state.copyWith(submitting: true, error: null, errorCause: null);
    try {
      final updated = await ref
          .read(userProfileRepositoryProvider)
          .apply(profileId: profileId, userId: userId);
      // Deliberately does NOT set `saved` — that flag drives
      // `UserDetailScreen`'s auto-pop-on-success, and an apply stays on the
      // same screen to show the account's new permissions (FR-022), unlike
      // an ordinary save.
      state = state.copyWith(
        submitting: false,
        administrator: updated.administrator,
        status: updated.status,
        privileges: updated.privileges,
        profileId: updated.profileId,
        profileName: updated.profileName ?? '',
      );
      _invalidateCaches();
    } on AppError catch (e) {
      state = state.copyWith(
        submitting: false,
        error: UserFormErrorCode.applyFailed,
        errorCause: e,
      );
    }
  }

  void clearRecoveryResult() =>
      state = state.copyWith(recoveryToken: null, recoveryExpiresAt: null);
}
