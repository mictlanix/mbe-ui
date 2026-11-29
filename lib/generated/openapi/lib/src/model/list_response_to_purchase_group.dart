//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/to_purchase_group.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_response_to_purchase_group.g.dart';

/// ListResponseToPurchaseGroup
///
/// Properties:
/// * [items]
/// * [total]
@BuiltValue()
abstract class ListResponseToPurchaseGroup
    implements
        Built<ListResponseToPurchaseGroup, ListResponseToPurchaseGroupBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<ToPurchaseGroup> get items;

  @BuiltValueField(wireName: r'total')
  int get total;

  ListResponseToPurchaseGroup._();

  factory ListResponseToPurchaseGroup([
    void updates(ListResponseToPurchaseGroupBuilder b),
  ]) = _$ListResponseToPurchaseGroup;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListResponseToPurchaseGroupBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListResponseToPurchaseGroup> get serializer =>
      _$ListResponseToPurchaseGroupSerializer();
}

class _$ListResponseToPurchaseGroupSerializer
    implements PrimitiveSerializer<ListResponseToPurchaseGroup> {
  @override
  final Iterable<Type> types = const [
    ListResponseToPurchaseGroup,
    _$ListResponseToPurchaseGroup,
  ];

  @override
  final String wireName = r'ListResponseToPurchaseGroup';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListResponseToPurchaseGroup object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ToPurchaseGroup)]),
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
    ListResponseToPurchaseGroup object, {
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
    required ListResponseToPurchaseGroupBuilder result,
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
                      FullType(ToPurchaseGroup),
                    ]),
                  )
                  as BuiltList<ToPurchaseGroup>;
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
  ListResponseToPurchaseGroup deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListResponseToPurchaseGroupBuilder();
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
