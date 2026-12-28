// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection_performance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CollectionPeriod {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionPeriod);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CollectionPeriod()';
}


}

/// @nodoc
class $CollectionPeriodCopyWith<$Res>  {
$CollectionPeriodCopyWith(CollectionPeriod _, $Res Function(CollectionPeriod) __);
}


/// Adds pattern-matching-related methods to [CollectionPeriod].
extension CollectionPeriodPatterns on CollectionPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LastMonthPeriod value)?  lastMonth,TResult Function( MonthPeriod value)?  month,TResult Function( ThisMonthPeriod value)?  thisMonth,TResult Function( LastMonthsPeriod value)?  lastMonths,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LastMonthPeriod() when lastMonth != null:
return lastMonth(_that);case MonthPeriod() when month != null:
return month(_that);case ThisMonthPeriod() when thisMonth != null:
return thisMonth(_that);case LastMonthsPeriod() when lastMonths != null:
return lastMonths(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LastMonthPeriod value)  lastMonth,required TResult Function( MonthPeriod value)  month,required TResult Function( ThisMonthPeriod value)  thisMonth,required TResult Function( LastMonthsPeriod value)  lastMonths,}){
final _that = this;
switch (_that) {
case LastMonthPeriod():
return lastMonth(_that);case MonthPeriod():
return month(_that);case ThisMonthPeriod():
return thisMonth(_that);case LastMonthsPeriod():
return lastMonths(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LastMonthPeriod value)?  lastMonth,TResult? Function( MonthPeriod value)?  month,TResult? Function( ThisMonthPeriod value)?  thisMonth,TResult? Function( LastMonthsPeriod value)?  lastMonths,}){
final _that = this;
switch (_that) {
case LastMonthPeriod() when lastMonth != null:
return lastMonth(_that);case MonthPeriod() when month != null:
return month(_that);case ThisMonthPeriod() when thisMonth != null:
return thisMonth(_that);case LastMonthsPeriod() when lastMonths != null:
return lastMonths(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  lastMonth,TResult Function( int year,  int month)?  month,TResult Function()?  thisMonth,TResult Function( int months)?  lastMonths,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LastMonthPeriod() when lastMonth != null:
return lastMonth();case MonthPeriod() when month != null:
return month(_that.year,_that.month);case ThisMonthPeriod() when thisMonth != null:
return thisMonth();case LastMonthsPeriod() when lastMonths != null:
return lastMonths(_that.months);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  lastMonth,required TResult Function( int year,  int month)  month,required TResult Function()  thisMonth,required TResult Function( int months)  lastMonths,}) {final _that = this;
switch (_that) {
case LastMonthPeriod():
return lastMonth();case MonthPeriod():
return month(_that.year,_that.month);case ThisMonthPeriod():
return thisMonth();case LastMonthsPeriod():
return lastMonths(_that.months);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  lastMonth,TResult? Function( int year,  int month)?  month,TResult? Function()?  thisMonth,TResult? Function( int months)?  lastMonths,}) {final _that = this;
switch (_that) {
case LastMonthPeriod() when lastMonth != null:
return lastMonth();case MonthPeriod() when month != null:
return month(_that.year,_that.month);case ThisMonthPeriod() when thisMonth != null:
return thisMonth();case LastMonthsPeriod() when lastMonths != null:
return lastMonths(_that.months);case _:
  return null;

}
}

}

/// @nodoc


class LastMonthPeriod extends CollectionPeriod {
  const LastMonthPeriod(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LastMonthPeriod);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CollectionPeriod.lastMonth()';
}


}




/// @nodoc


class MonthPeriod extends CollectionPeriod {
  const MonthPeriod(this.year, this.month): super._();
  

 final  int year;
 final  int month;

/// Create a copy of CollectionPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthPeriodCopyWith<MonthPeriod> get copyWith => _$MonthPeriodCopyWithImpl<MonthPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthPeriod&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month));
}


@override
int get hashCode {
    return Object.hash(runtimeType,year,month);
}

@override
String toString() {
    return 'CollectionPeriod.month(year: $year, month: $month)';
}


}

/// @nodoc
abstract mixin class $MonthPeriodCopyWith<$Res> implements $CollectionPeriodCopyWith<$Res> {
  factory $MonthPeriodCopyWith(MonthPeriod value, $Res Function(MonthPeriod) _then) = _$MonthPeriodCopyWithImpl;
@useResult
$Res call({
 int year, int month
});




}
/// @nodoc
class _$MonthPeriodCopyWithImpl<$Res>
    implements $MonthPeriodCopyWith<$Res> {
  _$MonthPeriodCopyWithImpl(this._self, this._then);

  final MonthPeriod _self;
  final $Res Function(MonthPeriod) _then;

/// Create a copy of CollectionPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? year = null,Object? month = null,}) {
  return _then(MonthPeriod(
null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ThisMonthPeriod extends CollectionPeriod {
  const ThisMonthPeriod(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ThisMonthPeriod);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CollectionPeriod.thisMonth()';
}


}




/// @nodoc


class LastMonthsPeriod extends CollectionPeriod {
  const LastMonthsPeriod(this.months): super._();
  

 final  int months;

/// Create a copy of CollectionPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastMonthsPeriodCopyWith<LastMonthsPeriod> get copyWith => _$LastMonthsPeriodCopyWithImpl<LastMonthsPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LastMonthsPeriod&&(identical(other.months, months) || other.months == months));
}


@override
int get hashCode {
    return Object.hash(runtimeType,months);
}

@override
String toString() {
    return 'CollectionPeriod.lastMonths(months: $months)';
}


}

/// @nodoc
abstract mixin class $LastMonthsPeriodCopyWith<$Res> implements $CollectionPeriodCopyWith<$Res> {
  factory $LastMonthsPeriodCopyWith(LastMonthsPeriod value, $Res Function(LastMonthsPeriod) _then) = _$LastMonthsPeriodCopyWithImpl;
@useResult
$Res call({
 int months
});




}
/// @nodoc
class _$LastMonthsPeriodCopyWithImpl<$Res>
    implements $LastMonthsPeriodCopyWith<$Res> {
  _$LastMonthsPeriodCopyWithImpl(this._self, this._then);

  final LastMonthsPeriod _self;
  final $Res Function(LastMonthsPeriod) _then;

/// Create a copy of CollectionPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? months = null,}) {
  return _then(LastMonthsPeriod(
null == months ? _self.months : months // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$CollectionKey {

 CollectionPeriod get collectionPeriod; int? get facilityId; int? get salesAgentId; int? get customerId;
/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionKeyCopyWith<CollectionKey> get copyWith => _$CollectionKeyCopyWithImpl<CollectionKey>(this as CollectionKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CollectionKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionKey&&(identical(other.collectionPeriod, _this.collectionPeriod) || other.collectionPeriod == _this.collectionPeriod)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.salesAgentId, _this.salesAgentId) || other.salesAgentId == _this.salesAgentId)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId));
}


@override
int get hashCode {
  final _this = this as CollectionKey;
  return Object.hash(runtimeType,_this.collectionPeriod,_this.facilityId,_this.salesAgentId,_this.customerId);
}

@override
String toString() {
  final _this = this as CollectionKey;
  return 'CollectionKey(collectionPeriod: ${_this.collectionPeriod}, facilityId: ${_this.facilityId}, salesAgentId: ${_this.salesAgentId}, customerId: ${_this.customerId})';
}


}

/// @nodoc
abstract mixin class $CollectionKeyCopyWith<$Res>  {
  factory $CollectionKeyCopyWith(CollectionKey value, $Res Function(CollectionKey) _then) = _$CollectionKeyCopyWithImpl;
@useResult
$Res call({
 CollectionPeriod collectionPeriod, int? facilityId, int? salesAgentId, int? customerId
});


$CollectionPeriodCopyWith<$Res> get collectionPeriod;

}
/// @nodoc
class _$CollectionKeyCopyWithImpl<$Res>
    implements $CollectionKeyCopyWith<$Res> {
  _$CollectionKeyCopyWithImpl(this._self, this._then);

  final CollectionKey _self;
  final $Res Function(CollectionKey) _then;

/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? collectionPeriod = null,Object? facilityId = freezed,Object? salesAgentId = freezed,Object? customerId = freezed,}) {
  return _then(CollectionKey(
collectionPeriod: null == collectionPeriod ? _self.collectionPeriod : collectionPeriod // ignore: cast_nullable_to_non_nullable
as CollectionPeriod,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollectionPeriodCopyWith<$Res> get collectionPeriod {
  
  return $CollectionPeriodCopyWith<$Res>(_self.collectionPeriod, (value) {
    return _then(_self.copyWith(collectionPeriod: value));
  });
}
}


/// Adds pattern-matching-related methods to [CollectionKey].
extension CollectionKeyPatterns on CollectionKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionKey value)  $default,){
final _that = this;
switch (_that) {
case _CollectionKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionKey value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CollectionPeriod collectionPeriod,  int? facilityId,  int? salesAgentId,  int? customerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionKey() when $default != null:
return $default(_that.collectionPeriod,_that.facilityId,_that.salesAgentId,_that.customerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CollectionPeriod collectionPeriod,  int? facilityId,  int? salesAgentId,  int? customerId)  $default,) {final _that = this;
switch (_that) {
case _CollectionKey():
return $default(_that.collectionPeriod,_that.facilityId,_that.salesAgentId,_that.customerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CollectionPeriod collectionPeriod,  int? facilityId,  int? salesAgentId,  int? customerId)?  $default,) {final _that = this;
switch (_that) {
case _CollectionKey() when $default != null:
return $default(_that.collectionPeriod,_that.facilityId,_that.salesAgentId,_that.customerId);case _:
  return null;

}
}

}

/// @nodoc


class _CollectionKey implements CollectionKey {
  const _CollectionKey({this.collectionPeriod = const CollectionPeriod.lastMonth(), this.facilityId, this.salesAgentId, this.customerId});
  

@override@JsonKey() final  CollectionPeriod collectionPeriod;
@override final  int? facilityId;
@override final  int? salesAgentId;
@override final  int? customerId;

/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionKeyCopyWith<_CollectionKey> get copyWith => __$CollectionKeyCopyWithImpl<_CollectionKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionKey&&(identical(other.collectionPeriod, collectionPeriod) || other.collectionPeriod == collectionPeriod)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.salesAgentId, salesAgentId) || other.salesAgentId == salesAgentId)&&(identical(other.customerId, customerId) || other.customerId == customerId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,collectionPeriod,facilityId,salesAgentId,customerId);
}

@override
String toString() {
    return 'CollectionKey(collectionPeriod: $collectionPeriod, facilityId: $facilityId, salesAgentId: $salesAgentId, customerId: $customerId)';
}


}

/// @nodoc
abstract mixin class _$CollectionKeyCopyWith<$Res> implements $CollectionKeyCopyWith<$Res> {
  factory _$CollectionKeyCopyWith(_CollectionKey value, $Res Function(_CollectionKey) _then) = __$CollectionKeyCopyWithImpl;
@override @useResult
$Res call({
 CollectionPeriod collectionPeriod, int? facilityId, int? salesAgentId, int? customerId
});


@override $CollectionPeriodCopyWith<$Res> get collectionPeriod;

}
/// @nodoc
class __$CollectionKeyCopyWithImpl<$Res>
    implements _$CollectionKeyCopyWith<$Res> {
  __$CollectionKeyCopyWithImpl(this._self, this._then);

  final _CollectionKey _self;
  final $Res Function(_CollectionKey) _then;

/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? collectionPeriod = null,Object? facilityId = freezed,Object? salesAgentId = freezed,Object? customerId = freezed,}) {
  return _then(_CollectionKey(
collectionPeriod: null == collectionPeriod ? _self.collectionPeriod : collectionPeriod // ignore: cast_nullable_to_non_nullable
as CollectionPeriod,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CollectionKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollectionPeriodCopyWith<$Res> get collectionPeriod {
  
  return $CollectionPeriodCopyWith<$Res>(_self.collectionPeriod, (value) {
    return _then(_self.copyWith(collectionPeriod: value));
  });
}
}

/// @nodoc
mixin _$CollectionPerformance {

 String? get dso; String? get dsoChange; String? get cei; String? get ceiChange; String? get dueInPeriod; String? get dueCollected; String? get creditSales;/// The range the server used.
 DateTime get start; DateTime get end;/// Receivable month-ends never recorded: figures read there are null (#556).
 List<DateTime> get missingMonthEnds;
/// Create a copy of CollectionPerformance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionPerformanceCopyWith<CollectionPerformance> get copyWith => _$CollectionPerformanceCopyWithImpl<CollectionPerformance>(this as CollectionPerformance, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CollectionPerformance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionPerformance&&(identical(other.dso, _this.dso) || other.dso == _this.dso)&&(identical(other.dsoChange, _this.dsoChange) || other.dsoChange == _this.dsoChange)&&(identical(other.cei, _this.cei) || other.cei == _this.cei)&&(identical(other.ceiChange, _this.ceiChange) || other.ceiChange == _this.ceiChange)&&(identical(other.dueInPeriod, _this.dueInPeriod) || other.dueInPeriod == _this.dueInPeriod)&&(identical(other.dueCollected, _this.dueCollected) || other.dueCollected == _this.dueCollected)&&(identical(other.creditSales, _this.creditSales) || other.creditSales == _this.creditSales)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _this.missingMonthEnds));
}


@override
int get hashCode {
  final _this = this as CollectionPerformance;
  return Object.hash(runtimeType,_this.dso,_this.dsoChange,_this.cei,_this.ceiChange,_this.dueInPeriod,_this.dueCollected,_this.creditSales,_this.start,_this.end,const DeepCollectionEquality().hash(_this.missingMonthEnds));
}

@override
String toString() {
  final _this = this as CollectionPerformance;
  return 'CollectionPerformance(dso: ${_this.dso}, dsoChange: ${_this.dsoChange}, cei: ${_this.cei}, ceiChange: ${_this.ceiChange}, dueInPeriod: ${_this.dueInPeriod}, dueCollected: ${_this.dueCollected}, creditSales: ${_this.creditSales}, start: ${_this.start}, end: ${_this.end}, missingMonthEnds: ${_this.missingMonthEnds})';
}


}

/// @nodoc
abstract mixin class $CollectionPerformanceCopyWith<$Res>  {
  factory $CollectionPerformanceCopyWith(CollectionPerformance value, $Res Function(CollectionPerformance) _then) = _$CollectionPerformanceCopyWithImpl;
@useResult
$Res call({
 String? dso, String? dsoChange, String? cei, String? ceiChange, String? dueInPeriod, String? dueCollected, String? creditSales, DateTime start, DateTime end, List<DateTime> missingMonthEnds
});




}
/// @nodoc
class _$CollectionPerformanceCopyWithImpl<$Res>
    implements $CollectionPerformanceCopyWith<$Res> {
  _$CollectionPerformanceCopyWithImpl(this._self, this._then);

  final CollectionPerformance _self;
  final $Res Function(CollectionPerformance) _then;

/// Create a copy of CollectionPerformance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dso = freezed,Object? dsoChange = freezed,Object? cei = freezed,Object? ceiChange = freezed,Object? dueInPeriod = freezed,Object? dueCollected = freezed,Object? creditSales = freezed,Object? start = null,Object? end = null,Object? missingMonthEnds = null,}) {
  return _then(CollectionPerformance(
dso: freezed == dso ? _self.dso : dso // ignore: cast_nullable_to_non_nullable
as String?,dsoChange: freezed == dsoChange ? _self.dsoChange : dsoChange // ignore: cast_nullable_to_non_nullable
as String?,cei: freezed == cei ? _self.cei : cei // ignore: cast_nullable_to_non_nullable
as String?,ceiChange: freezed == ceiChange ? _self.ceiChange : ceiChange // ignore: cast_nullable_to_non_nullable
as String?,dueInPeriod: freezed == dueInPeriod ? _self.dueInPeriod : dueInPeriod // ignore: cast_nullable_to_non_nullable
as String?,dueCollected: freezed == dueCollected ? _self.dueCollected : dueCollected // ignore: cast_nullable_to_non_nullable
as String?,creditSales: freezed == creditSales ? _self.creditSales : creditSales // ignore: cast_nullable_to_non_nullable
as String?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,missingMonthEnds: null == missingMonthEnds ? _self.missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [CollectionPerformance].
extension CollectionPerformancePatterns on CollectionPerformance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionPerformance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionPerformance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionPerformance value)  $default,){
final _that = this;
switch (_that) {
case _CollectionPerformance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionPerformance value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionPerformance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? dso,  String? dsoChange,  String? cei,  String? ceiChange,  String? dueInPeriod,  String? dueCollected,  String? creditSales,  DateTime start,  DateTime end,  List<DateTime> missingMonthEnds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionPerformance() when $default != null:
return $default(_that.dso,_that.dsoChange,_that.cei,_that.ceiChange,_that.dueInPeriod,_that.dueCollected,_that.creditSales,_that.start,_that.end,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? dso,  String? dsoChange,  String? cei,  String? ceiChange,  String? dueInPeriod,  String? dueCollected,  String? creditSales,  DateTime start,  DateTime end,  List<DateTime> missingMonthEnds)  $default,) {final _that = this;
switch (_that) {
case _CollectionPerformance():
return $default(_that.dso,_that.dsoChange,_that.cei,_that.ceiChange,_that.dueInPeriod,_that.dueCollected,_that.creditSales,_that.start,_that.end,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? dso,  String? dsoChange,  String? cei,  String? ceiChange,  String? dueInPeriod,  String? dueCollected,  String? creditSales,  DateTime start,  DateTime end,  List<DateTime> missingMonthEnds)?  $default,) {final _that = this;
switch (_that) {
case _CollectionPerformance() when $default != null:
return $default(_that.dso,_that.dsoChange,_that.cei,_that.ceiChange,_that.dueInPeriod,_that.dueCollected,_that.creditSales,_that.start,_that.end,_that.missingMonthEnds);case _:
  return null;

}
}

}

/// @nodoc


class _CollectionPerformance implements CollectionPerformance {
  const _CollectionPerformance({required this.dso, required this.dsoChange, required this.cei, required this.ceiChange, required this.dueInPeriod, required this.dueCollected, required this.creditSales, required this.start, required this.end,  List<DateTime> missingMonthEnds = const <DateTime>[]}): _missingMonthEnds = missingMonthEnds;
  

@override final  String? dso;
@override final  String? dsoChange;
@override final  String? cei;
@override final  String? ceiChange;
@override final  String? dueInPeriod;
@override final  String? dueCollected;
@override final  String? creditSales;
/// The range the server used.
@override final  DateTime start;
@override final  DateTime end;
/// Receivable month-ends never recorded: figures read there are null (#556).
 final  List<DateTime> _missingMonthEnds;
/// Receivable month-ends never recorded: figures read there are null (#556).
@override@JsonKey() List<DateTime> get missingMonthEnds {
  if (_missingMonthEnds is EqualUnmodifiableListView) return _missingMonthEnds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingMonthEnds);
}


/// Create a copy of CollectionPerformance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionPerformanceCopyWith<_CollectionPerformance> get copyWith => __$CollectionPerformanceCopyWithImpl<_CollectionPerformance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionPerformance&&(identical(other.dso, dso) || other.dso == dso)&&(identical(other.dsoChange, dsoChange) || other.dsoChange == dsoChange)&&(identical(other.cei, cei) || other.cei == cei)&&(identical(other.ceiChange, ceiChange) || other.ceiChange == ceiChange)&&(identical(other.dueInPeriod, dueInPeriod) || other.dueInPeriod == dueInPeriod)&&(identical(other.dueCollected, dueCollected) || other.dueCollected == dueCollected)&&(identical(other.creditSales, creditSales) || other.creditSales == creditSales)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _missingMonthEnds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dso,dsoChange,cei,ceiChange,dueInPeriod,dueCollected,creditSales,start,end,const DeepCollectionEquality().hash(_missingMonthEnds));
}

@override
String toString() {
    return 'CollectionPerformance(dso: $dso, dsoChange: $dsoChange, cei: $cei, ceiChange: $ceiChange, dueInPeriod: $dueInPeriod, dueCollected: $dueCollected, creditSales: $creditSales, start: $start, end: $end, missingMonthEnds: $missingMonthEnds)';
}


}

/// @nodoc
abstract mixin class _$CollectionPerformanceCopyWith<$Res> implements $CollectionPerformanceCopyWith<$Res> {
  factory _$CollectionPerformanceCopyWith(_CollectionPerformance value, $Res Function(_CollectionPerformance) _then) = __$CollectionPerformanceCopyWithImpl;
@override @useResult
$Res call({
 String? dso, String? dsoChange, String? cei, String? ceiChange, String? dueInPeriod, String? dueCollected, String? creditSales, DateTime start, DateTime end, List<DateTime> missingMonthEnds
});




}
/// @nodoc
class __$CollectionPerformanceCopyWithImpl<$Res>
    implements _$CollectionPerformanceCopyWith<$Res> {
  __$CollectionPerformanceCopyWithImpl(this._self, this._then);

  final _CollectionPerformance _self;
  final $Res Function(_CollectionPerformance) _then;

/// Create a copy of CollectionPerformance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dso = freezed,Object? dsoChange = freezed,Object? cei = freezed,Object? ceiChange = freezed,Object? dueInPeriod = freezed,Object? dueCollected = freezed,Object? creditSales = freezed,Object? start = null,Object? end = null,Object? missingMonthEnds = null,}) {
  return _then(_CollectionPerformance(
dso: freezed == dso ? _self.dso : dso // ignore: cast_nullable_to_non_nullable
as String?,dsoChange: freezed == dsoChange ? _self.dsoChange : dsoChange // ignore: cast_nullable_to_non_nullable
as String?,cei: freezed == cei ? _self.cei : cei // ignore: cast_nullable_to_non_nullable
as String?,ceiChange: freezed == ceiChange ? _self.ceiChange : ceiChange // ignore: cast_nullable_to_non_nullable
as String?,dueInPeriod: freezed == dueInPeriod ? _self.dueInPeriod : dueInPeriod // ignore: cast_nullable_to_non_nullable
as String?,dueCollected: freezed == dueCollected ? _self.dueCollected : dueCollected // ignore: cast_nullable_to_non_nullable
as String?,creditSales: freezed == creditSales ? _self.creditSales : creditSales // ignore: cast_nullable_to_non_nullable
as String?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,missingMonthEnds: null == missingMonthEnds ? _self._missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}


}

// dart format on
