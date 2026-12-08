//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'credit_note_response.g.dart';

/// A credit note is a view over its backing payment (FR-070, spec 034).  `amount` is what was issued, the payment's amount. `remaining` is the payment's unapplied amount, change handed back included, and 0 once the note was paid back in cash. `refunded` is what was handed back in cash then, the column's meaning in the current system: 0 otherwise.
///
/// Properties:
/// * [creditNoteId]
/// * [customer]
/// * [customerDisplayName] - The customer's own name, joined from the customer record. This is the field to render in a list. Null only if the customer row is missing.
/// * [salesOrder]
/// * [customerRefund]
/// * [customerPayment]
/// * [facility]
/// * [facilityName]
/// * [amount]
/// * [remaining]
/// * [refunded]
/// * [refundedToCustomer]
/// * [cashSession]
/// * [date] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
@BuiltValue()
abstract class CreditNoteResponse
    implements Built<CreditNoteResponse, CreditNoteResponseBuilder> {
  @BuiltValueField(wireName: r'credit_note_id')
  int get creditNoteId;

  @BuiltValueField(wireName: r'customer')
  int get customer;

  /// The customer's own name, joined from the customer record. This is the field to render in a list. Null only if the customer row is missing.
  @BuiltValueField(wireName: r'customer_display_name')
  String? get customerDisplayName;

  @BuiltValueField(wireName: r'sales_order')
  int get salesOrder;

  @BuiltValueField(wireName: r'customer_refund')
  int get customerRefund;

  @BuiltValueField(wireName: r'customer_payment')
  int get customerPayment;

  @BuiltValueField(wireName: r'facility')
  int get facility;

  @BuiltValueField(wireName: r'facility_name')
  String? get facilityName;

  @BuiltValueField(wireName: r'amount')
  String get amount;

  @BuiltValueField(wireName: r'remaining')
  String get remaining;

  @BuiltValueField(wireName: r'refunded')
  String get refunded;

  @BuiltValueField(wireName: r'refunded_to_customer')
  bool get refundedToCustomer;

  @BuiltValueField(wireName: r'cash_session')
  int? get cashSession;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'date')
  DateTime? get date;

  CreditNoteResponse._();

  factory CreditNoteResponse([void updates(CreditNoteResponseBuilder b)]) =
      _$CreditNoteResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreditNoteResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreditNoteResponse> get serializer =>
      _$CreditNoteResponseSerializer();
}

class _$CreditNoteResponseSerializer
    implements PrimitiveSerializer<CreditNoteResponse> {
  @override
  final Iterable<Type> types = const [CreditNoteResponse, _$CreditNoteResponse];

  @override
  final String wireName = r'CreditNoteResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreditNoteResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'credit_note_id';
    yield serializers.serialize(
      object.creditNoteId,
      specifiedType: const FullType(int),
    );
    yield r'customer';
    yield serializers.serialize(
      object.customer,
      specifiedType: const FullType(int),
    );
    if (object.customerDisplayName != null) {
      yield r'customer_display_name';
      yield serializers.serialize(
        object.customerDisplayName,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'sales_order';
    yield serializers.serialize(
      object.salesOrder,
      specifiedType: const FullType(int),
    );
    yield r'customer_refund';
    yield serializers.serialize(
      object.customerRefund,
      specifiedType: const FullType(int),
    );
    yield r'customer_payment';
    yield serializers.serialize(
      object.customerPayment,
      specifiedType: const FullType(int),
    );
    yield r'facility';
    yield serializers.serialize(
      object.facility,
      specifiedType: const FullType(int),
    );
    if (object.facilityName != null) {
      yield r'facility_name';
      yield serializers.serialize(
        object.facilityName,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'amount';
    yield serializers.serialize(
      object.amount,
      specifiedType: const FullType(String),
    );
    yield r'remaining';
    yield serializers.serialize(
      object.remaining,
      specifiedType: const FullType(String),
    );
    yield r'refunded';
    yield serializers.serialize(
      object.refunded,
      specifiedType: const FullType(String),
    );
    yield r'refunded_to_customer';
    yield serializers.serialize(
      object.refundedToCustomer,
      specifiedType: const FullType(bool),
    );
    yield r'cash_session';
    yield object.cashSession == null
        ? null
        : serializers.serialize(
            object.cashSession,
            specifiedType: const FullType.nullable(int),
          );
    yield r'date';
    yield object.date == null
        ? null
        : serializers.serialize(
            object.date,
            specifiedType: const FullType.nullable(DateTime),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreditNoteResponse object, {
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
    required CreditNoteResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'credit_note_id':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.creditNoteId = valueDes;
          break;
        case r'customer':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.customer = valueDes;
          break;
        case r'customer_display_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.customerDisplayName = valueDes;
          break;
        case r'sales_order':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.salesOrder = valueDes;
          break;
        case r'customer_refund':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.customerRefund = valueDes;
          break;
        case r'customer_payment':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.customerPayment = valueDes;
          break;
        case r'facility':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.facility = valueDes;
          break;
        case r'facility_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.facilityName = valueDes;
          break;
        case r'amount':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.amount = valueDes;
          break;
        case r'remaining':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.remaining = valueDes;
          break;
        case r'refunded':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.refunded = valueDes;
          break;
        case r'refunded_to_customer':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(bool),
                  )
                  as bool;
          result.refundedToCustomer = valueDes;
          break;
        case r'cash_session':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.cashSession = valueDes;
          break;
        case r'date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.date = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreditNoteResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreditNoteResponseBuilder();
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
