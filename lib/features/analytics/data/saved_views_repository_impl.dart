import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/saved_views_repository.dart';

final savedViewsRepositoryProvider = Provider<SavedViewsRepository>(
  (ref) => SavedViewsRepositoryImpl(ref.watch(dioProvider)),
);

/// `SavedViewsRepository` backed by the generated `AnalyticsApi`.
class SavedViewsRepositoryImpl implements SavedViewsRepository {
  SavedViewsRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  Future<T> _guard<T>(Future<T?> Function() call) async {
    try {
      final r = await call();
      if (r == null) throw const AppError.server();
      return r;
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }

  Future<void> _guardVoid(Future<Object?> Function() call) async {
    try {
      await call();
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }

  @override
  Future<List<SavedView>> listViews() => _guard(
    () async => [
      for (final v
          in (await _api.listViewsApiV1AnalyticsViewsGet()).data ??
              const <api.AnalyticsViewResponse>[])
        mapSavedView(v),
    ],
  );

  @override
  Future<SavedView> createView(
    SavedViewKind kind,
    Map<String, Object?> definition,
    SavedViewDraft draft, {
    Map<String, Object?>? presentation,
  }) => _guard(() async {
    final r = (await _api.createViewApiV1AnalyticsViewsPost(
      analyticsViewCreate: viewCreateToApi(
        kind,
        definition,
        draft,
        presentation: presentation,
      ),
    )).data;
    return r == null ? null : mapSavedView(r);
  });

  @override
  Future<SavedView> updateView(
    int id, {
    String? name,
    ViewPeriod? period,
    List<String>? sharedWith,
  }) => _guard(() async {
    final r = (await _api.updateViewApiV1AnalyticsViewsAnalyticsViewIdPatch(
      analyticsViewId: id,
      analyticsViewUpdate: viewUpdateToApi(
        name: name,
        period: period,
        sharedWith: sharedWith,
      ),
    )).data;
    return r == null ? null : mapSavedView(r);
  });

  @override
  Future<void> deleteView(int id) => _guardVoid(
    () => _api.deleteViewApiV1AnalyticsViewsAnalyticsViewIdDelete(
      analyticsViewId: id,
    ),
  );

  @override
  Future<ViewRun> runView(int id, SavedViewKind kind) => _guard(() async {
    final r = (await _api.runViewApiV1AnalyticsViewsAnalyticsViewIdRunPost(
      analyticsViewId: id,
    )).data;
    return r == null ? null : mapViewRun(kind, r.anyOf.values.values);
  });

  @override
  Future<List<ViewRecipient>> listRecipients(int viewId, {String? search}) =>
      _guard(() async {
        final r = (await _api.listRecipientsApiV1AnalyticsRecipientsGet(
          view: viewId,
          search: search,
        )).data;
        return r == null
            ? null
            : [for (final u in r.items) (id: u.userId, name: u.name)];
      });

  @override
  Future<List<Schedule>> listSchedules() => _guard(
    () async => [
      for (final s
          in (await _api.listSchedulesApiV1AnalyticsSchedulesGet()).data ??
              const <api.AnalyticsScheduleResponse>[])
        mapSchedule(s),
    ],
  );

  @override
  Future<Schedule> createSchedule(int viewId, ScheduleDraft draft) =>
      _guard(() async {
        final r = (await _api.createScheduleApiV1AnalyticsSchedulesPost(
          analyticsScheduleCreate: scheduleCreateToApi(viewId, draft),
        )).data;
        return r == null ? null : mapSchedule(r);
      });

  @override
  Future<Schedule> updateSchedule(
    int id,
    ScheduleChanges changes,
  ) => _guard(() async {
    final r =
        (await _api
                .updateScheduleApiV1AnalyticsSchedulesAnalyticsScheduleIdPatch(
                  analyticsScheduleId: id,
                  analyticsScheduleUpdate: scheduleUpdateToApi(changes),
                ))
            .data;
    return r == null ? null : mapSchedule(r);
  });

  @override
  Future<void> deleteSchedule(int id) => _guardVoid(
    () => _api.deleteScheduleApiV1AnalyticsSchedulesAnalyticsScheduleIdDelete(
      analyticsScheduleId: id,
    ),
  );

  @override
  Future<SendPage> listSends(
    int id, {
    int skip = 0,
    int limit = 20,
  }) => _guard(() async {
    final r =
        (await _api.listSendsApiV1AnalyticsSchedulesAnalyticsScheduleIdSendsGet(
          analyticsScheduleId: id,
          skip: skip,
          limit: limit,
        )).data;
    return r == null ? null : mapSendPage(r);
  });
}
