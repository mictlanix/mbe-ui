import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';

/// The name of an order's salesperson, for a user allowed to look it up (spec
/// 083 FR-007a, research R8). mbe-api sends `salesperson_name` on open
/// documents (mbe-api#363); this employee-list lookup is the fallback for an
/// older server that sends only the employee id.
///
/// Null, with no request, for a user who is neither an administrator nor a
/// reader of Employees (6): the lookup would be refused. Null too for an
/// employee that no longer exists, so the cell reads "—" and never an id.
final orderSalespersonNameProvider = FutureProvider.family<String?, int>((
  ref,
  employeeId,
) async {
  final access = ref.watch(accessControlProvider);
  // Employees (6) read, or an administrator.
  if (!access.isAdministrator &&
      !access.can(SystemObject.employees, AccessRight.read)) {
    return null;
  }
  return ref.watch(employeeDisplayNameProvider(employeeId).future);
});

/// An open order's salesperson as a name, or "—": the server's own name when
/// it sends one (mbe-api#363), else the lookup above (older servers). Never a
/// bare id.
class OrderSalespersonName extends ConsumerWidget {
  const OrderSalespersonName({super.key, required this.document});

  final OpenDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverName = document.salespersonName;
    final id = document.salespersonId;
    final name =
        serverName ??
        (id == null ? null : ref.watch(orderSalespersonNameProvider(id)).value);
    final text = name == null || name.isEmpty ? emptyValuePlaceholder : name;
    return Tooltip(
      message: text,
      child: Text(text, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}
