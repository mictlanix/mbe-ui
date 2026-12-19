// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payments_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentsSummaryKey {

 DateTime get start; DateTime get end; int? get facilityId; int? get customerId; int? get methodCode; int? get cashSessionId; SummaryBy get by;
/// Create a copy of PaymentsSummaryKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentsSummaryKeyCopyWith<PaymentsSummaryKey> get copyWith => _$PaymentsSummaryKeyCopyWithImpl<PaymentsSummaryKey>(this as PaymentsSummaryKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentsSummaryKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentsSummaryKey&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.methodCode, _this.methodCode) || other.methodCode == _this.methodCode)&&(identical(other.cashSessionId, _this.cashSessionId) || other.cashSessionId == _this.cashSessionId)&&(identical(other.by, _this.by) || other.by == _this.by));
}


@override
int get hashCode {
  final _this = this as PaymentsSummaryKey;
  return Object.hash(runtimeType,_this.start,_this.end,_this.facilityId,_this.customerId,_this.methodCode,_this.cashSessionId,_this.by);
}

@override
String toString() {
  final _this = this as PaymentsSummaryKey;
  return 'PaymentsSummaryKey(start: ${_this.start}, end: ${_this.end}, facilityId: ${_this.facilityId}, customerId: ${_this.customerId}, methodCode: ${_this.methodCode}, cashSessionId: ${_this.cashSessionId}, by: ${_this.by})';
}


}

/// @nodoc
abstract mixin class $PaymentsSummaryKeyCopyWith<$Res>  {
  factory $PaymentsSummaryKeyCopyWith(PaymentsSummaryKey value, $Res Function(PaymentsSummaryKey) _then) = _$PaymentsSummaryKeyCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, int? facilityId, int? customerId, int? methodCode, int? cashSessionId, SummaryBy by
});




}
/// @nodoc
class _$PaymentsSummaryKeyCopyWithImpl<$Res>
    implements $PaymentsSummaryKeyCopyWith<$Res> {
  _$PaymentsSummaryKeyCopyWithImpl(this._self, this._then);

  final PaymentsSummaryKey _self;
  final $Res Function(PaymentsSummaryKey) _then;

/// Create a copy of PaymentsSummaryKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? facilityId = freezed,Object? customerId = freezed,Object? methodCode = freezed,Object? cashSessionId = freezed,Object? by = null,}) {
  return _then(PaymentsSummaryKey(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,methodCode: freezed == methodCode ? _self.methodCode : methodCode // ignore: cast_nullable_to_non_nullable
as int?,cashSessionId: freezed == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int?,by: null == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as SummaryBy,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentsSummaryKey].
extension PaymentsSummaryKeyPatterns on PaymentsSummaryKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentsSummaryKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentsSummaryKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentsSummaryKey value)  $default,){
final _that = this;
switch (_that) {
case _PaymentsSummaryKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentsSummaryKey value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentsSummaryKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  int? facilityId,  int? customerId,  int? methodCode,  int? cashSessionId,  SummaryBy by)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentsSummaryKey() when $default != null:
return $default(_that.start,_that.end,_that.facilityId,_that.customerId,_that.methodCode,_that.cashSessionId,_that.by);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  int? facilityId,  int? customerId,  int? methodCode,  int? cashSessionId,  SummaryBy by)  $default,) {final _that = this;
switch (_that) {
case _PaymentsSummaryKey():
return $default(_that.start,_that.end,_that.facilityId,_that.customerId,_that.methodCode,_that.cashSessionId,_that.by);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  DateTime end,  int? facilityId,  int? customerId,  int? methodCode,  int? cashSessionId,  SummaryBy by)?  $default,) {final _that = this;
switch (_that) {
case _PaymentsSummaryKey() when $default != null:
return $default(_that.start,_that.end,_that.facilityId,_that.customerId,_that.methodCode,_that.cashSessionId,_that.by);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentsSummaryKey implements PaymentsSummaryKey {
  const _PaymentsSummaryKey({required this.start, required this.end, this.facilityId, this.customerId, this.methodCode, this.cashSessionId, this.by = SummaryBy.method});
  

@override final  DateTime start;
@override final  DateTime end;
@override final  int? facilityId;
@override final  int? customerId;
@override final  int? methodCode;
@override final  int? cashSessionId;
@override@JsonKey() final  SummaryBy by;

/// Create a copy of PaymentsSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentsSummaryKeyCopyWith<_PaymentsSummaryKey> get copyWith => __$PaymentsSummaryKeyCopyWithImpl<_PaymentsSummaryKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentsSummaryKey&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.methodCode, methodCode) || other.methodCode == methodCode)&&(identical(other.cashSessionId, cashSessionId) || other.cashSessionId == cashSessionId)&&(identical(other.by, by) || other.by == by));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end,facilityId,customerId,methodCode,cashSessionId,by);
}

@override
String toString() {
    return 'PaymentsSummaryKey(start: $start, end: $end, facilityId: $facilityId, customerId: $customerId, methodCode: $methodCode, cashSessionId: $cashSessionId, by: $by)';
}


}

/// @nodoc
abstract mixin class _$PaymentsSummaryKeyCopyWith<$Res> implements $PaymentsSummaryKeyCopyWith<$Res> {
  factory _$PaymentsSummaryKeyCopyWith(_PaymentsSummaryKey value, $Res Function(_PaymentsSummaryKey) _then) = __$PaymentsSummaryKeyCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, DateTime end, int? facilityId, int? customerId, int? methodCode, int? cashSessionId, SummaryBy by
});




}
/// @nodoc
class __$PaymentsSummaryKeyCopyWithImpl<$Res>
    implements _$PaymentsSummaryKeyCopyWith<$Res> {
  __$PaymentsSummaryKeyCopyWithImpl(this._self, this._then);

  final _PaymentsSummaryKey _self;
  final $Res Function(_PaymentsSummaryKey) _then;

/// Create a copy of PaymentsSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? facilityId = freezed,Object? customerId = freezed,Object? methodCode = freezed,Object? cashSessionId = freezed,Object? by = null,}) {
  return _then(_PaymentsSummaryKey(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,methodCode: freezed == methodCode ? _self.methodCode : methodCode // ignore: cast_nullable_to_non_nullable
as int?,cashSessionId: freezed == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int?,by: null == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as SummaryBy,
  ));
}


}

/// @nodoc
mixin _$SummaryRow {

 String get value; String? get label; int? get payments; String? get collected;
/// Create a copy of SummaryRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryRowCopyWith<SummaryRow> get copyWith => _$SummaryRowCopyWithImpl<SummaryRow>(this as SummaryRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SummaryRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryRow&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.payments, _this.payments) || other.payments == _this.payments)&&(identical(other.collected, _this.collected) || other.collected == _this.collected));
}


@override
int get hashCode {
  final _this = this as SummaryRow;
  return Object.hash(runtimeType,_this.value,_this.label,_this.payments,_this.collected);
}

@override
String toString() {
  final _this = this as SummaryRow;
  return 'SummaryRow(value: ${_this.value}, label: ${_this.label}, payments: ${_this.payments}, collected: ${_this.collected})';
}


}

/// @nodoc
abstract mixin class $SummaryRowCopyWith<$Res>  {
  factory $SummaryRowCopyWith(SummaryRow value, $Res Function(SummaryRow) _then) = _$SummaryRowCopyWithImpl;
@useResult
$Res call({
 String value, String? label, int? payments, String? collected
});




}
/// @nodoc
class _$SummaryRowCopyWithImpl<$Res>
    implements $SummaryRowCopyWith<$Res> {
  _$SummaryRowCopyWithImpl(this._self, this._then);

  final SummaryRow _self;
  final $Res Function(SummaryRow) _then;

/// Create a copy of SummaryRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = freezed,Object? payments = freezed,Object? collected = freezed,}) {
  return _then(SummaryRow(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,payments: freezed == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as int?,collected: freezed == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SummaryRow].
extension SummaryRowPatterns on SummaryRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SummaryRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SummaryRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SummaryRow value)  $default,){
final _that = this;
switch (_that) {
case _SummaryRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SummaryRow value)?  $default,){
final _that = this;
switch (_that) {
case _SummaryRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  String? label,  int? payments,  String? collected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SummaryRow() when $default != null:
return $default(_that.value,_that.label,_that.payments,_that.collected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  String? label,  int? payments,  String? collected)  $default,) {final _that = this;
switch (_that) {
case _SummaryRow():
return $default(_that.value,_that.label,_that.payments,_that.collected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  String? label,  int? payments,  String? collected)?  $default,) {final _that = this;
switch (_that) {
case _SummaryRow() when $default != null:
return $default(_that.value,_that.label,_that.payments,_that.collected);case _:
  return null;

}
}

}

/// @nodoc


class _SummaryRow implements SummaryRow {
  const _SummaryRow({required this.value, this.label, this.payments, this.collected});
  

@override final  String value;
@override final  String? label;
@override final  int? payments;
@override final  String? collected;

/// Create a copy of SummaryRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SummaryRowCopyWith<_SummaryRow> get copyWith => __$SummaryRowCopyWithImpl<_SummaryRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SummaryRow&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label)&&(identical(other.payments, payments) || other.payments == payments)&&(identical(other.collected, collected) || other.collected == collected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,label,payments,collected);
}

@override
String toString() {
    return 'SummaryRow(value: $value, label: $label, payments: $payments, collected: $collected)';
}


}

/// @nodoc
abstract mixin class _$SummaryRowCopyWith<$Res> implements $SummaryRowCopyWith<$Res> {
  factory _$SummaryRowCopyWith(_SummaryRow value, $Res Function(_SummaryRow) _then) = __$SummaryRowCopyWithImpl;
@override @useResult
$Res call({
 String value, String? label, int? payments, String? collected
});




}
/// @nodoc
class __$SummaryRowCopyWithImpl<$Res>
    implements _$SummaryRowCopyWith<$Res> {
  __$SummaryRowCopyWithImpl(this._self, this._then);

  final _SummaryRow _self;
  final $Res Function(_SummaryRow) _then;

/// Create a copy of SummaryRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = freezed,Object? payments = freezed,Object? collected = freezed,}) {
  return _then(_SummaryRow(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,payments: freezed == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as int?,collected: freezed == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PaymentsSummary {

 int? get payments; String? get collected; String? get refundsPaidOut; List<SummaryRow> get rows; SummaryRow? get others;/// The key asked for every branch, but the server limited the answer to
/// one (a Payments Editor reader without 101).
 bool get branchOnly;
/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentsSummaryCopyWith<PaymentsSummary> get copyWith => _$PaymentsSummaryCopyWithImpl<PaymentsSummary>(this as PaymentsSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentsSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentsSummary&&(identical(other.payments, _this.payments) || other.payments == _this.payments)&&(identical(other.collected, _this.collected) || other.collected == _this.collected)&&(identical(other.refundsPaidOut, _this.refundsPaidOut) || other.refundsPaidOut == _this.refundsPaidOut)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.others, _this.others) || other.others == _this.others)&&(identical(other.branchOnly, _this.branchOnly) || other.branchOnly == _this.branchOnly));
}


@override
int get hashCode {
  final _this = this as PaymentsSummary;
  return Object.hash(runtimeType,_this.payments,_this.collected,_this.refundsPaidOut,const DeepCollectionEquality().hash(_this.rows),_this.others,_this.branchOnly);
}

@override
String toString() {
  final _this = this as PaymentsSummary;
  return 'PaymentsSummary(payments: ${_this.payments}, collected: ${_this.collected}, refundsPaidOut: ${_this.refundsPaidOut}, rows: ${_this.rows}, others: ${_this.others}, branchOnly: ${_this.branchOnly})';
}


}

/// @nodoc
abstract mixin class $PaymentsSummaryCopyWith<$Res>  {
  factory $PaymentsSummaryCopyWith(PaymentsSummary value, $Res Function(PaymentsSummary) _then) = _$PaymentsSummaryCopyWithImpl;
@useResult
$Res call({
 int? payments, String? collected, String? refundsPaidOut, List<SummaryRow> rows, SummaryRow? others, bool branchOnly
});


$SummaryRowCopyWith<$Res>? get others;

}
/// @nodoc
class _$PaymentsSummaryCopyWithImpl<$Res>
    implements $PaymentsSummaryCopyWith<$Res> {
  _$PaymentsSummaryCopyWithImpl(this._self, this._then);

  final PaymentsSummary _self;
  final $Res Function(PaymentsSummary) _then;

/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? payments = freezed,Object? collected = freezed,Object? refundsPaidOut = freezed,Object? rows = null,Object? others = freezed,Object? branchOnly = null,}) {
  return _then(PaymentsSummary(
payments: freezed == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as int?,collected: freezed == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as String?,refundsPaidOut: freezed == refundsPaidOut ? _self.refundsPaidOut : refundsPaidOut // ignore: cast_nullable_to_non_nullable
as String?,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<SummaryRow>,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as SummaryRow?,branchOnly: null == branchOnly ? _self.branchOnly : branchOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SummaryRowCopyWith<$Res>? get others {
    if (_self.others == null) {
    return null;
  }

  return $SummaryRowCopyWith<$Res>(_self.others!, (value) {
    return _then(_self.copyWith(others: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentsSummary].
extension PaymentsSummaryPatterns on PaymentsSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentsSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentsSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentsSummary value)  $default,){
final _that = this;
switch (_that) {
case _PaymentsSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentsSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentsSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? payments,  String? collected,  String? refundsPaidOut,  List<SummaryRow> rows,  SummaryRow? others,  bool branchOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentsSummary() when $default != null:
return $default(_that.payments,_that.collected,_that.refundsPaidOut,_that.rows,_that.others,_that.branchOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? payments,  String? collected,  String? refundsPaidOut,  List<SummaryRow> rows,  SummaryRow? others,  bool branchOnly)  $default,) {final _that = this;
switch (_that) {
case _PaymentsSummary():
return $default(_that.payments,_that.collected,_that.refundsPaidOut,_that.rows,_that.others,_that.branchOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? payments,  String? collected,  String? refundsPaidOut,  List<SummaryRow> rows,  SummaryRow? others,  bool branchOnly)?  $default,) {final _that = this;
switch (_that) {
case _PaymentsSummary() when $default != null:
return $default(_that.payments,_that.collected,_that.refundsPaidOut,_that.rows,_that.others,_that.branchOnly);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentsSummary implements PaymentsSummary {
  const _PaymentsSummary({this.payments, this.collected, this.refundsPaidOut,  List<SummaryRow> rows = const <SummaryRow>[], this.others, this.branchOnly = false}): _rows = rows;
  

@override final  int? payments;
@override final  String? collected;
@override final  String? refundsPaidOut;
 final  List<SummaryRow> _rows;
@override@JsonKey() List<SummaryRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  SummaryRow? others;
/// The key asked for every branch, but the server limited the answer to
/// one (a Payments Editor reader without 101).
@override@JsonKey() final  bool branchOnly;

/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentsSummaryCopyWith<_PaymentsSummary> get copyWith => __$PaymentsSummaryCopyWithImpl<_PaymentsSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentsSummary&&(identical(other.payments, payments) || other.payments == payments)&&(identical(other.collected, collected) || other.collected == collected)&&(identical(other.refundsPaidOut, refundsPaidOut) || other.refundsPaidOut == refundsPaidOut)&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.others, others) || other.others == others)&&(identical(other.branchOnly, branchOnly) || other.branchOnly == branchOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,payments,collected,refundsPaidOut,const DeepCollectionEquality().hash(_rows),others,branchOnly);
}

@override
String toString() {
    return 'PaymentsSummary(payments: $payments, collected: $collected, refundsPaidOut: $refundsPaidOut, rows: $rows, others: $others, branchOnly: $branchOnly)';
}


}

/// @nodoc
abstract mixin class _$PaymentsSummaryCopyWith<$Res> implements $PaymentsSummaryCopyWith<$Res> {
  factory _$PaymentsSummaryCopyWith(_PaymentsSummary value, $Res Function(_PaymentsSummary) _then) = __$PaymentsSummaryCopyWithImpl;
@override @useResult
$Res call({
 int? payments, String? collected, String? refundsPaidOut, List<SummaryRow> rows, SummaryRow? others, bool branchOnly
});


@override $SummaryRowCopyWith<$Res>? get others;

}
/// @nodoc
class __$PaymentsSummaryCopyWithImpl<$Res>
    implements _$PaymentsSummaryCopyWith<$Res> {
  __$PaymentsSummaryCopyWithImpl(this._self, this._then);

  final _PaymentsSummary _self;
  final $Res Function(_PaymentsSummary) _then;

/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? payments = freezed,Object? collected = freezed,Object? refundsPaidOut = freezed,Object? rows = null,Object? others = freezed,Object? branchOnly = null,}) {
  return _then(_PaymentsSummary(
payments: freezed == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as int?,collected: freezed == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as String?,refundsPaidOut: freezed == refundsPaidOut ? _self.refundsPaidOut : refundsPaidOut // ignore: cast_nullable_to_non_nullable
as String?,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<SummaryRow>,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as SummaryRow?,branchOnly: null == branchOnly ? _self.branchOnly : branchOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PaymentsSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SummaryRowCopyWith<$Res>? get others {
    if (_self.others == null) {
    return null;
  }

  return $SummaryRowCopyWith<$Res>(_self.others!, (value) {
    return _then(_self.copyWith(others: value));
  });
}
}

// dart format on
