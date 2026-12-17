import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../accounts/accounts_test_access.dart';

const _costMeasures = {
  api.MeasureKey.costOfSales,
  api.MeasureKey.grossMargin,
  api.MeasureKey.marginPct,
  api.MeasureKey.costCoverage,
};

/// Every generated measure, each accepting every dimension.
ExploreCatalog _catalog({Set<api.MeasureKey> without = const {}}) =>
    ExploreCatalog(
      measures: [
        for (final k in api.MeasureKey.values)
          if (!without.contains(k))
            CatalogMeasure(
              key: k,
              fallbackLabel: k.name,
              unit: MeasureUnit.money,
              family: api.Family.sales,
              dimensions: api.DimensionKey.values.toSet(),
            ),
      ],
      dimensions: {
        for (final d in api.DimensionKey.values)
          d: CatalogDimension(key: d, fallbackLabel: d.name),
      },
    );

final _read = AccessRight.read.value;
final _admin = accessFor({}, administrator: true);
final _es = lookupAppLocalizations(const Locale('es'));
final _en = lookupAppLocalizations(const Locale('en'));

ReadyReport _byId(String id) => kReadyReports.singleWhere((r) => r.id == id);

Set<String> _listedIds(ExploreCatalog catalog, AccessControlService access) => {
  for (final r in kReadyReports)
    if (r.listed(catalog, access)) r.id,
};

void main() {
  group('kReadyReports (research R9)', () {
    test('has 21 entries with unique ids and a title in each locale', () {
      expect(kReadyReports, hasLength(21));
      expect(kReadyReports.map((r) => r.id).toSet(), hasLength(21));
      for (final r in kReadyReports) {
        expect(r.title(_es), isNot(r.id), reason: r.id);
        expect(r.title(_en), isNot(r.id), reason: r.id);
      }
    });

    test('each definition validates against a full catalog', () {
      final catalog = _catalog();
      for (final r in kReadyReports) {
        final target = r.target;
        if (target is! ExploreTarget) continue;
        final d = target.template;
        expect(d.measures, isNotEmpty, reason: r.id);
        // normalized drops a sort or filter naming nothing chosen.
        expect(d.normalized(catalog), d, reason: r.id);
        for (final dim in d.dimensions) {
          expect(catalog.disabledReason(dim, d.measures), isNull);
        }
      }
    });

    test('only "Resumen de ventas por mes" sets a period', () {
      for (final r in kReadyReports) {
        final target = r.target;
        if (target is! ExploreTarget) continue;
        expect(
          target.template.period,
          r.id == 'sales_by_month'
              ? const PresetPeriod(PeriodPreset.thisYear)
              : const PresetPeriod(PeriodPreset.thisMonth),
          reason: r.id,
        );
      }
    });

    test('the best sellers sort by units sold, descending', () {
      final t = _byId('best_sellers_of_customer').target as ExploreTarget;
      expect(t.template.sort!.wire, '-units_sold');
      expect(t.template.needs, {NeedChoice.customer});
    });
  });

  group('listed (FR-019, clarification Q2)', () {
    test('an administrator with the full catalog sees every report', () {
      expect(_listedIds(_catalog(), _admin), hasLength(21));
    });

    test('profit reports are absent without the cost measures', () {
      final ids = _listedIds(_catalog(without: _costMeasures), _admin);
      expect(
        ids,
        isNot(
          anyOf(
            contains('profit_by_customer'),
            contains('profit_by_salesperson'),
            contains('profit_by_product'),
          ),
        ),
      );
      expect(ids, contains('best_sellers_of_customer'));
    });

    test('a choice report needs its picker right', () {
      final orders = {SystemObject.salesOrders: _read};
      final none = _listedIds(_catalog(), accessFor(orders));
      expect(none, isNot(contains('best_sellers_of_customer')));
      expect(none, isNot(contains('best_sellers_of_salesperson')));
      // Neither picker: the dialog has nothing to show.
      expect(none, isNot(contains('orders_of_customer_or_salesperson')));

      // Customers (2) read.
      final customers = _listedIds(
        _catalog(),
        accessFor({...orders, SystemObject.customers: _read}),
      );
      expect(customers, contains('best_sellers_of_customer'));
      expect(customers, isNot(contains('best_sellers_of_salesperson')));
      expect(customers, contains('orders_of_customer_or_salesperson'));

      // Employees (6) read.
      final employees = _listedIds(
        _catalog(),
        accessFor({...orders, SystemObject.employees: _read}),
      );
      expect(employees, contains('best_sellers_of_salesperson'));
      expect(employees, isNot(contains('best_sellers_of_customer')));
      expect(employees, contains('orders_of_customer_or_salesperson'));
    });

    test('a document list follows canOpenDetail', () {
      final pickers = {
        SystemObject.customers: _read,
        SystemObject.employees: _read,
      };
      final without = _listedIds(_catalog(), accessFor(pickers));
      expect(without, isNot(contains('lines_sold')));
      expect(without, isNot(contains('orders_of_customer_or_salesperson')));

      // SalesOrders (7) read.
      final with_ = _listedIds(
        _catalog(),
        accessFor({...pickers, SystemObject.salesOrders: _read}),
      );
      expect(
        with_,
        containsAll(['lines_sold', 'orders_of_customer_or_salesperson']),
      );
    });
  });

  group('groupReports', () {
    test('keeps display order and hides a group with nothing listed', () {
      final all = groupReports(kReadyReports);
      expect(all.keys, ReportGroup.values);

      // No cost and no pickers: Utilidad y más vendidos is empty.
      final catalog = _catalog(without: _costMeasures);
      final access = accessFor({SystemObject.salesOrders: _read});
      final grouped = groupReports(
        kReadyReports.where((r) => r.listed(catalog, access)),
      );
      expect(grouped.keys, [ReportGroup.ventas, ReportGroup.productos]);
    });

    test('every group has a title', () {
      for (final g in ReportGroup.values) {
        expect(reportGroupTitle(g, _es), isNotEmpty);
      }
    });
  });

  group('matches (FR-020)', () {
    test('a blank query matches every report', () {
      expect(kReadyReports.every((r) => r.matches('  ', _es)), isTrue);
    });

    test('is case- and accent-insensitive and spans groups', () {
      final hits = kReadyReports.where((r) => r.matches('VENDEDOR', _es));
      expect(hits.map((r) => r.group).toSet(), ReportGroup.values.toSet());

      final title = _byId('sales_by_day').title(_es);
      expect(title, contains('í'));
      expect(_byId('sales_by_day').matches('dia', _es), isTrue);
      expect(_byId('sales_by_day').matches('zzz', _es), isFalse);
    });
  });
}
