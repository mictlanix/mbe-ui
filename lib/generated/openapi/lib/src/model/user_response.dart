//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/entity_status.dart';
import 'package:mbe_api_client/src/model/user_settings_response.dart';
import 'package:mbe_api_client/src/model/privilege_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'user_response.g.dart';

/// UserResponse
///
/// Properties:
/// * [userId]
/// * [email]
/// * [employeeId]
/// * [administrator]
/// * [status]
/// * [sessionVersion]
/// * [mustChangePassword]
/// * [profileId]
/// * [profileName]
/// * [settings]
/// * [privileges]
/// * [readsOwnCommissionsOnly]
@BuiltValue()
abstract class UserResponse
    implements Built<UserResponse, UserResponseBuilder> {
  @BuiltValueField(wireName: r'user_id')
  String get userId;

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'employee_id')
  int get employeeId;

  @BuiltValueField(wireName: r'administrator')
  bool get administrator;

  @BuiltValueField(wireName: r'status')
  EntityStatus get status;
  // enum statusEnum {  0,  1,  2,  };

  @BuiltValueField(wireName: r'session_version')
  int get sessionVersion;

  @BuiltValueField(wireName: r'must_change_password')
  bool? get mustChangePassword;

  @BuiltValueField(wireName: r'profile_id')
  int? get profileId;

  @BuiltValueField(wireName: r'profile_name')
  String? get profileName;

  @BuiltValueField(wireName: r'settings')
  UserSettingsResponse? get settings;

  @BuiltValueField(wireName: r'privileges')
  BuiltList<PrivilegeResponse> get privileges;

  @BuiltValueField(wireName: r'reads_own_commissions_only')
  bool? get readsOwnCommissionsOnly;

  UserResponse._();

  factory UserResponse([void updates(UserResponseBuilder b)]) = _$UserResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UserResponseBuilder b) => b
    ..mustChangePassword = false
    ..readsOwnCommissionsOnly = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<UserResponse> get serializer => _$UserResponseSerializer();
}

class _$UserResponseSerializer implements PrimitiveSerializer<UserResponse> {
  @override
  final Iterable<Type> types = const [UserResponse, _$UserResponse];

  @override
  final String wireName = r'UserResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UserResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'employee_id';
    yield serializers.serialize(
      object.employeeId,
      specifiedType: const FullType(int),
    );
    yield r'administrator';
    yield serializers.serialize(
      object.administrator,
      specifiedType: const FullType(bool),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(EntityStatus),
    );
    yield r'session_version';
    yield serializers.serialize(
      object.sessionVersion,
      specifiedType: const FullType(int),
    );
    if (object.mustChangePassword != null) {
      yield r'must_change_password';
      yield serializers.serialize(
        object.mustChangePassword,
        specifiedType: const FullType(bool),
      );
    }
    if (object.profileId != null) {
      yield r'profile_id';
      yield serializers.serialize(
        object.profileId,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.profileName != null) {
      yield r'profile_name';
      yield serializers.serialize(
        object.profileName,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'settings';
    yield object.settings == null
        ? null
        : serializers.serialize(
            object.settings,
            specifiedType: const FullType.nullable(UserSettingsResponse),
          );
    yield r'privileges';
    yield serializers.serialize(
      object.privileges,
      specifiedType: const FullType(BuiltList, [FullType(PrivilegeResponse)]),
    );
    if (object.readsOwnCommissionsOnly != null) {
      yield r'reads_own_commissions_only';
      yield serializers.serialize(
        object.readsOwnCommissionsOnly,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UserResponse object, {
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
    required UserResponseBuilder result,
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
        case r'email':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.email = valueDes;
          break;
        case r'employee_id':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.employeeId = valueDes;
          break;
        case r'administrator':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.administrator = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(EntityStatus),
                  )
                  as EntityStatus;
          result.status = valueDes;
          break;
        case r'session_version':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.sessionVersion = valueDes;
          break;
        case r'must_change_password':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(bool),
                  )
                  as bool?;
          if (valueDes == null) continue;
          result.mustChangePassword = valueDes;
          break;
        case r'profile_id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.profileId = valueDes;
          break;
        case r'profile_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.profileName = valueDes;
          break;
        case r'settings':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(
                      UserSettingsResponse,
                    ),
                  )
                  as UserSettingsResponse?;
          if (valueDes == null) continue;
          result.settings.replace(valueDes);
          break;
        case r'privileges':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(PrivilegeResponse),
                    ]),
                  )
                  as BuiltList<PrivilegeResponse>;
          result.privileges.replace(valueDes);
          break;
        case r'reads_own_commissions_only':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(bool),
                  )
                  as bool?;
          if (valueDes == null) continue;
          result.readsOwnCommissionsOnly = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UserResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UserResponseBuilder();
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
