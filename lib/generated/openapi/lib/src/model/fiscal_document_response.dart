//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mbe_api_client/src/model/fiscal_document_cancellation_response.dart';
import 'package:mbe_api_client/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/paid_invoice_response.dart';
import 'package:mbe_api_client/src/model/fiscal_document_relation_response.dart';
import 'package:mbe_api_client/src/model/fiscal_document_stamp.dart';
import 'package:mbe_api_client/src/model/fiscal_document_line.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fiscal_document_response.g.dart';

/// FiscalDocumentResponse
///
/// Properties:
/// * [fiscalDocumentId]
/// * [type]
/// * [version]
/// * [batch]
/// * [serial]
/// * [issuer]
/// * [issuerName]
/// * [recipient]
/// * [recipientName]
/// * [issued] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [stampUuid]
/// * [status]
/// * [total]
/// * [issuerRegime]
/// * [issuerRegimeName]
/// * [taxpayerRegime]
/// * [taxpayerPostalCode]
/// * [usage]
/// * [paymentMethod]
/// * [paymentTerms]
/// * [currency]
/// * [exchangeRate]
/// * [issuedLocation]
/// * [reference]
/// * [comment]
/// * [stamped] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [cancellationDate] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [cancellationReason]
/// * [customer]
/// * [customerDisplayName] - The customer's own name, joined from the customer record. This is the field to render in a list. Null only if the customer row is missing.
/// * [facility]
/// * [facilityName]
/// * [paymentDate]
/// * [paymentAmount]
/// * [paymentReference]
/// * [customerPayment]
/// * [lines]
/// * [relations]
/// * [paidInvoices]
/// * [stamp]
/// * [stampingSince] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [cancellationSubstitution]
/// * [cancellations]
@BuiltValue()
abstract class FiscalDocumentResponse
    implements Built<FiscalDocumentResponse, FiscalDocumentResponseBuilder> {
  @BuiltValueField(wireName: r'fiscal_document_id')
  int get fiscalDocumentId;

  @BuiltValueField(wireName: r'type')
  int get type;

  @BuiltValueField(wireName: r'version')
  String get version;

  @BuiltValueField(wireName: r'batch')
  String? get batch;

  @BuiltValueField(wireName: r'serial')
  int? get serial;

  @BuiltValueField(wireName: r'issuer')
  String get issuer;

  @BuiltValueField(wireName: r'issuer_name')
  String? get issuerName;

  @BuiltValueField(wireName: r'recipient')
  String? get recipient;

  @BuiltValueField(wireName: r'recipient_name')
  String? get recipientName;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'issued')
  DateTime? get issued;

  @BuiltValueField(wireName: r'stamp_uuid')
  String? get stampUuid;

  @BuiltValueField(wireName: r'status')
  FiscalDocumentResponseStatusEnum get status;
  // enum statusEnum {  draft,  sealed,  stamping,  issued,  cancellation_pending,  cancelled,  };

  @BuiltValueField(wireName: r'total')
  String? get total;

  @BuiltValueField(wireName: r'issuer_regime')
  String? get issuerRegime;

  @BuiltValueField(wireName: r'issuer_regime_name')
  String? get issuerRegimeName;

  @BuiltValueField(wireName: r'taxpayer_regime')
  String? get taxpayerRegime;

  @BuiltValueField(wireName: r'taxpayer_postal_code')
  String? get taxpayerPostalCode;

  @BuiltValueField(wireName: r'usage')
  String? get usage;

  @BuiltValueField(wireName: r'payment_method')
  int get paymentMethod;

  @BuiltValueField(wireName: r'payment_terms')
  int get paymentTerms;

  @BuiltValueField(wireName: r'currency')
  int get currency;

  @BuiltValueField(wireName: r'exchange_rate')
  String get exchangeRate;

  @BuiltValueField(wireName: r'issued_location')
  String get issuedLocation;

  @BuiltValueField(wireName: r'reference')
  String? get reference;

  @BuiltValueField(wireName: r'comment')
  String? get comment;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'stamped')
  DateTime? get stamped;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'cancellation_date')
  DateTime? get cancellationDate;

  @BuiltValueField(wireName: r'cancellation_reason')
  String? get cancellationReason;

  @BuiltValueField(wireName: r'customer')
  int? get customer;

  /// The customer's own name, joined from the customer record. This is the field to render in a list. Null only if the customer row is missing.
  @BuiltValueField(wireName: r'customer_display_name')
  String? get customerDisplayName;

  @BuiltValueField(wireName: r'facility')
  int? get facility;

  @BuiltValueField(wireName: r'facility_name')
  String? get facilityName;

  @BuiltValueField(wireName: r'payment_date')
  Date? get paymentDate;

  @BuiltValueField(wireName: r'payment_amount')
  String? get paymentAmount;

  @BuiltValueField(wireName: r'payment_reference')
  String? get paymentReference;

  @BuiltValueField(wireName: r'customer_payment')
  int? get customerPayment;

  @BuiltValueField(wireName: r'lines')
  BuiltList<FiscalDocumentLine> get lines;

  @BuiltValueField(wireName: r'relations')
  BuiltList<FiscalDocumentRelationResponse>? get relations;

  @BuiltValueField(wireName: r'paid_invoices')
  BuiltList<PaidInvoiceResponse>? get paidInvoices;

  @BuiltValueField(wireName: r'stamp')
  FiscalDocumentStamp? get stamp;

  /// Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
  @BuiltValueField(wireName: r'stamping_since')
  DateTime? get stampingSince;

  @BuiltValueField(wireName: r'cancellation_substitution')
  String? get cancellationSubstitution;

  @BuiltValueField(wireName: r'cancellations')
  BuiltList<FiscalDocumentCancellationResponse>? get cancellations;

  FiscalDocumentResponse._();

  factory FiscalDocumentResponse([
    void updates(FiscalDocumentResponseBuilder b),
  ]) = _$FiscalDocumentResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FiscalDocumentResponseBuilder b) => b
    ..relations = ListBuilder()
    ..paidInvoices = ListBuilder()
    ..cancellations = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<FiscalDocumentResponse> get serializer =>
      _$FiscalDocumentResponseSerializer();
}

class _$FiscalDocumentResponseSerializer
    implements PrimitiveSerializer<FiscalDocumentResponse> {
  @override
  final Iterable<Type> types = const [
    FiscalDocumentResponse,
    _$FiscalDocumentResponse,
  ];

  @override
  final String wireName = r'FiscalDocumentResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FiscalDocumentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fiscal_document_id';
    yield serializers.serialize(
      object.fiscalDocumentId,
      specifiedType: const FullType(int),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(int),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(String),
    );
    yield r'batch';
    yield object.batch == null
        ? null
        : serializers.serialize(
            object.batch,
            specifiedType: const FullType.nullable(String),
          );
    yield r'serial';
    yield object.serial == null
        ? null
        : serializers.serialize(
            object.serial,
            specifiedType: const FullType.nullable(int),
          );
    yield r'issuer';
    yield serializers.serialize(
      object.issuer,
      specifiedType: const FullType(String),
    );
    yield r'issuer_name';
    yield object.issuerName == null
        ? null
        : serializers.serialize(
            object.issuerName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'recipient';
    yield object.recipient == null
        ? null
        : serializers.serialize(
            object.recipient,
            specifiedType: const FullType.nullable(String),
          );
    yield r'recipient_name';
    yield object.recipientName == null
        ? null
        : serializers.serialize(
            object.recipientName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'issued';
    yield object.issued == null
        ? null
        : serializers.serialize(
            object.issued,
            specifiedType: const FullType.nullable(DateTime),
          );
    yield r'stamp_uuid';
    yield object.stampUuid == null
        ? null
        : serializers.serialize(
            object.stampUuid,
            specifiedType: const FullType.nullable(String),
          );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(FiscalDocumentResponseStatusEnum),
    );
    yield r'total';
    yield object.total == null
        ? null
        : serializers.serialize(
            object.total,
            specifiedType: const FullType.nullable(String),
          );
    yield r'issuer_regime';
    yield object.issuerRegime == null
        ? null
        : serializers.serialize(
            object.issuerRegime,
            specifiedType: const FullType.nullable(String),
          );
    yield r'issuer_regime_name';
    yield object.issuerRegimeName == null
        ? null
        : serializers.serialize(
            object.issuerRegimeName,
            specifiedType: const FullType.nullable(String),
          );
    yield r'taxpayer_regime';
    yield object.taxpayerRegime == null
        ? null
        : serializers.serialize(
            object.taxpayerRegime,
            specifiedType: const FullType.nullable(String),
          );
    yield r'taxpayer_postal_code';
    yield object.taxpayerPostalCode == null
        ? null
        : serializers.serialize(
            object.taxpayerPostalCode,
            specifiedType: const FullType.nullable(String),
          );
    yield r'usage';
    yield object.usage == null
        ? null
        : serializers.serialize(
            object.usage,
            specifiedType: const FullType.nullable(String),
          );
    yield r'payment_method';
    yield serializers.serialize(
      object.paymentMethod,
      specifiedType: const FullType(int),
    );
    yield r'payment_terms';
    yield serializers.serialize(
      object.paymentTerms,
      specifiedType: const FullType(int),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(int),
    );
    yield r'exchange_rate';
    yield serializers.serialize(
      object.exchangeRate,
      specifiedType: const FullType(String),
    );
    yield r'issued_location';
    yield serializers.serialize(
      object.issuedLocation,
      specifiedType: const FullType(String),
    );
    yield r'reference';
    yield object.reference == null
        ? null
        : serializers.serialize(
            object.reference,
            specifiedType: const FullType.nullable(String),
          );
    yield r'comment';
    yield object.comment == null
        ? null
        : serializers.serialize(
            object.comment,
            specifiedType: const FullType.nullable(String),
          );
    yield r'stamped';
    yield object.stamped == null
        ? null
        : serializers.serialize(
            object.stamped,
            specifiedType: const FullType.nullable(DateTime),
          );
    yield r'cancellation_date';
    yield object.cancellationDate == null
        ? null
        : serializers.serialize(
            object.cancellationDate,
            specifiedType: const FullType.nullable(DateTime),
          );
    yield r'cancellation_reason';
    yield object.cancellationReason == null
        ? null
        : serializers.serialize(
            object.cancellationReason,
            specifiedType: const FullType.nullable(String),
          );
    if (object.customer != null) {
      yield r'customer';
      yield serializers.serialize(
        object.customer,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.customerDisplayName != null) {
      yield r'customer_display_name';
      yield serializers.serialize(
        object.customerDisplayName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.facility != null) {
      yield r'facility';
      yield serializers.serialize(
        object.facility,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.facilityName != null) {
      yield r'facility_name';
      yield serializers.serialize(
        object.facilityName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.paymentDate != null) {
      yield r'payment_date';
      yield serializers.serialize(
        object.paymentDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.paymentAmount != null) {
      yield r'payment_amount';
      yield serializers.serialize(
        object.paymentAmount,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.paymentReference != null) {
      yield r'payment_reference';
      yield serializers.serialize(
        object.paymentReference,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.customerPayment != null) {
      yield r'customer_payment';
      yield serializers.serialize(
        object.customerPayment,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'lines';
    yield serializers.serialize(
      object.lines,
      specifiedType: const FullType(BuiltList, [FullType(FiscalDocumentLine)]),
    );
    if (object.relations != null) {
      yield r'relations';
      yield serializers.serialize(
        object.relations,
        specifiedType: const FullType(BuiltList, [
          FullType(FiscalDocumentRelationResponse),
        ]),
      );
    }
    if (object.paidInvoices != null) {
      yield r'paid_invoices';
      yield serializers.serialize(
        object.paidInvoices,
        specifiedType: const FullType(BuiltList, [
          FullType(PaidInvoiceResponse),
        ]),
      );
    }
    if (object.stamp != null) {
      yield r'stamp';
      yield serializers.serialize(
        object.stamp,
        specifiedType: const FullType.nullable(FiscalDocumentStamp),
      );
    }
    if (object.stampingSince != null) {
      yield r'stamping_since';
      yield serializers.serialize(
        object.stampingSince,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.cancellationSubstitution != null) {
      yield r'cancellation_substitution';
      yield serializers.serialize(
        object.cancellationSubstitution,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.cancellations != null) {
      yield r'cancellations';
      yield serializers.serialize(
        object.cancellations,
        specifiedType: const FullType(BuiltList, [
          FullType(FiscalDocumentCancellationResponse),
        ]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FiscalDocumentResponse object, {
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
    required FiscalDocumentResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fiscal_document_id':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.fiscalDocumentId = valueDes;
          break;
        case r'type':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.type = valueDes;
          break;
        case r'version':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.version = valueDes;
          break;
        case r'batch':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.batch = valueDes;
          break;
        case r'serial':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.serial = valueDes;
          break;
        case r'issuer':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.issuer = valueDes;
          break;
        case r'issuer_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.issuerName = valueDes;
          break;
        case r'recipient':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.recipient = valueDes;
          break;
        case r'recipient_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.recipientName = valueDes;
          break;
        case r'issued':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.issued = valueDes;
          break;
        case r'stamp_uuid':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.stampUuid = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      FiscalDocumentResponseStatusEnum,
                    ),
                  )
                  as FiscalDocumentResponseStatusEnum;
          result.status = valueDes;
          break;
        case r'total':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.total = valueDes;
          break;
        case r'issuer_regime':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.issuerRegime = valueDes;
          break;
        case r'issuer_regime_name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.issuerRegimeName = valueDes;
          break;
        case r'taxpayer_regime':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.taxpayerRegime = valueDes;
          break;
        case r'taxpayer_postal_code':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.taxpayerPostalCode = valueDes;
          break;
        case r'usage':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.usage = valueDes;
          break;
        case r'payment_method':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.paymentMethod = valueDes;
          break;
        case r'payment_terms':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.paymentTerms = valueDes;
          break;
        case r'currency':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.currency = valueDes;
          break;
        case r'exchange_rate':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.exchangeRate = valueDes;
          break;
        case r'issued_location':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.issuedLocation = valueDes;
          break;
        case r'reference':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.reference = valueDes;
          break;
        case r'comment':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.comment = valueDes;
          break;
        case r'stamped':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.stamped = valueDes;
          break;
        case r'cancellation_date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.cancellationDate = valueDes;
          break;
        case r'cancellation_reason':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.cancellationReason = valueDes;
          break;
        case r'customer':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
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
        case r'facility':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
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
        case r'payment_date':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(Date),
                  )
                  as Date?;
          if (valueDes == null) continue;
          result.paymentDate = valueDes;
          break;
        case r'payment_amount':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.paymentAmount = valueDes;
          break;
        case r'payment_reference':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.paymentReference = valueDes;
          break;
        case r'customer_payment':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.customerPayment = valueDes;
          break;
        case r'lines':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(FiscalDocumentLine),
                    ]),
                  )
                  as BuiltList<FiscalDocumentLine>;
          result.lines.replace(valueDes);
          break;
        case r'relations':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(FiscalDocumentRelationResponse),
                    ]),
                  )
                  as BuiltList<FiscalDocumentRelationResponse>?;
          if (valueDes == null) continue;
          result.relations.replace(valueDes);
          break;
        case r'paid_invoices':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(PaidInvoiceResponse),
                    ]),
                  )
                  as BuiltList<PaidInvoiceResponse>?;
          if (valueDes == null) continue;
          result.paidInvoices.replace(valueDes);
          break;
        case r'stamp':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(FiscalDocumentStamp),
                  )
                  as FiscalDocumentStamp?;
          if (valueDes == null) continue;
          result.stamp.replace(valueDes);
          break;
        case r'stamping_since':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.stampingSince = valueDes;
          break;
        case r'cancellation_substitution':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.cancellationSubstitution = valueDes;
          break;
        case r'cancellations':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(FiscalDocumentCancellationResponse),
                    ]),
                  )
                  as BuiltList<FiscalDocumentCancellationResponse>?;
          if (valueDes == null) continue;
          result.cancellations.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FiscalDocumentResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FiscalDocumentResponseBuilder();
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

class FiscalDocumentResponseStatusEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'draft')
  static const FiscalDocumentResponseStatusEnum draft =
      _$fiscalDocumentResponseStatusEnum_draft;
  @BuiltValueEnumConst(wireName: r'sealed')
  static const FiscalDocumentResponseStatusEnum sealed_ =
      _$fiscalDocumentResponseStatusEnum_sealed_;
  @BuiltValueEnumConst(wireName: r'stamping')
  static const FiscalDocumentResponseStatusEnum stamping =
      _$fiscalDocumentResponseStatusEnum_stamping;
  @BuiltValueEnumConst(wireName: r'issued')
  static const FiscalDocumentResponseStatusEnum issued =
      _$fiscalDocumentResponseStatusEnum_issued;
  @BuiltValueEnumConst(wireName: r'cancellation_pending')
  static const FiscalDocumentResponseStatusEnum cancellationPending =
      _$fiscalDocumentResponseStatusEnum_cancellationPending;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const FiscalDocumentResponseStatusEnum cancelled =
      _$fiscalDocumentResponseStatusEnum_cancelled;

  static Serializer<FiscalDocumentResponseStatusEnum> get serializer =>
      _$fiscalDocumentResponseStatusEnumSerializer;

  const FiscalDocumentResponseStatusEnum._(String name) : super(name);

  static BuiltSet<FiscalDocumentResponseStatusEnum> get values =>
      _$fiscalDocumentResponseStatusEnumValues;
  static FiscalDocumentResponseStatusEnum valueOf(String name) =>
      _$fiscalDocumentResponseStatusEnumValueOf(name);
}
