import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart'
    hide heldFamilies, holdsCost;
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart'
    as family
    show heldFamilies, holdsCost;
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';

part 'dashboard_providers.g.dart';

/// The tile families the user holds, in section order (research R3).
@riverpod
List<AnalyticsFamily> heldFamilies(Ref ref) =>
    family.heldFamilies(ref.watch(accessControlProvider));

/// Whether the user holds the cost family (research R3).
@riverpod
bool holdsCost(Ref ref) => family.holdsCost(ref.watch(accessControlProvider));

/// Each measure's unit by key, read from the session's one catalog call
/// (research R10, 086 R4). A catalog the server refuses (`auth.forbidden`)
/// is an empty map: every figure is then formatted by its fallback unit.
@Riverpod(keepAlive: true)
Future<Map<String, MeasureUnit>> measureUnits(Ref ref) async =>
    catalogUnits(await ref.watch(exploreCatalogProvider.future));

/// [choice] resolved against today and the user's branch scope
/// (research R6), or null for a scoped user with no facility: there is
/// nothing to scope the request to, so the screen requests nothing.
///
/// A wide user's request carries the chosen facility (null: every one); a
/// scoped user's always carries their own, whatever the choice says.
@riverpod
DashboardRequest? dashboardRequest(Ref ref, DashboardChoice choice) {
  final request = choice.toRequest(ref.watch(analyticsTodayProvider));
  return switch (ref.watch(accountsScopeProvider)) {
    WideAccountsScope() => request,
    ScopedAccountsScope(:final facilityId) => request.copyWith(
      facilityId: facilityId,
    ),
    NoFacilityScope() => null,
  };
}

/// One family's answer, and whether the facility it asked for was refused.
class FamilyDashboardView {
  const FamilyDashboardView({
    required this.dashboard,
    this.facilityRefused = false,
  });

  final FamilyDashboard dashboard;

  /// The server refused the requested facility (403
  /// `facility.other_facility`), so this answer was loaded without it. The
  /// screen says so and drops the facility from the choice (story 2
  /// scenario 5), as 083's receivables summary does.
  final bool facilityRefused;
}

/// One family's dashboard for a resolved request (research R4): one call with
/// `families: [family]`. Retry on a failed section invalidates only this
/// provider.
///
/// A wide user's refused facility is retried once without it. A scoped user
/// sends their own facility, so a refusal there is a real fault and is
/// surfaced.
@riverpod
Future<FamilyDashboardView> familyDashboard(
  Ref ref,
  (DashboardRequest, AnalyticsFamily) key,
) async {
  final (request, section) = key;
  final repository = ref.watch(analyticsRepositoryProvider);
  final scope = ref.watch(accountsScopeProvider);
  try {
    return FamilyDashboardView(
      dashboard: await repository.familyDashboard(request, section),
    );
  } on AppError catch (e) {
    final refused =
        e.problem?.code == api.ErrorCode.facilityPeriodOtherFacility;
    if (refused && scope is WideAccountsScope && request.facilityId != null) {
      return FamilyDashboardView(
        dashboard: await repository.familyDashboard(
          request.copyWith(facilityId: null),
          section,
        ),
        facilityRefused: true,
      );
    }
    rethrow;
  }
}
