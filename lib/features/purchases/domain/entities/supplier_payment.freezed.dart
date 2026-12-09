// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supplier_payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupplierPaymentSummary {

 int get id;/// Null on a legacy payment.
 int? get facilityId;/// Null on a legacy payment.
 int? get serial; SupplierPaymentStatus get status; int get supplierId;/// Falls back to `#supplierId` where shown.
 String? get supplierName; Decimal get amount;/// The wire code. An unknown code shows raw (`paymentMethodLabel`).
 int get method; DateTime get date; String? get reference; String? get comment;/// Set exactly when the payment is cash.
 int? get cashSessionId;/// The sum of the live applications.
 Decimal get applied;/// 0 once cancelled, and for a legacy payment.
 Decimal get credit;/// Server-joined names (mbe-api#374); null when none, and the screens
/// then look the facility up.
 String? get facilityName; String? get creatorName;
/// Create a copy of SupplierPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierPaymentSummaryCopyWith<SupplierPaymentSummary> get copyWith => _$SupplierPaymentSummaryCopyWithImpl<SupplierPaymentSummary>(this as SupplierPaymentSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierPaymentSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierPaymentSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.supplierName, _this.supplierName) || other.supplierName == _this.supplierName)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.cashSessionId, _this.cashSessionId) || other.cashSessionId == _this.cashSessionId)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&(identical(other.facilityName, _this.facilityName) || other.facilityName == _this.facilityName)&&(identical(other.creatorName, _this.creatorName) || other.creatorName == _this.creatorName));
}


@override
int get hashCode {
  final _this = this as SupplierPaymentSummary;
  return Object.hash(runtimeType,_this.id,_this.facilityId,_this.serial,_this.status,_this.supplierId,_this.supplierName,_this.amount,_this.method,_this.date,_this.reference,_this.comment,_this.cashSessionId,_this.applied,_this.credit,_this.facilityName,_this.creatorName);
}

@override
String toString() {
  final _this = this as SupplierPaymentSummary;
  return 'SupplierPaymentSummary(id: ${_this.id}, facilityId: ${_this.facilityId}, serial: ${_this.serial}, status: ${_this.status}, supplierId: ${_this.supplierId}, supplierName: ${_this.supplierName}, amount: ${_this.amount}, method: ${_this.method}, date: ${_this.date}, reference: ${_this.reference}, comment: ${_this.comment}, cashSessionId: ${_this.cashSessionId}, applied: ${_this.applied}, credit: ${_this.credit}, facilityName: ${_this.facilityName}, creatorName: ${_this.creatorName})';
}


}

/// @nodoc
abstract mixin class $SupplierPaymentSummaryCopyWith<$Res>  {
  factory $SupplierPaymentSummaryCopyWith(SupplierPaymentSummary value, $Res Function(SupplierPaymentSummary) _then) = _$SupplierPaymentSummaryCopyWithImpl;
@useResult
$Res call({
 int id, int? facilityId, int? serial, SupplierPaymentStatus status, int supplierId, String? supplierName, Decimal amount, int method, DateTime date, String? reference, String? comment, int? cashSessionId, Decimal applied, Decimal credit, String? facilityName, String? creatorName
});




}
/// @nodoc
class _$SupplierPaymentSummaryCopyWithImpl<$Res>
    implements $SupplierPaymentSummaryCopyWith<$Res> {
  _$SupplierPaymentSummaryCopyWithImpl(this._self, this._then);

  final SupplierPaymentSummary _self;
  final $Res Function(SupplierPaymentSummary) _then;

/// Create a copy of SupplierPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? facilityId = freezed,Object? serial = freezed,Object? status = null,Object? supplierId = null,Object? supplierName = freezed,Object? amount = null,Object? method = null,Object? date = null,Object? reference = freezed,Object? comment = freezed,Object? cashSessionId = freezed,Object? applied = null,Object? credit = null,Object? facilityName = freezed,Object? creatorName = freezed,}) {
  return _then(SupplierPaymentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierPaymentStatus,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,cashSessionId: freezed == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int?,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,facilityName: freezed == facilityName ? _self.facilityName : facilityName // ignore: cast_nullable_to_non_nullable
as String?,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierPaymentSummary].
extension SupplierPaymentSummaryPatterns on SupplierPaymentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierPaymentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierPaymentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierPaymentSummary value)  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierPaymentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? facilityId,  int? serial,  SupplierPaymentStatus status,  int supplierId,  String? supplierName,  Decimal amount,  int method,  DateTime date,  String? reference,  String? comment,  int? cashSessionId,  Decimal applied,  Decimal credit,  String? facilityName,  String? creatorName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierPaymentSummary() when $default != null:
return $default(_that.id,_that.facilityId,_that.serial,_that.status,_that.supplierId,_that.supplierName,_that.amount,_that.method,_that.date,_that.reference,_that.comment,_that.cashSessionId,_that.applied,_that.credit,_that.facilityName,_that.creatorName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? facilityId,  int? serial,  SupplierPaymentStatus status,  int supplierId,  String? supplierName,  Decimal amount,  int method,  DateTime date,  String? reference,  String? comment,  int? cashSessionId,  Decimal applied,  Decimal credit,  String? facilityName,  String? creatorName)  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentSummary():
return $default(_that.id,_that.facilityId,_that.serial,_that.status,_that.supplierId,_that.supplierName,_that.amount,_that.method,_that.date,_that.reference,_that.comment,_that.cashSessionId,_that.applied,_that.credit,_that.facilityName,_that.creatorName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? facilityId,  int? serial,  SupplierPaymentStatus status,  int supplierId,  String? supplierName,  Decimal amount,  int method,  DateTime date,  String? reference,  String? comment,  int? cashSessionId,  Decimal applied,  Decimal credit,  String? facilityName,  String? creatorName)?  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentSummary() when $default != null:
return $default(_that.id,_that.facilityId,_that.serial,_that.status,_that.supplierId,_that.supplierName,_that.amount,_that.method,_that.date,_that.reference,_that.comment,_that.cashSessionId,_that.applied,_that.credit,_that.facilityName,_that.creatorName);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierPaymentSummary extends SupplierPaymentSummary {
  const _SupplierPaymentSummary({required this.id, this.facilityId, this.serial, required this.status, required this.supplierId, this.supplierName, required this.amount, required this.method, required this.date, this.reference, this.comment, this.cashSessionId, required this.applied, required this.credit, this.facilityName, this.creatorName}): super._();
  

@override final  int id;
/// Null on a legacy payment.
@override final  int? facilityId;
/// Null on a legacy payment.
@override final  int? serial;
@override final  SupplierPaymentStatus status;
@override final  int supplierId;
/// Falls back to `#supplierId` where shown.
@override final  String? supplierName;
@override final  Decimal amount;
/// The wire code. An unknown code shows raw (`paymentMethodLabel`).
@override final  int method;
@override final  DateTime date;
@override final  String? reference;
@override final  String? comment;
/// Set exactly when the payment is cash.
@override final  int? cashSessionId;
/// The sum of the live applications.
@override final  Decimal applied;
/// 0 once cancelled, and for a legacy payment.
@override final  Decimal credit;
/// Server-joined names (mbe-api#374); null when none, and the screens
/// then look the facility up.
@override final  String? facilityName;
@override final  String? creatorName;

/// Create a copy of SupplierPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierPaymentSummaryCopyWith<_SupplierPaymentSummary> get copyWith => __$SupplierPaymentSummaryCopyWithImpl<_SupplierPaymentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierPaymentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.status, status) || other.status == status)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.method, method) || other.method == method)&&(identical(other.date, date) || other.date == date)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.cashSessionId, cashSessionId) || other.cashSessionId == cashSessionId)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.credit, credit) || other.credit == credit)&&(identical(other.facilityName, facilityName) || other.facilityName == facilityName)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,facilityId,serial,status,supplierId,supplierName,amount,method,date,reference,comment,cashSessionId,applied,credit,facilityName,creatorName);
}

@override
String toString() {
    return 'SupplierPaymentSummary(id: $id, facilityId: $facilityId, serial: $serial, status: $status, supplierId: $supplierId, supplierName: $supplierName, amount: $amount, method: $method, date: $date, reference: $reference, comment: $comment, cashSessionId: $cashSessionId, applied: $applied, credit: $credit, facilityName: $facilityName, creatorName: $creatorName)';
}


}

/// @nodoc
abstract mixin class _$SupplierPaymentSummaryCopyWith<$Res> implements $SupplierPaymentSummaryCopyWith<$Res> {
  factory _$SupplierPaymentSummaryCopyWith(_SupplierPaymentSummary value, $Res Function(_SupplierPaymentSummary) _then) = __$SupplierPaymentSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, int? facilityId, int? serial, SupplierPaymentStatus status, int supplierId, String? supplierName, Decimal amount, int method, DateTime date, String? reference, String? comment, int? cashSessionId, Decimal applied, Decimal credit, String? facilityName, String? creatorName
});




}
/// @nodoc
class __$SupplierPaymentSummaryCopyWithImpl<$Res>
    implements _$SupplierPaymentSummaryCopyWith<$Res> {
  __$SupplierPaymentSummaryCopyWithImpl(this._self, this._then);

  final _SupplierPaymentSummary _self;
  final $Res Function(_SupplierPaymentSummary) _then;

/// Create a copy of SupplierPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? facilityId = freezed,Object? serial = freezed,Object? status = null,Object? supplierId = null,Object? supplierName = freezed,Object? amount = null,Object? method = null,Object? date = null,Object? reference = freezed,Object? comment = freezed,Object? cashSessionId = freezed,Object? applied = null,Object? credit = null,Object? facilityName = freezed,Object? creatorName = freezed,}) {
  return _then(_SupplierPaymentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierPaymentStatus,supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,cashSessionId: freezed == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int?,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,facilityName: freezed == facilityName ? _self.facilityName : facilityName // ignore: cast_nullable_to_non_nullable
as String?,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SupplierPayment {

 SupplierPaymentSummary get head; List<SupplierPaymentApplication> get applications;
/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierPaymentCopyWith<SupplierPayment> get copyWith => _$SupplierPaymentCopyWithImpl<SupplierPayment>(this as SupplierPayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierPayment&&(identical(other.head, _this.head) || other.head == _this.head)&&const DeepCollectionEquality().equals(other.applications, _this.applications));
}


@override
int get hashCode {
  final _this = this as SupplierPayment;
  return Object.hash(runtimeType,_this.head,const DeepCollectionEquality().hash(_this.applications));
}

@override
String toString() {
  final _this = this as SupplierPayment;
  return 'SupplierPayment(head: ${_this.head}, applications: ${_this.applications})';
}


}

/// @nodoc
abstract mixin class $SupplierPaymentCopyWith<$Res>  {
  factory $SupplierPaymentCopyWith(SupplierPayment value, $Res Function(SupplierPayment) _then) = _$SupplierPaymentCopyWithImpl;
@useResult
$Res call({
 SupplierPaymentSummary head, List<SupplierPaymentApplication> applications
});


$SupplierPaymentSummaryCopyWith<$Res> get head;

}
/// @nodoc
class _$SupplierPaymentCopyWithImpl<$Res>
    implements $SupplierPaymentCopyWith<$Res> {
  _$SupplierPaymentCopyWithImpl(this._self, this._then);

  final SupplierPayment _self;
  final $Res Function(SupplierPayment) _then;

/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? head = null,Object? applications = null,}) {
  return _then(SupplierPayment(
head: null == head ? _self.head : head // ignore: cast_nullable_to_non_nullable
as SupplierPaymentSummary,applications: null == applications ? _self.applications : applications // ignore: cast_nullable_to_non_nullable
as List<SupplierPaymentApplication>,
  ));
}
/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SupplierPaymentSummaryCopyWith<$Res> get head {
  
  return $SupplierPaymentSummaryCopyWith<$Res>(_self.head, (value) {
    return _then(_self.copyWith(head: value));
  });
}
}


/// Adds pattern-matching-related methods to [SupplierPayment].
extension SupplierPaymentPatterns on SupplierPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierPayment value)  $default,){
final _that = this;
switch (_that) {
case _SupplierPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierPayment value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SupplierPaymentSummary head,  List<SupplierPaymentApplication> applications)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierPayment() when $default != null:
return $default(_that.head,_that.applications);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SupplierPaymentSummary head,  List<SupplierPaymentApplication> applications)  $default,) {final _that = this;
switch (_that) {
case _SupplierPayment():
return $default(_that.head,_that.applications);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SupplierPaymentSummary head,  List<SupplierPaymentApplication> applications)?  $default,) {final _that = this;
switch (_that) {
case _SupplierPayment() when $default != null:
return $default(_that.head,_that.applications);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierPayment extends SupplierPayment {
  const _SupplierPayment({required this.head, required  List<SupplierPaymentApplication> applications}): _applications = applications,super._();
  

@override final  SupplierPaymentSummary head;
 final  List<SupplierPaymentApplication> _applications;
@override List<SupplierPaymentApplication> get applications {
  if (_applications is EqualUnmodifiableListView) return _applications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_applications);
}


/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierPaymentCopyWith<_SupplierPayment> get copyWith => __$SupplierPaymentCopyWithImpl<_SupplierPayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierPayment&&(identical(other.head, head) || other.head == head)&&const DeepCollectionEquality().equals(other.applications, _applications));
}


@override
int get hashCode {
    return Object.hash(runtimeType,head,const DeepCollectionEquality().hash(_applications));
}

@override
String toString() {
    return 'SupplierPayment(head: $head, applications: $applications)';
}


}

/// @nodoc
abstract mixin class _$SupplierPaymentCopyWith<$Res> implements $SupplierPaymentCopyWith<$Res> {
  factory _$SupplierPaymentCopyWith(_SupplierPayment value, $Res Function(_SupplierPayment) _then) = __$SupplierPaymentCopyWithImpl;
@override @useResult
$Res call({
 SupplierPaymentSummary head, List<SupplierPaymentApplication> applications
});


@override $SupplierPaymentSummaryCopyWith<$Res> get head;

}
/// @nodoc
class __$SupplierPaymentCopyWithImpl<$Res>
    implements _$SupplierPaymentCopyWith<$Res> {
  __$SupplierPaymentCopyWithImpl(this._self, this._then);

  final _SupplierPayment _self;
  final $Res Function(_SupplierPayment) _then;

/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? head = null,Object? applications = null,}) {
  return _then(_SupplierPayment(
head: null == head ? _self.head : head // ignore: cast_nullable_to_non_nullable
as SupplierPaymentSummary,applications: null == applications ? _self._applications : applications // ignore: cast_nullable_to_non_nullable
as List<SupplierPaymentApplication>,
  ));
}

/// Create a copy of SupplierPayment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SupplierPaymentSummaryCopyWith<$Res> get head {
  
  return $SupplierPaymentSummaryCopyWith<$Res>(_self.head, (value) {
    return _then(_self.copyWith(head: value));
  });
}
}

/// @nodoc
mixin _$SupplierPaymentApplication {

 int get id; int get orderId; Decimal get amount; DateTime get date; bool get reversed;
/// Create a copy of SupplierPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierPaymentApplicationCopyWith<SupplierPaymentApplication> get copyWith => _$SupplierPaymentApplicationCopyWithImpl<SupplierPaymentApplication>(this as SupplierPaymentApplication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierPaymentApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierPaymentApplication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.reversed, _this.reversed) || other.reversed == _this.reversed));
}


@override
int get hashCode {
  final _this = this as SupplierPaymentApplication;
  return Object.hash(runtimeType,_this.id,_this.orderId,_this.amount,_this.date,_this.reversed);
}

@override
String toString() {
  final _this = this as SupplierPaymentApplication;
  return 'SupplierPaymentApplication(id: ${_this.id}, orderId: ${_this.orderId}, amount: ${_this.amount}, date: ${_this.date}, reversed: ${_this.reversed})';
}


}

/// @nodoc
abstract mixin class $SupplierPaymentApplicationCopyWith<$Res>  {
  factory $SupplierPaymentApplicationCopyWith(SupplierPaymentApplication value, $Res Function(SupplierPaymentApplication) _then) = _$SupplierPaymentApplicationCopyWithImpl;
@useResult
$Res call({
 int id, int orderId, Decimal amount, DateTime date, bool reversed
});




}
/// @nodoc
class _$SupplierPaymentApplicationCopyWithImpl<$Res>
    implements $SupplierPaymentApplicationCopyWith<$Res> {
  _$SupplierPaymentApplicationCopyWithImpl(this._self, this._then);

  final SupplierPaymentApplication _self;
  final $Res Function(SupplierPaymentApplication) _then;

/// Create a copy of SupplierPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? date = null,Object? reversed = null,}) {
  return _then(SupplierPaymentApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reversed: null == reversed ? _self.reversed : reversed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierPaymentApplication].
extension SupplierPaymentApplicationPatterns on SupplierPaymentApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierPaymentApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierPaymentApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierPaymentApplication value)  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierPaymentApplication value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int orderId,  Decimal amount,  DateTime date,  bool reversed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierPaymentApplication() when $default != null:
return $default(_that.id,_that.orderId,_that.amount,_that.date,_that.reversed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int orderId,  Decimal amount,  DateTime date,  bool reversed)  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentApplication():
return $default(_that.id,_that.orderId,_that.amount,_that.date,_that.reversed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int orderId,  Decimal amount,  DateTime date,  bool reversed)?  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentApplication() when $default != null:
return $default(_that.id,_that.orderId,_that.amount,_that.date,_that.reversed);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierPaymentApplication implements SupplierPaymentApplication {
  const _SupplierPaymentApplication({required this.id, required this.orderId, required this.amount, required this.date, required this.reversed});
  

@override final  int id;
@override final  int orderId;
@override final  Decimal amount;
@override final  DateTime date;
@override final  bool reversed;

/// Create a copy of SupplierPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierPaymentApplicationCopyWith<_SupplierPaymentApplication> get copyWith => __$SupplierPaymentApplicationCopyWithImpl<_SupplierPaymentApplication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierPaymentApplication&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.reversed, reversed) || other.reversed == reversed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,orderId,amount,date,reversed);
}

@override
String toString() {
    return 'SupplierPaymentApplication(id: $id, orderId: $orderId, amount: $amount, date: $date, reversed: $reversed)';
}


}

/// @nodoc
abstract mixin class _$SupplierPaymentApplicationCopyWith<$Res> implements $SupplierPaymentApplicationCopyWith<$Res> {
  factory _$SupplierPaymentApplicationCopyWith(_SupplierPaymentApplication value, $Res Function(_SupplierPaymentApplication) _then) = __$SupplierPaymentApplicationCopyWithImpl;
@override @useResult
$Res call({
 int id, int orderId, Decimal amount, DateTime date, bool reversed
});




}
/// @nodoc
class __$SupplierPaymentApplicationCopyWithImpl<$Res>
    implements _$SupplierPaymentApplicationCopyWith<$Res> {
  __$SupplierPaymentApplicationCopyWithImpl(this._self, this._then);

  final _SupplierPaymentApplication _self;
  final $Res Function(_SupplierPaymentApplication) _then;

/// Create a copy of SupplierPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? date = null,Object? reversed = null,}) {
  return _then(_SupplierPaymentApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reversed: null == reversed ? _self.reversed : reversed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$OrderPaymentApplication {

 int get id; int get paymentId;/// Null on a legacy payment.
 int? get paymentSerial; Decimal get amount; DateTime get date; bool get reversed;
/// Create a copy of OrderPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPaymentApplicationCopyWith<OrderPaymentApplication> get copyWith => _$OrderPaymentApplicationCopyWithImpl<OrderPaymentApplication>(this as OrderPaymentApplication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderPaymentApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPaymentApplication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.paymentId, _this.paymentId) || other.paymentId == _this.paymentId)&&(identical(other.paymentSerial, _this.paymentSerial) || other.paymentSerial == _this.paymentSerial)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.reversed, _this.reversed) || other.reversed == _this.reversed));
}


@override
int get hashCode {
  final _this = this as OrderPaymentApplication;
  return Object.hash(runtimeType,_this.id,_this.paymentId,_this.paymentSerial,_this.amount,_this.date,_this.reversed);
}

@override
String toString() {
  final _this = this as OrderPaymentApplication;
  return 'OrderPaymentApplication(id: ${_this.id}, paymentId: ${_this.paymentId}, paymentSerial: ${_this.paymentSerial}, amount: ${_this.amount}, date: ${_this.date}, reversed: ${_this.reversed})';
}


}

/// @nodoc
abstract mixin class $OrderPaymentApplicationCopyWith<$Res>  {
  factory $OrderPaymentApplicationCopyWith(OrderPaymentApplication value, $Res Function(OrderPaymentApplication) _then) = _$OrderPaymentApplicationCopyWithImpl;
@useResult
$Res call({
 int id, int paymentId, int? paymentSerial, Decimal amount, DateTime date, bool reversed
});




}
/// @nodoc
class _$OrderPaymentApplicationCopyWithImpl<$Res>
    implements $OrderPaymentApplicationCopyWith<$Res> {
  _$OrderPaymentApplicationCopyWithImpl(this._self, this._then);

  final OrderPaymentApplication _self;
  final $Res Function(OrderPaymentApplication) _then;

/// Create a copy of OrderPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? paymentId = null,Object? paymentSerial = freezed,Object? amount = null,Object? date = null,Object? reversed = null,}) {
  return _then(OrderPaymentApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,paymentSerial: freezed == paymentSerial ? _self.paymentSerial : paymentSerial // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reversed: null == reversed ? _self.reversed : reversed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderPaymentApplication].
extension OrderPaymentApplicationPatterns on OrderPaymentApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderPaymentApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderPaymentApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderPaymentApplication value)  $default,){
final _that = this;
switch (_that) {
case _OrderPaymentApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderPaymentApplication value)?  $default,){
final _that = this;
switch (_that) {
case _OrderPaymentApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int paymentId,  int? paymentSerial,  Decimal amount,  DateTime date,  bool reversed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderPaymentApplication() when $default != null:
return $default(_that.id,_that.paymentId,_that.paymentSerial,_that.amount,_that.date,_that.reversed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int paymentId,  int? paymentSerial,  Decimal amount,  DateTime date,  bool reversed)  $default,) {final _that = this;
switch (_that) {
case _OrderPaymentApplication():
return $default(_that.id,_that.paymentId,_that.paymentSerial,_that.amount,_that.date,_that.reversed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int paymentId,  int? paymentSerial,  Decimal amount,  DateTime date,  bool reversed)?  $default,) {final _that = this;
switch (_that) {
case _OrderPaymentApplication() when $default != null:
return $default(_that.id,_that.paymentId,_that.paymentSerial,_that.amount,_that.date,_that.reversed);case _:
  return null;

}
}

}

/// @nodoc


class _OrderPaymentApplication implements OrderPaymentApplication {
  const _OrderPaymentApplication({required this.id, required this.paymentId, this.paymentSerial, required this.amount, required this.date, required this.reversed});
  

@override final  int id;
@override final  int paymentId;
/// Null on a legacy payment.
@override final  int? paymentSerial;
@override final  Decimal amount;
@override final  DateTime date;
@override final  bool reversed;

/// Create a copy of OrderPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPaymentApplicationCopyWith<_OrderPaymentApplication> get copyWith => __$OrderPaymentApplicationCopyWithImpl<_OrderPaymentApplication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPaymentApplication&&(identical(other.id, id) || other.id == id)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.paymentSerial, paymentSerial) || other.paymentSerial == paymentSerial)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.reversed, reversed) || other.reversed == reversed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,paymentId,paymentSerial,amount,date,reversed);
}

@override
String toString() {
    return 'OrderPaymentApplication(id: $id, paymentId: $paymentId, paymentSerial: $paymentSerial, amount: $amount, date: $date, reversed: $reversed)';
}


}

/// @nodoc
abstract mixin class _$OrderPaymentApplicationCopyWith<$Res> implements $OrderPaymentApplicationCopyWith<$Res> {
  factory _$OrderPaymentApplicationCopyWith(_OrderPaymentApplication value, $Res Function(_OrderPaymentApplication) _then) = __$OrderPaymentApplicationCopyWithImpl;
@override @useResult
$Res call({
 int id, int paymentId, int? paymentSerial, Decimal amount, DateTime date, bool reversed
});




}
/// @nodoc
class __$OrderPaymentApplicationCopyWithImpl<$Res>
    implements _$OrderPaymentApplicationCopyWith<$Res> {
  __$OrderPaymentApplicationCopyWithImpl(this._self, this._then);

  final _OrderPaymentApplication _self;
  final $Res Function(_OrderPaymentApplication) _then;

/// Create a copy of OrderPaymentApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? paymentId = null,Object? paymentSerial = freezed,Object? amount = null,Object? date = null,Object? reversed = null,}) {
  return _then(_OrderPaymentApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,paymentSerial: freezed == paymentSerial ? _self.paymentSerial : paymentSerial // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reversed: null == reversed ? _self.reversed : reversed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PurchaseOrderPayments {

 int get orderId; int? get supplierId;/// False: the order was confirmed before the cutoff, or there is no
/// cutoff. It then carries no balance.
 bool get counts;/// With tax.
 Decimal get total; Decimal get applied;/// Null exactly when [counts] is false.
 Decimal? get balance; List<OrderPaymentApplication> get applications;
/// Create a copy of PurchaseOrderPayments
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderPaymentsCopyWith<PurchaseOrderPayments> get copyWith => _$PurchaseOrderPaymentsCopyWithImpl<PurchaseOrderPayments>(this as PurchaseOrderPayments, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderPayments;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderPayments&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.counts, _this.counts) || other.counts == _this.counts)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&const DeepCollectionEquality().equals(other.applications, _this.applications));
}


@override
int get hashCode {
  final _this = this as PurchaseOrderPayments;
  return Object.hash(runtimeType,_this.orderId,_this.supplierId,_this.counts,_this.total,_this.applied,_this.balance,const DeepCollectionEquality().hash(_this.applications));
}

@override
String toString() {
  final _this = this as PurchaseOrderPayments;
  return 'PurchaseOrderPayments(orderId: ${_this.orderId}, supplierId: ${_this.supplierId}, counts: ${_this.counts}, total: ${_this.total}, applied: ${_this.applied}, balance: ${_this.balance}, applications: ${_this.applications})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderPaymentsCopyWith<$Res>  {
  factory $PurchaseOrderPaymentsCopyWith(PurchaseOrderPayments value, $Res Function(PurchaseOrderPayments) _then) = _$PurchaseOrderPaymentsCopyWithImpl;
@useResult
$Res call({
 int orderId, int? supplierId, bool counts, Decimal total, Decimal applied, Decimal? balance, List<OrderPaymentApplication> applications
});




}
/// @nodoc
class _$PurchaseOrderPaymentsCopyWithImpl<$Res>
    implements $PurchaseOrderPaymentsCopyWith<$Res> {
  _$PurchaseOrderPaymentsCopyWithImpl(this._self, this._then);

  final PurchaseOrderPayments _self;
  final $Res Function(PurchaseOrderPayments) _then;

/// Create a copy of PurchaseOrderPayments
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? supplierId = freezed,Object? counts = null,Object? total = null,Object? applied = null,Object? balance = freezed,Object? applications = null,}) {
  return _then(PurchaseOrderPayments(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: freezed == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal?,applications: null == applications ? _self.applications : applications // ignore: cast_nullable_to_non_nullable
as List<OrderPaymentApplication>,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderPayments].
extension PurchaseOrderPaymentsPatterns on PurchaseOrderPayments {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderPayments value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderPayments() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderPayments value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderPayments():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderPayments value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderPayments() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orderId,  int? supplierId,  bool counts,  Decimal total,  Decimal applied,  Decimal? balance,  List<OrderPaymentApplication> applications)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderPayments() when $default != null:
return $default(_that.orderId,_that.supplierId,_that.counts,_that.total,_that.applied,_that.balance,_that.applications);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orderId,  int? supplierId,  bool counts,  Decimal total,  Decimal applied,  Decimal? balance,  List<OrderPaymentApplication> applications)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderPayments():
return $default(_that.orderId,_that.supplierId,_that.counts,_that.total,_that.applied,_that.balance,_that.applications);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orderId,  int? supplierId,  bool counts,  Decimal total,  Decimal applied,  Decimal? balance,  List<OrderPaymentApplication> applications)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderPayments() when $default != null:
return $default(_that.orderId,_that.supplierId,_that.counts,_that.total,_that.applied,_that.balance,_that.applications);case _:
  return null;

}
}

}

/// @nodoc


class _PurchaseOrderPayments implements PurchaseOrderPayments {
  const _PurchaseOrderPayments({required this.orderId, this.supplierId, required this.counts, required this.total, required this.applied, this.balance, required  List<OrderPaymentApplication> applications}): _applications = applications;
  

@override final  int orderId;
@override final  int? supplierId;
/// False: the order was confirmed before the cutoff, or there is no
/// cutoff. It then carries no balance.
@override final  bool counts;
/// With tax.
@override final  Decimal total;
@override final  Decimal applied;
/// Null exactly when [counts] is false.
@override final  Decimal? balance;
 final  List<OrderPaymentApplication> _applications;
@override List<OrderPaymentApplication> get applications {
  if (_applications is EqualUnmodifiableListView) return _applications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_applications);
}


/// Create a copy of PurchaseOrderPayments
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderPaymentsCopyWith<_PurchaseOrderPayments> get copyWith => __$PurchaseOrderPaymentsCopyWithImpl<_PurchaseOrderPayments>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderPayments&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.counts, counts) || other.counts == counts)&&(identical(other.total, total) || other.total == total)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.balance, balance) || other.balance == balance)&&const DeepCollectionEquality().equals(other.applications, _applications));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderId,supplierId,counts,total,applied,balance,const DeepCollectionEquality().hash(_applications));
}

@override
String toString() {
    return 'PurchaseOrderPayments(orderId: $orderId, supplierId: $supplierId, counts: $counts, total: $total, applied: $applied, balance: $balance, applications: $applications)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderPaymentsCopyWith<$Res> implements $PurchaseOrderPaymentsCopyWith<$Res> {
  factory _$PurchaseOrderPaymentsCopyWith(_PurchaseOrderPayments value, $Res Function(_PurchaseOrderPayments) _then) = __$PurchaseOrderPaymentsCopyWithImpl;
@override @useResult
$Res call({
 int orderId, int? supplierId, bool counts, Decimal total, Decimal applied, Decimal? balance, List<OrderPaymentApplication> applications
});




}
/// @nodoc
class __$PurchaseOrderPaymentsCopyWithImpl<$Res>
    implements _$PurchaseOrderPaymentsCopyWith<$Res> {
  __$PurchaseOrderPaymentsCopyWithImpl(this._self, this._then);

  final _PurchaseOrderPayments _self;
  final $Res Function(_PurchaseOrderPayments) _then;

/// Create a copy of PurchaseOrderPayments
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? supplierId = freezed,Object? counts = null,Object? total = null,Object? applied = null,Object? balance = freezed,Object? applications = null,}) {
  return _then(_PurchaseOrderPayments(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: freezed == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal?,applications: null == applications ? _self._applications : applications // ignore: cast_nullable_to_non_nullable
as List<OrderPaymentApplication>,
  ));
}


}

/// @nodoc
mixin _$SupplierBalanceOrder {

 int get orderId; DateTime get confirmed; Decimal get total; Decimal get applied; Decimal get balance;
/// Create a copy of SupplierBalanceOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierBalanceOrderCopyWith<SupplierBalanceOrder> get copyWith => _$SupplierBalanceOrderCopyWithImpl<SupplierBalanceOrder>(this as SupplierBalanceOrder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierBalanceOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierBalanceOrder&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.confirmed, _this.confirmed) || other.confirmed == _this.confirmed)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.balance, _this.balance) || other.balance == _this.balance));
}


@override
int get hashCode {
  final _this = this as SupplierBalanceOrder;
  return Object.hash(runtimeType,_this.orderId,_this.confirmed,_this.total,_this.applied,_this.balance);
}

@override
String toString() {
  final _this = this as SupplierBalanceOrder;
  return 'SupplierBalanceOrder(orderId: ${_this.orderId}, confirmed: ${_this.confirmed}, total: ${_this.total}, applied: ${_this.applied}, balance: ${_this.balance})';
}


}

/// @nodoc
abstract mixin class $SupplierBalanceOrderCopyWith<$Res>  {
  factory $SupplierBalanceOrderCopyWith(SupplierBalanceOrder value, $Res Function(SupplierBalanceOrder) _then) = _$SupplierBalanceOrderCopyWithImpl;
@useResult
$Res call({
 int orderId, DateTime confirmed, Decimal total, Decimal applied, Decimal balance
});




}
/// @nodoc
class _$SupplierBalanceOrderCopyWithImpl<$Res>
    implements $SupplierBalanceOrderCopyWith<$Res> {
  _$SupplierBalanceOrderCopyWithImpl(this._self, this._then);

  final SupplierBalanceOrder _self;
  final $Res Function(SupplierBalanceOrder) _then;

/// Create a copy of SupplierBalanceOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? confirmed = null,Object? total = null,Object? applied = null,Object? balance = null,}) {
  return _then(SupplierBalanceOrder(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierBalanceOrder].
extension SupplierBalanceOrderPatterns on SupplierBalanceOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierBalanceOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierBalanceOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierBalanceOrder value)  $default,){
final _that = this;
switch (_that) {
case _SupplierBalanceOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierBalanceOrder value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierBalanceOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orderId,  DateTime confirmed,  Decimal total,  Decimal applied,  Decimal balance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierBalanceOrder() when $default != null:
return $default(_that.orderId,_that.confirmed,_that.total,_that.applied,_that.balance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orderId,  DateTime confirmed,  Decimal total,  Decimal applied,  Decimal balance)  $default,) {final _that = this;
switch (_that) {
case _SupplierBalanceOrder():
return $default(_that.orderId,_that.confirmed,_that.total,_that.applied,_that.balance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orderId,  DateTime confirmed,  Decimal total,  Decimal applied,  Decimal balance)?  $default,) {final _that = this;
switch (_that) {
case _SupplierBalanceOrder() when $default != null:
return $default(_that.orderId,_that.confirmed,_that.total,_that.applied,_that.balance);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierBalanceOrder implements SupplierBalanceOrder {
  const _SupplierBalanceOrder({required this.orderId, required this.confirmed, required this.total, required this.applied, required this.balance});
  

@override final  int orderId;
@override final  DateTime confirmed;
@override final  Decimal total;
@override final  Decimal applied;
@override final  Decimal balance;

/// Create a copy of SupplierBalanceOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierBalanceOrderCopyWith<_SupplierBalanceOrder> get copyWith => __$SupplierBalanceOrderCopyWithImpl<_SupplierBalanceOrder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierBalanceOrder&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&(identical(other.total, total) || other.total == total)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.balance, balance) || other.balance == balance));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderId,confirmed,total,applied,balance);
}

@override
String toString() {
    return 'SupplierBalanceOrder(orderId: $orderId, confirmed: $confirmed, total: $total, applied: $applied, balance: $balance)';
}


}

/// @nodoc
abstract mixin class _$SupplierBalanceOrderCopyWith<$Res> implements $SupplierBalanceOrderCopyWith<$Res> {
  factory _$SupplierBalanceOrderCopyWith(_SupplierBalanceOrder value, $Res Function(_SupplierBalanceOrder) _then) = __$SupplierBalanceOrderCopyWithImpl;
@override @useResult
$Res call({
 int orderId, DateTime confirmed, Decimal total, Decimal applied, Decimal balance
});




}
/// @nodoc
class __$SupplierBalanceOrderCopyWithImpl<$Res>
    implements _$SupplierBalanceOrderCopyWith<$Res> {
  __$SupplierBalanceOrderCopyWithImpl(this._self, this._then);

  final _SupplierBalanceOrder _self;
  final $Res Function(_SupplierBalanceOrder) _then;

/// Create a copy of SupplierBalanceOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? confirmed = null,Object? total = null,Object? applied = null,Object? balance = null,}) {
  return _then(_SupplierBalanceOrder(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}


}

/// @nodoc
mixin _$BalancePayment {

 int get paymentId; int get facilityId; int get serial; DateTime get date; Decimal get amount; Decimal get credit;
/// Create a copy of BalancePayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BalancePaymentCopyWith<BalancePayment> get copyWith => _$BalancePaymentCopyWithImpl<BalancePayment>(this as BalancePayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BalancePayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BalancePayment&&(identical(other.paymentId, _this.paymentId) || other.paymentId == _this.paymentId)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.credit, _this.credit) || other.credit == _this.credit));
}


@override
int get hashCode {
  final _this = this as BalancePayment;
  return Object.hash(runtimeType,_this.paymentId,_this.facilityId,_this.serial,_this.date,_this.amount,_this.credit);
}

@override
String toString() {
  final _this = this as BalancePayment;
  return 'BalancePayment(paymentId: ${_this.paymentId}, facilityId: ${_this.facilityId}, serial: ${_this.serial}, date: ${_this.date}, amount: ${_this.amount}, credit: ${_this.credit})';
}


}

/// @nodoc
abstract mixin class $BalancePaymentCopyWith<$Res>  {
  factory $BalancePaymentCopyWith(BalancePayment value, $Res Function(BalancePayment) _then) = _$BalancePaymentCopyWithImpl;
@useResult
$Res call({
 int paymentId, int facilityId, int serial, DateTime date, Decimal amount, Decimal credit
});




}
/// @nodoc
class _$BalancePaymentCopyWithImpl<$Res>
    implements $BalancePaymentCopyWith<$Res> {
  _$BalancePaymentCopyWithImpl(this._self, this._then);

  final BalancePayment _self;
  final $Res Function(BalancePayment) _then;

/// Create a copy of BalancePayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paymentId = null,Object? facilityId = null,Object? serial = null,Object? date = null,Object? amount = null,Object? credit = null,}) {
  return _then(BalancePayment(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}

}


/// Adds pattern-matching-related methods to [BalancePayment].
extension BalancePaymentPatterns on BalancePayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BalancePayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BalancePayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BalancePayment value)  $default,){
final _that = this;
switch (_that) {
case _BalancePayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BalancePayment value)?  $default,){
final _that = this;
switch (_that) {
case _BalancePayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int paymentId,  int facilityId,  int serial,  DateTime date,  Decimal amount,  Decimal credit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BalancePayment() when $default != null:
return $default(_that.paymentId,_that.facilityId,_that.serial,_that.date,_that.amount,_that.credit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int paymentId,  int facilityId,  int serial,  DateTime date,  Decimal amount,  Decimal credit)  $default,) {final _that = this;
switch (_that) {
case _BalancePayment():
return $default(_that.paymentId,_that.facilityId,_that.serial,_that.date,_that.amount,_that.credit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int paymentId,  int facilityId,  int serial,  DateTime date,  Decimal amount,  Decimal credit)?  $default,) {final _that = this;
switch (_that) {
case _BalancePayment() when $default != null:
return $default(_that.paymentId,_that.facilityId,_that.serial,_that.date,_that.amount,_that.credit);case _:
  return null;

}
}

}

/// @nodoc


class _BalancePayment implements BalancePayment {
  const _BalancePayment({required this.paymentId, required this.facilityId, required this.serial, required this.date, required this.amount, required this.credit});
  

@override final  int paymentId;
@override final  int facilityId;
@override final  int serial;
@override final  DateTime date;
@override final  Decimal amount;
@override final  Decimal credit;

/// Create a copy of BalancePayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BalancePaymentCopyWith<_BalancePayment> get copyWith => __$BalancePaymentCopyWithImpl<_BalancePayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BalancePayment&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.date, date) || other.date == date)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.credit, credit) || other.credit == credit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,paymentId,facilityId,serial,date,amount,credit);
}

@override
String toString() {
    return 'BalancePayment(paymentId: $paymentId, facilityId: $facilityId, serial: $serial, date: $date, amount: $amount, credit: $credit)';
}


}

/// @nodoc
abstract mixin class _$BalancePaymentCopyWith<$Res> implements $BalancePaymentCopyWith<$Res> {
  factory _$BalancePaymentCopyWith(_BalancePayment value, $Res Function(_BalancePayment) _then) = __$BalancePaymentCopyWithImpl;
@override @useResult
$Res call({
 int paymentId, int facilityId, int serial, DateTime date, Decimal amount, Decimal credit
});




}
/// @nodoc
class __$BalancePaymentCopyWithImpl<$Res>
    implements _$BalancePaymentCopyWith<$Res> {
  __$BalancePaymentCopyWithImpl(this._self, this._then);

  final _BalancePayment _self;
  final $Res Function(_BalancePayment) _then;

/// Create a copy of BalancePayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paymentId = null,Object? facilityId = null,Object? serial = null,Object? date = null,Object? amount = null,Object? credit = null,}) {
  return _then(_BalancePayment(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}


}

/// @nodoc
mixin _$SupplierBalance {

 int get supplierId; String get supplierName;/// Null: no order accepts payments yet, so every payment stays as credit.
 DateTime? get cutoff; Decimal get owed; Decimal get credit; Decimal get net;/// More than 0.01 left, oldest first. The client doesn't filter them.
 List<SupplierBalanceOrder> get orders;/// Credit above 0, oldest first.
 List<BalancePayment> get payments;
/// Create a copy of SupplierBalance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierBalanceCopyWith<SupplierBalance> get copyWith => _$SupplierBalanceCopyWithImpl<SupplierBalance>(this as SupplierBalance, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierBalance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierBalance&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.supplierName, _this.supplierName) || other.supplierName == _this.supplierName)&&(identical(other.cutoff, _this.cutoff) || other.cutoff == _this.cutoff)&&(identical(other.owed, _this.owed) || other.owed == _this.owed)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&(identical(other.net, _this.net) || other.net == _this.net)&&const DeepCollectionEquality().equals(other.orders, _this.orders)&&const DeepCollectionEquality().equals(other.payments, _this.payments));
}


@override
int get hashCode {
  final _this = this as SupplierBalance;
  return Object.hash(runtimeType,_this.supplierId,_this.supplierName,_this.cutoff,_this.owed,_this.credit,_this.net,const DeepCollectionEquality().hash(_this.orders),const DeepCollectionEquality().hash(_this.payments));
}

@override
String toString() {
  final _this = this as SupplierBalance;
  return 'SupplierBalance(supplierId: ${_this.supplierId}, supplierName: ${_this.supplierName}, cutoff: ${_this.cutoff}, owed: ${_this.owed}, credit: ${_this.credit}, net: ${_this.net}, orders: ${_this.orders}, payments: ${_this.payments})';
}


}

/// @nodoc
abstract mixin class $SupplierBalanceCopyWith<$Res>  {
  factory $SupplierBalanceCopyWith(SupplierBalance value, $Res Function(SupplierBalance) _then) = _$SupplierBalanceCopyWithImpl;
@useResult
$Res call({
 int supplierId, String supplierName, DateTime? cutoff, Decimal owed, Decimal credit, Decimal net, List<SupplierBalanceOrder> orders, List<BalancePayment> payments
});




}
/// @nodoc
class _$SupplierBalanceCopyWithImpl<$Res>
    implements $SupplierBalanceCopyWith<$Res> {
  _$SupplierBalanceCopyWithImpl(this._self, this._then);

  final SupplierBalance _self;
  final $Res Function(SupplierBalance) _then;

/// Create a copy of SupplierBalance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supplierId = null,Object? supplierName = null,Object? cutoff = freezed,Object? owed = null,Object? credit = null,Object? net = null,Object? orders = null,Object? payments = null,}) {
  return _then(SupplierBalance(
supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,cutoff: freezed == cutoff ? _self.cutoff : cutoff // ignore: cast_nullable_to_non_nullable
as DateTime?,owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Decimal,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<SupplierBalanceOrder>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<BalancePayment>,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierBalance].
extension SupplierBalancePatterns on SupplierBalance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierBalance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierBalance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierBalance value)  $default,){
final _that = this;
switch (_that) {
case _SupplierBalance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierBalance value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierBalance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int supplierId,  String supplierName,  DateTime? cutoff,  Decimal owed,  Decimal credit,  Decimal net,  List<SupplierBalanceOrder> orders,  List<BalancePayment> payments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierBalance() when $default != null:
return $default(_that.supplierId,_that.supplierName,_that.cutoff,_that.owed,_that.credit,_that.net,_that.orders,_that.payments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int supplierId,  String supplierName,  DateTime? cutoff,  Decimal owed,  Decimal credit,  Decimal net,  List<SupplierBalanceOrder> orders,  List<BalancePayment> payments)  $default,) {final _that = this;
switch (_that) {
case _SupplierBalance():
return $default(_that.supplierId,_that.supplierName,_that.cutoff,_that.owed,_that.credit,_that.net,_that.orders,_that.payments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int supplierId,  String supplierName,  DateTime? cutoff,  Decimal owed,  Decimal credit,  Decimal net,  List<SupplierBalanceOrder> orders,  List<BalancePayment> payments)?  $default,) {final _that = this;
switch (_that) {
case _SupplierBalance() when $default != null:
return $default(_that.supplierId,_that.supplierName,_that.cutoff,_that.owed,_that.credit,_that.net,_that.orders,_that.payments);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierBalance implements SupplierBalance {
  const _SupplierBalance({required this.supplierId, required this.supplierName, this.cutoff, required this.owed, required this.credit, required this.net, required  List<SupplierBalanceOrder> orders, required  List<BalancePayment> payments}): _orders = orders,_payments = payments;
  

@override final  int supplierId;
@override final  String supplierName;
/// Null: no order accepts payments yet, so every payment stays as credit.
@override final  DateTime? cutoff;
@override final  Decimal owed;
@override final  Decimal credit;
@override final  Decimal net;
/// More than 0.01 left, oldest first. The client doesn't filter them.
 final  List<SupplierBalanceOrder> _orders;
/// More than 0.01 left, oldest first. The client doesn't filter them.
@override List<SupplierBalanceOrder> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

/// Credit above 0, oldest first.
 final  List<BalancePayment> _payments;
/// Credit above 0, oldest first.
@override List<BalancePayment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of SupplierBalance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierBalanceCopyWith<_SupplierBalance> get copyWith => __$SupplierBalanceCopyWithImpl<_SupplierBalance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierBalance&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.cutoff, cutoff) || other.cutoff == cutoff)&&(identical(other.owed, owed) || other.owed == owed)&&(identical(other.credit, credit) || other.credit == credit)&&(identical(other.net, net) || other.net == net)&&const DeepCollectionEquality().equals(other.orders, _orders)&&const DeepCollectionEquality().equals(other.payments, _payments));
}


@override
int get hashCode {
    return Object.hash(runtimeType,supplierId,supplierName,cutoff,owed,credit,net,const DeepCollectionEquality().hash(_orders),const DeepCollectionEquality().hash(_payments));
}

@override
String toString() {
    return 'SupplierBalance(supplierId: $supplierId, supplierName: $supplierName, cutoff: $cutoff, owed: $owed, credit: $credit, net: $net, orders: $orders, payments: $payments)';
}


}

/// @nodoc
abstract mixin class _$SupplierBalanceCopyWith<$Res> implements $SupplierBalanceCopyWith<$Res> {
  factory _$SupplierBalanceCopyWith(_SupplierBalance value, $Res Function(_SupplierBalance) _then) = __$SupplierBalanceCopyWithImpl;
@override @useResult
$Res call({
 int supplierId, String supplierName, DateTime? cutoff, Decimal owed, Decimal credit, Decimal net, List<SupplierBalanceOrder> orders, List<BalancePayment> payments
});




}
/// @nodoc
class __$SupplierBalanceCopyWithImpl<$Res>
    implements _$SupplierBalanceCopyWith<$Res> {
  __$SupplierBalanceCopyWithImpl(this._self, this._then);

  final _SupplierBalance _self;
  final $Res Function(_SupplierBalance) _then;

/// Create a copy of SupplierBalance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supplierId = null,Object? supplierName = null,Object? cutoff = freezed,Object? owed = null,Object? credit = null,Object? net = null,Object? orders = null,Object? payments = null,}) {
  return _then(_SupplierBalance(
supplierId: null == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,cutoff: freezed == cutoff ? _self.cutoff : cutoff // ignore: cast_nullable_to_non_nullable
as DateTime?,owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Decimal,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<SupplierBalanceOrder>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<BalancePayment>,
  ));
}


}

// dart format on
