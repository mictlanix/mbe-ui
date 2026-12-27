//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/analytics_recipient.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_response_analytics_recipient.g.dart';

/// ListResponseAnalyticsRecipient
///
/// Properties:
/// * [items]
/// * [total]
@BuiltValue()
abstract class ListResponseAnalyticsRecipient
    implements
        Built<
          ListResponseAnalyticsRecipient,
          ListResponseAnalyticsRecipientBuilder
        > {
  @BuiltValueField(wireName: r'items')
  BuiltList<AnalyticsRecipient> get items;

  @BuiltValueField(wireName: r'total')
  int get total;

  ListResponseAnalyticsRecipient._();

  factory ListResponseAnalyticsRecipient([
    void updates(ListResponseAnalyticsRecipientBuilder b),
  ]) = _$ListResponseAnalyticsRecipient;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListResponseAnalyticsRecipientBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListResponseAnalyticsRecipient> get serializer =>
      _$ListResponseAnalyticsRecipientSerializer();
}

class _$ListResponseAnalyticsRecipientSerializer
    implements PrimitiveSerializer<ListResponseAnalyticsRecipient> {
  @override
  final Iterable<Type> types = const [
    ListResponseAnalyticsRecipient,
    _$ListResponseAnalyticsRecipient,
  ];

  @override
  final String wireName = r'ListResponseAnalyticsRecipient';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListResponseAnalyticsRecipient object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AnalyticsRecipient)]),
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
    ListResponseAnalyticsRecipient object, {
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
    required ListResponseAnalyticsRecipientBuilder result,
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
                      FullType(AnalyticsRecipient),
                    ]),
                  )
                  as BuiltList<AnalyticsRecipient>;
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
  ListResponseAnalyticsRecipient deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListResponseAnalyticsRecipientBuilder();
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
