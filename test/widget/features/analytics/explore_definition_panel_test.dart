import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_definition_panel.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Holds the definition, as the screen does, and records every change.
class _Host extends StatefulWidget {
  const _Host({required this.initial, required this.changes});

  final ExploreDefinition initial;
  final List<ExploreDefinition> changes;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late var _def = widget.initial;

  @override
  Widget build(BuildContext context) => ExploreDefinitionPanel(
    definition: _def,
    catalog: catalogFixture(),
    onChanged: (d) {
      widget.changes.add(d);
      setState(() => _def = d);
    },
  );
}

void main() {
  late AnalyticsHarness harness;
  late List<ExploreDefinition> changes;
  setUp(() {
    harness = AnalyticsHarness();
    changes = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    ExploreDefinition definition = const ExploreDefinition(),
    User? who,
  }) => harness.pumpChild(
    tester,
    _Host(initial: definition, changes: changes),
    who: who ?? AnalyticsHarness.admin(),
    surface: const Size(900, 4000),
    extraOverrides: [
      customerDisplayNameProvider.overrideWith(
        (ref, id) async => 'Cliente $id',
      ),
    ],
  );

  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  ExploreDefinition withMeasures(List<api.MeasureKey> ms) =>
      ExploreDefinition(measures: ms);

  group('sections', () {
    testWidgets('the sections show in the contract order', (tester) async {
      await pump(
        tester,
        definition: withMeasures([
          api.MeasureKey.netSales,
          api.MeasureKey.onHand,
        ]),
      );
      final order = [
        'explore_period_thisMonth',
        'explore_facility',
        'explore_comparison',
        'explore_measure_search',
        'explore_dimension_date',
        'explore_filter_product',
        'explore_sort',
        'explore_top',
        'explore_others',
        'explore_vat',
        'explore_stock',
      ];
      final ys = [for (final k in order) tester.getTopLeft(key(k)).dy];
      for (var i = 1; i < ys.length; i++) {
        expect(ys[i], greaterThan(ys[i - 1]), reason: order[i]);
      }
    });

    testWidgets('a scoped user gets no Sucursal', (tester) async {
      await pump(tester, who: AnalyticsHarness.user());
      expect(key('explore_facility'), findsNothing);
    });

    testWidgets('the comparison applies at once', (tester) async {
      await pump(tester);
      await tap(tester, 'explore_comparison_none');
      expect(changes.last.comparison, ExploreComparison.none);
    });
  });

  group('measures', () {
    testWidgets('grouped by family with Spanish names; search filters', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Ventas'), findsOneWidget);
      expect(find.text('Costo y utilidad'), findsOneWidget);
      expect(find.text('Inventario'), findsWidgets);
      expect(find.text('Ventas netas'), findsOneWidget);

      await tester.enterText(key('explore_measure_search'), 'inventario');
      await tester.pumpAndSettle();
      expect(key('explore_measure_net_sales'), findsNothing);
      expect(key('explore_measure_on_hand'), findsNothing);

      await tester.enterText(key('explore_measure_search'), 'netas');
      await tester.pumpAndSettle();
      expect(key('explore_measure_net_sales'), findsOneWidget);
      expect(key('explore_measure_orders'), findsNothing);
    });

    testWidgets('checking and unchecking a measure', (tester) async {
      await pump(tester);
      await tap(tester, 'explore_measure_net_sales');
      expect(changes.last.measures, [api.MeasureKey.netSales]);
      await tap(tester, 'explore_measure_net_sales');
      expect(changes.last.measures, isEmpty);
    });

    testWidgets('at 12 chosen the rest are disabled with the helper', (
      tester,
    ) async {
      final cat = catalogFixture();
      final twelve = [for (final m in cat.measures.take(12)) m.key];
      final thirteenth = cat.measures[12].key;
      await pump(tester, definition: withMeasures(twelve));
      expect(find.text('Máximo 12 medidas'), findsOneWidget);
      final tile = tester.widget<CheckboxListTile>(
        key('explore_measure_${wireOf(thirteenth)}'),
      );
      expect(tile.onChanged, isNull);
    });

    testWidgets('a measure a chosen dimension rejects is disabled with the '
        'reason', (tester) async {
      await pump(
        tester,
        definition: const ExploreDefinition(
          dimensions: [api.DimensionKey.customer],
        ),
      );
      final tile = tester.widget<CheckboxListTile>(
        key('explore_measure_collected'),
      );
      expect(tile.onChanged, isNull);
      expect(find.textContaining('no se agrupa por «Cliente»'), findsWidgets);
    });
  });

  group('dimensions', () {
    testWidgets('a dimension a chosen measure rejects is disabled with the '
        'reason', (tester) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.collected]));
      final tile = tester.widget<CheckboxListTile>(
        key('explore_dimension_customer'),
      );
      expect(tile.onChanged, isNull);
      expect(find.textContaining('no se agrupa por «Cliente»'), findsOneWidget);
    });

    testWidgets('at 3 chosen the rest are disabled with the helper', (
      tester,
    ) async {
      await pump(
        tester,
        definition: const ExploreDefinition(
          measures: [api.MeasureKey.netSales],
          dimensions: [
            api.DimensionKey.facility,
            api.DimensionKey.customer,
            api.DimensionKey.product,
          ],
        ),
      );
      expect(find.text('Máximo 3 dimensiones'), findsOneWidget);
      expect(
        tester
            .widget<CheckboxListTile>(key('explore_dimension_brand'))
            .onChanged,
        isNull,
      );
    });

    testWidgets('the grain shows only with Fecha, with the catalog grains', (
      tester,
    ) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.netSales]));
      expect(key('explore_grain'), findsNothing);
      await tap(tester, 'explore_dimension_date');
      expect(changes.last.dimensions, [api.DimensionKey.date]);
      expect(key('explore_grain'), findsOneWidget);
      for (final g in ['day', 'week', 'month', 'quarter', 'year']) {
        expect(key('explore_grain_$g'), findsOneWidget);
      }
      await tap(tester, 'explore_grain_week');
      expect(changes.last.grain, api.Grain.week);
    });
  });

  group('sort, show, VAT and stock', () {
    testWidgets('sort lists only the chosen keys', (tester) async {
      await pump(
        tester,
        definition: const ExploreDefinition(
          measures: [api.MeasureKey.netSales],
          dimensions: [api.DimensionKey.customer],
        ),
      );
      await tap(tester, 'explore_sort');
      expect(find.text('Predeterminado'), findsWidgets);
      expect(find.text('Ventas netas (descendente)'), findsWidgets);
      expect(find.text('Cliente (ascendente)'), findsWidgets);
      expect(find.textContaining('Pedidos ('), findsNothing);
      await tester.tap(find.text('Ventas netas (descendente)').last);
      await tester.pumpAndSettle();
      expect(changes.last.sort?.wire, '-net_sales');
    });

    testWidgets('top N applies after the pause and refuses out of bounds', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(key('explore_top'), '150');
      await tester.pump(kExploreTypingDebounce);
      expect(find.text('Escribe un número entre 1 y 100.'), findsOneWidget);
      expect(changes, isEmpty);

      await tester.enterText(key('explore_top'), '10');
      await tester.pump(const Duration(milliseconds: 100));
      expect(changes, isEmpty);
      await tester.pump(kExploreTypingDebounce);
      expect(changes.last.top, 10);

      await tap(tester, 'explore_others');
      expect(changes.last.showOthers, isFalse);
    });

    testWidgets('VAT and stock options show only when they apply', (
      tester,
    ) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.orders]));
      expect(key('explore_vat'), findsNothing);
      expect(key('explore_stock'), findsNothing);

      await tap(tester, 'explore_measure_net_sales');
      expect(key('explore_vat'), findsOneWidget);
      await tester.tap(find.text('Con IVA'));
      await tester.pumpAndSettle();
      expect(changes.last.vatIncluded, isTrue);

      await tap(tester, 'explore_measure_on_hand');
      expect(key('explore_stock'), findsOneWidget);
    });

    testWidgets('a stock day out of bounds is refused with the bound', (
      tester,
    ) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.onHand]));
      await tap(tester, 'explore_stock');
      await tester.enterText(key('explore_stock_velocity'), '10');
      await tester.pump(kExploreTypingDebounce);
      expect(find.text('Escribe un número entre 30 y 365.'), findsOneWidget);
      expect(changes, isEmpty);
      await tester.enterText(key('explore_stock_velocity'), '60');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(changes.last.stock.velocityDays, 60);
    });
  });

  group('filters', () {
    testWidgets('rows only for applicable dimensions with a picker right', (
      tester,
    ) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.netSales]));
      for (final d in [
        'customer',
        'salesperson',
        'product',
        'label',
        'payment_method',
      ]) {
        expect(key('explore_filter_$d'), findsOneWidget, reason: d);
      }
      // Sales measures accept neither supplier nor warehouse.
      expect(key('explore_filter_supplier'), findsNothing);
      expect(key('explore_filter_warehouse'), findsNothing);
      // Facility is set by Sucursal, not a filter.
      expect(key('explore_filter_facility'), findsNothing);
    });

    testWidgets('without the catalog right there is no row', (tester) async {
      await pump(
        tester,
        definition: withMeasures([api.MeasureKey.netSales]),
        who: AnalyticsHarness.user(rights: {SystemObject.salesByCustomer: 2}),
      );
      expect(key('explore_filter_customer'), findsNothing);
      expect(key('explore_filter_payment_method'), findsOneWidget);
    });

    testWidgets('Agregar opens the picker', (tester) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.netSales]));
      expect(key('explore_filter_customer_picker'), findsNothing);
      await tap(tester, 'explore_filter_customer_add');
      expect(key('explore_filter_customer_picker'), findsOneWidget);
    });

    testWidgets('a payment method picked adds a chip that removes', (
      tester,
    ) async {
      await pump(tester, definition: withMeasures([api.MeasureKey.netSales]));
      await tap(tester, 'explore_filter_payment_method_add');
      await tester.tap(key('explore_filter_payment_method_option_1'));
      await tester.pumpAndSettle();
      expect(changes.last.filters, [
        const ExploreFilter(
          dimension: api.DimensionKey.paymentMethod,
          value: '1',
          label: 'Efectivo',
        ),
      ]);
      expect(key('explore_filter_payment_method_1'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: key('explore_filter_payment_method_1'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();
      expect(changes.last.filters, isEmpty);
    });

    testWidgets('chips from an address resolve names and show without a '
        'picker', (tester) async {
      await pump(
        tester,
        definition: const ExploreDefinition(
          measures: [api.MeasureKey.netSales],
          filters: [
            ExploreFilter(dimension: api.DimensionKey.customer, value: '9'),
            ExploreFilter(dimension: api.DimensionKey.facility, value: '51'),
            ExploreFilter(dimension: api.DimensionKey.brand, value: 'Acme'),
          ],
        ),
      );
      expect(find.text('Cliente 9'), findsOneWidget);
      expect(find.text('Sucursal 51'), findsOneWidget);
      expect(find.text('Acme'), findsOneWidget);
      // No picker for facility or brand: removable, never added.
      expect(key('explore_filter_facility_add'), findsNothing);
      expect(key('explore_filter_brand_add'), findsNothing);

      await tester.ensureVisible(key('explore_filter_brand_Acme'));
      await tester.tap(
        find.descendant(
          of: key('explore_filter_brand_Acme'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();
      expect(changes.last.filters.map((f) => f.value), ['9', '51']);
    });

    testWidgets('a chip without the catalog right shows kind and number', (
      tester,
    ) async {
      await pump(
        tester,
        definition: const ExploreDefinition(
          measures: [api.MeasureKey.netSales],
          filters: [
            ExploreFilter(dimension: api.DimensionKey.customer, value: '9'),
          ],
        ),
        who: AnalyticsHarness.user(),
      );
      expect(find.text('Cliente 9'), findsNothing);
      expect(key('explore_filter_customer_9'), findsOneWidget);
    });
  });
}
