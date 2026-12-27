import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/l10n/app_localizations_en.dart';
import 'package:mbe_ui/l10n/app_localizations_es.dart';

/// The keys mbe-api's dashboard sends (`app/services/analytics/dashboard.py`).
const _kpis = [
  'net_sales',
  'margin_pct',
  'cost_coverage',
  'orders',
  'average_ticket',
  'refunds',
  'collected',
  'collected_today',
  'stock_value',
  'receivable_overdue',
  'dso',
  'uninvoiced_sales',
];
const _series = [
  'sales_over_time',
  'sales_by_facility',
  'sales_by_label',
  'sales_by_brand',
  'top_products',
  'top_customers',
  'payment_mix',
  'heatmap',
  'stock_value_by_facility',
  'receivable_overdue_trend',
  'top_debtors',
  'collected_vs_due',
  'invoice_coverage',
];
const _alerts = [
  'overdue_credit_orders',
  'lines_below_cost',
  'lines_without_cost',
  'refund_rate',
  'stock_outs',
  'below_reorder',
  'dead_stock',
  'uncosted_stock',
  'payables_overdue',
];

void main() {
  final languages = <String, AppLocalizations>{
    'es': AppLocalizationsEs(),
    'en': AppLocalizationsEn(),
  };

  for (final MapEntry(key: language, value: l10n) in languages.entries) {
    group(language, () {
      test('every known KPI key has its own text', () {
        for (final key in _kpis) {
          expect(kpiLabel(l10n, key), isNot(key), reason: key);
          expect(kpiLabel(l10n, key), isNotEmpty, reason: key);
        }
      });

      test('every known series key has its own text', () {
        for (final key in _series) {
          expect(seriesLabel(l10n, key), isNot(key), reason: key);
          expect(seriesLabel(l10n, key), isNotEmpty, reason: key);
        }
      });

      test('every known alert key has its own text', () {
        for (final key in _alerts) {
          expect(alertLabel(l10n, key), isNot(key), reason: key);
          expect(alertLabel(l10n, key), isNotEmpty, reason: key);
        }
      });

      test('every family has a heading', () {
        for (final f in AnalyticsFamily.values) {
          expect(familyLabel(l10n, f), isNotEmpty, reason: f.name);
        }
        expect(
          AnalyticsFamily.values.map((f) => familyLabel(l10n, f)).toSet(),
          hasLength(AnalyticsFamily.values.length),
        );
      });
    });
  }

  test('the refund alert names its branch', () {
    final es = AppLocalizationsEs();
    expect(
      alertLabel(es, 'refund_rate', facilityName: 'Centro'),
      contains('Centro'),
    );
  });

  test('an unknown key shows the key itself', () {
    final es = AppLocalizationsEs();
    expect(kpiLabel(es, 'new_kpi'), 'new_kpi');
    expect(seriesLabel(es, 'new_series'), 'new_series');
    expect(alertLabel(es, 'new_alert'), 'new_alert');
  });

  test('every known KPI has an icon; an unknown one the fallback', () {
    for (final key in _kpis) {
      expect(kKpiIcons, contains(key));
      expect(kpiIcon(key), kKpiIcons[key]);
    }
    expect(kpiIcon('new_kpi'), kKpiFallbackIcon);
    expect(kKpiFallbackIcon, isA<IconData>());
  });

  group('rowKeyLabel (spec 087 research R6)', () {
    final es = AppLocalizationsEs();
    RowKey k(api.DimensionKey d, String? value, String label) =>
        RowKey(dimension: d, value: value, label: label);

    test('fixed values have a name in both languages (#506, #541)', () {
      final en = AppLocalizationsEn();
      for (final (d, value, inEs, inEn) in [
        (api.DimensionKey.weekday, '1', 'Lunes', 'Monday'),
        (api.DimensionKey.weekday, '7', 'Domingo', 'Sunday'),
        (api.DimensionKey.paymentMethod, '1', 'Efectivo', 'Cash'),
        (api.DimensionKey.paymentTerms, 'credit', 'Crédito', 'Credit'),
        (api.DimensionKey.paymentTerms, 'immediate', 'Contado', 'Cash'),
        (api.DimensionKey.customerType, 'credit', 'Crédito', 'Credit'),
        (api.DimensionKey.customerType, 'cash', 'Contado', 'Cash'),
        (api.DimensionKey.documentType, 'invoice', 'Factura', 'Invoice'),
        (api.DimensionKey.documentType, 'credit_note', 'Nota de crédito', null),
        (
          api.DimensionKey.documentType,
          'payment_receipt',
          'Recibo de pago',
          null,
        ),
        (api.DimensionKey.documentStatus, 'stamped', 'Timbrados', 'Stamped'),
        (api.DimensionKey.documentStatus, 'cancelled', 'Cancelados', null),
        (api.DimensionKey.documentStatus, 'pending', 'Pendientes', null),
        (api.DimensionKey.commissionStatus, 'provisional', 'Provisional', null),
        (api.DimensionKey.commissionStatus, 'closed', 'Cerrado', 'Closed'),
      ]) {
        expect(rowKeyLabel(es, k(d, value, 'raw')), inEs);
        if (inEn != null) expect(rowKeyLabel(en, k(d, value, 'raw')), inEn);
        // A value this app doesn't know keeps the server's label.
        expect(rowKeyLabel(es, k(d, '777', 'raw')), 'raw');
        expect(rowKeyLabel(es, k(d, null, '(none)')), 'Sin valor');
      }
    });

    test('a movement type is named by its number, never the server label', () {
      expect(
        rowKeyLabel(es, k(api.DimensionKey.movementType, '12', '12')),
        'Conteo físico',
      );
      expect(
        rowKeyLabel(es, k(api.DimensionKey.movementType, '4', '4')),
        'Entrada de almacén',
      );
    });

    test('an unreadable movement type keeps the server label', () {
      expect(
        rowKeyLabel(es, k(api.DimensionKey.movementType, 'x', 'Otro')),
        'Otro',
      );
    });

    test('none is Sin valor; another dimension keeps the server label', () {
      expect(
        rowKeyLabel(es, k(api.DimensionKey.movementType, null, '(none)')),
        es.analyticsExploreNoValue,
      );
      expect(
        rowKeyLabel(es, k(api.DimensionKey.warehouse, '12', 'Matriz')),
        'Matriz',
      );
    });

    test('aging ranges are named in Spanish, never the server label '
        '(spec 088 research R6)', () {
      String aging(String v) =>
          rowKeyLabel(es, k(api.DimensionKey.agingBucket, v, v));
      expect(aging('current'), 'Al corriente');
      expect(aging('1-30'), '1–30 días');
      expect(aging('31-60'), '31–60 días');
      expect(aging('61-90'), '61–90 días');
      expect(aging('90+'), 'Más de 90 días');
    });

    test('due ranges are named in Spanish', () {
      String due(String v) =>
          rowKeyLabel(es, k(api.DimensionKey.dueBucket, v, v));
      expect(due('overdue'), 'Vencido');
      expect(due('1-7'), 'Vence en 1–7 días');
      expect(due('8-30'), 'Vence en 8–30 días');
      expect(due('31-60'), 'Vence en 31–60 días');
      expect(due('60+'), 'Vence en más de 60 días');
    });

    test('an unknown range keeps the server label', () {
      expect(
        rowKeyLabel(es, k(api.DimensionKey.agingBucket, '120+', '120+')),
        '120+',
      );
    });

    test('an empty agent or salesperson is Sin agente (spec 088 R6)', () {
      for (final d in [
        api.DimensionKey.salesAgent,
        api.DimensionKey.salesperson,
      ]) {
        expect(rowKeyLabel(es, k(d, null, '(none)')), 'Sin agente');
        expect(rowKeyLabel(es, k(d, '', '(none)')), 'Sin agente');
        expect(rowKeyLabel(es, k(d, '12', 'Ana López')), 'Ana López');
      }
      expect(
        rowKeyLabel(es, k(api.DimensionKey.customer, null, '(none)')),
        es.analyticsExploreNoValue,
      );
    });
  });
}
