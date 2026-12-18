import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';

part 'customer360_providers.g.dart';

/// Cliente 360 as the server answers [query] (spec 088 US3): one request per
/// query. Every failure is an `AppError` (the repository's contract).
@riverpod
Future<Customer360> customer360(Ref ref, Customer360Query query) =>
    ref.watch(analyticsRepositoryProvider).customer(query);

/// The customer record behind the subline (code and credit days), read only
/// with Customers (2) read; null without it, and nothing is requested. The
/// 360 response carries no code (spec 088 research R7).
@riverpod
Future<Customer?> customer360Header(Ref ref, int customerId) async {
  // 2: Customers read.
  if (!ref
      .watch(accessControlProvider)
      .can(SystemObject.customers, AccessRight.read)) {
    return null;
  }
  return ref.watch(customerRepositoryProvider).get(customerId: customerId);
}
