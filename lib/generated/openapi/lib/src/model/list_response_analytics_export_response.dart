//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/analytics_export_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_response_analytics_export_response.g.dart';

/// ListResponseAnalyticsExportResponse
///
/// Properties:
/// * [items]
/// * [total]
@BuiltValue()
abstract class ListResponseAnalyticsExportResponse
    implements
        Built<
          ListResponseAnalyticsExportResponse,
          ListResponseAnalyticsExportResponseBuilder
        > {
  @BuiltValueField(wireName: r'items')
  BuiltList<AnalyticsExportResponse> get items;

  @BuiltValueField(wireName: r'total')
  int get total;

  ListResponseAnalyticsExportResponse._();

  factory ListResponseAnalyticsExportResponse([
    void updates(ListResponseAnalyticsExportResponseBuilder b),
  ]) = _$ListResponseAnalyticsExportResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListResponseAnalyticsExportResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListResponseAnalyticsExportResponse> get serializer =>
      _$ListResponseAnalyticsExportResponseSerializer();
}

class _$ListResponseAnalyticsExportResponseSerializer
    implements PrimitiveSerializer<ListResponseAnalyticsExportResponse> {
  @override
  final Iterable<Type> types = const [
    ListResponseAnalyticsExportResponse,
    _$ListResponseAnalyticsExportResponse,
  ];

  @override
  final String wireName = r'ListResponseAnalyticsExportResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListResponseAnalyticsExportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [
        FullType(AnalyticsExportResponse),
      ]),
    );
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ListResponseAnalyticsExportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(
      serializers,
      object,
      specifiedType: specifiedType,
    ).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ListResponseAnalyticsExportResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(AnalyticsExportResponse),
                    ]),
                  )
                  as BuiltList<AnalyticsExportResponse>;
          result.items.replace(valueDes);
          break;
        case r'total':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.total = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ListResponseAnalyticsExportResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListResponseAnalyticsExportResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}
