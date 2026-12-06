import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' hide EntityStatus;
import 'package:one_of/any_of.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_discount.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart'
    as domain;
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepositoryImpl(ref.watch(dioProvider));
});

/// Resolves a customer id to the customer's name — for the payments list and
/// payment view, whose rows carry only `customer` (spec 054 research R2,
/// until mbe-api#270 puts the name on the row). One request per distinct id,
/// since a family is keyed by it. `null` on any failure — a deleted customer,
/// or a user without Customers read — so a caller falls back to the number
/// rather than blocking the screen.
final customerDisplayNameProvider = FutureProvider.family<String?, int>((
  ref,
  customerId,
) async {
  // A new sign-in starts a fresh cache (#339).
  ref.watch(sessionKeyProvider);
  try {
    final customer = await ref
        .watch(customerRepositoryProvider)
        .get(customerId: customerId);
    return customer.name;
  } catch (_) {
    return null;
  }
});

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(Dio dio) : _api = CustomersApi(dio, appSerializers);

  final CustomersApi _api;

  @override
  Future<CustomerPage> list({
    String? search,
    EntityStatus? status,
    int? priceList,
    int? salesperson,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.listCustomersApiV1CustomersGet(
        search: search,
        status: status?.toApi(),
        priceList: priceList,
        salesperson: salesperson,
        skip: skip,
        limit: limit,
      );
      final result = response.data;
      if (result == null) throw const AppError.server();
      return CustomerPage(
        items: result.items.map(domain.CustomerListItem.fromResponse).toList(),
        total: result.total,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Customer> get({required int customerId}) async {
    try {
      final response = await _api.getCustomerApiV1CustomersCustomerIdGet(
        customerId: customerId,
      );
      final customer = response.data;
      if (customer == null) throw const AppError.server();
      return Customer.fromResponse(customer);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Customer> create({
    String? code,
    required String name,
    required int priceList,
    String? zone,
    String? creditLimit,
    int? creditDays,
    int? salesperson,
    String? comment,
    List<int>? addresses,
    List<int>? contacts,
    List<String>? taxpayers,
  }) async {
    try {
      final response = await _api.createCustomerApiV1CustomersPost(
        customerCreate: CustomerCreate((b) {
          b
            ..code = code
            ..name = name
            ..priceList = priceList
            ..zone = zone
            ..creditDays = creditDays
            ..salesperson = salesperson
            ..comment = comment;
          if (creditLimit != null) _setCreditLimit(b.creditLimit, creditLimit);
          if (addresses != null) b.addresses = ListBuilder<int>(addresses);
          if (contacts != null) b.contacts = ListBuilder<int>(contacts);
          if (taxpayers != null) {
            b.taxpayers = ListBuilder<String>(taxpayers);
          }
        }),
      );
      final customer = response.data;
      if (customer == null) throw const AppError.server();
      return Customer.fromResponse(customer);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<Customer> update({
    required int customerId,
    String? code,
    String? name,
    int? priceList,
    String? zone,
    String? creditLimit,
    int? creditDays,
    int? salesperson,
    EntityStatus? status,
    String? comment,
    List<int>? addresses,
    List<int>? contacts,
    List<String>? taxpayers,
  }) async {
    try {
      final response = await _api.updateCustomerApiV1CustomersCustomerIdPut(
        customerId: customerId,
        customerUpdate: CustomerUpdate((b) {
          if (code != null) b.code = code;
          if (name != null) b.name = name;
          if (priceList != null) b.priceList = priceList;
          if (zone != null) b.zone = zone;
          if (creditDays != null) b.creditDays = creditDays;
          if (salesperson != null) b.salesperson = salesperson;
          if (status != null) b.status = status.toApi();
          if (comment != null) b.comment = comment;
          if (creditLimit != null) {
            _setCreditLimit1(b.creditLimit, creditLimit);
          }
          // Replace-all: an omitted list leaves the customer's existing links
          // alone, an empty one unlinks everything (contracts/mbe-api-pos.md
          // §4).
          if (addresses != null) b.addresses = ListBuilder<int>(addresses);
          if (contacts != null) b.contacts = ListBuilder<int>(contacts);
          if (taxpayers != null) {
            b.taxpayers = ListBuilder<String>(taxpayers);
          }
        }),
      );
      final customer = response.data;
      if (customer == null) throw const AppError.server();
      return Customer.fromResponse(customer);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> delete({required int customerId}) async {
    try {
      await _api.deleteCustomerApiV1CustomersCustomerIdDelete(
        customerId: customerId,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<List<CustomerDiscount>> listDiscounts({
    required int customerId,
  }) async {
    try {
      final response = await _api
          .listDiscountsApiV1CustomersCustomerIdDiscountsGet(
            customerId: customerId,
          );
      final discounts = response.data;
      if (discounts == null) throw const AppError.server();
      return discounts.map(CustomerDiscount.fromResponse).toList();
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<CustomerDiscount> createDiscount({
    required int customerId,
    required int productId,
    required String discount,
  }) async {
    try {
      final response = await _api
          .createDiscountApiV1CustomersCustomerIdDiscountsPost(
            customerId: customerId,
            customerDiscountCreate: CustomerDiscountCreate((b) {
              b.product = productId;
              _setDiscount(b.discount, discount);
            }),
          );
      final created = response.data;
      if (created == null) throw const AppError.server();
      return CustomerDiscount.fromResponse(created);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<CustomerDiscount> updateDiscount({
    required int customerId,
    required int customerDiscountId,
    required String discount,
  }) async {
    try {
      final response = await _api
          .updateDiscountApiV1CustomersCustomerIdDiscountsCustomerDiscountIdPut(
            customerId: customerId,
            customerDiscountId: customerDiscountId,
            customerDiscountUpdate: CustomerDiscountUpdate(
              (b) => _setDiscount(b.discount, discount),
            ),
          );
      final updated = response.data;
      if (updated == null) throw const AppError.server();
      return CustomerDiscount.fromResponse(updated);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<void> deleteDiscount({
    required int customerId,
    required int customerDiscountId,
  }) async {
    try {
      await _api
          .deleteDiscountApiV1CustomersCustomerIdDiscountsCustomerDiscountIdDelete(
            customerId: customerId,
            customerDiscountId: customerDiscountId,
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

/// `creditLimit` is `anyOf: [number, string]`; always send the String arm —
/// `AnyOf2<String, num>(values: {0: value})` — same proven construction as
/// Supplier's (research.md §4).
void _setCreditLimit(CreditLimitBuilder builder, String value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value});
}

void _setCreditLimit1(CreditLimit1Builder builder, String value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value});
}

/// `discount` is `anyOf: [string, num]`; always send the String arm, as
/// [_setCreditLimit] does. Create and update share the one `Discount` wrapper.
void _setDiscount(DiscountBuilder builder, String value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value});
}
