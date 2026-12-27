import 'package:built_value/serializer.dart';
import 'package:flutter/foundation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

/// Reads the analytics catalog without the measures, dimensions and grains
/// this version of the app does not know (mbe-ui#537).
///
/// The generated enums throw on an unknown value, so one measure added on
/// the server made the app refuse the whole catalog, and Explorar and
/// Reportes stopped working until the app was updated. An entry left out
/// here shows up once the client is regenerated.
class AnalyticsCatalogSerializer
    implements PrimitiveSerializer<api.AnalyticsCatalogResponse> {
  const AnalyticsCatalogSerializer();

  static final _generated =
      api.AnalyticsCatalogResponse.serializer
          as PrimitiveSerializer<api.AnalyticsCatalogResponse>;

  @override
  Iterable<Type> get types => _generated.types;

  @override
  String get wireName => _generated.wireName;

  @override
  Object serialize(
    Serializers serializers,
    api.AnalyticsCatalogResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) => _generated.serialize(serializers, object, specifiedType: specifiedType);

  @override
  api.AnalyticsCatalogResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    Set<Object?> wires(Iterable<Object> values, Type type) => {
      for (final v in values)
        serializers.serialize(v, specifiedType: FullType(type)),
    };
    final measures = wires(api.MeasureKey.values, api.MeasureKey);
    final dimensions = wires(api.DimensionKey.values, api.DimensionKey);
    final grains = wires(api.Grain.values, api.Grain);
    final skipped = <Object?>{};

    bool isKnown(Set<Object?> known, Object? value) {
      if (known.contains(value)) return true;
      skipped.add(value);
      return false;
    }

    // The entries whose key is known, each with only the known values in
    // its [list]. Anything of another shape is left for the generated
    // serializer to refuse.
    Object? knownEntries(
      Object? entries,
      Set<Object?> keys,
      String list,
      Set<Object?> values,
    ) {
      if (entries is! List) return entries;
      return [
        for (final entry in entries)
          if (entry is! Map)
            entry
          else if (isKnown(keys, entry['key']))
            {
              ...entry,
              if (entry[list] case final List<Object?> all)
                list: [
                  for (final v in all)
                    if (isKnown(values, v)) v,
                ],
            },
      ];
    }

    // The JSON plugin hands an object over as [name, value, name, value…].
    final fields = (serialized as Iterable<Object?>).toList();
    for (var i = 0; i + 1 < fields.length; i += 2) {
      fields[i + 1] = switch (fields[i]) {
        'measures' => knownEntries(
          fields[i + 1],
          measures,
          'dimensions',
          dimensions,
        ),
        'dimensions' => knownEntries(
          fields[i + 1],
          dimensions,
          'grains',
          grains,
        ),
        _ => fields[i + 1],
      };
    }
    if (skipped.isNotEmpty) {
      debugPrint('analytics-catalog: left out unknown ${skipped.join(', ')}');
    }
    return _generated.deserialize(
      serializers,
      fields,
      specifiedType: specifiedType,
    );
  }
}
