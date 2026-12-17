import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';

/// One measure of the server's catalog (research R4).
class CatalogMeasure {
  const CatalogMeasure({
    required this.key,
    required this.fallbackLabel,
    required this.unit,
    required this.family,
    this.isBalance = false,
    this.sensitive = false,
    this.vatAffected = false,
    this.additive = false,
    this.dimensions = const {},
  });

  final api.MeasureKey key;

  /// The catalog's English label, used only when R5 has no string.
  final String fallbackLabel;
  final MeasureUnit unit;
  final api.Family family;
  final bool isBalance;
  final bool sensitive;
  final bool vatAffected;

  /// Share is sent only for additive measures.
  final bool additive;

  /// The dimensions it can be grouped or filtered by.
  final Set<api.DimensionKey> dimensions;
}

/// One dimension of the catalog; [grains] is non-empty only for `date`.
class CatalogDimension {
  const CatalogDimension({
    required this.key,
    required this.fallbackLabel,
    this.grains = const [],
  });

  final api.DimensionKey key;
  final String fallbackLabel;
  final List<api.Grain> grains;
}

/// The measures and dimensions the user may choose, mapped once per session
/// (research R4). The catalog is the authority for what is offered (FR-002).
class ExploreCatalog {
  const ExploreCatalog({this.measures = const [], this.dimensions = const {}});

  /// Catalog order.
  final List<CatalogMeasure> measures;
  final Map<api.DimensionKey, CatalogDimension> dimensions;

  bool get isEmpty => measures.isEmpty;

  CatalogMeasure? measure(api.MeasureKey key) =>
      measures.where((m) => m.key == key).firstOrNull;

  /// Whether [measure] can be grouped or filtered by [dimension]. An unknown
  /// measure does not apply.
  bool applies(api.MeasureKey measure, api.DimensionKey dimension) =>
      this.measure(measure)?.dimensions.contains(dimension) ?? false;

  /// The first of [chosenMeasures], in the order given, that rejects
  /// [dimension]; null when the dimension is allowed (FR-005). A measure
  /// missing from the catalog is not counted as rejecting.
  api.MeasureKey? disabledReason(
    api.DimensionKey dimension,
    Iterable<api.MeasureKey> chosenMeasures,
  ) {
    for (final key in chosenMeasures) {
      final m = measure(key);
      if (m != null && !m.dimensions.contains(dimension)) return key;
    }
    return null;
  }

  /// The measures grouped by family, families in first-appearance order and
  /// measures in catalog order.
  Map<api.Family, List<CatalogMeasure>> get measuresByFamily {
    final out = <api.Family, List<CatalogMeasure>>{};
    for (final m in measures) {
      (out[m.family] ??= []).add(m);
    }
    return out;
  }
}
