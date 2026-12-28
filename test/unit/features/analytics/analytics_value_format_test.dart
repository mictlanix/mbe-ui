import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mbe_ui/core/config/formatting_settings.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/l10n/app_localizations_en.dart';

void main() {
  late AppFormatters fmt;
  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initializeDateFormatting();
    fmt = AppFormatters(
      locale: const Locale('en', 'US'),
      settings: const FormattingSettings(),
    );
  });

  String format(MeasureUnit unit, String? value) =>
      formatValue(fmt, l10n, unit, value);

  group('formatValue', () {
    test('times is a number of times, not a percentage (#587)', () {
      expect(format(MeasureUnit.times, '0.4091'), '0.41×');
    });

    test('a ratio is a percentage', () {
      expect(format(MeasureUnit.ratio, '0.2530'), '25.30 %');
    });

    test('money is currency', () {
      expect(format(MeasureUnit.money, '1204330.10'), r'$1,204,330.10');
    });

    test('a count reads a decimal string and groups it', () {
      expect(format(MeasureUnit.count, '1482.0000'), '1,482');
      expect(format(MeasureUnit.count, '1482'), '1,482');
      expect(format(MeasureUnit.count, '0'), '0');
    });

    test('a count is never round-tripped through double', () {
      // 2^53 + 1: a double would round it to ...992.
      expect(
        format(MeasureUnit.count, '9007199254740993.0000'),
        '9,007,199,254,740,993',
      );
    });

    test('quantity and an unknown unit drop trailing zeros', () {
      expect(format(MeasureUnit.quantity, '2.5000'), '2.5');
      expect(format(MeasureUnit.unknown, '2.5000'), '2.5');
    });

    test('days are a quantity with the unit', () {
      expect(format(MeasureUnit.days, '42.0000'), l10n.analyticsDays('42'));
    });

    test('null and garbage show the placeholder, for every unit', () {
      for (final unit in MeasureUnit.values) {
        expect(format(unit, null), emptyValuePlaceholder, reason: unit.name);
        expect(format(unit, 'nope'), emptyValuePlaceholder, reason: unit.name);
      }
    });
  });

  group('kpiChange', () {
    KpiChange? change(MeasureUnit unit, KpiFigure kpi) =>
        kpiChange(fmt, l10n, unit, kpi);

    test('money, count, quantity and days show change_pct, unsigned', () {
      const kpi = KpiFigure(
        key: 'net_sales',
        value: '110',
        comparison: '100',
        change: '10',
        changePct: '0.0820',
      );
      for (final unit in [
        MeasureUnit.money,
        MeasureUnit.count,
        MeasureUnit.quantity,
        MeasureUnit.days,
      ]) {
        final c = change(unit, kpi)!;
        expect(c.text, '8.20 %', reason: unit.name);
        expect(c.direction, KpiChangeDirection.up, reason: unit.name);
      }
    });

    test('a negative change points down and keeps the magnitude', () {
      final c = change(
        MeasureUnit.money,
        const KpiFigure(
          key: 'net_sales',
          value: '90',
          comparison: '100',
          change: '-10',
          changePct: '-0.1000',
        ),
      )!;
      expect(c.text, '10.00 %');
      expect(c.direction, KpiChangeDirection.down);
    });

    test('a ratio change is in points, from change', () {
      final c = change(
        MeasureUnit.ratio,
        const KpiFigure(
          key: 'margin_pct',
          value: '0.2530',
          comparison: '0.2640',
          change: '-0.0110',
          changePct: '-0.0417',
        ),
      )!;
      expect(c.text, l10n.analyticsChangePoints('1.10'));
      expect(c.direction, KpiChangeDirection.down);
    });

    test('a times change is a percentage, from change_pct (#587)', () {
      final c = change(
        MeasureUnit.times,
        const KpiFigure(
          key: 'turnover',
          value: '0.5',
          comparison: '0.4',
          change: '0.1',
          changePct: '0.2500',
        ),
      )!;
      expect(c.text, '25.00 %');
    });

    test('a null comparison gives no change', () {
      expect(
        change(
          MeasureUnit.money,
          const KpiFigure(key: 'net_sales', value: '110', changePct: '0.1'),
        ),
        isNull,
      );
    });

    test('an unreadable change gives no change', () {
      expect(
        change(
          MeasureUnit.money,
          const KpiFigure(key: 'net_sales', value: '0', comparison: '0'),
        ),
        isNull,
      );
    });

    test('a zero change is flat', () {
      final c = change(
        MeasureUnit.money,
        const KpiFigure(
          key: 'net_sales',
          value: '100',
          comparison: '100',
          change: '0.00',
          changePct: '0.0000',
        ),
      )!;
      expect(c.direction, KpiChangeDirection.flat);
      expect(c.text, '0.00 %');
    });
  });

  group('unitForKpi', () {
    test('the catalog decides, by the same key', () {
      expect(
        unitForKpi('net_sales', const {'net_sales': MeasureUnit.money}),
        MeasureUnit.money,
      );
      expect(
        unitForKpi('stock_value', const {'stock_value': MeasureUnit.quantity}),
        MeasureUnit.quantity,
      );
    });

    test('three keys have a fixed fallback', () {
      expect(unitForKpi('collected_today', const {}), MeasureUnit.money);
      expect(unitForKpi('stock_value', const {}), MeasureUnit.money);
      expect(unitForKpi('dso', const {}), MeasureUnit.days);
    });

    test('anything else is unknown', () {
      expect(unitForKpi('new_kpi', const {}), MeasureUnit.unknown);
    });
  });

  group('formatFileSize', () {
    String size(int bytes) => formatFileSize(l10n, fmt, bytes);

    test('under a megabyte reads in KB, at least 1', () {
      expect(size(0), '1 KB');
      expect(size(700), '1 KB');
      expect(size(45213), '44 KB');
      expect(size(1024 * 1024 - 1), '1,024 KB');
    });

    test('a megabyte or more reads in MB, groups included', () {
      expect(size(1024 * 1024), '1 MB');
      expect(size(5 * 1024 * 1024 + 400000), '5 MB');
    });
  });
}
