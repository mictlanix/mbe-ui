//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'analytics_recipient.g.dart';

/// An active user, as the recipients and share pickers list them (#400).
///
/// Properties:
/// * [userId]
/// * [name] - The user's employee name.
@BuiltValue()
abstract class AnalyticsRecipient
    implements Built<AnalyticsRecipient, AnalyticsRecipientBuilder> {
  @BuiltValueField(wireName: r'user_id')
  String get userId;

  /// The user's employee name.
  @BuiltValueField(wireName: r'name')
  String? get name;

  AnalyticsRecipient._();

  factory AnalyticsRecipient([void updates(AnalyticsRecipientBuilder b)]) =
      _$AnalyticsRecipient;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnalyticsRecipientBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnalyticsRecipient> get serializer =>
      _$AnalyticsRecipientSerializer();
}

class _$AnalyticsRecipientSerializer
    implements PrimitiveSerializer<AnalyticsRecipient> {
  @override
  final Iterable<Type> types = const [AnalyticsRecipient, _$AnalyticsRecipient];

  @override
  final String wireName = r'AnalyticsRecipient';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnalyticsRecipient object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield object.name == null
        ? null
        : serializers.serialize(
            object.name,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnalyticsRecipient object, {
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
    required AnalyticsRecipientBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'user_id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.userId = valueDes;
          break;
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnalyticsRecipient deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnalyticsRecipientBuilder();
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
