import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_scope.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_filter_section.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How long a typed number (top N, the stock days) waits before it applies
/// (research R14). Chips, checkboxes and selections apply at once.
const kExploreTypingDebounce = Duration(milliseconds: 400);

/// Explorar's definition panel (FR-003, contracts/ui-contract.md): the ten
/// sections in the contract's order and keys. A pure view: it shows
/// [definition] and gives [onChanged] each whole new definition. The period
/// goes out unvalidated, as Tablero's chips do; the screen validates it.
///
/// Typed numbers are debounced here by [typingDebounce]: a valid value
/// applies after the pause, or at once on submit; a value out of bounds shows
/// the bound and never reaches [onChanged].
class ExploreDefinitionPanel extends ConsumerStatefulWidget {
  const ExploreDefinitionPanel({
    super.key,
    required this.definition,
    required this.catalog,
    required this.onChanged,
    this.onTyped,
    this.typingDebounce = kExploreTypingDebounce,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;
  final ValueChanged<ExploreDefinition> onChanged;

  /// A typed number's change, which has already waited [typingDebounce] or
  /// was submitted; [onChanged] takes it when null.
  final ValueChanged<ExploreDefinition>? onTyped;
  final Duration typingDebounce;

  @override
  ConsumerState<ExploreDefinitionPanel> createState() =>
      _ExploreDefinitionPanelState();
}

class _ExploreDefinitionPanelState
    extends ConsumerState<ExploreDefinitionPanel> {
  String _search = '';

  ExploreDefinition get _def => widget.definition;
  ExploreCatalog get _catalog => widget.catalog;

  void _emit(ExploreDefinition d) => widget.onChanged(d);

  void _emitTyped(ExploreDefinition d) =>
      (widget.onTyped ?? widget.onChanged)(d);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;

    Widget heading(String text) =>
        Text(text, style: theme.textTheme.titleSmall);

    final chosen = [for (final m in _def.measures) ?_catalog.measure(m)];
    final showVat = chosen.any((m) => m.vatAffected);
    final showStock = chosen.any((m) => m.family == api.Family.inventory);
    final facility = _facility(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.md,
      children: [
        // 1. Período.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.xs,
          children: [
            heading(l10n.analyticsPeriodLabel),
            AnalyticsPeriodChips(
              period: _def.period,
              keyPrefix: 'explore_period',
              onChanged: (p) => _emit(_def.copyWith(period: p)),
            ),
          ],
        ),
        // 2. Sucursal.
        ?facility,
        // 3. Comparar con.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.xs,
          children: [
            heading(l10n.analyticsExploreComparison),
            Wrap(
              key: const Key('explore_comparison'),
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: [
                for (final (c, text) in [
                  (ExploreComparison.previous, l10n.analyticsComparePrevious),
                  (ExploreComparison.lastYear, l10n.analyticsCompareLastYear),
                  (ExploreComparison.none, l10n.analyticsExploreNoComparison),
                ])
                  ChoiceChip(
                    key: Key('explore_comparison_${c.name}'),
                    label: Text(text),
                    selected: _def.comparison == c,
                    onSelected: (_) => _emit(_def.copyWith(comparison: c)),
                  ),
              ],
            ),
          ],
        ),
        // 4. Medidas.
        _measures(l10n, heading),
        // 5. Agrupar por.
        _dimensions(l10n, heading),
        // 6. Filtros.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.xs,
          children: [
            heading(l10n.analyticsExploreFilters),
            ExploreFilterSection(
              definition: _def,
              catalog: _catalog,
              onChanged: _emit,
            ),
          ],
        ),
        // 7. Ordenar por.
        _sort(l10n, heading),
        // 8. Mostrar.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.xs,
          children: [
            heading(l10n.analyticsExploreShow),
            _BoundedIntField(
              key: const Key('explore_top'),
              label: l10n.analyticsExploreTop,
              hint: l10n.analyticsExploreTopHint,
              value: _def.top,
              min: kMinTop,
              max: kMaxTop,
              debounce: widget.typingDebounce,
              onChanged: (v) => _emitTyped(_def.copyWith(top: v)),
            ),
            SwitchListTile(
              key: const Key('explore_others'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.analyticsExploreOthers),
              value: _def.showOthers,
              onChanged: (v) => _emit(_def.copyWith(showOthers: v)),
            ),
          ],
        ),
        // 9. Montos: only when a chosen measure is affected by VAT.
        if (showVat)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.xs,
            children: [
              heading(l10n.analyticsExploreAmounts),
              SegmentedButton<bool>(
                key: const Key('explore_vat'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.analyticsVatExcluded),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.analyticsVatIncluded),
                  ),
                ],
                selected: {_def.vatIncluded},
                onSelectionChanged: (s) =>
                    _emit(_def.copyWith(vatIncluded: s.first)),
              ),
            ],
          ),
        // 10. Opciones de inventario: only with an inventory measure.
        if (showStock) _stock(l10n),
      ],
    );
  }

  /// Sucursal, as Tablero's branch picker: only for the wide scope. With
  /// Read on Facilities (29) the picker plus "Todas las sucursales"; without
  /// it, a chosen branch shows read-only with a ✕. Null for a scoped user.
  Widget? _facility(AppLocalizations l10n) {
    final scope = ref.watch(analyticsScopeProvider(_def.onlyCommissions));
    if (scope is! WideAccountsScope) return null;
    final access = ref.watch(accessControlProvider);
    final canPick =
        access.isAdministrator ||
        access.can(SystemObject.facilities, AccessRight.read);
    final id = _def.facility;
    final spacing = Theme.of(context).spacing;
    if (canPick) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.xs,
        children: [
          CatalogEntityPicker<FacilityListItem>(
            key: const Key('explore_facility'),
            label: l10n.analyticsBranch,
            displayStringForOption: (f) => f.name,
            optionsBuilder: (search) async =>
                (await ref
                        .read(facilityRepositoryProvider)
                        .list(search: search.isEmpty ? null : search))
                    .items,
            onSelected: (f) => _emit(_def.copyWith(facility: f.facilityId)),
            initialDisplayText: id == null
                ? l10n.analyticsAllBranches
                : ref.watch(facilityDisplayNameProvider(id)).value ??
                      entityRef(l10n, EntityKind.facility, id),
          ),
          if (id != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('explore_facility_all'),
                onPressed: () => _emit(_def.copyWith(facility: null)),
                child: Text(l10n.analyticsAllBranches),
              ),
            ),
        ],
      );
    }
    if (id == null) return null;
    return AppliedFilterField(
      key: const Key('explore_facility'),
      label: l10n.analyticsBranch,
      value: entityRef(l10n, EntityKind.facility, id),
      removeTooltip: l10n.removeFilterTooltip,
      onRemove: () => _emit(_def.copyWith(facility: null)),
    );
  }

  String _measureName(AppLocalizations l10n, api.MeasureKey key) =>
      measureLabel(l10n, wireOf(key), _catalog.measure(key)?.fallbackLabel);

  String _dimensionName(AppLocalizations l10n, api.DimensionKey key) =>
      dimensionLabel(
        l10n,
        wireOf(key),
        _catalog.dimensions[key]?.fallbackLabel,
      );

  /// Medidas: searchable, grouped by family, a checkbox each. An unchosen
  /// measure is disabled at 12 chosen, or with the reason when a chosen
  /// dimension rejects it (FR-005's "and the other way round").
  Widget _measures(AppLocalizations l10n, Widget Function(String) heading) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final atCap = _def.measures.length >= kMaxExploreMeasures;
    final needle = _search.trim().toLowerCase();

    String? rejection(CatalogMeasure m) {
      for (final d in _def.dimensions) {
        if (!m.dimensions.contains(d)) {
          return l10n.analyticsExploreDimensionDisabled(
            _measureName(l10n, m.key),
            _dimensionName(l10n, d),
          );
        }
      }
      return null;
    }

    final groups = <Widget>[];
    for (final MapEntry(key: family, value: measures)
        in _catalog.measuresByFamily.entries) {
      final shown = [
        for (final m in measures)
          if (needle.isEmpty ||
              _measureName(l10n, m.key).toLowerCase().contains(needle))
            m,
      ];
      if (shown.isEmpty) continue;
      groups.add(
        Padding(
          padding: EdgeInsets.only(top: spacing.xs),
          child: Text(
            catalogFamilyLabel(l10n, family),
            style: theme.textTheme.labelLarge,
          ),
        ),
      );
      for (final m in shown) {
        final selected = _def.measures.contains(m.key);
        final reason = selected ? null : rejection(m);
        final enabled = selected || (!atCap && reason == null);
        final tile = CheckboxListTile(
          key: Key('explore_measure_${wireOf(m.key)}'),
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(_measureName(l10n, m.key)),
          subtitle: reason == null ? null : Text(reason),
          value: selected,
          onChanged: enabled
              ? (v) => _emit(
                  v == true
                      ? _def.addMeasure(m.key).normalized(_catalog)
                      : _def.removeMeasure(m.key, _catalog),
                )
              : null,
        );
        groups.add(
          reason == null ? tile : Tooltip(message: reason, child: tile),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        heading(l10n.analyticsExploreMeasures),
        TextField(
          key: const Key('explore_measure_search'),
          decoration: InputDecoration(
            hintText: l10n.analyticsExploreSearchMeasures,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
        if (atCap)
          Text(
            l10n.analyticsExploreMaxMeasures,
            key: const Key('explore_measure_max'),
            style: theme.textTheme.bodySmall,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: groups,
        ),
      ],
    );
  }

  /// Agrupar por: a checkbox per catalog dimension, disabled with the reason
  /// a chosen measure rejects it, or at 3 chosen; the grain when Fecha is
  /// chosen, offering only the catalog's grains (FR-006).
  Widget _dimensions(AppLocalizations l10n, Widget Function(String) heading) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final atCap = _def.dimensions.length >= kMaxExploreDimensions;
    final grains =
        _catalog.dimensions[api.DimensionKey.date]?.grains ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        heading(l10n.analyticsExploreGroupBy),
        if (atCap)
          Text(
            l10n.analyticsExploreMaxDimensions,
            key: const Key('explore_dimension_max'),
            style: theme.textTheme.bodySmall,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final d in _catalog.dimensions.keys)
              Builder(
                builder: (_) {
                  final selected = _def.dimensions.contains(d);
                  final rejecting = selected
                      ? null
                      : _catalog.disabledReason(d, _def.measures);
                  final reason = rejecting == null
                      ? null
                      : l10n.analyticsExploreDimensionDisabled(
                          _measureName(l10n, rejecting),
                          _dimensionName(l10n, d),
                        );
                  final enabled = selected || (!atCap && reason == null);
                  final tile = CheckboxListTile(
                    key: Key('explore_dimension_${wireOf(d)}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(_dimensionName(l10n, d)),
                    subtitle: reason == null ? null : Text(reason),
                    value: selected,
                    onChanged: enabled
                        ? (v) => _emit(
                            v == true
                                ? _def.addDimension(d, _catalog)
                                : _def.removeDimension(d, _catalog),
                          )
                        : null,
                  );
                  return reason == null
                      ? tile
                      : Tooltip(message: reason, child: tile);
                },
              ),
          ],
        ),
        if (_def.hasDate && grains.isNotEmpty) ...[
          Text(l10n.analyticsExploreGrain, style: theme.textTheme.labelLarge),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<api.Grain>(
              key: const Key('explore_grain'),
              showSelectedIcon: false,
              emptySelectionAllowed: true,
              segments: [
                for (final g in grains)
                  ButtonSegment(
                    value: g,
                    label: Text(
                      grainLabel(l10n, g),
                      key: Key('explore_grain_${wireOf(g)}'),
                    ),
                  ),
              ],
              selected: {if (grains.contains(_def.grain)) _def.grain},
              onSelectionChanged: (s) {
                if (s.isNotEmpty) _emit(_def.copyWith(grain: s.first));
              },
            ),
          ),
        ],
      ],
    );
  }

  /// Ordenar por: "Predeterminado", then each chosen measure and dimension
  /// ascending and descending (FR-011: the server sorts, never the client).
  Widget _sort(AppLocalizations l10n, Widget Function(String) heading) {
    final spacing = Theme.of(context).spacing;
    final names = <String, String>{
      for (final m in _def.measures) wireOf(m): _measureName(l10n, m),
      for (final d in _def.dimensions) wireOf(d): _dimensionName(l10n, d),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        heading(l10n.analyticsExploreSortBy),
        // A form field keeps its own value; re-keying it on the definition's
        // sort makes it follow a sort cleared from outside.
        KeyedSubtree(
          key: ValueKey(('sort', _def.sort?.wire)),
          child: DropdownButtonFormField<String?>(
            key: const Key('explore_sort'),
            style: Theme.of(context).dropdownValue,
            isExpanded: true,
            initialValue: _def.sort?.wire,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.analyticsExploreSortDefault),
              ),
              for (final MapEntry(key: wire, value: name) in names.entries) ...[
                DropdownMenuItem(
                  value: wire,
                  child: Text(
                    l10n.analyticsExploreSortAscending(name),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: '-$wire',
                  child: Text(
                    l10n.analyticsExploreSortDescending(name),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
            onChanged: (v) =>
                _emit(_def.copyWith(sort: ExploreSort.fromWire(v))),
          ),
        ),
      ],
    );
  }

  /// Opciones de inventario: five optional fields, each empty for the
  /// server's default and refused outside the server's bounds (research R12).
  Widget _stock(AppLocalizations l10n) {
    final spacing = Theme.of(context).spacing;
    final s = _def.stock;
    void set(StockOptionsChoice v) => _emit(_def.copyWith(stock: v));

    Widget field(
      String name,
      String label,
      int? value,
      ({int min, int max}) range,
      StockOptionsChoice Function(int?) apply,
    ) => _BoundedIntField(
      key: Key('explore_stock_$name'),
      label: label,
      hint: l10n.analyticsExploreBoundsHint(range.min, range.max),
      value: value,
      min: range.min,
      max: range.max,
      debounce: widget.typingDebounce,
      onChanged: (v) => _emitTyped(_def.copyWith(stock: apply(v))),
    );

    return ExpansionTile(
      key: const Key('explore_stock'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.only(bottom: spacing.sm),
      title: Text(l10n.analyticsExploreStockOptions),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.sm,
          children: [
            field(
              'velocity',
              l10n.analyticsExploreStockVelocityDays,
              s.velocityDays,
              kVelocityDaysRange,
              (v) => s.copyWith(velocityDays: v),
            ),
            KeyedSubtree(
              key: ValueKey(('dead', s.deadDays)),
              child: DropdownButtonFormField<int?>(
                key: const Key('explore_stock_dead'),
                style: Theme.of(context).dropdownValue,
                isExpanded: true,
                initialValue: s.deadDays,
                decoration: InputDecoration(
                  labelText: l10n.analyticsExploreStockDeadDays,
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.analyticsExploreStockDefault),
                  ),
                  for (final days in kDeadDaysOptions)
                    DropdownMenuItem(value: days, child: Text('$days')),
                ],
                onChanged: (v) => set(s.copyWith(deadDays: v)),
              ),
            ),
            field(
              'slow_cover',
              l10n.analyticsExploreStockSlowCoverDays,
              s.slowCoverDays,
              kSlowCoverDaysRange,
              (v) => s.copyWith(slowCoverDays: v),
            ),
            field(
              'lead',
              l10n.analyticsExploreStockLeadDays,
              s.leadDays,
              kLeadDaysRange,
              (v) => s.copyWith(leadDays: v),
            ),
            field(
              'cover',
              l10n.analyticsExploreStockCoverDays,
              s.coverDays,
              kCoverDaysRange,
              (v) => s.copyWith(coverDays: v),
            ),
          ],
        ),
      ],
    );
  }
}

/// A whole-number field, empty for null. A value inside [min]–[max] (or an
/// empty field) goes to [onChanged] after [debounce], or at once on submit;
/// one outside shows the bound as its error and is not sent.
class _BoundedIntField extends StatefulWidget {
  const _BoundedIntField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.min,
    required this.max,
    required this.debounce,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final int? value;
  final int min;
  final int max;
  final Duration debounce;
  final ValueChanged<int?> onChanged;

  @override
  State<_BoundedIntField> createState() => _BoundedIntFieldState();
}

class _BoundedIntFieldState extends State<_BoundedIntField> {
  late final _controller = TextEditingController(
    text: widget.value?.toString() ?? '',
  );
  Timer? _timer;
  bool _invalid = false;

  @override
  void didUpdateWidget(_BoundedIntField old) {
    super.didUpdateWidget(old);
    // A value changed from outside (the address, Limpiar) replaces the text;
    // the user's own typing is left alone.
    if (widget.value != old.value &&
        int.tryParse(_controller.text) != widget.value) {
      _controller.text = widget.value?.toString() ?? '';
      _invalid = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// The typed value, or null for an empty field; `(false, _)` when out of
  /// bounds.
  (bool, int?) _parse(String text) {
    if (text.isEmpty) return (true, null);
    final v = int.tryParse(text);
    return (v != null && v >= widget.min && v <= widget.max, v);
  }

  void _changed(String text, {bool now = false}) {
    _timer?.cancel();
    final (valid, v) = _parse(text);
    setState(() => _invalid = !valid);
    if (!valid || v == widget.value) return;
    if (now) {
      widget.onChanged(v);
    } else {
      _timer = Timer(widget.debounce, () => widget.onChanged(v));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: _invalid
            ? l10n.analyticsExploreBoundsError(widget.min, widget.max)
            : null,
      ),
      onChanged: _changed,
      onSubmitted: (t) => _changed(t, now: true),
    );
  }
}
