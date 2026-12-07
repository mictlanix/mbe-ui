import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart';
import 'package:one_of/any_of.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_agreement.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  return SupplierRepositoryImpl(ref.watch(dioProvider));
});

/// Resolves a supplier id to its display name — for a list screen's facet
/// filter picker on a cold load (a shared link/bookmark/refresh carrying
/// only `supplier=<id>` in the URL, 017-ui-consistency-filters
/// data-model.md §4). `null` on any failure (e.g. the id no longer exists),
/// so a caller falls back to displaying the raw id rather than blocking the
/// list. Matches `product_detail_screen.dart`'s supplier picker's own
/// `'${code} — ${name}'` display format, so the resolved text is identical
/// whether it arrived via cold-load or via picking from the dropdown.
final supplierDisplayNameProvider = FutureProvider.family<String?, int>((
  ref,
  supplierId,
) async {
  // A new sign-in starts a fresh cache (#339).
  ref.watch(sessionKeyProvider);
  try {
    final supplier = await ref
        .watch(supplierRepositoryProvider)
        .get(supplierId: supplierId);
    return '${supplier.code} — ${supplier.name}';
  } catch (_) {
    return null;
  }
});

class SupplierRepositoryImpl implements SupplierRepository {
  SupplierRepositoryImpl(Dio dio) : _api = SuppliersApi(dio, appSerializers);

  final SuppliersApi _api;

  @override
  Future<SupplierListResult> list({
    String? search,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.listSuppliersApiV1SuppliersGet(
        search: search,
        skip: skip,
        limit: limit,
      );
      final result = response.data;
      if (result == null) throw const AppError.server();
      return SupplierListResult(
        items: result.items.map(SupplierListItem.fromResponse).toList(),
        total: result.total,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<SupplierPage> listDetailed({
    String? search,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.listSuppliersApiV1SuppliersGet(
        search: search,
        skip: skip,
        limit: limit,
      );
      final result = response.data;
      if (result == null) throw const AppError.server();
      return SupplierPage(
        items: result.items.map(Supplier.fromResponse).toList(),
        total: result.total,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Supplier> get({required int supplierId}) async {
    try {
      final response = await _api.getSupplierApiV1SuppliersSupplierIdGet(
        supplierId: supplierId,
      );
      final supplier = response.data;
      if (supplier == null) throw const AppError.server();
      return Supplier.fromDetailResponse(supplier);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Supplier> create({
    required String code,
    required String name,
    String? zone,
    String? creditLimit,
    int? creditDays,
    String? comment,
    List<int>? addressIds,
    List<int>? contactIds,
    List<int>? bankAccountIds,
  }) async {
    try {
      final response = await _api.createSupplierApiV1SuppliersPost(
        supplierCreate: SupplierCreate((b) {
          b
            ..code = code
            ..name = name
            ..zone = zone
            ..creditDays = creditDays
            ..comment = comment;
          if (creditLimit != null) _setCreditLimit(b.creditLimit, creditLimit);
          if (addressIds != null) b.addresses.replace(addressIds);
          if (contactIds != null) b.contacts.replace(contactIds);
          if (bankAccountIds != null) b.bankAccounts.replace(bankAccountIds);
        }),
      );
      final supplier = response.data;
      if (supplier == null) throw const AppError.server();
      return Supplier.fromDetailResponse(supplier);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Supplier> update({
    required int supplierId,
    String? code,
    String? name,
    String? zone,
    String? creditLimit,
    int? creditDays,
    String? comment,
    List<int>? addressIds,
    List<int>? contactIds,
    List<int>? bankAccountIds,
  }) async {
    try {
      final response = await _api.updateSupplierApiV1SuppliersSupplierIdPut(
        supplierId: supplierId,
        supplierUpdate: SupplierUpdate((b) {
          if (code != null) b.code = code;
          if (name != null) b.name = name;
          if (zone != null) b.zone = zone;
          if (creditDays != null) b.creditDays = creditDays;
          if (comment != null) b.comment = comment;
          if (creditLimit != null) {
            _setCreditLimit1(b.creditLimit, creditLimit);
          }
          if (addressIds != null) b.addresses.replace(addressIds);
          if (contactIds != null) b.contacts.replace(contactIds);
          if (bankAccountIds != null) b.bankAccounts.replace(bankAccountIds);
        }),
      );
      final supplier = response.data;
      if (supplier == null) throw const AppError.server();
      return Supplier.fromDetailResponse(supplier);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> delete({required int supplierId}) async {
    try {
      await _api.deleteSupplierApiV1SuppliersSupplierIdDelete(
        supplierId: supplierId,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<List<SupplierAgreement>> listAgreements({
    required int supplierId,
  }) async {
    try {
      final response = await _api
          .listAgreementsApiV1SuppliersSupplierIdAgreementsGet(
            supplierId: supplierId,
          );
      final agreements = response.data;
      if (agreements == null) throw const AppError.server();
      return agreements.map(SupplierAgreement.fromResponse).toList();
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<SupplierAgreement> createAgreement({
    required int supplierId,
    required DateTime start,
    required DateTime end,
    String? comment,
  }) async {
    try {
      final response = await _api
          .createAgreementApiV1SuppliersSupplierIdAgreementsPost(
            supplierId: supplierId,
            supplierAgreementCreate: SupplierAgreementCreate((b) {
              b
                ..start = start.toDate()
                ..end = end.toDate()
                ..comment = comment;
            }),
          );
      final agreement = response.data;
      if (agreement == null) throw const AppError.server();
      return SupplierAgreement.fromResponse(agreement);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<SupplierAgreement> updateAgreement({
    required int supplierId,
    required int agreementId,
    required DateTime start,
    required DateTime end,
    String? comment,
  }) async {
    try {
      final response = await _api
          .updateAgreementApiV1SuppliersSupplierIdAgreementsSupplierAgreementIdPut(
            supplierId: supplierId,
            supplierAgreementId: agreementId,
            supplierAgreementUpdate: SupplierAgreementUpdate((b) {
              b
                ..start = start.toDate()
                ..end = end.toDate()
                ..comment = comment;
            }),
          );
      final agreement = response.data;
      if (agreement == null) throw const AppError.server();
      return SupplierAgreement.fromResponse(agreement);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> deleteAgreement({
    required int supplierId,
    required int agreementId,
  }) async {
    try {
      await _api
          .deleteAgreementApiV1SuppliersSupplierIdAgreementsSupplierAgreementIdDelete(
            supplierId: supplierId,
            supplierAgreementId: agreementId,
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

/// `creditLimit` is `anyOf: [number, string]` in mbe-api's schema; always
/// send the String arm — `AnyOf2<String, num>(values: {0: value})` (String
/// first, key 0), mirroring the proven construction in
/// `product_repository_impl.dart`'s `_setTaxRate` and the pricing feature's
/// margin/price wrappers (research.md §4). Create and update use distinct
/// generated wrapper classes for the same field.
void _setCreditLimit(CreditLimitBuilder builder, String value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value});
}

void _setCreditLimit1(CreditLimit1Builder builder, String value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value});
}
