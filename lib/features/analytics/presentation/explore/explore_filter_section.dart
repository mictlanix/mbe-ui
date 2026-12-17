import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/label_multi_picker.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/warehouse.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_warehouse_options.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The dimensions a filter can be added on, in the order they are listed
/// (research R11). Facility is not here: the panel's Sucursal sets the
/// request's facility.
// simplified: no filter on brand, model or any other dimension without an
// existing picker (the server has no value-lookup endpoint); they group only.
// When one is needed, add a picker for it and list it here.
const kExploreFilterDimensions = [
  api.DimensionKey.customer,
  api.DimensionKey.salesperson,
  api.DimensionKey.product,
  api.DimensionKey.supplier,
  api.DimensionKey.warehouse,
  api.DimensionKey.label,
  api.DimensionKey.paymentMethod,
];

/// Explorar's "Filtros" (FR-007, research R11): one row per filterable
/// dimension that every chosen measure accepts and whose picker this user may
/// list, with "Agregar" to open the picker; each value is an
/// [AppliedFilterField] with a ✕. A filter already in the definition (from an
/// address, a ready-made report or a row) shows and can be removed even on a
/// dimension with no picker, such as facility or brand, but nothing can be
/// added there. A pure view: [onChanged] gets the whole new definition.
class ExploreFilterSection extends ConsumerStatefulWidget {
  const ExploreFilterSection({
    super.key,
    required this.definition,
    required this.catalog,
    required this.onChanged,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;
  final ValueChanged<ExploreDefinition> onChanged;

  @override
  ConsumerState<ExploreFilterSection> createState() =>
      _ExploreFilterSectionState();
}

class _ExploreFilterSectionState extends ConsumerState<ExploreFilterSection> {
  /// The dimensions whose picker is open.
  final _open = <api.DimensionKey>{};

  ExploreDefinition get _def => widget.definition;

  void _add(api.DimensionKey dimension, String value, String label) {
    setState(() => _open.remove(dimension));
    widget.onChanged(
      _def
          .copyWith(
            filters: [
              ..._def.filters,
              ExploreFilter(dimension: dimension, value: value, label: label),
            ],
          )
          .normalized(widget.catalog),
    );
  }

  void _remove(ExploreFilter filter) => widget.onChanged(
    _def.copyWith(
      filters: [
        for (final f in _def.filters)
          if (f.dimension != filter.dimension || f.value != filter.value) f,
      ],
    ),
  );

  /// Whether this user may list [dimension]'s picker options.
  bool _canPick(AccessControlService access, api.DimensionKey dimension) =>
      switch (dimension) {
        // Customers (2) read: the picker lists the customer catalog.
        api.DimensionKey.customer => access.can(
          SystemObject.customers,
          AccessRight.read,
        ),
        // Employees (6) read, or an administrator: it lists salespeople.
        api.DimensionKey.salesperson =>
          access.isAdministrator ||
              access.can(SystemObject.employees, AccessRight.read),
        // Products (0) read: it lists the product catalog.
        api.DimensionKey.product => access.can(
          SystemObject.products,
          AccessRight.read,
        ),
        // Suppliers (3) read: it lists the supplier catalog.
        api.DimensionKey.supplier => access.can(
          SystemObject.suppliers,
          AccessRight.read,
        ),
        // Warehouses (4) read, as the inventory screens (071).
        api.DimensionKey.warehouse => access.can(
          SystemObject.warehouses,
          AccessRight.read,
        ),
        // Labels (1) read: it lists every label.
        api.DimensionKey.label => access.can(
          SystemObject.labels,
          AccessRight.read,
        ),
        // A fixed list in the app: no right needed.
        api.DimensionKey.paymentMethod => true,
        _ => false,
      };

  /// The chip's text: the label the picker or row gave, else the name read
  /// by id (only with the catalog's right, so no request is refused), else
  /// the record's kind and number.
  String _valueName(
    AppLocalizations l10n,
    AccessControlService access,
    ExploreFilter f,
  ) {
    if (f.label != null) return f.label!;
    if (f.dimension == api.DimensionKey.paymentMethod) {
      final code = int.tryParse(f.value);
      return code == null ? f.value : paymentMethodLabel(l10n, code);
    }
    final id = int.tryParse(f.value);
    final kind = switch (f.dimension) {
      api.DimensionKey.facility => EntityKind.facility,
      api.DimensionKey.salesperson => EntityKind.employee,
      api.DimensionKey.warehouse => EntityKind.warehouse,
      api.DimensionKey.customer => EntityKind.customer,
      api.DimensionKey.product => EntityKind.product,
      api.DimensionKey.supplier => EntityKind.supplier,
      api.DimensionKey.label => EntityKind.label,
      _ => null,
    };
    // Brand, model and the other dimensions without a record: the value is
    // the name.
    if (id == null || kind == null) return f.value;
    final canRead = f.dimension == api.DimensionKey.facility
        // Facilities (29) read, as Tablero's branch picker.
        ? access.isAdministrator ||
              access.can(SystemObject.facilities, AccessRight.read)
        : _canPick(access, f.dimension);
    final String? name = !canRead
        ? null
        : switch (f.dimension) {
            api.DimensionKey.facility =>
              ref.watch(facilityDisplayNameProvider(id)).value,
            api.DimensionKey.salesperson =>
              ref.watch(employeeDisplayNameProvider(id)).value,
            api.DimensionKey.warehouse =>
              ref.watch(warehouseDisplayNameProvider(id)).value,
            api.DimensionKey.customer =>
              ref.watch(customerDisplayNameProvider(id)).value,
            api.DimensionKey.product =>
              ref.watch(productByIdProvider(id)).value?.name,
            api.DimensionKey.supplier =>
              ref.watch(supplierDisplayNameProvider(id)).value,
            api.DimensionKey.label =>
              ref
                  .watch(allLabelsProvider)
                  .value
                  ?.where((l) => l.labelId == id)
                  .firstOrNull
                  ?.name,
            _ => null,
          };
    return name ?? entityRef(l10n, kind, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    final measures = _def.measures;

    bool applies(api.DimensionKey d) =>
        measures.isNotEmpty &&
        widget.catalog.dimensions.containsKey(d) &&
        widget.catalog.disabledReason(d, measures) == null;

    final addable = {
      for (final d in kExploreFilterDimensions)
        if (applies(d) && _canPick(access, d)) d,
    };
    // Every dimension with a picker or a value, picker dimensions first.
    final rows = <api.DimensionKey>[
      ...kExploreFilterDimensions.where(
        (d) => addable.contains(d) || _def.filters.any((f) => f.dimension == d),
      ),
      for (final d in {for (final f in _def.filters) f.dimension})
        if (!kExploreFilterDimensions.contains(d)) d,
    ];

    String title(api.DimensionKey d) => dimensionLabel(
      l10n,
      wireOf(d),
      widget.catalog.dimensions[d]?.fallbackLabel,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        for (final d in rows)
          Column(
            key: Key('explore_filter_${wireOf(d)}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.xs,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title(d), style: theme.textTheme.labelLarge),
                  ),
                  if (addable.contains(d))
                    d == api.DimensionKey.paymentMethod
                        ? _paymentMethodAdd(l10n)
                        : TextButton.icon(
                            key: Key('explore_filter_${wireOf(d)}_add'),
                            icon: const Icon(Icons.add),
                            label: Text(l10n.analyticsExploreAddFilter),
                            onPressed: () => setState(
                              () => _open.contains(d)
                                  ? _open.remove(d)
                                  : _open.add(d),
                            ),
                          ),
                ],
              ),
              for (final f in _def.filters.where((f) => f.dimension == d))
                AppliedFilterField(
                  key: Key('explore_filter_${wireOf(d)}_${f.value}'),
                  label: title(d),
                  value: _valueName(l10n, access, f),
                  removeTooltip: l10n.removeFilterTooltip,
                  onRemove: () => _remove(f),
                ),
              if (addable.contains(d) && _open.contains(d))
                _picker(l10n, d, title(d)),
            ],
          ),
      ],
    );
  }

  /// "Agregar" for the payment method: a dropdown of the methods not chosen.
  Widget _paymentMethodAdd(AppLocalizations l10n) {
    final chosen = {
      for (final f in _def.filters)
        if (f.dimension == api.DimensionKey.paymentMethod) f.value,
    };
    return PopupMenuButton<PaymentMethod>(
      key: const Key('explore_filter_payment_method_add'),
      tooltip: l10n.analyticsExploreAddFilter,
      onSelected: (m) => _add(
        api.DimensionKey.paymentMethod,
        '${m.code}',
        paymentMethodLabel(l10n, m.code),
      ),
      itemBuilder: (_) => [
        for (final m in PaymentMethod.values)
          if (!chosen.contains('${m.code}'))
            PopupMenuItem(
              key: Key('explore_filter_payment_method_option_${m.code}'),
              value: m,
              child: Text(paymentMethodLabel(l10n, m.code)),
            ),
      ],
      child: IgnorePointer(
        child: TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.analyticsExploreAddFilter),
          onPressed: () {},
        ),
      ),
    );
  }

  /// The open picker of [d] (research R11's table).
  Widget _picker(AppLocalizations l10n, api.DimensionKey d, String label) {
    final key = Key('explore_filter_${wireOf(d)}_picker');
    switch (d) {
      case api.DimensionKey.customer:
        return CatalogEntityPicker<CustomerListItem>(
          key: key,
          label: label,
          autofocus: true,
          displayStringForOption: (c) => c.name,
          optionsBuilder: (search) async =>
              (await ref
                      .read(customerRepositoryProvider)
                      .list(search: search.isEmpty ? null : search))
                  .items,
          onSelected: (c) => _add(d, '${c.customerId}', c.name),
        );
      case api.DimensionKey.salesperson:
        return CatalogEntityPicker<EmployeeListItem>(
          key: key,
          label: label,
          autofocus: true,
          displayStringForOption: (e) => e.fullName,
          optionsBuilder: (search) async =>
              (await ref
                      .read(employeeRepositoryProvider)
                      .list(
                        search: search.isEmpty ? null : search,
                        salesPerson: true,
                      ))
                  .items,
          onSelected: (e) => _add(d, '${e.employeeId}', e.fullName),
        );
      case api.DimensionKey.product:
        return CatalogEntityPicker<ProductListItem>(
          key: key,
          label: label,
          autofocus: true,
          displayStringForOption: (p) => p.name,
          optionSubtitle: (p) => p.code,
          optionsBuilder: (search) async {
            final trimmed = search.trim();
            if (trimmed.isEmpty) return const [];
            return (await ref
                    .read(productRepositoryProvider)
                    .list(
                      search: trimmed,
                      status: EntityStatus.active,
                      limit: 10,
                    ))
                .items;
          },
          onSelected: (p) => _add(d, '${p.productId}', p.name),
        );
      case api.DimensionKey.supplier:
        return CatalogEntityPicker<SupplierListItem>(
          key: key,
          label: label,
          autofocus: true,
          // As supplierDisplayNameProvider names it.
          displayStringForOption: (s) => '${s.code} — ${s.name}',
          optionsBuilder: (search) async =>
              (await ref
                      .read(supplierRepositoryProvider)
                      .list(search: search.isEmpty ? null : search))
                  .items,
          onSelected: (s) =>
              _add(d, '${s.supplierId}', '${s.code} — ${s.name}'),
        );
      case api.DimensionKey.warehouse:
        return CatalogEntityPicker<Warehouse>(
          key: key,
          label: label,
          autofocus: true,
          displayStringForOption: (w) => w.name,
          optionSubtitle: (w) => w.facilityName,
          optionsBuilder: (search) => inventoryFilterWarehouseOptions(
            ref.read(warehouseRepositoryProvider),
            search,
          ),
          onSelected: (w) => _add(d, '${w.warehouseId}', w.name),
        );
      case api.DimensionKey.label:
        final labels = ref.watch(allLabelsProvider).value ?? const [];
        final selected = [
          for (final f in _def.filters)
            if (f.dimension == d) ?int.tryParse(f.value),
        ];
        return LabelMultiPicker(
          key: key,
          labels: labels,
          selectedIds: selected,
          // The picker toggles: its new selection replaces the label filters,
          // keeping the names of those that stay.
          onChanged: (ids) => widget.onChanged(
            _def.copyWith(
              filters: [
                for (final f in _def.filters)
                  if (f.dimension != d) f,
                for (final id in ids)
                  _def.filters
                          .where((f) => f.dimension == d && f.value == '$id')
                          .firstOrNull ??
                      ExploreFilter(
                        dimension: d,
                        value: '$id',
                        label: labels
                            .where((l) => l.labelId == id)
                            .firstOrNull
                            ?.name,
                      ),
              ],
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
