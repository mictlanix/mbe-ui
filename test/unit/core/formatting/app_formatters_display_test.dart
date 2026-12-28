import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mbe_ui/core/config/formatting_settings.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';

void main() {
  // DateFormat requires locale symbol data initialized before use — normally
  // done once at app startup (main.dart); a plain unit test has no app
  // startup to piggyback on (money_formatters_test.dart's own convention).
  setUpAll(() async {
    await initializeDateFormatting();
  });

  DisplayFormatters display({
    Locale locale = const Locale('es', 'MX'),
    FormattingSettings settings = const FormattingSettings(),
  }) => DisplayFormatters(locale: locale, settings: settings);

  group('display.monthYear', () {
    test('es keeps the month lowercase, as Spanish writes it', () {
      expect(display().monthYear(2026, 10), 'octubre de 2026');
      expect(display().monthYear(2026, 1), 'enero de 2026');
      expect(display().monthYear(2026, 12), 'diciembre de 2026');
    });

    test('monthName gives the bare month, stand-alone', () {
      expect(display().monthName(10), 'octubre');
      expect(display().monthName(1, capitalize: true), 'Enero');
      expect(display().monthName(13), emptyValuePlaceholder);
    });

    test('capitalize uppercases the first letter for titles', () {
      expect(
        display().monthYear(2026, 10, capitalize: true),
        'Octubre de 2026',
      );
    });

    test('en renders the English month name', () {
      final en = display(locale: const Locale('en'));
      expect(en.monthYear(2026, 10), 'October 2026');
      expect(en.monthYear(2026, 1), 'January 2026');
      expect(en.monthYear(2026, 12), 'December 2026');
    });

    test('an out-of-range month is the placeholder, never a throw', () {
      expect(display().monthYear(2026, 0), emptyValuePlaceholder);
      expect(display().monthYear(2026, 13), emptyValuePlaceholder);
    });
  });

  group('display.currency (contracts/formatting-surface.md)', () {
    test('formats a decimal amount at the default symbol/digits', () {
      expect(display().currency('120.5'), r'$120.50');
    });

    test('a high-precision value is not truncated to the wrong magnitude', () {
      final formatted = display().currency('1234567.891234');
      expect(formatted, r'$1,234,567.89');
      expect(formatted, isNot(contains('e')));
    });

    test('a configured symbol/digit count is honored', () {
      final custom = display(
        settings: const FormattingSettings(
          currencySymbol: 'S/',
          currencyDecimalDigits: 3,
        ),
      );
      expect(custom.currency('120.5'), 'S/120.500');
    });

    test('null renders the empty placeholder', () {
      expect(display().currency(null), emptyValuePlaceholder);
    });

    test('unparseable input renders the empty placeholder', () {
      expect(display().currency('not-a-number'), emptyValuePlaceholder);
    });
  });

  group('display.percent (contracts/formatting-surface.md)', () {
    test('renders two decimals and a % suffix at the default', () {
      expect(display().percent('0.16'), '16.00 %');
    });

    test(
      'deliberately not NumberFormat.percentPattern\'s bare form (research.md R4)',
      () {
        // percentPattern would render '16%' with no configurable decimals —
        // one of the two disagreeing behaviors this surface unifies away.
        expect(display().percent('0.16'), isNot('16%'));
      },
    );

    test('a configured decimal count is honored', () {
      final custom = display(
        settings: const FormattingSettings(percentDecimalDigits: 0),
      );
      expect(custom.percent('0.16'), '16 %');
    });

    test('null renders the empty placeholder', () {
      expect(display().percent(null), emptyValuePlaceholder);
    });

    test('unparseable input renders the empty placeholder', () {
      expect(display().percent('nope'), emptyValuePlaceholder);
    });
  });

  group('display.times (#587)', () {
    test('two decimals, grouped, and the sign', () {
      expect(display().times('0.4091'), '0.41×');
      expect(display().times('87.3100'), '87.31×');
      expect(display().times('1263.3284'), '1,263.33×');
    });

    test('null or unparseable renders the empty placeholder', () {
      expect(display().times(null), emptyValuePlaceholder);
      expect(display().times('nope'), emptyValuePlaceholder);
    });
  });

  group('display.percentPoints (spec 085 research R10)', () {
    test('a negative difference is the unsigned magnitude, no % sign', () {
      expect(
        display(locale: const Locale('en')).percentPoints('-0.0110'),
        '1.10',
      );
    });

    test('follows the locale: es-MX uses a point, es a comma', () {
      expect(display().percentPoints('-0.0110'), '1.10');
      expect(
        display(locale: const Locale('es')).percentPoints('-0.0110'),
        '1,10',
      );
    });

    test('a configured decimal count is honored', () {
      final custom = display(
        settings: const FormattingSettings(percentDecimalDigits: 0),
      );
      expect(custom.percentPoints('0.0420'), '4');
    });

    test('null renders the empty placeholder', () {
      expect(display().percentPoints(null), emptyValuePlaceholder);
    });

    test('unparseable input renders the empty placeholder', () {
      expect(display().percentPoints('nope'), emptyValuePlaceholder);
    });
  });

  group('display.date (spec 028 FR-011 — ISO default)', () {
    final probe = DateTime(2026, 8, 17, 14, 30);

    test('renders ISO yyyy-MM-dd at the default', () {
      expect(display().date(probe), '2026-08-17');
    });

    test('a deployment can opt out to a local pattern', () {
      final local = display(
        settings: const FormattingSettings(datePattern: 'd/M/yyyy'),
      );
      expect(local.date(probe), '17/8/2026');
    });

    test('null renders the empty placeholder', () {
      expect(display().date(null), emptyValuePlaceholder);
    });
  });

  group('display.dateTime (spec 028 FR-011 — ISO default)', () {
    final probe = DateTime(2026, 8, 17, 14, 30);

    test('renders ISO yyyy-MM-dd HH:mm at the default', () {
      expect(display().dateTime(probe), '2026-08-17 14:30');
    });

    test('a deployment can opt out to a local pattern', () {
      final local = display(
        settings: const FormattingSettings(dateTimePattern: 'd/M/yyyy HH:mm'),
      );
      expect(local.dateTime(probe), '17/8/2026 14:30');
    });

    test('null renders the empty placeholder', () {
      expect(display().dateTime(null), emptyValuePlaceholder);
    });
  });

  group('display.quantity', () {
    test('groups the whole part by the locale, never the decimals (#508)', () {
      expect(display().quantity('404869.24030'), '404,869.2403');
      expect(display().quantity('-1234567.0000'), '-1,234,567');
      expect(display().quantity('999.12345'), '999.12345');
      expect(display().quantity('1000'), '1,000');
    });

    test('drops trailing zeros at the default (digits=0)', () {
      expect(display().quantity('3.0000'), '3');
      expect(display().quantity('2.5000'), '2.5');
    });

    test('null renders the empty placeholder', () {
      expect(display().quantity(null), emptyValuePlaceholder);
    });

    test('unparseable input renders the empty placeholder', () {
      expect(display().quantity('nope'), emptyValuePlaceholder);
    });
  });

  group(
    'display.count (specs/034-price-list-retirement-ui research.md R3)',
    () {
      test('groups a whole number for both app locales', () {
        // es-MX groups thousands exactly like en-US (comma, not the
        // period-grouping Spain's es-ES uses) — the two app languages read
        // identically here, which is the correct Mexican convention, not a
        // bug.
        expect(display().count(4312), '4,312');
        expect(display(locale: const Locale('en')).count(4312), '4,312');
      });

      test('a locale is actually honored, not hardcoded', () {
        // de-DE groups with a period and would misread as a decimal if this
        // formatter ignored locale, proving `count` really delegates to
        // NumberFormat.decimalPattern(locale) rather than a fixed pattern.
        expect(display(locale: const Locale('de')).count(4312), '4.312');
      });

      test('a large count stays grouped, not truncated or abbreviated', () {
        expect(display().count(1234567), '1,234,567');
      });

      test('zero is rendered plainly', () {
        expect(display().count(0), '0');
      });
    },
  );
}
