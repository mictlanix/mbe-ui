import 'dart:typed_data';

import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart'
    hide EntityStatus, FacilityType;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/domain/facility_type.dart' as domain;
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';

final facilityRepositoryProvider = Provider<FacilityRepository>((ref) {
  return FacilityRepositoryImpl(ref.watch(dioProvider));
});

/// Resolves a facility id to its display name — for a list screen's facet
/// filter picker on a cold load (a shared link/bookmark/refresh carrying
/// only `facility=<id>` in the URL, 017-ui-consistency-filters data-model.md
/// §4). `null` on any failure (e.g. the id no longer exists), so a caller
/// falls back to displaying the raw id rather than blocking the list.
final facilityDisplayNameProvider = FutureProvider.family<String?, int>((
  ref,
  facilityId,
) async {
  // A new sign-in starts a fresh cache (#339).
  ref.watch(sessionKeyProvider);
  try {
    final facility = await ref
        .watch(facilityRepositoryProvider)
        .get(facilityId: facilityId);
    return facility.name;
  } catch (_) {
    return null;
  }
});

class FacilityRepositoryImpl implements FacilityRepository {
  FacilityRepositoryImpl(Dio dio)
    : _dio = dio,
      _api = FacilitiesApi(dio, appSerializers);

  final Dio _dio;
  final FacilitiesApi _api;

  @override
  Future<FacilityListResult> list({
    String? search,
    EntityStatus? status,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.listFacilitiesApiV1FacilitiesGet(
        search: search,
        status: status?.toApi(),
        skip: skip,
        limit: limit,
      );
      final result = response.data;
      if (result == null) throw const AppError.server();
      return FacilityListResult(
        items: result.items.map(FacilityListItem.fromResponse).toList(),
        total: result.total,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Facility> get({required int facilityId}) async {
    try {
      final response = await _api.getFacilityApiV1FacilitiesFacilityIdGet(
        facilityId: facilityId,
      );
      final facility = response.data;
      if (facility == null) throw const AppError.server();
      return Facility.fromResponse(facility);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Facility> create({
    required String code,
    required String name,
    domain.FacilityType? type,
    required String location,
    required int address,
    required String taxpayer,
    String? receiptMessage,
    String? defaultBatch,
    EntityStatus? status,
  }) async {
    try {
      final response = await _api.createFacilityApiV1FacilitiesPost(
        facilityCreate: FacilityCreate((b) {
          b
            ..code = code
            ..name = name
            ..type = type?.toApi()
            ..location = location
            ..address = address
            ..taxpayer = taxpayer
            ..receiptMessage = receiptMessage
            ..defaultBatch = defaultBatch
            ..status = status?.toApi();
        }),
      );
      final facility = response.data;
      if (facility == null) throw const AppError.server();
      return Facility.fromResponse(facility);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Facility> update({
    required int facilityId,
    String? code,
    String? name,
    domain.FacilityType? type,
    String? location,
    int? address,
    String? taxpayer,
    String? receiptMessage,
    String? defaultBatch,
    EntityStatus? status,
  }) async {
    try {
      final response = await _api.updateFacilityApiV1FacilitiesFacilityIdPut(
        facilityId: facilityId,
        facilityUpdate: FacilityUpdate((b) {
          if (code != null) b.code = code;
          if (name != null) b.name = name;
          if (type != null) b.type = type.toApi();
          if (location != null) b.location = location;
          if (address != null) b.address = address;
          if (taxpayer != null) b.taxpayer = taxpayer;
          if (receiptMessage != null) b.receiptMessage = receiptMessage;
          if (defaultBatch != null) b.defaultBatch = defaultBatch;
          if (status != null) b.status = status.toApi();
        }),
      );
      final facility = response.data;
      if (facility == null) throw const AppError.server();
      return Facility.fromResponse(facility);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Facility> uploadLogo({
    required int facilityId,
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final response = await _api
          .uploadFacilityLogoApiV1FacilitiesFacilityIdLogoPost(
            facilityId: facilityId,
            file: MultipartFile.fromBytes(bytes, filename: filename),
          );
      final facility = response.data;
      if (facility == null) throw const AppError.server();
      return Facility.fromResponse(facility);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  /// A raw PUT rather than the generated update: `FacilityUpdate`'s
  /// serializer drops null fields, so it can't send the explicit
  /// `{"logo": null}` that clears the logo.
  @override
  Future<Facility> removeLogo({required int facilityId}) async {
    try {
      final response = await _dio.put<Object>(
        '/api/v1/facilities/$facilityId',
        data: {'logo': null},
      );
      final raw = response.data;
      if (raw == null) throw const AppError.server();
      return Facility.fromResponse(
        appSerializers.deserialize(
              raw,
              specifiedType: const FullType(FacilityResponse),
            )
            as FacilityResponse,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> delete({required int facilityId}) async {
    try {
      await _api.deleteFacilityApiV1FacilitiesFacilityIdDelete(
        facilityId: facilityId,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
