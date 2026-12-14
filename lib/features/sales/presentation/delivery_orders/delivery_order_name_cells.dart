import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/sales/domain/entities/destination.dart';
import 'package:mbe_ui/features/sales/presentation/capture/facility_warehouses_controller.dart';
import 'package:mbe_ui/features/sales/presentation/capture/sale_customer_controller.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The read-only names behind a delivery order's ids, shared by the list and
/// the detail screen (spec 061 research R4, FR-025).
///
/// A caller holding the server's joined name (mbe-api#324–#326) passes it as
/// `name` and it is shown as is. Without one, each resolves through the app's
/// cached per-id providers and falls back to `#id` when the name can't be
/// read: a missing catalog right, a deleted record or a failed request.
/// While loading it shows `…`.
///
/// Every name is one line, ellipsized, with the full text in a tooltip
/// (constitution §VI); pass `truncate: false` where the full text fits, such
/// as the detail screen's band.
class _NameText extends StatelessWidget {
  const _NameText(this.text, {required this.truncate});

  final String text;
  final bool truncate;

  @override
  Widget build(BuildContext context) {
    if (!truncate) return Text(text);
    return Tooltip(
      message: text,
      child: Text(text, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}

/// The server's [name] when it carries one, else what [lookup] resolves.
String _serverOr(String? name, String Function() lookup) =>
    name != null && name.isNotEmpty ? name : lookup();

String _resolved(
  AppLocalizations l10n,
  EntityKind kind,
  AsyncValue<String?> value,
  int id,
) => value.when(
  data: (name) => name ?? entityRef(l10n, kind, id),
  loading: () => '…',
  error: (_, _) => entityRef(l10n, kind, id),
);

/// The customer's name (Customers read).
class DeliveryOrderCustomerName extends ConsumerWidget {
  const DeliveryOrderCustomerName({
    super.key,
    required this.customerId,
    this.name,
    this.truncate = true,
  });

  final int customerId;
  final String? name;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _NameText(
    _serverOr(
      name,
      () => _resolved(
        AppLocalizations.of(context)!,
        EntityKind.customer,
        ref.watch(customerDisplayNameProvider(customerId)),
        customerId,
      ),
    ),
    truncate: truncate,
  );
}

/// The facility's name (Facilities read).
class DeliveryOrderFacilityName extends ConsumerWidget {
  const DeliveryOrderFacilityName({
    super.key,
    required this.facilityId,
    this.name,
    this.truncate = true,
  });

  final int facilityId;
  final String? name;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _NameText(
    _serverOr(
      name,
      () => _resolved(
        AppLocalizations.of(context)!,
        EntityKind.facility,
        ref.watch(facilityDisplayNameProvider(facilityId)),
        facilityId,
      ),
    ),
    truncate: truncate,
  );
}

/// An employee's name (Employees read, or a related right the server's
/// lookup accepts). Used by the history and the proof sections.
class DeliveryOrderEmployeeName extends ConsumerWidget {
  const DeliveryOrderEmployeeName({
    super.key,
    required this.employeeId,
    this.name,
    this.truncate = true,
  });

  final int employeeId;
  final String? name;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _NameText(
    _serverOr(
      name,
      () => _resolved(
        AppLocalizations.of(context)!,
        EntityKind.employee,
        ref.watch(employeeDisplayNameProvider(employeeId)),
        employeeId,
      ),
    ),
    truncate: truncate,
  );
}

/// A line's dispatch warehouse, from the order facility's warehouses
/// (Warehouses read), as `_WarehouseCell` in `refund_detail_screen.dart`.
/// A line can come from another facility's stock, so a warehouse missing
/// from that list is looked up by id (#332).
class DeliveryOrderWarehouseName extends ConsumerWidget {
  const DeliveryOrderWarehouseName({
    super.key,
    required this.facilityId,
    required this.warehouseId,
    this.name,
  });

  final int facilityId;
  final int warehouseId;

  /// The server's joined name, shown before any lookup.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final server = name;
    if (server != null && server.isNotEmpty) {
      return _NameText(server, truncate: true);
    }
    final warehouses = ref.watch(
      facilityWarehousesControllerProvider(facilityId),
    );
    final resolved = warehouses.when(
      data: (list) =>
          list.where((w) => w.warehouseId == warehouseId).firstOrNull?.name ??
          _resolved(
            AppLocalizations.of(context)!,
            EntityKind.warehouse,
            ref.watch(warehouseDisplayNameProvider(warehouseId)),
            warehouseId,
          ),
      loading: () => '…',
      error: (_, _) => entityRef(
        AppLocalizations.of(context)!,
        EntityKind.warehouse,
        warehouseId,
      ),
    );
    return _NameText(resolved, truncate: true);
  }
}

/// Where the order goes. A pickup's ship-to is a facility address the
/// customer's list doesn't hold, so it shows the facility's name instead
/// (research R4). A delivery's comes from the customer's embedded addresses
/// (Customers read).
class DeliveryOrderShipTo extends ConsumerWidget {
  const DeliveryOrderShipTo({
    super.key,
    required this.type,
    required this.customerId,
    required this.facilityId,
    required this.shipToId,
    this.shipToLabel,
    this.facilityName,
    this.truncate = true,
  });

  final FulfillmentType type;
  final int customerId;
  final int facilityId;
  final int? shipToId;

  /// The server's one-line address; null for a counter pickup.
  final String? shipToLabel;
  final String? facilityName;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (type == FulfillmentType.counterPickup) {
      return DeliveryOrderFacilityName(
        facilityId: facilityId,
        name: facilityName,
        truncate: truncate,
      );
    }
    return DeliveryOrderCustomerAddress(
      customerId: customerId,
      shipToId: shipToId,
      label: shipToLabel,
      truncate: truncate,
    );
  }
}

/// A delivery's ship-to, from the customer's embedded addresses (Customers
/// read). `DeliveryOrderShipTo`'s delivery branch, on its own for callers that
/// only ever hold delivery lines and have no facility to pass (spec 063 R7).
class DeliveryOrderCustomerAddress extends ConsumerWidget {
  const DeliveryOrderCustomerAddress({
    super.key,
    required this.customerId,
    required this.shipToId,
    this.label,
    this.truncate = true,
  });

  final int customerId;
  final int? shipToId;

  /// The server's one-line address, when the row carries one.
  final String? label;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = shipToId;
    if (id == null) {
      return _NameText(emptyValuePlaceholder, truncate: truncate);
    }
    final server = label;
    if (server != null && server.isNotEmpty) {
      return _NameText(server, truncate: truncate);
    }
    return _NameText(
      _fromCustomer(
        AppLocalizations.of(context)!,
        EntityKind.address,
        ref.watch(saleCustomerControllerProvider(customerId)),
        id,
        (customer) => customer.addresses
            .where((a) => a.addressId == id)
            .firstOrNull
            ?.label,
      ),
      truncate: truncate,
    );
  }
}

/// A warehouse's name from its id alone (Warehouses read), for callers whose
/// row carries no facility. `DeliveryOrderWarehouseName` needs the facility;
/// this doesn't (spec 063 R7).
class WarehouseNameById extends ConsumerWidget {
  const WarehouseNameById({super.key, required this.warehouseId, this.name});

  final int warehouseId;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _NameText(
    _serverOr(
      name,
      () => _resolved(
        AppLocalizations.of(context)!,
        EntityKind.warehouse,
        ref.watch(warehouseDisplayNameProvider(warehouseId)),
        warehouseId,
      ),
    ),
    truncate: true,
  );
}

/// The order's contact, from the customer's embedded contacts (Customers
/// read): the name, then a phone when there is one.
class DeliveryOrderContact extends ConsumerWidget {
  const DeliveryOrderContact({
    super.key,
    required this.customerId,
    required this.contactId,
    this.truncate = true,
  });

  final int customerId;
  final int? contactId;
  final bool truncate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = contactId;
    if (id == null) {
      return _NameText(emptyValuePlaceholder, truncate: truncate);
    }
    return _NameText(
      _fromCustomer(
        AppLocalizations.of(context)!,
        EntityKind.contact,
        ref.watch(saleCustomerControllerProvider(customerId)),
        id,
        (customer) {
          final contact = customer.contacts
              .where((c) => c.contactId == id)
              .firstOrNull;
          if (contact == null) return null;
          final phone = contact.phone ?? contact.mobile;
          return phone == null || phone.isEmpty
              ? contact.name
              : '${contact.name} · $phone';
        },
      ),
      truncate: truncate,
    );
  }
}

String _fromCustomer(
  AppLocalizations l10n,
  EntityKind kind,
  AsyncValue<Customer> customer,
  int id,
  String? Function(Customer customer) pick,
) => customer.when(
  data: (value) => pick(value) ?? entityRef(l10n, kind, id),
  loading: () => '…',
  error: (_, _) => entityRef(l10n, kind, id),
);
