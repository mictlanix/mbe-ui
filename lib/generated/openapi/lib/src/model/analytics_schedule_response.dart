//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mbe_api_client/src/model/cadence.dart';
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/export_format.dart';
import 'package:mbe_api_client/src/model/analytics_last_send.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'analytics_schedule_response.g.dart';

/// AnalyticsScheduleResponse
///
/// Properties:
/// * [analyticsScheduleId]
/// * [analyticsView]
/// * [viewName]
/// * [owner] - The view's owner, user id.
/// * [ownerName] - The owner's employee name.
/// * [cadence]
/// * [weekdays]
/// * [monthDay]
/// * [timeOfDay]
/// * [format]
/// * [subject]
/// * [recipients] - Empty: the send goes to the owner alone.
/// * [enabled]
/// * [nextRunTime] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [lastSend] - The latest attempt; null before any.
@BuiltValue()
abstract class AnalyticsScheduleResponse
    implements
        Built<AnalyticsScheduleResponse, AnalyticsScheduleResponseBuilder> {
  @BuiltValueField(wireName: r'analytics_schedule_id')
  int get analyticsScheduleId;

  @BuiltValueField(wireName: r'analytics_view')
  int get analyticsView;

  @BuiltValueField(wireName: r'view_name')
  String get viewName;

  /// The view's owner, user id.
  @BuiltValueField(wireName: r'owner')
  String get owner;

  /// The owner's employee name.
  @BuiltValueField(wireName: r'owner_name')
  String? get ownerName;

  @BuiltValueField(wireName: r'cadence')
  Cadence get cadence;
  // enum cadenceEnum {  daily,  weekly,  monthly,  };

  @BuiltValueField(wireName: r'weekdays')
  BuiltList<int> get weekdays;

  @BuiltValueField(wireName: r'month_day')
  int? get monthDay;

  @BuiltValueField(wireName: r'time_of_day')
  String get timeOfDay;

  @BuiltValueField(wireName: r'format')
  ExportFormat get format;
  // enum formatEnum {  xlsx,  pdf,  csv,  };

  @BuiltValueField(wireName: r'subject')
  String get subject;

  /// Empty: the send goes to the owner alone.
  @BuiltValueField(wireName: r'recipients')
  BuiltList<String> get recipients;

  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'next_run_time')
  DateTime get nextRunTime;

  /// The latest attempt; null before any.
  @BuiltValueField(wireName: r'last_send')
  AnalyticsLastSend? get lastSend;

  AnalyticsScheduleResponse._();

  factory AnalyticsScheduleResponse([
    void updates(AnalyticsScheduleResponseBuilder b),
  ]) = _$AnalyticsScheduleResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnalyticsScheduleResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnalyticsScheduleResponse> get serializer =>
      _$AnalyticsScheduleResponseSerializer();
}

class _$AnalyticsScheduleResponseSerializer
    implements PrimitiveSerializer<AnalyticsScheduleResponse> {
  @override
  final Iterable<Type> types = const [
    AnalyticsScheduleResponse,
    _$AnalyticsScheduleResponse,
  ];

  @override
  final String wireName = r'AnalyticsScheduleResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnalyticsScheduleResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'analytics_schedule_id';
    yield serializers.serialize(
      object.analyticsScheduleId,
      specifiedType: const FullType(int),
    );
    yield r'analytics_view';
    yield serializers.serialize(
      object.analyticsView,
      specifiedType: const FullType(int),
    );
    yield r'view_name';
    yield serializers.serialize(
      object.viewName,
      specifiedType: const FullType(String),
    );
    yield r'owner';
    yield serializers.serialize(
      object.owner,
      specifiedType: const FullType(String),
    );
    yield r'owner_name';
    yield object.ownerName == null
        ? null
        : serializers.serialize(
            object.ownerName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'cadence';
    yield serializers.serialize(
      object.cadence,
      specifiedType: const FullType(Cadence),
    );
    yield r'weekdays';
    yield serializers.serialize(
      object.weekdays,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
    yield r'month_day';
    yield object.monthDay == null
        ? null
        : serializers.serialize(
            object.monthDay,
            specifiedType: const FullType.nullable(int),
          );
    yield r'time_of_day';
    yield serializers.serialize(
      object.timeOfDay,
      specifiedType: const FullType(String),
    );
    yield r'format';
    yield serializers.serialize(
      object.format,
      specifiedType: const FullType(ExportFormat),
    );
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
    yield r'recipients';
    yield serializers.serialize(
      object.recipients,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'next_run_time';
    yield serializers.serialize(
      object.nextRunTime,
      specifiedType: const FullType(DateTime),
    );
    yield r'last_send';
    yield object.lastSend == null
        ? null
        : serializers.serialize(
            object.lastSend,
            specifiedType: const FullType.nullable(AnalyticsLastSend),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnalyticsScheduleResponse object, {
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
    required AnalyticsScheduleResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'analytics_schedule_id':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.analyticsScheduleId = valueDes;
          break;
        case r'analytics_view':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.analyticsView = valueDes;
          break;
        case r'view_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.viewName = valueDes;
          break;
        case r'owner':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.owner = valueDes;
          break;
        case r'owner_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.ownerName = valueDes;
          break;
        case r'cadence':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(Cadence),
                  )
                  as Cadence;
          result.cadence = valueDes;
          break;
        case r'weekdays':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [FullType(int)]),
                  )
                  as BuiltList<int>;
          result.weekdays.replace(valueDes);
          break;
        case r'month_day':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.monthDay = valueDes;
          break;
        case r'time_of_day':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.timeOfDay = valueDes;
          break;
        case r'format':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(ExportFormat),
                  )
                  as ExportFormat;
          result.format = valueDes;
          break;
        case r'subject':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.subject = valueDes;
          break;
        case r'recipients':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(String),
                    ]),
                  )
                  as BuiltList<String>;
          result.recipients.replace(valueDes);
          break;
        case r'enabled':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.enabled = valueDes;
          break;
        case r'next_run_time':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(DateTime),
                  )
                  as DateTime;
          result.nextRunTime = valueDes;
          break;
        case r'last_send':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(AnalyticsLastSend),
                  )
                  as AnalyticsLastSend?;
          if (valueDes == null) continue;
          result.lastSend.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnalyticsScheduleResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnalyticsScheduleResponseBuilder();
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
