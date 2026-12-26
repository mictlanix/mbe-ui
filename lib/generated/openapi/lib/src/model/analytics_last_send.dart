//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mbe_api_client/src/model/send_outcome.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'analytics_last_send.g.dart';

/// AnalyticsLastSend
///
/// Properties:
/// * [occurrence] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [outcome] - A row left running over 10 minutes reads as failed.
/// * [code] - The spec 036 code of a failure or skip.
@BuiltValue()
abstract class AnalyticsLastSend
    implements Built<AnalyticsLastSend, AnalyticsLastSendBuilder> {
  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'occurrence')
  DateTime get occurrence;

  /// A row left running over 10 minutes reads as failed.
  @BuiltValueField(wireName: r'outcome')
  SendOutcome get outcome;
  // enum outcomeEnum {  running,  sent,  failed,  skipped,  };

  /// The spec 036 code of a failure or skip.
  @BuiltValueField(wireName: r'code')
  String? get code;

  AnalyticsLastSend._();

  factory AnalyticsLastSend([void updates(AnalyticsLastSendBuilder b)]) =
      _$AnalyticsLastSend;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnalyticsLastSendBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnalyticsLastSend> get serializer =>
      _$AnalyticsLastSendSerializer();
}

class _$AnalyticsLastSendSerializer
    implements PrimitiveSerializer<AnalyticsLastSend> {
  @override
  final Iterable<Type> types = const [AnalyticsLastSend, _$AnalyticsLastSend];

  @override
  final String wireName = r'AnalyticsLastSend';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnalyticsLastSend object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'occurrence';
    yield serializers.serialize(
      object.occurrence,
      specifiedType: const FullType(DateTime),
    );
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(SendOutcome),
    );
    yield r'code';
    yield object.code == null
        ? null
        : serializers.serialize(
            object.code,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnalyticsLastSend object, {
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
    required AnalyticsLastSendBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'occurrence':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(DateTime),
                  )
                  as DateTime;
          result.occurrence = valueDes;
          break;
        case r'outcome':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(SendOutcome),
                  )
                  as SendOutcome;
          result.outcome = valueDes;
          break;
        case r'code':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnalyticsLastSend deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnalyticsLastSendBuilder();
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
