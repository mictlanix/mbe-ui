// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'party_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgingBuckets {

 Decimal get current; Decimal get days1to30; Decimal get days31to60; Decimal get days61to90; Decimal get over90;
/// Create a copy of AgingBuckets
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgingBucketsCopyWith<AgingBuckets> get copyWith => _$AgingBucketsCopyWithImpl<AgingBuckets>(this as AgingBuckets, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AgingBuckets;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgingBuckets&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.days1to30, _this.days1to30) || other.days1to30 == _this.days1to30)&&(identical(other.days31to60, _this.days31to60) || other.days31to60 == _this.days31to60)&&(identical(other.days61to90, _this.days61to90) || other.days61to90 == _this.days61to90)&&(identical(other.over90, _this.over90) || other.over90 == _this.over90));
}


@override
int get hashCode {
  final _this = this as AgingBuckets;
  return Object.hash(runtimeType,_this.current,_this.days1to30,_this.days31to60,_this.days61to90,_this.over90);
}

@override
String toString() {
  final _this = this as AgingBuckets;
  return 'AgingBuckets(current: ${_this.current}, days1to30: ${_this.days1to30}, days31to60: ${_this.days31to60}, days61to90: ${_this.days61to90}, over90: ${_this.over90})';
}


}

/// @nodoc
abstract mixin class $AgingBucketsCopyWith<$Res>  {
  factory $AgingBucketsCopyWith(AgingBuckets value, $Res Function(AgingBuckets) _then) = _$AgingBucketsCopyWithImpl;
@useResult
$Res call({
 Decimal current, Decimal days1to30, Decimal days31to60, Decimal days61to90, Decimal over90
});




}
/// @nodoc
class _$AgingBucketsCopyWithImpl<$Res>
    implements $AgingBucketsCopyWith<$Res> {
  _$AgingBucketsCopyWithImpl(this._self, this._then);

  final AgingBuckets _self;
  final $Res Function(AgingBuckets) _then;

/// Create a copy of AgingBuckets
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? days1to30 = null,Object? days31to60 = null,Object? days61to90 = null,Object? over90 = null,}) {
  return _then(AgingBuckets(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as Decimal,days1to30: null == days1to30 ? _self.days1to30 : days1to30 // ignore: cast_nullable_to_non_nullable
as Decimal,days31to60: null == days31to60 ? _self.days31to60 : days31to60 // ignore: cast_nullable_to_non_nullable
as Decimal,days61to90: null == days61to90 ? _self.days61to90 : days61to90 // ignore: cast_nullable_to_non_nullable
as Decimal,over90: null == over90 ? _self.over90 : over90 // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}

}


/// Adds pattern-matching-related methods to [AgingBuckets].
extension AgingBucketsPatterns on AgingBuckets {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgingBuckets value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgingBuckets() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgingBuckets value)  $default,){
final _that = this;
switch (_that) {
case _AgingBuckets():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgingBuckets value)?  $default,){
final _that = this;
switch (_that) {
case _AgingBuckets() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Decimal current,  Decimal days1to30,  Decimal days31to60,  Decimal days61to90,  Decimal over90)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgingBuckets() when $default != null:
return $default(_that.current,_that.days1to30,_that.days31to60,_that.days61to90,_that.over90);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Decimal current,  Decimal days1to30,  Decimal days31to60,  Decimal days61to90,  Decimal over90)  $default,) {final _that = this;
switch (_that) {
case _AgingBuckets():
return $default(_that.current,_that.days1to30,_that.days31to60,_that.days61to90,_that.over90);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Decimal current,  Decimal days1to30,  Decimal days31to60,  Decimal days61to90,  Decimal over90)?  $default,) {final _that = this;
switch (_that) {
case _AgingBuckets() when $default != null:
return $default(_that.current,_that.days1to30,_that.days31to60,_that.days61to90,_that.over90);case _:
  return null;

}
}

}

/// @nodoc


class _AgingBuckets implements AgingBuckets {
  const _AgingBuckets({required this.current, required this.days1to30, required this.days31to60, required this.days61to90, required this.over90});
  

@override final  Decimal current;
@override final  Decimal days1to30;
@override final  Decimal days31to60;
@override final  Decimal days61to90;
@override final  Decimal over90;

/// Create a copy of AgingBuckets
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgingBucketsCopyWith<_AgingBuckets> get copyWith => __$AgingBucketsCopyWithImpl<_AgingBuckets>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgingBuckets&&(identical(other.current, current) || other.current == current)&&(identical(other.days1to30, days1to30) || other.days1to30 == days1to30)&&(identical(other.days31to60, days31to60) || other.days31to60 == days31to60)&&(identical(other.days61to90, days61to90) || other.days61to90 == days61to90)&&(identical(other.over90, over90) || other.over90 == over90));
}


@override
int get hashCode {
    return Object.hash(runtimeType,current,days1to30,days31to60,days61to90,over90);
}

@override
String toString() {
    return 'AgingBuckets(current: $current, days1to30: $days1to30, days31to60: $days31to60, days61to90: $days61to90, over90: $over90)';
}


}

/// @nodoc
abstract mixin class _$AgingBucketsCopyWith<$Res> implements $AgingBucketsCopyWith<$Res> {
  factory _$AgingBucketsCopyWith(_AgingBuckets value, $Res Function(_AgingBuckets) _then) = __$AgingBucketsCopyWithImpl;
@override @useResult
$Res call({
 Decimal current, Decimal days1to30, Decimal days31to60, Decimal days61to90, Decimal over90
});




}
/// @nodoc
class __$AgingBucketsCopyWithImpl<$Res>
    implements _$AgingBucketsCopyWith<$Res> {
  __$AgingBucketsCopyWithImpl(this._self, this._then);

  final _AgingBuckets _self;
  final $Res Function(_AgingBuckets) _then;

/// Create a copy of AgingBuckets
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? days1to30 = null,Object? days31to60 = null,Object? days61to90 = null,Object? over90 = null,}) {
  return _then(_AgingBuckets(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as Decimal,days1to30: null == days1to30 ? _self.days1to30 : days1to30 // ignore: cast_nullable_to_non_nullable
as Decimal,days31to60: null == days31to60 ? _self.days31to60 : days31to60 // ignore: cast_nullable_to_non_nullable
as Decimal,days61to90: null == days61to90 ? _self.days61to90 : days61to90 // ignore: cast_nullable_to_non_nullable
as Decimal,over90: null == over90 ? _self.over90 : over90 // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}


}

/// @nodoc
mixin _$PartyAccountSummary {

 int get partyId; String get name;/// `customer.salesperson`. Customers only.
 int? get salesAgentId; String? get salesAgentName; Decimal get owed; Decimal get overdue; AgingBuckets get buckets; DateTime? get oldest;/// The unapplied amount of the customer's payments.
 Decimal get credit;/// Owed less credit. Negative when credit exceeds what is owed.
 Decimal get net;/// Null or 0 means "no limit"; the server sends null for both.
 Decimal? get creditLimit; int? get creditDays;/// What the customer owes across every facility. The base of
/// [utilization].
 Decimal get owedCompany;/// A ratio, `owedCompany / creditLimit` (1.12 is 112 %). Null with no limit.
 Decimal? get utilization; Decimal? get availableCredit;
/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartyAccountSummaryCopyWith<PartyAccountSummary> get copyWith => _$PartyAccountSummaryCopyWithImpl<PartyAccountSummary>(this as PartyAccountSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PartyAccountSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartyAccountSummary&&(identical(other.partyId, _this.partyId) || other.partyId == _this.partyId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.salesAgentId, _this.salesAgentId) || other.salesAgentId == _this.salesAgentId)&&(identical(other.salesAgentName, _this.salesAgentName) || other.salesAgentName == _this.salesAgentName)&&(identical(other.owed, _this.owed) || other.owed == _this.owed)&&(identical(other.overdue, _this.overdue) || other.overdue == _this.overdue)&&(identical(other.buckets, _this.buckets) || other.buckets == _this.buckets)&&(identical(other.oldest, _this.oldest) || other.oldest == _this.oldest)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&(identical(other.net, _this.net) || other.net == _this.net)&&(identical(other.creditLimit, _this.creditLimit) || other.creditLimit == _this.creditLimit)&&(identical(other.creditDays, _this.creditDays) || other.creditDays == _this.creditDays)&&(identical(other.owedCompany, _this.owedCompany) || other.owedCompany == _this.owedCompany)&&(identical(other.utilization, _this.utilization) || other.utilization == _this.utilization)&&(identical(other.availableCredit, _this.availableCredit) || other.availableCredit == _this.availableCredit));
}


@override
int get hashCode {
  final _this = this as PartyAccountSummary;
  return Object.hash(runtimeType,_this.partyId,_this.name,_this.salesAgentId,_this.salesAgentName,_this.owed,_this.overdue,_this.buckets,_this.oldest,_this.credit,_this.net,_this.creditLimit,_this.creditDays,_this.owedCompany,_this.utilization,_this.availableCredit);
}

@override
String toString() {
  final _this = this as PartyAccountSummary;
  return 'PartyAccountSummary(partyId: ${_this.partyId}, name: ${_this.name}, salesAgentId: ${_this.salesAgentId}, salesAgentName: ${_this.salesAgentName}, owed: ${_this.owed}, overdue: ${_this.overdue}, buckets: ${_this.buckets}, oldest: ${_this.oldest}, credit: ${_this.credit}, net: ${_this.net}, creditLimit: ${_this.creditLimit}, creditDays: ${_this.creditDays}, owedCompany: ${_this.owedCompany}, utilization: ${_this.utilization}, availableCredit: ${_this.availableCredit})';
}


}

/// @nodoc
abstract mixin class $PartyAccountSummaryCopyWith<$Res>  {
  factory $PartyAccountSummaryCopyWith(PartyAccountSummary value, $Res Function(PartyAccountSummary) _then) = _$PartyAccountSummaryCopyWithImpl;
@useResult
$Res call({
 int partyId, String name, int? salesAgentId, String? salesAgentName, Decimal owed, Decimal overdue, AgingBuckets buckets, DateTime? oldest, Decimal credit, Decimal net, Decimal? creditLimit, int? creditDays, Decimal owedCompany, Decimal? utilization, Decimal? availableCredit
});


$AgingBucketsCopyWith<$Res> get buckets;

}
/// @nodoc
class _$PartyAccountSummaryCopyWithImpl<$Res>
    implements $PartyAccountSummaryCopyWith<$Res> {
  _$PartyAccountSummaryCopyWithImpl(this._self, this._then);

  final PartyAccountSummary _self;
  final $Res Function(PartyAccountSummary) _then;

/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partyId = null,Object? name = null,Object? salesAgentId = freezed,Object? salesAgentName = freezed,Object? owed = null,Object? overdue = null,Object? buckets = null,Object? oldest = freezed,Object? credit = null,Object? net = null,Object? creditLimit = freezed,Object? creditDays = freezed,Object? owedCompany = null,Object? utilization = freezed,Object? availableCredit = freezed,}) {
  return _then(PartyAccountSummary(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentName: freezed == salesAgentName ? _self.salesAgentName : salesAgentName // ignore: cast_nullable_to_non_nullable
as String?,owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as Decimal,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as AgingBuckets,oldest: freezed == oldest ? _self.oldest : oldest // ignore: cast_nullable_to_non_nullable
as DateTime?,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Decimal,creditLimit: freezed == creditLimit ? _self.creditLimit : creditLimit // ignore: cast_nullable_to_non_nullable
as Decimal?,creditDays: freezed == creditDays ? _self.creditDays : creditDays // ignore: cast_nullable_to_non_nullable
as int?,owedCompany: null == owedCompany ? _self.owedCompany : owedCompany // ignore: cast_nullable_to_non_nullable
as Decimal,utilization: freezed == utilization ? _self.utilization : utilization // ignore: cast_nullable_to_non_nullable
as Decimal?,availableCredit: freezed == availableCredit ? _self.availableCredit : availableCredit // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}
/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgingBucketsCopyWith<$Res> get buckets {
  
  return $AgingBucketsCopyWith<$Res>(_self.buckets, (value) {
    return _then(_self.copyWith(buckets: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartyAccountSummary].
extension PartyAccountSummaryPatterns on PartyAccountSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartyAccountSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartyAccountSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartyAccountSummary value)  $default,){
final _that = this;
switch (_that) {
case _PartyAccountSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartyAccountSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PartyAccountSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int partyId,  String name,  int? salesAgentId,  String? salesAgentName,  Decimal owed,  Decimal overdue,  AgingBuckets buckets,  DateTime? oldest,  Decimal credit,  Decimal net,  Decimal? creditLimit,  int? creditDays,  Decimal owedCompany,  Decimal? utilization,  Decimal? availableCredit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartyAccountSummary() when $default != null:
return $default(_that.partyId,_that.name,_that.salesAgentId,_that.salesAgentName,_that.owed,_that.overdue,_that.buckets,_that.oldest,_that.credit,_that.net,_that.creditLimit,_that.creditDays,_that.owedCompany,_that.utilization,_that.availableCredit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int partyId,  String name,  int? salesAgentId,  String? salesAgentName,  Decimal owed,  Decimal overdue,  AgingBuckets buckets,  DateTime? oldest,  Decimal credit,  Decimal net,  Decimal? creditLimit,  int? creditDays,  Decimal owedCompany,  Decimal? utilization,  Decimal? availableCredit)  $default,) {final _that = this;
switch (_that) {
case _PartyAccountSummary():
return $default(_that.partyId,_that.name,_that.salesAgentId,_that.salesAgentName,_that.owed,_that.overdue,_that.buckets,_that.oldest,_that.credit,_that.net,_that.creditLimit,_that.creditDays,_that.owedCompany,_that.utilization,_that.availableCredit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int partyId,  String name,  int? salesAgentId,  String? salesAgentName,  Decimal owed,  Decimal overdue,  AgingBuckets buckets,  DateTime? oldest,  Decimal credit,  Decimal net,  Decimal? creditLimit,  int? creditDays,  Decimal owedCompany,  Decimal? utilization,  Decimal? availableCredit)?  $default,) {final _that = this;
switch (_that) {
case _PartyAccountSummary() when $default != null:
return $default(_that.partyId,_that.name,_that.salesAgentId,_that.salesAgentName,_that.owed,_that.overdue,_that.buckets,_that.oldest,_that.credit,_that.net,_that.creditLimit,_that.creditDays,_that.owedCompany,_that.utilization,_that.availableCredit);case _:
  return null;

}
}

}

/// @nodoc


class _PartyAccountSummary extends PartyAccountSummary {
  const _PartyAccountSummary({required this.partyId, required this.name, this.salesAgentId, this.salesAgentName, required this.owed, required this.overdue, required this.buckets, this.oldest, required this.credit, required this.net, this.creditLimit, this.creditDays, required this.owedCompany, this.utilization, this.availableCredit}): super._();
  

@override final  int partyId;
@override final  String name;
/// `customer.salesperson`. Customers only.
@override final  int? salesAgentId;
@override final  String? salesAgentName;
@override final  Decimal owed;
@override final  Decimal overdue;
@override final  AgingBuckets buckets;
@override final  DateTime? oldest;
/// The unapplied amount of the customer's payments.
@override final  Decimal credit;
/// Owed less credit. Negative when credit exceeds what is owed.
@override final  Decimal net;
/// Null or 0 means "no limit"; the server sends null for both.
@override final  Decimal? creditLimit;
@override final  int? creditDays;
/// What the customer owes across every facility. The base of
/// [utilization].
@override final  Decimal owedCompany;
/// A ratio, `owedCompany / creditLimit` (1.12 is 112 %). Null with no limit.
@override final  Decimal? utilization;
@override final  Decimal? availableCredit;

/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartyAccountSummaryCopyWith<_PartyAccountSummary> get copyWith => __$PartyAccountSummaryCopyWithImpl<_PartyAccountSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartyAccountSummary&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.name, name) || other.name == name)&&(identical(other.salesAgentId, salesAgentId) || other.salesAgentId == salesAgentId)&&(identical(other.salesAgentName, salesAgentName) || other.salesAgentName == salesAgentName)&&(identical(other.owed, owed) || other.owed == owed)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.buckets, buckets) || other.buckets == buckets)&&(identical(other.oldest, oldest) || other.oldest == oldest)&&(identical(other.credit, credit) || other.credit == credit)&&(identical(other.net, net) || other.net == net)&&(identical(other.creditLimit, creditLimit) || other.creditLimit == creditLimit)&&(identical(other.creditDays, creditDays) || other.creditDays == creditDays)&&(identical(other.owedCompany, owedCompany) || other.owedCompany == owedCompany)&&(identical(other.utilization, utilization) || other.utilization == utilization)&&(identical(other.availableCredit, availableCredit) || other.availableCredit == availableCredit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,partyId,name,salesAgentId,salesAgentName,owed,overdue,buckets,oldest,credit,net,creditLimit,creditDays,owedCompany,utilization,availableCredit);
}

@override
String toString() {
    return 'PartyAccountSummary(partyId: $partyId, name: $name, salesAgentId: $salesAgentId, salesAgentName: $salesAgentName, owed: $owed, overdue: $overdue, buckets: $buckets, oldest: $oldest, credit: $credit, net: $net, creditLimit: $creditLimit, creditDays: $creditDays, owedCompany: $owedCompany, utilization: $utilization, availableCredit: $availableCredit)';
}


}

/// @nodoc
abstract mixin class _$PartyAccountSummaryCopyWith<$Res> implements $PartyAccountSummaryCopyWith<$Res> {
  factory _$PartyAccountSummaryCopyWith(_PartyAccountSummary value, $Res Function(_PartyAccountSummary) _then) = __$PartyAccountSummaryCopyWithImpl;
@override @useResult
$Res call({
 int partyId, String name, int? salesAgentId, String? salesAgentName, Decimal owed, Decimal overdue, AgingBuckets buckets, DateTime? oldest, Decimal credit, Decimal net, Decimal? creditLimit, int? creditDays, Decimal owedCompany, Decimal? utilization, Decimal? availableCredit
});


@override $AgingBucketsCopyWith<$Res> get buckets;

}
/// @nodoc
class __$PartyAccountSummaryCopyWithImpl<$Res>
    implements _$PartyAccountSummaryCopyWith<$Res> {
  __$PartyAccountSummaryCopyWithImpl(this._self, this._then);

  final _PartyAccountSummary _self;
  final $Res Function(_PartyAccountSummary) _then;

/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partyId = null,Object? name = null,Object? salesAgentId = freezed,Object? salesAgentName = freezed,Object? owed = null,Object? overdue = null,Object? buckets = null,Object? oldest = freezed,Object? credit = null,Object? net = null,Object? creditLimit = freezed,Object? creditDays = freezed,Object? owedCompany = null,Object? utilization = freezed,Object? availableCredit = freezed,}) {
  return _then(_PartyAccountSummary(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentName: freezed == salesAgentName ? _self.salesAgentName : salesAgentName // ignore: cast_nullable_to_non_nullable
as String?,owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as Decimal,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as AgingBuckets,oldest: freezed == oldest ? _self.oldest : oldest // ignore: cast_nullable_to_non_nullable
as DateTime?,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as Decimal,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Decimal,creditLimit: freezed == creditLimit ? _self.creditLimit : creditLimit // ignore: cast_nullable_to_non_nullable
as Decimal?,creditDays: freezed == creditDays ? _self.creditDays : creditDays // ignore: cast_nullable_to_non_nullable
as int?,owedCompany: null == owedCompany ? _self.owedCompany : owedCompany // ignore: cast_nullable_to_non_nullable
as Decimal,utilization: freezed == utilization ? _self.utilization : utilization // ignore: cast_nullable_to_non_nullable
as Decimal?,availableCredit: freezed == availableCredit ? _self.availableCredit : availableCredit // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}

/// Create a copy of PartyAccountSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgingBucketsCopyWith<$Res> get buckets {
  
  return $AgingBucketsCopyWith<$Res>(_self.buckets, (value) {
    return _then(_self.copyWith(buckets: value));
  });
}
}

/// @nodoc
mixin _$AccountScope {

 int? get facilityId; bool get allFacilities;
/// Create a copy of AccountScope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountScopeCopyWith<AccountScope> get copyWith => _$AccountScopeCopyWithImpl<AccountScope>(this as AccountScope, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountScope;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountScope&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.allFacilities, _this.allFacilities) || other.allFacilities == _this.allFacilities));
}


@override
int get hashCode {
  final _this = this as AccountScope;
  return Object.hash(runtimeType,_this.facilityId,_this.allFacilities);
}

@override
String toString() {
  final _this = this as AccountScope;
  return 'AccountScope(facilityId: ${_this.facilityId}, allFacilities: ${_this.allFacilities})';
}


}

/// @nodoc
abstract mixin class $AccountScopeCopyWith<$Res>  {
  factory $AccountScopeCopyWith(AccountScope value, $Res Function(AccountScope) _then) = _$AccountScopeCopyWithImpl;
@useResult
$Res call({
 int? facilityId, bool allFacilities
});




}
/// @nodoc
class _$AccountScopeCopyWithImpl<$Res>
    implements $AccountScopeCopyWith<$Res> {
  _$AccountScopeCopyWithImpl(this._self, this._then);

  final AccountScope _self;
  final $Res Function(AccountScope) _then;

/// Create a copy of AccountScope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? facilityId = freezed,Object? allFacilities = null,}) {
  return _then(AccountScope(
facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,allFacilities: null == allFacilities ? _self.allFacilities : allFacilities // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountScope].
extension AccountScopePatterns on AccountScope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountScope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountScope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountScope value)  $default,){
final _that = this;
switch (_that) {
case _AccountScope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountScope value)?  $default,){
final _that = this;
switch (_that) {
case _AccountScope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? facilityId,  bool allFacilities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountScope() when $default != null:
return $default(_that.facilityId,_that.allFacilities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? facilityId,  bool allFacilities)  $default,) {final _that = this;
switch (_that) {
case _AccountScope():
return $default(_that.facilityId,_that.allFacilities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? facilityId,  bool allFacilities)?  $default,) {final _that = this;
switch (_that) {
case _AccountScope() when $default != null:
return $default(_that.facilityId,_that.allFacilities);case _:
  return null;

}
}

}

/// @nodoc


class _AccountScope implements AccountScope {
  const _AccountScope({this.facilityId, required this.allFacilities});
  

@override final  int? facilityId;
@override final  bool allFacilities;

/// Create a copy of AccountScope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountScopeCopyWith<_AccountScope> get copyWith => __$AccountScopeCopyWithImpl<_AccountScope>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountScope&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.allFacilities, allFacilities) || other.allFacilities == allFacilities));
}


@override
int get hashCode {
    return Object.hash(runtimeType,facilityId,allFacilities);
}

@override
String toString() {
    return 'AccountScope(facilityId: $facilityId, allFacilities: $allFacilities)';
}


}

/// @nodoc
abstract mixin class _$AccountScopeCopyWith<$Res> implements $AccountScopeCopyWith<$Res> {
  factory _$AccountScopeCopyWith(_AccountScope value, $Res Function(_AccountScope) _then) = __$AccountScopeCopyWithImpl;
@override @useResult
$Res call({
 int? facilityId, bool allFacilities
});




}
/// @nodoc
class __$AccountScopeCopyWithImpl<$Res>
    implements _$AccountScopeCopyWith<$Res> {
  __$AccountScopeCopyWithImpl(this._self, this._then);

  final _AccountScope _self;
  final $Res Function(_AccountScope) _then;

/// Create a copy of AccountScope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? facilityId = freezed,Object? allFacilities = null,}) {
  return _then(_AccountScope(
facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,allFacilities: null == allFacilities ? _self.allFacilities : allFacilities // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$AccountTotals {

 Decimal get owed; Decimal get overdue; AgingBuckets get buckets;
/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountTotalsCopyWith<AccountTotals> get copyWith => _$AccountTotalsCopyWithImpl<AccountTotals>(this as AccountTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountTotals&&(identical(other.owed, _this.owed) || other.owed == _this.owed)&&(identical(other.overdue, _this.overdue) || other.overdue == _this.overdue)&&(identical(other.buckets, _this.buckets) || other.buckets == _this.buckets));
}


@override
int get hashCode {
  final _this = this as AccountTotals;
  return Object.hash(runtimeType,_this.owed,_this.overdue,_this.buckets);
}

@override
String toString() {
  final _this = this as AccountTotals;
  return 'AccountTotals(owed: ${_this.owed}, overdue: ${_this.overdue}, buckets: ${_this.buckets})';
}


}

/// @nodoc
abstract mixin class $AccountTotalsCopyWith<$Res>  {
  factory $AccountTotalsCopyWith(AccountTotals value, $Res Function(AccountTotals) _then) = _$AccountTotalsCopyWithImpl;
@useResult
$Res call({
 Decimal owed, Decimal overdue, AgingBuckets buckets
});


$AgingBucketsCopyWith<$Res> get buckets;

}
/// @nodoc
class _$AccountTotalsCopyWithImpl<$Res>
    implements $AccountTotalsCopyWith<$Res> {
  _$AccountTotalsCopyWithImpl(this._self, this._then);

  final AccountTotals _self;
  final $Res Function(AccountTotals) _then;

/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? owed = null,Object? overdue = null,Object? buckets = null,}) {
  return _then(AccountTotals(
owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as Decimal,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as AgingBuckets,
  ));
}
/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgingBucketsCopyWith<$Res> get buckets {
  
  return $AgingBucketsCopyWith<$Res>(_self.buckets, (value) {
    return _then(_self.copyWith(buckets: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccountTotals].
extension AccountTotalsPatterns on AccountTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountTotals value)  $default,){
final _that = this;
switch (_that) {
case _AccountTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountTotals value)?  $default,){
final _that = this;
switch (_that) {
case _AccountTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Decimal owed,  Decimal overdue,  AgingBuckets buckets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountTotals() when $default != null:
return $default(_that.owed,_that.overdue,_that.buckets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Decimal owed,  Decimal overdue,  AgingBuckets buckets)  $default,) {final _that = this;
switch (_that) {
case _AccountTotals():
return $default(_that.owed,_that.overdue,_that.buckets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Decimal owed,  Decimal overdue,  AgingBuckets buckets)?  $default,) {final _that = this;
switch (_that) {
case _AccountTotals() when $default != null:
return $default(_that.owed,_that.overdue,_that.buckets);case _:
  return null;

}
}

}

/// @nodoc


class _AccountTotals implements AccountTotals {
  const _AccountTotals({required this.owed, required this.overdue, required this.buckets});
  

@override final  Decimal owed;
@override final  Decimal overdue;
@override final  AgingBuckets buckets;

/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountTotalsCopyWith<_AccountTotals> get copyWith => __$AccountTotalsCopyWithImpl<_AccountTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountTotals&&(identical(other.owed, owed) || other.owed == owed)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.buckets, buckets) || other.buckets == buckets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,owed,overdue,buckets);
}

@override
String toString() {
    return 'AccountTotals(owed: $owed, overdue: $overdue, buckets: $buckets)';
}


}

/// @nodoc
abstract mixin class _$AccountTotalsCopyWith<$Res> implements $AccountTotalsCopyWith<$Res> {
  factory _$AccountTotalsCopyWith(_AccountTotals value, $Res Function(_AccountTotals) _then) = __$AccountTotalsCopyWithImpl;
@override @useResult
$Res call({
 Decimal owed, Decimal overdue, AgingBuckets buckets
});


@override $AgingBucketsCopyWith<$Res> get buckets;

}
/// @nodoc
class __$AccountTotalsCopyWithImpl<$Res>
    implements _$AccountTotalsCopyWith<$Res> {
  __$AccountTotalsCopyWithImpl(this._self, this._then);

  final _AccountTotals _self;
  final $Res Function(_AccountTotals) _then;

/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? owed = null,Object? overdue = null,Object? buckets = null,}) {
  return _then(_AccountTotals(
owed: null == owed ? _self.owed : owed // ignore: cast_nullable_to_non_nullable
as Decimal,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as Decimal,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as AgingBuckets,
  ));
}

/// Create a copy of AccountTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgingBucketsCopyWith<$Res> get buckets {
  
  return $AgingBucketsCopyWith<$Res>(_self.buckets, (value) {
    return _then(_self.copyWith(buckets: value));
  });
}
}

/// @nodoc
mixin _$AccountsPage {

 List<PartyAccountSummary> get items;/// Rows across every page.
 int get total; AccountScope get scope;/// Null on receivables when the as-of month-end was never recorded:
/// nothing to total, not 0 (mbe-api#435). Payables always send it.
 AccountTotals? get totals;/// The supplier-balance cutoff (spec 032): only orders confirmed on or
/// after it count. Always null on receivables. Null on payables means
/// balances start at go-live, so there is nothing to list yet.
 DateTime? get cutoff;/// Receivables only: the day the balances are at, today or the stored
/// month-end an as-of day read (mbe-api#388). Null on payables.
 DateTime? get asOf;/// Receivable month-ends never recorded: the list is then empty (#556).
 List<DateTime> get missingMonthEnds;
/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountsPageCopyWith<AccountsPage> get copyWith => _$AccountsPageCopyWithImpl<AccountsPage>(this as AccountsPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountsPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountsPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.cutoff, _this.cutoff) || other.cutoff == _this.cutoff)&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _this.missingMonthEnds));
}


@override
int get hashCode {
  final _this = this as AccountsPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.scope,_this.totals,_this.cutoff,_this.asOf,const DeepCollectionEquality().hash(_this.missingMonthEnds));
}

@override
String toString() {
  final _this = this as AccountsPage;
  return 'AccountsPage(items: ${_this.items}, total: ${_this.total}, scope: ${_this.scope}, totals: ${_this.totals}, cutoff: ${_this.cutoff}, asOf: ${_this.asOf}, missingMonthEnds: ${_this.missingMonthEnds})';
}


}

/// @nodoc
abstract mixin class $AccountsPageCopyWith<$Res>  {
  factory $AccountsPageCopyWith(AccountsPage value, $Res Function(AccountsPage) _then) = _$AccountsPageCopyWithImpl;
@useResult
$Res call({
 List<PartyAccountSummary> items, int total, AccountScope scope, AccountTotals? totals, DateTime? cutoff, DateTime? asOf, List<DateTime> missingMonthEnds
});


$AccountScopeCopyWith<$Res> get scope;$AccountTotalsCopyWith<$Res>? get totals;

}
/// @nodoc
class _$AccountsPageCopyWithImpl<$Res>
    implements $AccountsPageCopyWith<$Res> {
  _$AccountsPageCopyWithImpl(this._self, this._then);

  final AccountsPage _self;
  final $Res Function(AccountsPage) _then;

/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? scope = null,Object? totals = freezed,Object? cutoff = freezed,Object? asOf = freezed,Object? missingMonthEnds = null,}) {
  return _then(AccountsPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PartyAccountSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as AccountScope,totals: freezed == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as AccountTotals?,cutoff: freezed == cutoff ? _self.cutoff : cutoff // ignore: cast_nullable_to_non_nullable
as DateTime?,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,missingMonthEnds: null == missingMonthEnds ? _self.missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}
/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountScopeCopyWith<$Res> get scope {
  
  return $AccountScopeCopyWith<$Res>(_self.scope, (value) {
    return _then(_self.copyWith(scope: value));
  });
}/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountTotalsCopyWith<$Res>? get totals {
    if (_self.totals == null) {
    return null;
  }

  return $AccountTotalsCopyWith<$Res>(_self.totals!, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccountsPage].
extension AccountsPagePatterns on AccountsPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountsPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountsPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountsPage value)  $default,){
final _that = this;
switch (_that) {
case _AccountsPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountsPage value)?  $default,){
final _that = this;
switch (_that) {
case _AccountsPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PartyAccountSummary> items,  int total,  AccountScope scope,  AccountTotals? totals,  DateTime? cutoff,  DateTime? asOf,  List<DateTime> missingMonthEnds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountsPage() when $default != null:
return $default(_that.items,_that.total,_that.scope,_that.totals,_that.cutoff,_that.asOf,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PartyAccountSummary> items,  int total,  AccountScope scope,  AccountTotals? totals,  DateTime? cutoff,  DateTime? asOf,  List<DateTime> missingMonthEnds)  $default,) {final _that = this;
switch (_that) {
case _AccountsPage():
return $default(_that.items,_that.total,_that.scope,_that.totals,_that.cutoff,_that.asOf,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PartyAccountSummary> items,  int total,  AccountScope scope,  AccountTotals? totals,  DateTime? cutoff,  DateTime? asOf,  List<DateTime> missingMonthEnds)?  $default,) {final _that = this;
switch (_that) {
case _AccountsPage() when $default != null:
return $default(_that.items,_that.total,_that.scope,_that.totals,_that.cutoff,_that.asOf,_that.missingMonthEnds);case _:
  return null;

}
}

}

/// @nodoc


class _AccountsPage implements AccountsPage {
  const _AccountsPage({required  List<PartyAccountSummary> items, required this.total, required this.scope, this.totals, this.cutoff, this.asOf,  List<DateTime> missingMonthEnds = const <DateTime>[]}): _items = items,_missingMonthEnds = missingMonthEnds;
  

 final  List<PartyAccountSummary> _items;
@override List<PartyAccountSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Rows across every page.
@override final  int total;
@override final  AccountScope scope;
/// Null on receivables when the as-of month-end was never recorded:
/// nothing to total, not 0 (mbe-api#435). Payables always send it.
@override final  AccountTotals? totals;
/// The supplier-balance cutoff (spec 032): only orders confirmed on or
/// after it count. Always null on receivables. Null on payables means
/// balances start at go-live, so there is nothing to list yet.
@override final  DateTime? cutoff;
/// Receivables only: the day the balances are at, today or the stored
/// month-end an as-of day read (mbe-api#388). Null on payables.
@override final  DateTime? asOf;
/// Receivable month-ends never recorded: the list is then empty (#556).
 final  List<DateTime> _missingMonthEnds;
/// Receivable month-ends never recorded: the list is then empty (#556).
@override@JsonKey() List<DateTime> get missingMonthEnds {
  if (_missingMonthEnds is EqualUnmodifiableListView) return _missingMonthEnds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingMonthEnds);
}


/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountsPageCopyWith<_AccountsPage> get copyWith => __$AccountsPageCopyWithImpl<_AccountsPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountsPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.cutoff, cutoff) || other.cutoff == cutoff)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _missingMonthEnds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,scope,totals,cutoff,asOf,const DeepCollectionEquality().hash(_missingMonthEnds));
}

@override
String toString() {
    return 'AccountsPage(items: $items, total: $total, scope: $scope, totals: $totals, cutoff: $cutoff, asOf: $asOf, missingMonthEnds: $missingMonthEnds)';
}


}

/// @nodoc
abstract mixin class _$AccountsPageCopyWith<$Res> implements $AccountsPageCopyWith<$Res> {
  factory _$AccountsPageCopyWith(_AccountsPage value, $Res Function(_AccountsPage) _then) = __$AccountsPageCopyWithImpl;
@override @useResult
$Res call({
 List<PartyAccountSummary> items, int total, AccountScope scope, AccountTotals? totals, DateTime? cutoff, DateTime? asOf, List<DateTime> missingMonthEnds
});


@override $AccountScopeCopyWith<$Res> get scope;@override $AccountTotalsCopyWith<$Res>? get totals;

}
/// @nodoc
class __$AccountsPageCopyWithImpl<$Res>
    implements _$AccountsPageCopyWith<$Res> {
  __$AccountsPageCopyWithImpl(this._self, this._then);

  final _AccountsPage _self;
  final $Res Function(_AccountsPage) _then;

/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? scope = null,Object? totals = freezed,Object? cutoff = freezed,Object? asOf = freezed,Object? missingMonthEnds = null,}) {
  return _then(_AccountsPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PartyAccountSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as AccountScope,totals: freezed == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as AccountTotals?,cutoff: freezed == cutoff ? _self.cutoff : cutoff // ignore: cast_nullable_to_non_nullable
as DateTime?,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,missingMonthEnds: null == missingMonthEnds ? _self._missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}

/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountScopeCopyWith<$Res> get scope {
  
  return $AccountScopeCopyWith<$Res>(_self.scope, (value) {
    return _then(_self.copyWith(scope: value));
  });
}/// Create a copy of AccountsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountTotalsCopyWith<$Res>? get totals {
    if (_self.totals == null) {
    return null;
  }

  return $AccountTotalsCopyWith<$Res>(_self.totals!, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

/// @nodoc
mixin _$LinkedDocumentRef {

 int get id; String get label;
/// Create a copy of LinkedDocumentRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkedDocumentRefCopyWith<LinkedDocumentRef> get copyWith => _$LinkedDocumentRefCopyWithImpl<LinkedDocumentRef>(this as LinkedDocumentRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinkedDocumentRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkedDocumentRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as LinkedDocumentRef;
  return Object.hash(runtimeType,_this.id,_this.label);
}

@override
String toString() {
  final _this = this as LinkedDocumentRef;
  return 'LinkedDocumentRef(id: ${_this.id}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $LinkedDocumentRefCopyWith<$Res>  {
  factory $LinkedDocumentRefCopyWith(LinkedDocumentRef value, $Res Function(LinkedDocumentRef) _then) = _$LinkedDocumentRefCopyWithImpl;
@useResult
$Res call({
 int id, String label
});




}
/// @nodoc
class _$LinkedDocumentRefCopyWithImpl<$Res>
    implements $LinkedDocumentRefCopyWith<$Res> {
  _$LinkedDocumentRefCopyWithImpl(this._self, this._then);

  final LinkedDocumentRef _self;
  final $Res Function(LinkedDocumentRef) _then;

/// Create a copy of LinkedDocumentRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,}) {
  return _then(LinkedDocumentRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkedDocumentRef].
extension LinkedDocumentRefPatterns on LinkedDocumentRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkedDocumentRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkedDocumentRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkedDocumentRef value)  $default,){
final _that = this;
switch (_that) {
case _LinkedDocumentRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkedDocumentRef value)?  $default,){
final _that = this;
switch (_that) {
case _LinkedDocumentRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkedDocumentRef() when $default != null:
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String label)  $default,) {final _that = this;
switch (_that) {
case _LinkedDocumentRef():
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String label)?  $default,) {final _that = this;
switch (_that) {
case _LinkedDocumentRef() when $default != null:
return $default(_that.id,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _LinkedDocumentRef implements LinkedDocumentRef {
  const _LinkedDocumentRef({required this.id, required this.label});
  

@override final  int id;
@override final  String label;

/// Create a copy of LinkedDocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkedDocumentRefCopyWith<_LinkedDocumentRef> get copyWith => __$LinkedDocumentRefCopyWithImpl<_LinkedDocumentRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkedDocumentRef&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,label);
}

@override
String toString() {
    return 'LinkedDocumentRef(id: $id, label: $label)';
}


}

/// @nodoc
abstract mixin class _$LinkedDocumentRefCopyWith<$Res> implements $LinkedDocumentRefCopyWith<$Res> {
  factory _$LinkedDocumentRefCopyWith(_LinkedDocumentRef value, $Res Function(_LinkedDocumentRef) _then) = __$LinkedDocumentRefCopyWithImpl;
@override @useResult
$Res call({
 int id, String label
});




}
/// @nodoc
class __$LinkedDocumentRefCopyWithImpl<$Res>
    implements _$LinkedDocumentRefCopyWith<$Res> {
  __$LinkedDocumentRefCopyWithImpl(this._self, this._then);

  final _LinkedDocumentRef _self;
  final $Res Function(_LinkedDocumentRef) _then;

/// Create a copy of LinkedDocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,}) {
  return _then(_LinkedDocumentRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$OpenDocument {

/// The sale id: the link target and what an application is made against.
 int get id; int? get serial; DateTime get date; DateTime? get dueDate;/// 0 when not yet due.
 int get daysPastDue; AgingBucket get bucket;/// The bucket as the server sent it, shown when [bucket] is unknown.
 String get bucketWire; int? get facilityId; String? get facilityCode; int? get salespersonId;/// The server's `salesperson_name` (mbe-api#363). Null from an older
/// server, which falls back to the employee-list lookup.
 String? get salespersonName; List<LinkedDocumentRef> get linked; Currency get currency; Decimal get exchangeRate; Decimal get total;/// Refunds and credit notes.
 Decimal get deductions; Decimal get applied; Decimal get balance;
/// Create a copy of OpenDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenDocumentCopyWith<OpenDocument> get copyWith => _$OpenDocumentCopyWithImpl<OpenDocument>(this as OpenDocument, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpenDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.daysPastDue, _this.daysPastDue) || other.daysPastDue == _this.daysPastDue)&&(identical(other.bucket, _this.bucket) || other.bucket == _this.bucket)&&(identical(other.bucketWire, _this.bucketWire) || other.bucketWire == _this.bucketWire)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.facilityCode, _this.facilityCode) || other.facilityCode == _this.facilityCode)&&(identical(other.salespersonId, _this.salespersonId) || other.salespersonId == _this.salespersonId)&&(identical(other.salespersonName, _this.salespersonName) || other.salespersonName == _this.salespersonName)&&const DeepCollectionEquality().equals(other.linked, _this.linked)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.exchangeRate, _this.exchangeRate) || other.exchangeRate == _this.exchangeRate)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.deductions, _this.deductions) || other.deductions == _this.deductions)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.balance, _this.balance) || other.balance == _this.balance));
}


@override
int get hashCode {
  final _this = this as OpenDocument;
  return Object.hash(runtimeType,_this.id,_this.serial,_this.date,_this.dueDate,_this.daysPastDue,_this.bucket,_this.bucketWire,_this.facilityId,_this.facilityCode,_this.salespersonId,_this.salespersonName,const DeepCollectionEquality().hash(_this.linked),_this.currency,_this.exchangeRate,_this.total,_this.deductions,_this.applied,_this.balance);
}

@override
String toString() {
  final _this = this as OpenDocument;
  return 'OpenDocument(id: ${_this.id}, serial: ${_this.serial}, date: ${_this.date}, dueDate: ${_this.dueDate}, daysPastDue: ${_this.daysPastDue}, bucket: ${_this.bucket}, bucketWire: ${_this.bucketWire}, facilityId: ${_this.facilityId}, facilityCode: ${_this.facilityCode}, salespersonId: ${_this.salespersonId}, salespersonName: ${_this.salespersonName}, linked: ${_this.linked}, currency: ${_this.currency}, exchangeRate: ${_this.exchangeRate}, total: ${_this.total}, deductions: ${_this.deductions}, applied: ${_this.applied}, balance: ${_this.balance})';
}


}

/// @nodoc
abstract mixin class $OpenDocumentCopyWith<$Res>  {
  factory $OpenDocumentCopyWith(OpenDocument value, $Res Function(OpenDocument) _then) = _$OpenDocumentCopyWithImpl;
@useResult
$Res call({
 int id, int? serial, DateTime date, DateTime? dueDate, int daysPastDue, AgingBucket bucket, String bucketWire, int? facilityId, String? facilityCode, int? salespersonId, String? salespersonName, List<LinkedDocumentRef> linked, Currency currency, Decimal exchangeRate, Decimal total, Decimal deductions, Decimal applied, Decimal balance
});




}
/// @nodoc
class _$OpenDocumentCopyWithImpl<$Res>
    implements $OpenDocumentCopyWith<$Res> {
  _$OpenDocumentCopyWithImpl(this._self, this._then);

  final OpenDocument _self;
  final $Res Function(OpenDocument) _then;

/// Create a copy of OpenDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? serial = freezed,Object? date = null,Object? dueDate = freezed,Object? daysPastDue = null,Object? bucket = null,Object? bucketWire = null,Object? facilityId = freezed,Object? facilityCode = freezed,Object? salespersonId = freezed,Object? salespersonName = freezed,Object? linked = null,Object? currency = null,Object? exchangeRate = null,Object? total = null,Object? deductions = null,Object? applied = null,Object? balance = null,}) {
  return _then(OpenDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,daysPastDue: null == daysPastDue ? _self.daysPastDue : daysPastDue // ignore: cast_nullable_to_non_nullable
as int,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as AgingBucket,bucketWire: null == bucketWire ? _self.bucketWire : bucketWire // ignore: cast_nullable_to_non_nullable
as String,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,facilityCode: freezed == facilityCode ? _self.facilityCode : facilityCode // ignore: cast_nullable_to_non_nullable
as String?,salespersonId: freezed == salespersonId ? _self.salespersonId : salespersonId // ignore: cast_nullable_to_non_nullable
as int?,salespersonName: freezed == salespersonName ? _self.salespersonName : salespersonName // ignore: cast_nullable_to_non_nullable
as String?,linked: null == linked ? _self.linked : linked // ignore: cast_nullable_to_non_nullable
as List<LinkedDocumentRef>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as Decimal,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,deductions: null == deductions ? _self.deductions : deductions // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenDocument].
extension OpenDocumentPatterns on OpenDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenDocument value)  $default,){
final _that = this;
switch (_that) {
case _OpenDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenDocument value)?  $default,){
final _that = this;
switch (_that) {
case _OpenDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? serial,  DateTime date,  DateTime? dueDate,  int daysPastDue,  AgingBucket bucket,  String bucketWire,  int? facilityId,  String? facilityCode,  int? salespersonId,  String? salespersonName,  List<LinkedDocumentRef> linked,  Currency currency,  Decimal exchangeRate,  Decimal total,  Decimal deductions,  Decimal applied,  Decimal balance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenDocument() when $default != null:
return $default(_that.id,_that.serial,_that.date,_that.dueDate,_that.daysPastDue,_that.bucket,_that.bucketWire,_that.facilityId,_that.facilityCode,_that.salespersonId,_that.salespersonName,_that.linked,_that.currency,_that.exchangeRate,_that.total,_that.deductions,_that.applied,_that.balance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? serial,  DateTime date,  DateTime? dueDate,  int daysPastDue,  AgingBucket bucket,  String bucketWire,  int? facilityId,  String? facilityCode,  int? salespersonId,  String? salespersonName,  List<LinkedDocumentRef> linked,  Currency currency,  Decimal exchangeRate,  Decimal total,  Decimal deductions,  Decimal applied,  Decimal balance)  $default,) {final _that = this;
switch (_that) {
case _OpenDocument():
return $default(_that.id,_that.serial,_that.date,_that.dueDate,_that.daysPastDue,_that.bucket,_that.bucketWire,_that.facilityId,_that.facilityCode,_that.salespersonId,_that.salespersonName,_that.linked,_that.currency,_that.exchangeRate,_that.total,_that.deductions,_that.applied,_that.balance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? serial,  DateTime date,  DateTime? dueDate,  int daysPastDue,  AgingBucket bucket,  String bucketWire,  int? facilityId,  String? facilityCode,  int? salespersonId,  String? salespersonName,  List<LinkedDocumentRef> linked,  Currency currency,  Decimal exchangeRate,  Decimal total,  Decimal deductions,  Decimal applied,  Decimal balance)?  $default,) {final _that = this;
switch (_that) {
case _OpenDocument() when $default != null:
return $default(_that.id,_that.serial,_that.date,_that.dueDate,_that.daysPastDue,_that.bucket,_that.bucketWire,_that.facilityId,_that.facilityCode,_that.salespersonId,_that.salespersonName,_that.linked,_that.currency,_that.exchangeRate,_that.total,_that.deductions,_that.applied,_that.balance);case _:
  return null;

}
}

}

/// @nodoc


class _OpenDocument extends OpenDocument {
  const _OpenDocument({required this.id, this.serial, required this.date, this.dueDate, required this.daysPastDue, required this.bucket, required this.bucketWire, this.facilityId, this.facilityCode, this.salespersonId, this.salespersonName,  List<LinkedDocumentRef> linked = const <LinkedDocumentRef>[], required this.currency, required this.exchangeRate, required this.total, required this.deductions, required this.applied, required this.balance}): _linked = linked,super._();
  

/// The sale id: the link target and what an application is made against.
@override final  int id;
@override final  int? serial;
@override final  DateTime date;
@override final  DateTime? dueDate;
/// 0 when not yet due.
@override final  int daysPastDue;
@override final  AgingBucket bucket;
/// The bucket as the server sent it, shown when [bucket] is unknown.
@override final  String bucketWire;
@override final  int? facilityId;
@override final  String? facilityCode;
@override final  int? salespersonId;
/// The server's `salesperson_name` (mbe-api#363). Null from an older
/// server, which falls back to the employee-list lookup.
@override final  String? salespersonName;
 final  List<LinkedDocumentRef> _linked;
@override@JsonKey() List<LinkedDocumentRef> get linked {
  if (_linked is EqualUnmodifiableListView) return _linked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linked);
}

@override final  Currency currency;
@override final  Decimal exchangeRate;
@override final  Decimal total;
/// Refunds and credit notes.
@override final  Decimal deductions;
@override final  Decimal applied;
@override final  Decimal balance;

/// Create a copy of OpenDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenDocumentCopyWith<_OpenDocument> get copyWith => __$OpenDocumentCopyWithImpl<_OpenDocument>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.date, date) || other.date == date)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.daysPastDue, daysPastDue) || other.daysPastDue == daysPastDue)&&(identical(other.bucket, bucket) || other.bucket == bucket)&&(identical(other.bucketWire, bucketWire) || other.bucketWire == bucketWire)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.facilityCode, facilityCode) || other.facilityCode == facilityCode)&&(identical(other.salespersonId, salespersonId) || other.salespersonId == salespersonId)&&(identical(other.salespersonName, salespersonName) || other.salespersonName == salespersonName)&&const DeepCollectionEquality().equals(other.linked, _linked)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.total, total) || other.total == total)&&(identical(other.deductions, deductions) || other.deductions == deductions)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.balance, balance) || other.balance == balance));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,serial,date,dueDate,daysPastDue,bucket,bucketWire,facilityId,facilityCode,salespersonId,salespersonName,const DeepCollectionEquality().hash(_linked),currency,exchangeRate,total,deductions,applied,balance);
}

@override
String toString() {
    return 'OpenDocument(id: $id, serial: $serial, date: $date, dueDate: $dueDate, daysPastDue: $daysPastDue, bucket: $bucket, bucketWire: $bucketWire, facilityId: $facilityId, facilityCode: $facilityCode, salespersonId: $salespersonId, salespersonName: $salespersonName, linked: $linked, currency: $currency, exchangeRate: $exchangeRate, total: $total, deductions: $deductions, applied: $applied, balance: $balance)';
}


}

/// @nodoc
abstract mixin class _$OpenDocumentCopyWith<$Res> implements $OpenDocumentCopyWith<$Res> {
  factory _$OpenDocumentCopyWith(_OpenDocument value, $Res Function(_OpenDocument) _then) = __$OpenDocumentCopyWithImpl;
@override @useResult
$Res call({
 int id, int? serial, DateTime date, DateTime? dueDate, int daysPastDue, AgingBucket bucket, String bucketWire, int? facilityId, String? facilityCode, int? salespersonId, String? salespersonName, List<LinkedDocumentRef> linked, Currency currency, Decimal exchangeRate, Decimal total, Decimal deductions, Decimal applied, Decimal balance
});




}
/// @nodoc
class __$OpenDocumentCopyWithImpl<$Res>
    implements _$OpenDocumentCopyWith<$Res> {
  __$OpenDocumentCopyWithImpl(this._self, this._then);

  final _OpenDocument _self;
  final $Res Function(_OpenDocument) _then;

/// Create a copy of OpenDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? serial = freezed,Object? date = null,Object? dueDate = freezed,Object? daysPastDue = null,Object? bucket = null,Object? bucketWire = null,Object? facilityId = freezed,Object? facilityCode = freezed,Object? salespersonId = freezed,Object? salespersonName = freezed,Object? linked = null,Object? currency = null,Object? exchangeRate = null,Object? total = null,Object? deductions = null,Object? applied = null,Object? balance = null,}) {
  return _then(_OpenDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,daysPastDue: null == daysPastDue ? _self.daysPastDue : daysPastDue // ignore: cast_nullable_to_non_nullable
as int,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as AgingBucket,bucketWire: null == bucketWire ? _self.bucketWire : bucketWire // ignore: cast_nullable_to_non_nullable
as String,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,facilityCode: freezed == facilityCode ? _self.facilityCode : facilityCode // ignore: cast_nullable_to_non_nullable
as String?,salespersonId: freezed == salespersonId ? _self.salespersonId : salespersonId // ignore: cast_nullable_to_non_nullable
as int?,salespersonName: freezed == salespersonName ? _self.salespersonName : salespersonName // ignore: cast_nullable_to_non_nullable
as String?,linked: null == linked ? _self._linked : linked // ignore: cast_nullable_to_non_nullable
as List<LinkedDocumentRef>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as Decimal,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,deductions: null == deductions ? _self.deductions : deductions // ignore: cast_nullable_to_non_nullable
as Decimal,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as Decimal,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}


}

/// @nodoc
mixin _$ApplicablePayment {

 int get id; int? get serial; DateTime get date;/// The wire code. An unknown code shows raw (`paymentMethodLabel`).
 int? get methodCode; Currency get currency; Decimal get amount; Decimal get unapplied;
/// Create a copy of ApplicablePayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicablePaymentCopyWith<ApplicablePayment> get copyWith => _$ApplicablePaymentCopyWithImpl<ApplicablePayment>(this as ApplicablePayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ApplicablePayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicablePayment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.methodCode, _this.methodCode) || other.methodCode == _this.methodCode)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.unapplied, _this.unapplied) || other.unapplied == _this.unapplied));
}


@override
int get hashCode {
  final _this = this as ApplicablePayment;
  return Object.hash(runtimeType,_this.id,_this.serial,_this.date,_this.methodCode,_this.currency,_this.amount,_this.unapplied);
}

@override
String toString() {
  final _this = this as ApplicablePayment;
  return 'ApplicablePayment(id: ${_this.id}, serial: ${_this.serial}, date: ${_this.date}, methodCode: ${_this.methodCode}, currency: ${_this.currency}, amount: ${_this.amount}, unapplied: ${_this.unapplied})';
}


}

/// @nodoc
abstract mixin class $ApplicablePaymentCopyWith<$Res>  {
  factory $ApplicablePaymentCopyWith(ApplicablePayment value, $Res Function(ApplicablePayment) _then) = _$ApplicablePaymentCopyWithImpl;
@useResult
$Res call({
 int id, int? serial, DateTime date, int? methodCode, Currency currency, Decimal amount, Decimal unapplied
});




}
/// @nodoc
class _$ApplicablePaymentCopyWithImpl<$Res>
    implements $ApplicablePaymentCopyWith<$Res> {
  _$ApplicablePaymentCopyWithImpl(this._self, this._then);

  final ApplicablePayment _self;
  final $Res Function(ApplicablePayment) _then;

/// Create a copy of ApplicablePayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? serial = freezed,Object? date = null,Object? methodCode = freezed,Object? currency = null,Object? amount = null,Object? unapplied = null,}) {
  return _then(ApplicablePayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,methodCode: freezed == methodCode ? _self.methodCode : methodCode // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,unapplied: null == unapplied ? _self.unapplied : unapplied // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplicablePayment].
extension ApplicablePaymentPatterns on ApplicablePayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplicablePayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplicablePayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplicablePayment value)  $default,){
final _that = this;
switch (_that) {
case _ApplicablePayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplicablePayment value)?  $default,){
final _that = this;
switch (_that) {
case _ApplicablePayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? serial,  DateTime date,  int? methodCode,  Currency currency,  Decimal amount,  Decimal unapplied)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplicablePayment() when $default != null:
return $default(_that.id,_that.serial,_that.date,_that.methodCode,_that.currency,_that.amount,_that.unapplied);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? serial,  DateTime date,  int? methodCode,  Currency currency,  Decimal amount,  Decimal unapplied)  $default,) {final _that = this;
switch (_that) {
case _ApplicablePayment():
return $default(_that.id,_that.serial,_that.date,_that.methodCode,_that.currency,_that.amount,_that.unapplied);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? serial,  DateTime date,  int? methodCode,  Currency currency,  Decimal amount,  Decimal unapplied)?  $default,) {final _that = this;
switch (_that) {
case _ApplicablePayment() when $default != null:
return $default(_that.id,_that.serial,_that.date,_that.methodCode,_that.currency,_that.amount,_that.unapplied);case _:
  return null;

}
}

}

/// @nodoc


class _ApplicablePayment implements ApplicablePayment {
  const _ApplicablePayment({required this.id, this.serial, required this.date, this.methodCode, required this.currency, required this.amount, required this.unapplied});
  

@override final  int id;
@override final  int? serial;
@override final  DateTime date;
/// The wire code. An unknown code shows raw (`paymentMethodLabel`).
@override final  int? methodCode;
@override final  Currency currency;
@override final  Decimal amount;
@override final  Decimal unapplied;

/// Create a copy of ApplicablePayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplicablePaymentCopyWith<_ApplicablePayment> get copyWith => __$ApplicablePaymentCopyWithImpl<_ApplicablePayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplicablePayment&&(identical(other.id, id) || other.id == id)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.date, date) || other.date == date)&&(identical(other.methodCode, methodCode) || other.methodCode == methodCode)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.unapplied, unapplied) || other.unapplied == unapplied));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,serial,date,methodCode,currency,amount,unapplied);
}

@override
String toString() {
    return 'ApplicablePayment(id: $id, serial: $serial, date: $date, methodCode: $methodCode, currency: $currency, amount: $amount, unapplied: $unapplied)';
}


}

/// @nodoc
abstract mixin class _$ApplicablePaymentCopyWith<$Res> implements $ApplicablePaymentCopyWith<$Res> {
  factory _$ApplicablePaymentCopyWith(_ApplicablePayment value, $Res Function(_ApplicablePayment) _then) = __$ApplicablePaymentCopyWithImpl;
@override @useResult
$Res call({
 int id, int? serial, DateTime date, int? methodCode, Currency currency, Decimal amount, Decimal unapplied
});




}
/// @nodoc
class __$ApplicablePaymentCopyWithImpl<$Res>
    implements _$ApplicablePaymentCopyWith<$Res> {
  __$ApplicablePaymentCopyWithImpl(this._self, this._then);

  final _ApplicablePayment _self;
  final $Res Function(_ApplicablePayment) _then;

/// Create a copy of ApplicablePayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? serial = freezed,Object? date = null,Object? methodCode = freezed,Object? currency = null,Object? amount = null,Object? unapplied = null,}) {
  return _then(_ApplicablePayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,methodCode: freezed == methodCode ? _self.methodCode : methodCode // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,unapplied: null == unapplied ? _self.unapplied : unapplied // ignore: cast_nullable_to_non_nullable
as Decimal,
  ));
}


}

/// @nodoc
mixin _$PartyAccount {

 PartyAccountSummary get summary; List<OpenDocument> get documents; List<ApplicablePayment> get payments;
/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartyAccountCopyWith<PartyAccount> get copyWith => _$PartyAccountCopyWithImpl<PartyAccount>(this as PartyAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PartyAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartyAccount&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&const DeepCollectionEquality().equals(other.payments, _this.payments));
}


@override
int get hashCode {
  final _this = this as PartyAccount;
  return Object.hash(runtimeType,_this.summary,const DeepCollectionEquality().hash(_this.documents),const DeepCollectionEquality().hash(_this.payments));
}

@override
String toString() {
  final _this = this as PartyAccount;
  return 'PartyAccount(summary: ${_this.summary}, documents: ${_this.documents}, payments: ${_this.payments})';
}


}

/// @nodoc
abstract mixin class $PartyAccountCopyWith<$Res>  {
  factory $PartyAccountCopyWith(PartyAccount value, $Res Function(PartyAccount) _then) = _$PartyAccountCopyWithImpl;
@useResult
$Res call({
 PartyAccountSummary summary, List<OpenDocument> documents, List<ApplicablePayment> payments
});


$PartyAccountSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$PartyAccountCopyWithImpl<$Res>
    implements $PartyAccountCopyWith<$Res> {
  _$PartyAccountCopyWithImpl(this._self, this._then);

  final PartyAccount _self;
  final $Res Function(PartyAccount) _then;

/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? documents = null,Object? payments = null,}) {
  return _then(PartyAccount(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PartyAccountSummary,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<OpenDocument>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<ApplicablePayment>,
  ));
}
/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartyAccountSummaryCopyWith<$Res> get summary {
  
  return $PartyAccountSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartyAccount].
extension PartyAccountPatterns on PartyAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartyAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartyAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartyAccount value)  $default,){
final _that = this;
switch (_that) {
case _PartyAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartyAccount value)?  $default,){
final _that = this;
switch (_that) {
case _PartyAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PartyAccountSummary summary,  List<OpenDocument> documents,  List<ApplicablePayment> payments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartyAccount() when $default != null:
return $default(_that.summary,_that.documents,_that.payments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PartyAccountSummary summary,  List<OpenDocument> documents,  List<ApplicablePayment> payments)  $default,) {final _that = this;
switch (_that) {
case _PartyAccount():
return $default(_that.summary,_that.documents,_that.payments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PartyAccountSummary summary,  List<OpenDocument> documents,  List<ApplicablePayment> payments)?  $default,) {final _that = this;
switch (_that) {
case _PartyAccount() when $default != null:
return $default(_that.summary,_that.documents,_that.payments);case _:
  return null;

}
}

}

/// @nodoc


class _PartyAccount implements PartyAccount {
  const _PartyAccount({required this.summary, required  List<OpenDocument> documents, required  List<ApplicablePayment> payments}): _documents = documents,_payments = payments;
  

@override final  PartyAccountSummary summary;
 final  List<OpenDocument> _documents;
@override List<OpenDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

 final  List<ApplicablePayment> _payments;
@override List<ApplicablePayment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartyAccountCopyWith<_PartyAccount> get copyWith => __$PartyAccountCopyWithImpl<_PartyAccount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartyAccount&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.documents, _documents)&&const DeepCollectionEquality().equals(other.payments, _payments));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(_documents),const DeepCollectionEquality().hash(_payments));
}

@override
String toString() {
    return 'PartyAccount(summary: $summary, documents: $documents, payments: $payments)';
}


}

/// @nodoc
abstract mixin class _$PartyAccountCopyWith<$Res> implements $PartyAccountCopyWith<$Res> {
  factory _$PartyAccountCopyWith(_PartyAccount value, $Res Function(_PartyAccount) _then) = __$PartyAccountCopyWithImpl;
@override @useResult
$Res call({
 PartyAccountSummary summary, List<OpenDocument> documents, List<ApplicablePayment> payments
});


@override $PartyAccountSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$PartyAccountCopyWithImpl<$Res>
    implements _$PartyAccountCopyWith<$Res> {
  __$PartyAccountCopyWithImpl(this._self, this._then);

  final _PartyAccount _self;
  final $Res Function(_PartyAccount) _then;

/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? documents = null,Object? payments = null,}) {
  return _then(_PartyAccount(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PartyAccountSummary,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<OpenDocument>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<ApplicablePayment>,
  ));
}

/// Create a copy of PartyAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartyAccountSummaryCopyWith<$Res> get summary {
  
  return $PartyAccountSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$StatementEmailReceipt {

 List<String> get recipients; DateTime get sentAt;
/// Create a copy of StatementEmailReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatementEmailReceiptCopyWith<StatementEmailReceipt> get copyWith => _$StatementEmailReceiptCopyWithImpl<StatementEmailReceipt>(this as StatementEmailReceipt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StatementEmailReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatementEmailReceipt&&const DeepCollectionEquality().equals(other.recipients, _this.recipients)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt));
}


@override
int get hashCode {
  final _this = this as StatementEmailReceipt;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.recipients),_this.sentAt);
}

@override
String toString() {
  final _this = this as StatementEmailReceipt;
  return 'StatementEmailReceipt(recipients: ${_this.recipients}, sentAt: ${_this.sentAt})';
}


}

/// @nodoc
abstract mixin class $StatementEmailReceiptCopyWith<$Res>  {
  factory $StatementEmailReceiptCopyWith(StatementEmailReceipt value, $Res Function(StatementEmailReceipt) _then) = _$StatementEmailReceiptCopyWithImpl;
@useResult
$Res call({
 List<String> recipients, DateTime sentAt
});




}
/// @nodoc
class _$StatementEmailReceiptCopyWithImpl<$Res>
    implements $StatementEmailReceiptCopyWith<$Res> {
  _$StatementEmailReceiptCopyWithImpl(this._self, this._then);

  final StatementEmailReceipt _self;
  final $Res Function(StatementEmailReceipt) _then;

/// Create a copy of StatementEmailReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recipients = null,Object? sentAt = null,}) {
  return _then(StatementEmailReceipt(
recipients: null == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [StatementEmailReceipt].
extension StatementEmailReceiptPatterns on StatementEmailReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatementEmailReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatementEmailReceipt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatementEmailReceipt value)  $default,){
final _that = this;
switch (_that) {
case _StatementEmailReceipt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatementEmailReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _StatementEmailReceipt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> recipients,  DateTime sentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatementEmailReceipt() when $default != null:
return $default(_that.recipients,_that.sentAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> recipients,  DateTime sentAt)  $default,) {final _that = this;
switch (_that) {
case _StatementEmailReceipt():
return $default(_that.recipients,_that.sentAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> recipients,  DateTime sentAt)?  $default,) {final _that = this;
switch (_that) {
case _StatementEmailReceipt() when $default != null:
return $default(_that.recipients,_that.sentAt);case _:
  return null;

}
}

}

/// @nodoc


class _StatementEmailReceipt implements StatementEmailReceipt {
  const _StatementEmailReceipt({required  List<String> recipients, required this.sentAt}): _recipients = recipients;
  

 final  List<String> _recipients;
@override List<String> get recipients {
  if (_recipients is EqualUnmodifiableListView) return _recipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipients);
}

@override final  DateTime sentAt;

/// Create a copy of StatementEmailReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatementEmailReceiptCopyWith<_StatementEmailReceipt> get copyWith => __$StatementEmailReceiptCopyWithImpl<_StatementEmailReceipt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatementEmailReceipt&&const DeepCollectionEquality().equals(other.recipients, _recipients)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_recipients),sentAt);
}

@override
String toString() {
    return 'StatementEmailReceipt(recipients: $recipients, sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class _$StatementEmailReceiptCopyWith<$Res> implements $StatementEmailReceiptCopyWith<$Res> {
  factory _$StatementEmailReceiptCopyWith(_StatementEmailReceipt value, $Res Function(_StatementEmailReceipt) _then) = __$StatementEmailReceiptCopyWithImpl;
@override @useResult
$Res call({
 List<String> recipients, DateTime sentAt
});




}
/// @nodoc
class __$StatementEmailReceiptCopyWithImpl<$Res>
    implements _$StatementEmailReceiptCopyWith<$Res> {
  __$StatementEmailReceiptCopyWithImpl(this._self, this._then);

  final _StatementEmailReceipt _self;
  final $Res Function(_StatementEmailReceipt) _then;

/// Create a copy of StatementEmailReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recipients = null,Object? sentAt = null,}) {
  return _then(_StatementEmailReceipt(
recipients: null == recipients ? _self._recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
