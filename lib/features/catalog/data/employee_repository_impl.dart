import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' hide EntityStatus;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/employee_repository.dart';

final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  return EmployeeRepositoryImpl(ref.watch(dioProvider));
});

/// Resolves an employee id to its display name — for a list screen's facet
/// filter picker on a cold load (a shared link/bookmark/refresh carrying
/// only `salesperson=<id>` in the URL, 017-ui-consistency-filters
/// data-model.md §4). `null` on any failure (e.g. the id no longer exists),
/// so a caller falls back to displaying the raw id rather than blocking the
/// list.
final employeeDisplayNameProvider = FutureProvider.family<String?, int>((
  ref,
  employeeId,
) async {
  // A new sign-in starts a fresh cache (#339).
  ref.watch(sessionKeyProvider);
  try {
    final employee = await ref
        .watch(employeeRepositoryProvider)
        .get(employeeId: employeeId);
    return '${employee.firstName} ${employee.lastName}';
  } catch (_) {
    return null;
  }
});

class EmployeeRepositoryImpl implements EmployeeRepository {
  EmployeeRepositoryImpl(Dio dio) : _api = EmployeesApi(dio, appSerializers);

  final EmployeesApi _api;

  @override
  Future<EmployeeListResult> list({
    String? search,
    EntityStatus? status,
    bool? salesPerson,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.listEmployeesApiV1EmployeesGet(
        search: search,
        status: status?.toApi(),
        salesPerson: salesPerson,
        skip: skip,
        limit: limit,
      );
      final result = response.data;
      if (result == null) throw const AppError.server();
      return EmployeeListResult(
        items: result.items.map(EmployeeListItem.fromResponse).toList(),
        total: result.total,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Employee> get({required int employeeId}) async {
    try {
      final response = await _api.getEmployeeApiV1EmployeesEmployeeIdGet(
        employeeId: employeeId,
      );
      final employee = response.data;
      if (employee == null) throw const AppError.server();
      return Employee.fromResponse(employee);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Employee> create({
    required String firstName,
    required String lastName,
    required String nickname,
    required int gender,
    required DateTime birthday,
    required DateTime startJobDate,
    String? taxpayerId,
    bool? salesPerson,
    EntityStatus? status,
    String? personalId,
    int? enrollNumber,
    String? comment,
  }) async {
    try {
      final response = await _api.createEmployeeApiV1EmployeesPost(
        employeeCreate: EmployeeCreate((b) {
          b
            ..firstName = firstName
            ..lastName = lastName
            ..nickname = nickname
            ..gender = gender
            ..birthday = birthday.toDate()
            ..startJobDate = startJobDate.toDate()
            ..taxpayerId = taxpayerId
            ..salesPerson = salesPerson
            ..status = status?.toApi()
            ..personalId = personalId
            ..enrollNumber = enrollNumber
            ..comment = comment;
        }),
      );
      final employee = response.data;
      if (employee == null) throw const AppError.server();
      return Employee.fromResponse(employee);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Employee> update({
    required int employeeId,
    String? firstName,
    String? lastName,
    String? nickname,
    int? gender,
    DateTime? birthday,
    DateTime? startJobDate,
    String? taxpayerId,
    bool? salesPerson,
    EntityStatus? status,
    String? personalId,
    int? enrollNumber,
    String? comment,
  }) async {
    try {
      final response = await _api.updateEmployeeApiV1EmployeesEmployeeIdPut(
        employeeId: employeeId,
        employeeUpdate: EmployeeUpdate((b) {
          if (firstName != null) b.firstName = firstName;
          if (lastName != null) b.lastName = lastName;
          if (nickname != null) b.nickname = nickname;
          if (gender != null) b.gender = gender;
          if (birthday != null) b.birthday = birthday.toDate();
          if (startJobDate != null) b.startJobDate = startJobDate.toDate();
          if (taxpayerId != null) b.taxpayerId = taxpayerId;
          if (salesPerson != null) b.salesPerson = salesPerson;
          if (status != null) b.status = status.toApi();
          if (personalId != null) b.personalId = personalId;
          if (enrollNumber != null) b.enrollNumber = enrollNumber;
          if (comment != null) b.comment = comment;
        }),
      );
      final employee = response.data;
      if (employee == null) throw const AppError.server();
      return Employee.fromResponse(employee);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> delete({required int employeeId}) async {
    try {
      await _api.deleteEmployeeApiV1EmployeesEmployeeIdDelete(
        employeeId: employeeId,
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
