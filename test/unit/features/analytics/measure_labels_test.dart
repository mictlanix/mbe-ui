import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_ui/core/network/api_serializers.dart';

import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/l10n/app_localizations_en.dart';
import 'package:mbe_ui/l10n/app_localizations_es.dart';

/// Research R5: every key the generated client knows has its own name in both
/// languages, so a regenerated client with a new key fails here, not on screen.
void main() {
  const fallback = '\u0000fallback';
  final locales = <String, AppLocalizations>{
    'es': AppLocalizationsEs(),
    'en': AppLocalizationsEn(),
  };

  String wire<T>(T value) =>
      appSerializers.serialize(value, specifiedType: FullType(T))! as String;

  for (final MapEntry(key: locale, value: l10n) in locales.entries) {
    test('every measure key has a $locale name', () {
      for (final key in api.MeasureKey.values) {
        final w = wire<api.MeasureKey>(key);
        final label = measureLabel(l10n, w, fallback);
        expect(label, isNot(fallback), reason: w);
        expect(label, isNot(w), reason: w);
      }
    });

    test('every dimension key has a $locale name', () {
      for (final key in api.DimensionKey.values) {
        final w = wire<api.DimensionKey>(key);
        final label = dimensionLabel(l10n, w, fallback);
        expect(label, isNot(fallback), reason: w);
        expect(label, isNot(w), reason: w);
      }
    });

    test('every grain has a $locale name', () {
      for (final grain in api.Grain.values) {
        expect(grainLabel(l10n, grain), isNot(grain.name), reason: grain.name);
      }
    });
  }

  test('the names differ between languages', () {
    expect(
      measureLabel(locales['es']!, 'net_sales'),
      isNot(measureLabel(locales['en']!, 'net_sales')),
    );
  });

  test('an unknown key shows the fallback, then itself', () {
    final l10n = locales['es']!;
    expect(measureLabel(l10n, 'new_measure', 'New measure'), 'New measure');
    expect(measureLabel(l10n, 'new_measure'), 'new_measure');
    expect(dimensionLabel(l10n, 'new_dim', 'New dim'), 'New dim');
    expect(dimensionLabel(l10n, 'new_dim'), 'new_dim');
  });
}
