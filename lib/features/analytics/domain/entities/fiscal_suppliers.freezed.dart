// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fiscal_suppliers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoicingSummary {

 String? get invoiced; int? get invoices; String? get outputVat; String? get uninvoicedSales; String? get coverage; String? get lagDays;/// True when an issuer was chosen, so the three sales-side figures
/// (Ventas sin facturar, Cobertura, Retraso) were not asked for: the
/// server can't split them by issuer (research R4).
 bool get issuerScoped;/// The facility the server served, when it limited the scope.
 int? get servedFacility;
/// Create a copy of InvoicingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoicingSummaryCopyWith<InvoicingSummary> get copyWith => _$InvoicingSummaryCopyWithImpl<InvoicingSummary>(this as InvoicingSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InvoicingSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoicingSummary&&(identical(other.invoiced, _this.invoiced) || other.invoiced == _this.invoiced)&&(identical(other.invoices, _this.invoices) || other.invoices == _this.invoices)&&(identical(other.outputVat, _this.outputVat) || other.outputVat == _this.outputVat)&&(identical(other.uninvoicedSales, _this.uninvoicedSales) || other.uninvoicedSales == _this.uninvoicedSales)&&(identical(other.coverage, _this.coverage) || other.coverage == _this.coverage)&&(identical(other.lagDays, _this.lagDays) || other.lagDays == _this.lagDays)&&(identical(other.issuerScoped, _this.issuerScoped) || other.issuerScoped == _this.issuerScoped)&&(identical(other.servedFacility, _this.servedFacility) || other.servedFacility == _this.servedFacility));
}


@override
int get hashCode {
  final _this = this as InvoicingSummary;
  return Object.hash(runtimeType,_this.invoiced,_this.invoices,_this.outputVat,_this.uninvoicedSales,_this.coverage,_this.lagDays,_this.issuerScoped,_this.servedFacility);
}

@override
String toString() {
  final _this = this as InvoicingSummary;
  return 'InvoicingSummary(invoiced: ${_this.invoiced}, invoices: ${_this.invoices}, outputVat: ${_this.outputVat}, uninvoicedSales: ${_this.uninvoicedSales}, coverage: ${_this.coverage}, lagDays: ${_this.lagDays}, issuerScoped: ${_this.issuerScoped}, servedFacility: ${_this.servedFacility})';
}


}

/// @nodoc
abstract mixin class $InvoicingSummaryCopyWith<$Res>  {
  factory $InvoicingSummaryCopyWith(InvoicingSummary value, $Res Function(InvoicingSummary) _then) = _$InvoicingSummaryCopyWithImpl;
@useResult
$Res call({
 String? invoiced, int? invoices, String? outputVat, String? uninvoicedSales, String? coverage, String? lagDays, bool issuerScoped, int? servedFacility
});




}
/// @nodoc
class _$InvoicingSummaryCopyWithImpl<$Res>
    implements $InvoicingSummaryCopyWith<$Res> {
  _$InvoicingSummaryCopyWithImpl(this._self, this._then);

  final InvoicingSummary _self;
  final $Res Function(InvoicingSummary) _then;

/// Create a copy of InvoicingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? invoiced = freezed,Object? invoices = freezed,Object? outputVat = freezed,Object? uninvoicedSales = freezed,Object? coverage = freezed,Object? lagDays = freezed,Object? issuerScoped = null,Object? servedFacility = freezed,}) {
  return _then(InvoicingSummary(
invoiced: freezed == invoiced ? _self.invoiced : invoiced // ignore: cast_nullable_to_non_nullable
as String?,invoices: freezed == invoices ? _self.invoices : invoices // ignore: cast_nullable_to_non_nullable
as int?,outputVat: freezed == outputVat ? _self.outputVat : outputVat // ignore: cast_nullable_to_non_nullable
as String?,uninvoicedSales: freezed == uninvoicedSales ? _self.uninvoicedSales : uninvoicedSales // ignore: cast_nullable_to_non_nullable
as String?,coverage: freezed == coverage ? _self.coverage : coverage // ignore: cast_nullable_to_non_nullable
as String?,lagDays: freezed == lagDays ? _self.lagDays : lagDays // ignore: cast_nullable_to_non_nullable
as String?,issuerScoped: null == issuerScoped ? _self.issuerScoped : issuerScoped // ignore: cast_nullable_to_non_nullable
as bool,servedFacility: freezed == servedFacility ? _self.servedFacility : servedFacility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoicingSummary].
extension InvoicingSummaryPatterns on InvoicingSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoicingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoicingSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoicingSummary value)  $default,){
final _that = this;
switch (_that) {
case _InvoicingSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoicingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _InvoicingSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? invoiced,  int? invoices,  String? outputVat,  String? uninvoicedSales,  String? coverage,  String? lagDays,  bool issuerScoped,  int? servedFacility)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoicingSummary() when $default != null:
return $default(_that.invoiced,_that.invoices,_that.outputVat,_that.uninvoicedSales,_that.coverage,_that.lagDays,_that.issuerScoped,_that.servedFacility);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? invoiced,  int? invoices,  String? outputVat,  String? uninvoicedSales,  String? coverage,  String? lagDays,  bool issuerScoped,  int? servedFacility)  $default,) {final _that = this;
switch (_that) {
case _InvoicingSummary():
return $default(_that.invoiced,_that.invoices,_that.outputVat,_that.uninvoicedSales,_that.coverage,_that.lagDays,_that.issuerScoped,_that.servedFacility);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? invoiced,  int? invoices,  String? outputVat,  String? uninvoicedSales,  String? coverage,  String? lagDays,  bool issuerScoped,  int? servedFacility)?  $default,) {final _that = this;
switch (_that) {
case _InvoicingSummary() when $default != null:
return $default(_that.invoiced,_that.invoices,_that.outputVat,_that.uninvoicedSales,_that.coverage,_that.lagDays,_that.issuerScoped,_that.servedFacility);case _:
  return null;

}
}

}

/// @nodoc


class _InvoicingSummary implements InvoicingSummary {
  const _InvoicingSummary({this.invoiced, this.invoices, this.outputVat, this.uninvoicedSales, this.coverage, this.lagDays, this.issuerScoped = false, this.servedFacility});
  

@override final  String? invoiced;
@override final  int? invoices;
@override final  String? outputVat;
@override final  String? uninvoicedSales;
@override final  String? coverage;
@override final  String? lagDays;
/// True when an issuer was chosen, so the three sales-side figures
/// (Ventas sin facturar, Cobertura, Retraso) were not asked for: the
/// server can't split them by issuer (research R4).
@override@JsonKey() final  bool issuerScoped;
/// The facility the server served, when it limited the scope.
@override final  int? servedFacility;

/// Create a copy of InvoicingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoicingSummaryCopyWith<_InvoicingSummary> get copyWith => __$InvoicingSummaryCopyWithImpl<_InvoicingSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoicingSummary&&(identical(other.invoiced, invoiced) || other.invoiced == invoiced)&&(identical(other.invoices, invoices) || other.invoices == invoices)&&(identical(other.outputVat, outputVat) || other.outputVat == outputVat)&&(identical(other.uninvoicedSales, uninvoicedSales) || other.uninvoicedSales == uninvoicedSales)&&(identical(other.coverage, coverage) || other.coverage == coverage)&&(identical(other.lagDays, lagDays) || other.lagDays == lagDays)&&(identical(other.issuerScoped, issuerScoped) || other.issuerScoped == issuerScoped)&&(identical(other.servedFacility, servedFacility) || other.servedFacility == servedFacility));
}


@override
int get hashCode {
    return Object.hash(runtimeType,invoiced,invoices,outputVat,uninvoicedSales,coverage,lagDays,issuerScoped,servedFacility);
}

@override
String toString() {
    return 'InvoicingSummary(invoiced: $invoiced, invoices: $invoices, outputVat: $outputVat, uninvoicedSales: $uninvoicedSales, coverage: $coverage, lagDays: $lagDays, issuerScoped: $issuerScoped, servedFacility: $servedFacility)';
}


}

/// @nodoc
abstract mixin class _$InvoicingSummaryCopyWith<$Res> implements $InvoicingSummaryCopyWith<$Res> {
  factory _$InvoicingSummaryCopyWith(_InvoicingSummary value, $Res Function(_InvoicingSummary) _then) = __$InvoicingSummaryCopyWithImpl;
@override @useResult
$Res call({
 String? invoiced, int? invoices, String? outputVat, String? uninvoicedSales, String? coverage, String? lagDays, bool issuerScoped, int? servedFacility
});




}
/// @nodoc
class __$InvoicingSummaryCopyWithImpl<$Res>
    implements _$InvoicingSummaryCopyWith<$Res> {
  __$InvoicingSummaryCopyWithImpl(this._self, this._then);

  final _InvoicingSummary _self;
  final $Res Function(_InvoicingSummary) _then;

/// Create a copy of InvoicingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? invoiced = freezed,Object? invoices = freezed,Object? outputVat = freezed,Object? uninvoicedSales = freezed,Object? coverage = freezed,Object? lagDays = freezed,Object? issuerScoped = null,Object? servedFacility = freezed,}) {
  return _then(_InvoicingSummary(
invoiced: freezed == invoiced ? _self.invoiced : invoiced // ignore: cast_nullable_to_non_nullable
as String?,invoices: freezed == invoices ? _self.invoices : invoices // ignore: cast_nullable_to_non_nullable
as int?,outputVat: freezed == outputVat ? _self.outputVat : outputVat // ignore: cast_nullable_to_non_nullable
as String?,uninvoicedSales: freezed == uninvoicedSales ? _self.uninvoicedSales : uninvoicedSales // ignore: cast_nullable_to_non_nullable
as String?,coverage: freezed == coverage ? _self.coverage : coverage // ignore: cast_nullable_to_non_nullable
as String?,lagDays: freezed == lagDays ? _self.lagDays : lagDays // ignore: cast_nullable_to_non_nullable
as String?,issuerScoped: null == issuerScoped ? _self.issuerScoped : issuerScoped // ignore: cast_nullable_to_non_nullable
as bool,servedFacility: freezed == servedFacility ? _self.servedFacility : servedFacility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$DocumentTypeFigures {

/// Factura counts by status, from `invoices`.
 Map<FiscalDocumentStatus, int> get invoiceCounts;/// Factura's stamped total, from `invoiced`.
 String? get invoiceTotal;/// Recibo de pago's stamped total, from `payment_receipts`.
 String? get receiptTotal;
/// Create a copy of DocumentTypeFigures
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentTypeFiguresCopyWith<DocumentTypeFigures> get copyWith => _$DocumentTypeFiguresCopyWithImpl<DocumentTypeFigures>(this as DocumentTypeFigures, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentTypeFigures;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentTypeFigures&&const DeepCollectionEquality().equals(other.invoiceCounts, _this.invoiceCounts)&&(identical(other.invoiceTotal, _this.invoiceTotal) || other.invoiceTotal == _this.invoiceTotal)&&(identical(other.receiptTotal, _this.receiptTotal) || other.receiptTotal == _this.receiptTotal));
}


@override
int get hashCode {
  final _this = this as DocumentTypeFigures;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.invoiceCounts),_this.invoiceTotal,_this.receiptTotal);
}

@override
String toString() {
  final _this = this as DocumentTypeFigures;
  return 'DocumentTypeFigures(invoiceCounts: ${_this.invoiceCounts}, invoiceTotal: ${_this.invoiceTotal}, receiptTotal: ${_this.receiptTotal})';
}


}

/// @nodoc
abstract mixin class $DocumentTypeFiguresCopyWith<$Res>  {
  factory $DocumentTypeFiguresCopyWith(DocumentTypeFigures value, $Res Function(DocumentTypeFigures) _then) = _$DocumentTypeFiguresCopyWithImpl;
@useResult
$Res call({
 Map<FiscalDocumentStatus, int> invoiceCounts, String? invoiceTotal, String? receiptTotal
});




}
/// @nodoc
class _$DocumentTypeFiguresCopyWithImpl<$Res>
    implements $DocumentTypeFiguresCopyWith<$Res> {
  _$DocumentTypeFiguresCopyWithImpl(this._self, this._then);

  final DocumentTypeFigures _self;
  final $Res Function(DocumentTypeFigures) _then;

/// Create a copy of DocumentTypeFigures
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? invoiceCounts = null,Object? invoiceTotal = freezed,Object? receiptTotal = freezed,}) {
  return _then(DocumentTypeFigures(
invoiceCounts: null == invoiceCounts ? _self.invoiceCounts : invoiceCounts // ignore: cast_nullable_to_non_nullable
as Map<FiscalDocumentStatus, int>,invoiceTotal: freezed == invoiceTotal ? _self.invoiceTotal : invoiceTotal // ignore: cast_nullable_to_non_nullable
as String?,receiptTotal: freezed == receiptTotal ? _self.receiptTotal : receiptTotal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentTypeFigures].
extension DocumentTypeFiguresPatterns on DocumentTypeFigures {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentTypeFigures value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentTypeFigures() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentTypeFigures value)  $default,){
final _that = this;
switch (_that) {
case _DocumentTypeFigures():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentTypeFigures value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentTypeFigures() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<FiscalDocumentStatus, int> invoiceCounts,  String? invoiceTotal,  String? receiptTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentTypeFigures() when $default != null:
return $default(_that.invoiceCounts,_that.invoiceTotal,_that.receiptTotal);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<FiscalDocumentStatus, int> invoiceCounts,  String? invoiceTotal,  String? receiptTotal)  $default,) {final _that = this;
switch (_that) {
case _DocumentTypeFigures():
return $default(_that.invoiceCounts,_that.invoiceTotal,_that.receiptTotal);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<FiscalDocumentStatus, int> invoiceCounts,  String? invoiceTotal,  String? receiptTotal)?  $default,) {final _that = this;
switch (_that) {
case _DocumentTypeFigures() when $default != null:
return $default(_that.invoiceCounts,_that.invoiceTotal,_that.receiptTotal);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentTypeFigures implements DocumentTypeFigures {
  const _DocumentTypeFigures({ Map<FiscalDocumentStatus, int> invoiceCounts = const {}, this.invoiceTotal, this.receiptTotal}): _invoiceCounts = invoiceCounts;
  

/// Factura counts by status, from `invoices`.
 final  Map<FiscalDocumentStatus, int> _invoiceCounts;
/// Factura counts by status, from `invoices`.
@override@JsonKey() Map<FiscalDocumentStatus, int> get invoiceCounts {
  if (_invoiceCounts is EqualUnmodifiableMapView) return _invoiceCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_invoiceCounts);
}

/// Factura's stamped total, from `invoiced`.
@override final  String? invoiceTotal;
/// Recibo de pago's stamped total, from `payment_receipts`.
@override final  String? receiptTotal;

/// Create a copy of DocumentTypeFigures
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentTypeFiguresCopyWith<_DocumentTypeFigures> get copyWith => __$DocumentTypeFiguresCopyWithImpl<_DocumentTypeFigures>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentTypeFigures&&const DeepCollectionEquality().equals(other.invoiceCounts, _invoiceCounts)&&(identical(other.invoiceTotal, invoiceTotal) || other.invoiceTotal == invoiceTotal)&&(identical(other.receiptTotal, receiptTotal) || other.receiptTotal == receiptTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_invoiceCounts),invoiceTotal,receiptTotal);
}

@override
String toString() {
    return 'DocumentTypeFigures(invoiceCounts: $invoiceCounts, invoiceTotal: $invoiceTotal, receiptTotal: $receiptTotal)';
}


}

/// @nodoc
abstract mixin class _$DocumentTypeFiguresCopyWith<$Res> implements $DocumentTypeFiguresCopyWith<$Res> {
  factory _$DocumentTypeFiguresCopyWith(_DocumentTypeFigures value, $Res Function(_DocumentTypeFigures) _then) = __$DocumentTypeFiguresCopyWithImpl;
@override @useResult
$Res call({
 Map<FiscalDocumentStatus, int> invoiceCounts, String? invoiceTotal, String? receiptTotal
});




}
/// @nodoc
class __$DocumentTypeFiguresCopyWithImpl<$Res>
    implements _$DocumentTypeFiguresCopyWith<$Res> {
  __$DocumentTypeFiguresCopyWithImpl(this._self, this._then);

  final _DocumentTypeFigures _self;
  final $Res Function(_DocumentTypeFigures) _then;

/// Create a copy of DocumentTypeFigures
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? invoiceCounts = null,Object? invoiceTotal = freezed,Object? receiptTotal = freezed,}) {
  return _then(_DocumentTypeFigures(
invoiceCounts: null == invoiceCounts ? _self._invoiceCounts : invoiceCounts // ignore: cast_nullable_to_non_nullable
as Map<FiscalDocumentStatus, int>,invoiceTotal: freezed == invoiceTotal ? _self.invoiceTotal : invoiceTotal // ignore: cast_nullable_to_non_nullable
as String?,receiptTotal: freezed == receiptTotal ? _self.receiptTotal : receiptTotal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PurchasesRow {

/// The key value: a supplier or product id, or the month's first day.
 String? get value;/// The server's label (a supplier's id until the server sends names,
/// mbe-api#399).
 String? get label; String? get purchases; int? get orders; String? get ordered; String? get received; String? get avgPurchasePrice; String? get avgSalePrice; String? get spreadPct;/// The server's drill for the row: the filters that open its lines.
 List<({String dimension, String value,})> get drill;
/// Create a copy of PurchasesRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchasesRowCopyWith<PurchasesRow> get copyWith => _$PurchasesRowCopyWithImpl<PurchasesRow>(this as PurchasesRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PurchasesRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchasesRow&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.purchases, _this.purchases) || other.purchases == _this.purchases)&&(identical(other.orders, _this.orders) || other.orders == _this.orders)&&(identical(other.ordered, _this.ordered) || other.ordered == _this.ordered)&&(identical(other.received, _this.received) || other.received == _this.received)&&(identical(other.avgPurchasePrice, _this.avgPurchasePrice) || other.avgPurchasePrice == _this.avgPurchasePrice)&&(identical(other.avgSalePrice, _this.avgSalePrice) || other.avgSalePrice == _this.avgSalePrice)&&(identical(other.spreadPct, _this.spreadPct) || other.spreadPct == _this.spreadPct)&&const DeepCollectionEquality().equals(other.drill, _this.drill));
}


@override
int get hashCode {
  final _this = this as PurchasesRow;
  return Object.hash(runtimeType,_this.value,_this.label,_this.purchases,_this.orders,_this.ordered,_this.received,_this.avgPurchasePrice,_this.avgSalePrice,_this.spreadPct,const DeepCollectionEquality().hash(_this.drill));
}

@override
String toString() {
  final _this = this as PurchasesRow;
  return 'PurchasesRow(value: ${_this.value}, label: ${_this.label}, purchases: ${_this.purchases}, orders: ${_this.orders}, ordered: ${_this.ordered}, received: ${_this.received}, avgPurchasePrice: ${_this.avgPurchasePrice}, avgSalePrice: ${_this.avgSalePrice}, spreadPct: ${_this.spreadPct}, drill: ${_this.drill})';
}


}

/// @nodoc
abstract mixin class $PurchasesRowCopyWith<$Res>  {
  factory $PurchasesRowCopyWith(PurchasesRow value, $Res Function(PurchasesRow) _then) = _$PurchasesRowCopyWithImpl;
@useResult
$Res call({
 String? value, String? label, String? purchases, int? orders, String? ordered, String? received, String? avgPurchasePrice, String? avgSalePrice, String? spreadPct, List<({String dimension, String value,})> drill
});




}
/// @nodoc
class _$PurchasesRowCopyWithImpl<$Res>
    implements $PurchasesRowCopyWith<$Res> {
  _$PurchasesRowCopyWithImpl(this._self, this._then);

  final PurchasesRow _self;
  final $Res Function(PurchasesRow) _then;

/// Create a copy of PurchasesRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? label = freezed,Object? purchases = freezed,Object? orders = freezed,Object? ordered = freezed,Object? received = freezed,Object? avgPurchasePrice = freezed,Object? avgSalePrice = freezed,Object? spreadPct = freezed,Object? drill = null,}) {
  return _then(PurchasesRow(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,purchases: freezed == purchases ? _self.purchases : purchases // ignore: cast_nullable_to_non_nullable
as String?,orders: freezed == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as int?,ordered: freezed == ordered ? _self.ordered : ordered // ignore: cast_nullable_to_non_nullable
as String?,received: freezed == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as String?,avgPurchasePrice: freezed == avgPurchasePrice ? _self.avgPurchasePrice : avgPurchasePrice // ignore: cast_nullable_to_non_nullable
as String?,avgSalePrice: freezed == avgSalePrice ? _self.avgSalePrice : avgSalePrice // ignore: cast_nullable_to_non_nullable
as String?,spreadPct: freezed == spreadPct ? _self.spreadPct : spreadPct // ignore: cast_nullable_to_non_nullable
as String?,drill: null == drill ? _self.drill : drill // ignore: cast_nullable_to_non_nullable
as List<({String dimension, String value,})>,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchasesRow].
extension PurchasesRowPatterns on PurchasesRow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchasesRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchasesRow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchasesRow value)  $default,){
final _that = this;
switch (_that) {
case _PurchasesRow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchasesRow value)?  $default,){
final _that = this;
switch (_that) {
case _PurchasesRow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? value,  String? label,  String? purchases,  int? orders,  String? ordered,  String? received,  String? avgPurchasePrice,  String? avgSalePrice,  String? spreadPct,  List<({String dimension, String value,})> drill)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchasesRow() when $default != null:
return $default(_that.value,_that.label,_that.purchases,_that.orders,_that.ordered,_that.received,_that.avgPurchasePrice,_that.avgSalePrice,_that.spreadPct,_that.drill);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? value,  String? label,  String? purchases,  int? orders,  String? ordered,  String? received,  String? avgPurchasePrice,  String? avgSalePrice,  String? spreadPct,  List<({String dimension, String value,})> drill)  $default,) {final _that = this;
switch (_that) {
case _PurchasesRow():
return $default(_that.value,_that.label,_that.purchases,_that.orders,_that.ordered,_that.received,_that.avgPurchasePrice,_that.avgSalePrice,_that.spreadPct,_that.drill);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? value,  String? label,  String? purchases,  int? orders,  String? ordered,  String? received,  String? avgPurchasePrice,  String? avgSalePrice,  String? spreadPct,  List<({String dimension, String value,})> drill)?  $default,) {final _that = this;
switch (_that) {
case _PurchasesRow() when $default != null:
return $default(_that.value,_that.label,_that.purchases,_that.orders,_that.ordered,_that.received,_that.avgPurchasePrice,_that.avgSalePrice,_that.spreadPct,_that.drill);case _:
  return null;

}
}

}

/// @nodoc


class _PurchasesRow implements PurchasesRow {
  const _PurchasesRow({this.value, this.label, this.purchases, this.orders, this.ordered, this.received, this.avgPurchasePrice, this.avgSalePrice, this.spreadPct,  List<({String dimension, String value,})> drill = const []}): _drill = drill;
  

/// The key value: a supplier or product id, or the month's first day.
@override final  String? value;
/// The server's label (a supplier's id until the server sends names,
/// mbe-api#399).
@override final  String? label;
@override final  String? purchases;
@override final  int? orders;
@override final  String? ordered;
@override final  String? received;
@override final  String? avgPurchasePrice;
@override final  String? avgSalePrice;
@override final  String? spreadPct;
/// The server's drill for the row: the filters that open its lines.
 final  List<({String dimension, String value,})> _drill;
/// The server's drill for the row: the filters that open its lines.
@override@JsonKey() List<({String dimension, String value,})> get drill {
  if (_drill is EqualUnmodifiableListView) return _drill;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drill);
}


/// Create a copy of PurchasesRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchasesRowCopyWith<_PurchasesRow> get copyWith => __$PurchasesRowCopyWithImpl<_PurchasesRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchasesRow&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label)&&(identical(other.purchases, purchases) || other.purchases == purchases)&&(identical(other.orders, orders) || other.orders == orders)&&(identical(other.ordered, ordered) || other.ordered == ordered)&&(identical(other.received, received) || other.received == received)&&(identical(other.avgPurchasePrice, avgPurchasePrice) || other.avgPurchasePrice == avgPurchasePrice)&&(identical(other.avgSalePrice, avgSalePrice) || other.avgSalePrice == avgSalePrice)&&(identical(other.spreadPct, spreadPct) || other.spreadPct == spreadPct)&&const DeepCollectionEquality().equals(other.drill, _drill));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,label,purchases,orders,ordered,received,avgPurchasePrice,avgSalePrice,spreadPct,const DeepCollectionEquality().hash(_drill));
}

@override
String toString() {
    return 'PurchasesRow(value: $value, label: $label, purchases: $purchases, orders: $orders, ordered: $ordered, received: $received, avgPurchasePrice: $avgPurchasePrice, avgSalePrice: $avgSalePrice, spreadPct: $spreadPct, drill: $drill)';
}


}

/// @nodoc
abstract mixin class _$PurchasesRowCopyWith<$Res> implements $PurchasesRowCopyWith<$Res> {
  factory _$PurchasesRowCopyWith(_PurchasesRow value, $Res Function(_PurchasesRow) _then) = __$PurchasesRowCopyWithImpl;
@override @useResult
$Res call({
 String? value, String? label, String? purchases, int? orders, String? ordered, String? received, String? avgPurchasePrice, String? avgSalePrice, String? spreadPct, List<({String dimension, String value,})> drill
});




}
/// @nodoc
class __$PurchasesRowCopyWithImpl<$Res>
    implements _$PurchasesRowCopyWith<$Res> {
  __$PurchasesRowCopyWithImpl(this._self, this._then);

  final _PurchasesRow _self;
  final $Res Function(_PurchasesRow) _then;

/// Create a copy of PurchasesRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? label = freezed,Object? purchases = freezed,Object? orders = freezed,Object? ordered = freezed,Object? received = freezed,Object? avgPurchasePrice = freezed,Object? avgSalePrice = freezed,Object? spreadPct = freezed,Object? drill = null,}) {
  return _then(_PurchasesRow(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,purchases: freezed == purchases ? _self.purchases : purchases // ignore: cast_nullable_to_non_nullable
as String?,orders: freezed == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as int?,ordered: freezed == ordered ? _self.ordered : ordered // ignore: cast_nullable_to_non_nullable
as String?,received: freezed == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as String?,avgPurchasePrice: freezed == avgPurchasePrice ? _self.avgPurchasePrice : avgPurchasePrice // ignore: cast_nullable_to_non_nullable
as String?,avgSalePrice: freezed == avgSalePrice ? _self.avgSalePrice : avgSalePrice // ignore: cast_nullable_to_non_nullable
as String?,spreadPct: freezed == spreadPct ? _self.spreadPct : spreadPct // ignore: cast_nullable_to_non_nullable
as String?,drill: null == drill ? _self._drill : drill // ignore: cast_nullable_to_non_nullable
as List<({String dimension, String value,})>,
  ));
}


}

/// @nodoc
mixin _$PurchasesTable {

 List<PurchasesRow> get rows; PurchasesRow get totals;/// The server's "others" row, when it sent one.
 PurchasesRow? get others;/// Whether the average sale price was asked for, and the difference.
 bool get hasSalePrice; bool get hasSpread;/// The facility the server served, when it limited the scope.
 int? get servedFacility;
/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchasesTableCopyWith<PurchasesTable> get copyWith => _$PurchasesTableCopyWithImpl<PurchasesTable>(this as PurchasesTable, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PurchasesTable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchasesTable&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.others, _this.others) || other.others == _this.others)&&(identical(other.hasSalePrice, _this.hasSalePrice) || other.hasSalePrice == _this.hasSalePrice)&&(identical(other.hasSpread, _this.hasSpread) || other.hasSpread == _this.hasSpread)&&(identical(other.servedFacility, _this.servedFacility) || other.servedFacility == _this.servedFacility));
}


@override
int get hashCode {
  final _this = this as PurchasesTable;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.rows),_this.totals,_this.others,_this.hasSalePrice,_this.hasSpread,_this.servedFacility);
}

@override
String toString() {
  final _this = this as PurchasesTable;
  return 'PurchasesTable(rows: ${_this.rows}, totals: ${_this.totals}, others: ${_this.others}, hasSalePrice: ${_this.hasSalePrice}, hasSpread: ${_this.hasSpread}, servedFacility: ${_this.servedFacility})';
}


}

/// @nodoc
abstract mixin class $PurchasesTableCopyWith<$Res>  {
  factory $PurchasesTableCopyWith(PurchasesTable value, $Res Function(PurchasesTable) _then) = _$PurchasesTableCopyWithImpl;
@useResult
$Res call({
 List<PurchasesRow> rows, PurchasesRow totals, PurchasesRow? others, bool hasSalePrice, bool hasSpread, int? servedFacility
});


$PurchasesRowCopyWith<$Res> get totals;$PurchasesRowCopyWith<$Res>? get others;

}
/// @nodoc
class _$PurchasesTableCopyWithImpl<$Res>
    implements $PurchasesTableCopyWith<$Res> {
  _$PurchasesTableCopyWithImpl(this._self, this._then);

  final PurchasesTable _self;
  final $Res Function(PurchasesTable) _then;

/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rows = null,Object? totals = null,Object? others = freezed,Object? hasSalePrice = null,Object? hasSpread = null,Object? servedFacility = freezed,}) {
  return _then(PurchasesTable(
rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<PurchasesRow>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as PurchasesRow,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as PurchasesRow?,hasSalePrice: null == hasSalePrice ? _self.hasSalePrice : hasSalePrice // ignore: cast_nullable_to_non_nullable
as bool,hasSpread: null == hasSpread ? _self.hasSpread : hasSpread // ignore: cast_nullable_to_non_nullable
as bool,servedFacility: freezed == servedFacility ? _self.servedFacility : servedFacility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchasesRowCopyWith<$Res> get totals {
  
  return $PurchasesRowCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchasesRowCopyWith<$Res>? get others {
    if (_self.others == null) {
    return null;
  }

  return $PurchasesRowCopyWith<$Res>(_self.others!, (value) {
    return _then(_self.copyWith(others: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchasesTable].
extension PurchasesTablePatterns on PurchasesTable {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchasesTable value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchasesTable() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchasesTable value)  $default,){
final _that = this;
switch (_that) {
case _PurchasesTable():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchasesTable value)?  $default,){
final _that = this;
switch (_that) {
case _PurchasesTable() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PurchasesRow> rows,  PurchasesRow totals,  PurchasesRow? others,  bool hasSalePrice,  bool hasSpread,  int? servedFacility)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchasesTable() when $default != null:
return $default(_that.rows,_that.totals,_that.others,_that.hasSalePrice,_that.hasSpread,_that.servedFacility);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PurchasesRow> rows,  PurchasesRow totals,  PurchasesRow? others,  bool hasSalePrice,  bool hasSpread,  int? servedFacility)  $default,) {final _that = this;
switch (_that) {
case _PurchasesTable():
return $default(_that.rows,_that.totals,_that.others,_that.hasSalePrice,_that.hasSpread,_that.servedFacility);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PurchasesRow> rows,  PurchasesRow totals,  PurchasesRow? others,  bool hasSalePrice,  bool hasSpread,  int? servedFacility)?  $default,) {final _that = this;
switch (_that) {
case _PurchasesTable() when $default != null:
return $default(_that.rows,_that.totals,_that.others,_that.hasSalePrice,_that.hasSpread,_that.servedFacility);case _:
  return null;

}
}

}

/// @nodoc


class _PurchasesTable implements PurchasesTable {
  const _PurchasesTable({required  List<PurchasesRow> rows, required this.totals, this.others, this.hasSalePrice = false, this.hasSpread = false, this.servedFacility}): _rows = rows;
  

 final  List<PurchasesRow> _rows;
@override List<PurchasesRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  PurchasesRow totals;
/// The server's "others" row, when it sent one.
@override final  PurchasesRow? others;
/// Whether the average sale price was asked for, and the difference.
@override@JsonKey() final  bool hasSalePrice;
@override@JsonKey() final  bool hasSpread;
/// The facility the server served, when it limited the scope.
@override final  int? servedFacility;

/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchasesTableCopyWith<_PurchasesTable> get copyWith => __$PurchasesTableCopyWithImpl<_PurchasesTable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchasesTable&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.others, others) || other.others == others)&&(identical(other.hasSalePrice, hasSalePrice) || other.hasSalePrice == hasSalePrice)&&(identical(other.hasSpread, hasSpread) || other.hasSpread == hasSpread)&&(identical(other.servedFacility, servedFacility) || other.servedFacility == servedFacility));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rows),totals,others,hasSalePrice,hasSpread,servedFacility);
}

@override
String toString() {
    return 'PurchasesTable(rows: $rows, totals: $totals, others: $others, hasSalePrice: $hasSalePrice, hasSpread: $hasSpread, servedFacility: $servedFacility)';
}


}

/// @nodoc
abstract mixin class _$PurchasesTableCopyWith<$Res> implements $PurchasesTableCopyWith<$Res> {
  factory _$PurchasesTableCopyWith(_PurchasesTable value, $Res Function(_PurchasesTable) _then) = __$PurchasesTableCopyWithImpl;
@override @useResult
$Res call({
 List<PurchasesRow> rows, PurchasesRow totals, PurchasesRow? others, bool hasSalePrice, bool hasSpread, int? servedFacility
});


@override $PurchasesRowCopyWith<$Res> get totals;@override $PurchasesRowCopyWith<$Res>? get others;

}
/// @nodoc
class __$PurchasesTableCopyWithImpl<$Res>
    implements _$PurchasesTableCopyWith<$Res> {
  __$PurchasesTableCopyWithImpl(this._self, this._then);

  final _PurchasesTable _self;
  final $Res Function(_PurchasesTable) _then;

/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rows = null,Object? totals = null,Object? others = freezed,Object? hasSalePrice = null,Object? hasSpread = null,Object? servedFacility = freezed,}) {
  return _then(_PurchasesTable(
rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<PurchasesRow>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as PurchasesRow,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as PurchasesRow?,hasSalePrice: null == hasSalePrice ? _self.hasSalePrice : hasSalePrice // ignore: cast_nullable_to_non_nullable
as bool,hasSpread: null == hasSpread ? _self.hasSpread : hasSpread // ignore: cast_nullable_to_non_nullable
as bool,servedFacility: freezed == servedFacility ? _self.servedFacility : servedFacility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchasesRowCopyWith<$Res> get totals {
  
  return $PurchasesRowCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of PurchasesTable
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchasesRowCopyWith<$Res>? get others {
    if (_self.others == null) {
    return null;
  }

  return $PurchasesRowCopyWith<$Res>(_self.others!, (value) {
    return _then(_self.copyWith(others: value));
  });
}
}

// dart format on
