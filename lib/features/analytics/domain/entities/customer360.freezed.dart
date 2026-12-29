// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'customer360.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Customer360Query {

 int get customerId; DateTime get start; DateTime get end;/// The pressed preset, when the dates alone would mean another (#564).
 RangePeriod? get period;/// Null: the server scopes.
 int? get facilityId;
/// Create a copy of Customer360Query
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Customer360QueryCopyWith<Customer360Query> get copyWith => _$Customer360QueryCopyWithImpl<Customer360Query>(this as Customer360Query, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Customer360Query;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer360Query&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId));
}


@override
int get hashCode {
  final _this = this as Customer360Query;
  return Object.hash(runtimeType,_this.customerId,_this.start,_this.end,_this.period,_this.facilityId);
}

@override
String toString() {
  final _this = this as Customer360Query;
  return 'Customer360Query(customerId: ${_this.customerId}, start: ${_this.start}, end: ${_this.end}, period: ${_this.period}, facilityId: ${_this.facilityId})';
}


}

/// @nodoc
abstract mixin class $Customer360QueryCopyWith<$Res>  {
  factory $Customer360QueryCopyWith(Customer360Query value, $Res Function(Customer360Query) _then) = _$Customer360QueryCopyWithImpl;
@useResult
$Res call({
 int customerId, DateTime start, DateTime end, RangePeriod? period, int? facilityId
});




}
/// @nodoc
class _$Customer360QueryCopyWithImpl<$Res>
    implements $Customer360QueryCopyWith<$Res> {
  _$Customer360QueryCopyWithImpl(this._self, this._then);

  final Customer360Query _self;
  final $Res Function(Customer360Query) _then;

/// Create a copy of Customer360Query
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? customerId = null,Object? start = null,Object? end = null,Object? period = freezed,Object? facilityId = freezed,}) {
  return _then(Customer360Query(
customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as RangePeriod?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Customer360Query].
extension Customer360QueryPatterns on Customer360Query {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer360Query value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer360Query() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer360Query value)  $default,){
final _that = this;
switch (_that) {
case _Customer360Query():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer360Query value)?  $default,){
final _that = this;
switch (_that) {
case _Customer360Query() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int customerId,  DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer360Query() when $default != null:
return $default(_that.customerId,_that.start,_that.end,_that.period,_that.facilityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int customerId,  DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId)  $default,) {final _that = this;
switch (_that) {
case _Customer360Query():
return $default(_that.customerId,_that.start,_that.end,_that.period,_that.facilityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int customerId,  DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId)?  $default,) {final _that = this;
switch (_that) {
case _Customer360Query() when $default != null:
return $default(_that.customerId,_that.start,_that.end,_that.period,_that.facilityId);case _:
  return null;

}
}

}

/// @nodoc


class _Customer360Query extends Customer360Query {
  const _Customer360Query({required this.customerId, required this.start, required this.end, this.period, this.facilityId}): super._();
  

@override final  int customerId;
@override final  DateTime start;
@override final  DateTime end;
/// The pressed preset, when the dates alone would mean another (#564).
@override final  RangePeriod? period;
/// Null: the server scopes.
@override final  int? facilityId;

/// Create a copy of Customer360Query
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Customer360QueryCopyWith<_Customer360Query> get copyWith => __$Customer360QueryCopyWithImpl<_Customer360Query>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer360Query&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.period, period) || other.period == period)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,customerId,start,end,period,facilityId);
}

@override
String toString() {
    return 'Customer360Query(customerId: $customerId, start: $start, end: $end, period: $period, facilityId: $facilityId)';
}


}

/// @nodoc
abstract mixin class _$Customer360QueryCopyWith<$Res> implements $Customer360QueryCopyWith<$Res> {
  factory _$Customer360QueryCopyWith(_Customer360Query value, $Res Function(_Customer360Query) _then) = __$Customer360QueryCopyWithImpl;
@override @useResult
$Res call({
 int customerId, DateTime start, DateTime end, RangePeriod? period, int? facilityId
});




}
/// @nodoc
class __$Customer360QueryCopyWithImpl<$Res>
    implements _$Customer360QueryCopyWith<$Res> {
  __$Customer360QueryCopyWithImpl(this._self, this._then);

  final _Customer360Query _self;
  final $Res Function(_Customer360Query) _then;

/// Create a copy of Customer360Query
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? customerId = null,Object? start = null,Object? end = null,Object? period = freezed,Object? facilityId = freezed,}) {
  return _then(_Customer360Query(
customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as RangePeriod?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$Customer360Sales {

/// By wire measure key: `net_sales`, `refunds`, `collected`,
/// `gross_margin`, `margin_pct`, `cost_coverage`.
 Map<String, String?> get values;/// Against the previous period, by measure key; empty without one.
 Map<String, String?> get change;
/// Create a copy of Customer360Sales
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Customer360SalesCopyWith<Customer360Sales> get copyWith => _$Customer360SalesCopyWithImpl<Customer360Sales>(this as Customer360Sales, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Customer360Sales;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer360Sales&&const DeepCollectionEquality().equals(other.values, _this.values)&&const DeepCollectionEquality().equals(other.change, _this.change));
}


@override
int get hashCode {
  final _this = this as Customer360Sales;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.values),const DeepCollectionEquality().hash(_this.change));
}

@override
String toString() {
  final _this = this as Customer360Sales;
  return 'Customer360Sales(values: ${_this.values}, change: ${_this.change})';
}


}

/// @nodoc
abstract mixin class $Customer360SalesCopyWith<$Res>  {
  factory $Customer360SalesCopyWith(Customer360Sales value, $Res Function(Customer360Sales) _then) = _$Customer360SalesCopyWithImpl;
@useResult
$Res call({
 Map<String, String?> values, Map<String, String?> change
});




}
/// @nodoc
class _$Customer360SalesCopyWithImpl<$Res>
    implements $Customer360SalesCopyWith<$Res> {
  _$Customer360SalesCopyWithImpl(this._self, this._then);

  final Customer360Sales _self;
  final $Res Function(Customer360Sales) _then;

/// Create a copy of Customer360Sales
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? values = null,Object? change = null,}) {
  return _then(Customer360Sales(
values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,
  ));
}

}


/// Adds pattern-matching-related methods to [Customer360Sales].
extension Customer360SalesPatterns on Customer360Sales {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer360Sales value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer360Sales() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer360Sales value)  $default,){
final _that = this;
switch (_that) {
case _Customer360Sales():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer360Sales value)?  $default,){
final _that = this;
switch (_that) {
case _Customer360Sales() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, String?> values,  Map<String, String?> change)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer360Sales() when $default != null:
return $default(_that.values,_that.change);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, String?> values,  Map<String, String?> change)  $default,) {final _that = this;
switch (_that) {
case _Customer360Sales():
return $default(_that.values,_that.change);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, String?> values,  Map<String, String?> change)?  $default,) {final _that = this;
switch (_that) {
case _Customer360Sales() when $default != null:
return $default(_that.values,_that.change);case _:
  return null;

}
}

}

/// @nodoc


class _Customer360Sales extends Customer360Sales {
  const _Customer360Sales({required  Map<String, String?> values, required  Map<String, String?> change}): _values = values,_change = change,super._();
  

/// By wire measure key: `net_sales`, `refunds`, `collected`,
/// `gross_margin`, `margin_pct`, `cost_coverage`.
 final  Map<String, String?> _values;
/// By wire measure key: `net_sales`, `refunds`, `collected`,
/// `gross_margin`, `margin_pct`, `cost_coverage`.
@override Map<String, String?> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}

/// Against the previous period, by measure key; empty without one.
 final  Map<String, String?> _change;
/// Against the previous period, by measure key; empty without one.
@override Map<String, String?> get change {
  if (_change is EqualUnmodifiableMapView) return _change;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_change);
}


/// Create a copy of Customer360Sales
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Customer360SalesCopyWith<_Customer360Sales> get copyWith => __$Customer360SalesCopyWithImpl<_Customer360Sales>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer360Sales&&const DeepCollectionEquality().equals(other.values, _values)&&const DeepCollectionEquality().equals(other.change, _change));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_values),const DeepCollectionEquality().hash(_change));
}

@override
String toString() {
    return 'Customer360Sales(values: $values, change: $change)';
}


}

/// @nodoc
abstract mixin class _$Customer360SalesCopyWith<$Res> implements $Customer360SalesCopyWith<$Res> {
  factory _$Customer360SalesCopyWith(_Customer360Sales value, $Res Function(_Customer360Sales) _then) = __$Customer360SalesCopyWithImpl;
@override @useResult
$Res call({
 Map<String, String?> values, Map<String, String?> change
});




}
/// @nodoc
class __$Customer360SalesCopyWithImpl<$Res>
    implements _$Customer360SalesCopyWith<$Res> {
  __$Customer360SalesCopyWithImpl(this._self, this._then);

  final _Customer360Sales _self;
  final $Res Function(_Customer360Sales) _then;

/// Create a copy of Customer360Sales
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? values = null,Object? change = null,}) {
  return _then(_Customer360Sales(
values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,change: null == change ? _self._change : change // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,
  ));
}


}

/// @nodoc
mixin _$Customer360Aging {

/// The day the server read the balance at (its definition's end).
 DateTime get day;/// The ranges sent, in [AgingBucket] order, with their balance.
 Map<AgingBucket, String?> get ranges;/// Each range's share, only where the server sent it.
 Map<AgingBucket, String?> get shares; String? get receivable; String? get current; String? get overdue;
/// Create a copy of Customer360Aging
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Customer360AgingCopyWith<Customer360Aging> get copyWith => _$Customer360AgingCopyWithImpl<Customer360Aging>(this as Customer360Aging, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Customer360Aging;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer360Aging&&(identical(other.day, _this.day) || other.day == _this.day)&&const DeepCollectionEquality().equals(other.ranges, _this.ranges)&&const DeepCollectionEquality().equals(other.shares, _this.shares)&&(identical(other.receivable, _this.receivable) || other.receivable == _this.receivable)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.overdue, _this.overdue) || other.overdue == _this.overdue));
}


@override
int get hashCode {
  final _this = this as Customer360Aging;
  return Object.hash(runtimeType,_this.day,const DeepCollectionEquality().hash(_this.ranges),const DeepCollectionEquality().hash(_this.shares),_this.receivable,_this.current,_this.overdue);
}

@override
String toString() {
  final _this = this as Customer360Aging;
  return 'Customer360Aging(day: ${_this.day}, ranges: ${_this.ranges}, shares: ${_this.shares}, receivable: ${_this.receivable}, current: ${_this.current}, overdue: ${_this.overdue})';
}


}

/// @nodoc
abstract mixin class $Customer360AgingCopyWith<$Res>  {
  factory $Customer360AgingCopyWith(Customer360Aging value, $Res Function(Customer360Aging) _then) = _$Customer360AgingCopyWithImpl;
@useResult
$Res call({
 DateTime day, Map<AgingBucket, String?> ranges, Map<AgingBucket, String?> shares, String? receivable, String? current, String? overdue
});




}
/// @nodoc
class _$Customer360AgingCopyWithImpl<$Res>
    implements $Customer360AgingCopyWith<$Res> {
  _$Customer360AgingCopyWithImpl(this._self, this._then);

  final Customer360Aging _self;
  final $Res Function(Customer360Aging) _then;

/// Create a copy of Customer360Aging
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? ranges = null,Object? shares = null,Object? receivable = freezed,Object? current = freezed,Object? overdue = freezed,}) {
  return _then(Customer360Aging(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,ranges: null == ranges ? _self.ranges : ranges // ignore: cast_nullable_to_non_nullable
as Map<AgingBucket, String?>,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as Map<AgingBucket, String?>,receivable: freezed == receivable ? _self.receivable : receivable // ignore: cast_nullable_to_non_nullable
as String?,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,overdue: freezed == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Customer360Aging].
extension Customer360AgingPatterns on Customer360Aging {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer360Aging value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer360Aging() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer360Aging value)  $default,){
final _that = this;
switch (_that) {
case _Customer360Aging():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer360Aging value)?  $default,){
final _that = this;
switch (_that) {
case _Customer360Aging() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  Map<AgingBucket, String?> ranges,  Map<AgingBucket, String?> shares,  String? receivable,  String? current,  String? overdue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer360Aging() when $default != null:
return $default(_that.day,_that.ranges,_that.shares,_that.receivable,_that.current,_that.overdue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  Map<AgingBucket, String?> ranges,  Map<AgingBucket, String?> shares,  String? receivable,  String? current,  String? overdue)  $default,) {final _that = this;
switch (_that) {
case _Customer360Aging():
return $default(_that.day,_that.ranges,_that.shares,_that.receivable,_that.current,_that.overdue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  Map<AgingBucket, String?> ranges,  Map<AgingBucket, String?> shares,  String? receivable,  String? current,  String? overdue)?  $default,) {final _that = this;
switch (_that) {
case _Customer360Aging() when $default != null:
return $default(_that.day,_that.ranges,_that.shares,_that.receivable,_that.current,_that.overdue);case _:
  return null;

}
}

}

/// @nodoc


class _Customer360Aging implements Customer360Aging {
  const _Customer360Aging({required this.day, required  Map<AgingBucket, String?> ranges, required  Map<AgingBucket, String?> shares, required this.receivable, required this.current, required this.overdue}): _ranges = ranges,_shares = shares;
  

/// The day the server read the balance at (its definition's end).
@override final  DateTime day;
/// The ranges sent, in [AgingBucket] order, with their balance.
 final  Map<AgingBucket, String?> _ranges;
/// The ranges sent, in [AgingBucket] order, with their balance.
@override Map<AgingBucket, String?> get ranges {
  if (_ranges is EqualUnmodifiableMapView) return _ranges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ranges);
}

/// Each range's share, only where the server sent it.
 final  Map<AgingBucket, String?> _shares;
/// Each range's share, only where the server sent it.
@override Map<AgingBucket, String?> get shares {
  if (_shares is EqualUnmodifiableMapView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_shares);
}

@override final  String? receivable;
@override final  String? current;
@override final  String? overdue;

/// Create a copy of Customer360Aging
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Customer360AgingCopyWith<_Customer360Aging> get copyWith => __$Customer360AgingCopyWithImpl<_Customer360Aging>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer360Aging&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.ranges, _ranges)&&const DeepCollectionEquality().equals(other.shares, _shares)&&(identical(other.receivable, receivable) || other.receivable == receivable)&&(identical(other.current, current) || other.current == current)&&(identical(other.overdue, overdue) || other.overdue == overdue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,const DeepCollectionEquality().hash(_ranges),const DeepCollectionEquality().hash(_shares),receivable,current,overdue);
}

@override
String toString() {
    return 'Customer360Aging(day: $day, ranges: $ranges, shares: $shares, receivable: $receivable, current: $current, overdue: $overdue)';
}


}

/// @nodoc
abstract mixin class _$Customer360AgingCopyWith<$Res> implements $Customer360AgingCopyWith<$Res> {
  factory _$Customer360AgingCopyWith(_Customer360Aging value, $Res Function(_Customer360Aging) _then) = __$Customer360AgingCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, Map<AgingBucket, String?> ranges, Map<AgingBucket, String?> shares, String? receivable, String? current, String? overdue
});




}
/// @nodoc
class __$Customer360AgingCopyWithImpl<$Res>
    implements _$Customer360AgingCopyWith<$Res> {
  __$Customer360AgingCopyWithImpl(this._self, this._then);

  final _Customer360Aging _self;
  final $Res Function(_Customer360Aging) _then;

/// Create a copy of Customer360Aging
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? ranges = null,Object? shares = null,Object? receivable = freezed,Object? current = freezed,Object? overdue = freezed,}) {
  return _then(_Customer360Aging(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,ranges: null == ranges ? _self._ranges : ranges // ignore: cast_nullable_to_non_nullable
as Map<AgingBucket, String?>,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as Map<AgingBucket, String?>,receivable: freezed == receivable ? _self.receivable : receivable // ignore: cast_nullable_to_non_nullable
as String?,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,overdue: freezed == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CustomerTopProduct {

 int? get productId; String? get code; String get name; String? get netSales; String? get units;
/// Create a copy of CustomerTopProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerTopProductCopyWith<CustomerTopProduct> get copyWith => _$CustomerTopProductCopyWithImpl<CustomerTopProduct>(this as CustomerTopProduct, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CustomerTopProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerTopProduct&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.netSales, _this.netSales) || other.netSales == _this.netSales)&&(identical(other.units, _this.units) || other.units == _this.units));
}


@override
int get hashCode {
  final _this = this as CustomerTopProduct;
  return Object.hash(runtimeType,_this.productId,_this.code,_this.name,_this.netSales,_this.units);
}

@override
String toString() {
  final _this = this as CustomerTopProduct;
  return 'CustomerTopProduct(productId: ${_this.productId}, code: ${_this.code}, name: ${_this.name}, netSales: ${_this.netSales}, units: ${_this.units})';
}


}

/// @nodoc
abstract mixin class $CustomerTopProductCopyWith<$Res>  {
  factory $CustomerTopProductCopyWith(CustomerTopProduct value, $Res Function(CustomerTopProduct) _then) = _$CustomerTopProductCopyWithImpl;
@useResult
$Res call({
 int? productId, String? code, String name, String? netSales, String? units
});




}
/// @nodoc
class _$CustomerTopProductCopyWithImpl<$Res>
    implements $CustomerTopProductCopyWith<$Res> {
  _$CustomerTopProductCopyWithImpl(this._self, this._then);

  final CustomerTopProduct _self;
  final $Res Function(CustomerTopProduct) _then;

/// Create a copy of CustomerTopProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = freezed,Object? code = freezed,Object? name = null,Object? netSales = freezed,Object? units = freezed,}) {
  return _then(CustomerTopProduct(
productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,netSales: freezed == netSales ? _self.netSales : netSales // ignore: cast_nullable_to_non_nullable
as String?,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerTopProduct].
extension CustomerTopProductPatterns on CustomerTopProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerTopProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerTopProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerTopProduct value)  $default,){
final _that = this;
switch (_that) {
case _CustomerTopProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerTopProduct value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerTopProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? productId,  String? code,  String name,  String? netSales,  String? units)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerTopProduct() when $default != null:
return $default(_that.productId,_that.code,_that.name,_that.netSales,_that.units);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? productId,  String? code,  String name,  String? netSales,  String? units)  $default,) {final _that = this;
switch (_that) {
case _CustomerTopProduct():
return $default(_that.productId,_that.code,_that.name,_that.netSales,_that.units);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? productId,  String? code,  String name,  String? netSales,  String? units)?  $default,) {final _that = this;
switch (_that) {
case _CustomerTopProduct() when $default != null:
return $default(_that.productId,_that.code,_that.name,_that.netSales,_that.units);case _:
  return null;

}
}

}

/// @nodoc


class _CustomerTopProduct implements CustomerTopProduct {
  const _CustomerTopProduct({required this.productId, required this.code, required this.name, required this.netSales, required this.units});
  

@override final  int? productId;
@override final  String? code;
@override final  String name;
@override final  String? netSales;
@override final  String? units;

/// Create a copy of CustomerTopProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerTopProductCopyWith<_CustomerTopProduct> get copyWith => __$CustomerTopProductCopyWithImpl<_CustomerTopProduct>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerTopProduct&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.netSales, netSales) || other.netSales == netSales)&&(identical(other.units, units) || other.units == units));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,code,name,netSales,units);
}

@override
String toString() {
    return 'CustomerTopProduct(productId: $productId, code: $code, name: $name, netSales: $netSales, units: $units)';
}


}

/// @nodoc
abstract mixin class _$CustomerTopProductCopyWith<$Res> implements $CustomerTopProductCopyWith<$Res> {
  factory _$CustomerTopProductCopyWith(_CustomerTopProduct value, $Res Function(_CustomerTopProduct) _then) = __$CustomerTopProductCopyWithImpl;
@override @useResult
$Res call({
 int? productId, String? code, String name, String? netSales, String? units
});




}
/// @nodoc
class __$CustomerTopProductCopyWithImpl<$Res>
    implements _$CustomerTopProductCopyWith<$Res> {
  __$CustomerTopProductCopyWithImpl(this._self, this._then);

  final _CustomerTopProduct _self;
  final $Res Function(_CustomerTopProduct) _then;

/// Create a copy of CustomerTopProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = freezed,Object? code = freezed,Object? name = null,Object? netSales = freezed,Object? units = freezed,}) {
  return _then(_CustomerTopProduct(
productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,netSales: freezed == netSales ? _self.netSales : netSales // ignore: cast_nullable_to_non_nullable
as String?,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Customer360TopProducts {

 List<CustomerTopProduct> get items; String? get others; String? get othersUnits;
/// Create a copy of Customer360TopProducts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Customer360TopProductsCopyWith<Customer360TopProducts> get copyWith => _$Customer360TopProductsCopyWithImpl<Customer360TopProducts>(this as Customer360TopProducts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Customer360TopProducts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer360TopProducts&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.others, _this.others) || other.others == _this.others)&&(identical(other.othersUnits, _this.othersUnits) || other.othersUnits == _this.othersUnits));
}


@override
int get hashCode {
  final _this = this as Customer360TopProducts;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.others,_this.othersUnits);
}

@override
String toString() {
  final _this = this as Customer360TopProducts;
  return 'Customer360TopProducts(items: ${_this.items}, others: ${_this.others}, othersUnits: ${_this.othersUnits})';
}


}

/// @nodoc
abstract mixin class $Customer360TopProductsCopyWith<$Res>  {
  factory $Customer360TopProductsCopyWith(Customer360TopProducts value, $Res Function(Customer360TopProducts) _then) = _$Customer360TopProductsCopyWithImpl;
@useResult
$Res call({
 List<CustomerTopProduct> items, String? others, String? othersUnits
});




}
/// @nodoc
class _$Customer360TopProductsCopyWithImpl<$Res>
    implements $Customer360TopProductsCopyWith<$Res> {
  _$Customer360TopProductsCopyWithImpl(this._self, this._then);

  final Customer360TopProducts _self;
  final $Res Function(Customer360TopProducts) _then;

/// Create a copy of Customer360TopProducts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? others = freezed,Object? othersUnits = freezed,}) {
  return _then(Customer360TopProducts(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CustomerTopProduct>,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as String?,othersUnits: freezed == othersUnits ? _self.othersUnits : othersUnits // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Customer360TopProducts].
extension Customer360TopProductsPatterns on Customer360TopProducts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer360TopProducts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer360TopProducts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer360TopProducts value)  $default,){
final _that = this;
switch (_that) {
case _Customer360TopProducts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer360TopProducts value)?  $default,){
final _that = this;
switch (_that) {
case _Customer360TopProducts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CustomerTopProduct> items,  String? others,  String? othersUnits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer360TopProducts() when $default != null:
return $default(_that.items,_that.others,_that.othersUnits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CustomerTopProduct> items,  String? others,  String? othersUnits)  $default,) {final _that = this;
switch (_that) {
case _Customer360TopProducts():
return $default(_that.items,_that.others,_that.othersUnits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CustomerTopProduct> items,  String? others,  String? othersUnits)?  $default,) {final _that = this;
switch (_that) {
case _Customer360TopProducts() when $default != null:
return $default(_that.items,_that.others,_that.othersUnits);case _:
  return null;

}
}

}

/// @nodoc


class _Customer360TopProducts implements Customer360TopProducts {
  const _Customer360TopProducts({required  List<CustomerTopProduct> items, required this.others, required this.othersUnits}): _items = items;
  

 final  List<CustomerTopProduct> _items;
@override List<CustomerTopProduct> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? others;
@override final  String? othersUnits;

/// Create a copy of Customer360TopProducts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Customer360TopProductsCopyWith<_Customer360TopProducts> get copyWith => __$Customer360TopProductsCopyWithImpl<_Customer360TopProducts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer360TopProducts&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.others, others) || other.others == others)&&(identical(other.othersUnits, othersUnits) || other.othersUnits == othersUnits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),others,othersUnits);
}

@override
String toString() {
    return 'Customer360TopProducts(items: $items, others: $others, othersUnits: $othersUnits)';
}


}

/// @nodoc
abstract mixin class _$Customer360TopProductsCopyWith<$Res> implements $Customer360TopProductsCopyWith<$Res> {
  factory _$Customer360TopProductsCopyWith(_Customer360TopProducts value, $Res Function(_Customer360TopProducts) _then) = __$Customer360TopProductsCopyWithImpl;
@override @useResult
$Res call({
 List<CustomerTopProduct> items, String? others, String? othersUnits
});




}
/// @nodoc
class __$Customer360TopProductsCopyWithImpl<$Res>
    implements _$Customer360TopProductsCopyWith<$Res> {
  __$Customer360TopProductsCopyWithImpl(this._self, this._then);

  final _Customer360TopProducts _self;
  final $Res Function(_Customer360TopProducts) _then;

/// Create a copy of Customer360TopProducts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? others = freezed,Object? othersUnits = freezed,}) {
  return _then(_Customer360TopProducts(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CustomerTopProduct>,others: freezed == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as String?,othersUnits: freezed == othersUnits ? _self.othersUnits : othersUnits // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Customer360 {

 DateTime get asOf; int get customerId; String get customerName; DateTime get start; DateTime get end; Customer360Sales? get sales; Customer360Aging? get aging; Customer360TopProducts? get topProducts; DateTime? get lastPurchase; String? get ordersPerMonth;/// Null with fewer than two orders in the 12 months.
 String? get daysBetweenOrders;/// Company-wide, whatever the user's branch scope, at [Customer360Aging.day].
 String? get creditLimit; String? get creditUtilization;/// What the customer owes across every branch, the balance
/// [creditUtilization] reads; a branch's balance can be less.
 String? get owedCompany;/// Receivable month-ends never recorded: figures read there are null (#556).
 List<DateTime> get missingMonthEnds;
/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Customer360CopyWith<Customer360> get copyWith => _$Customer360CopyWithImpl<Customer360>(this as Customer360, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Customer360;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer360&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.customerName, _this.customerName) || other.customerName == _this.customerName)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.sales, _this.sales) || other.sales == _this.sales)&&(identical(other.aging, _this.aging) || other.aging == _this.aging)&&(identical(other.topProducts, _this.topProducts) || other.topProducts == _this.topProducts)&&(identical(other.lastPurchase, _this.lastPurchase) || other.lastPurchase == _this.lastPurchase)&&(identical(other.ordersPerMonth, _this.ordersPerMonth) || other.ordersPerMonth == _this.ordersPerMonth)&&(identical(other.daysBetweenOrders, _this.daysBetweenOrders) || other.daysBetweenOrders == _this.daysBetweenOrders)&&(identical(other.creditLimit, _this.creditLimit) || other.creditLimit == _this.creditLimit)&&(identical(other.creditUtilization, _this.creditUtilization) || other.creditUtilization == _this.creditUtilization)&&(identical(other.owedCompany, _this.owedCompany) || other.owedCompany == _this.owedCompany)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _this.missingMonthEnds));
}


@override
int get hashCode {
  final _this = this as Customer360;
  return Object.hash(runtimeType,_this.asOf,_this.customerId,_this.customerName,_this.start,_this.end,_this.sales,_this.aging,_this.topProducts,_this.lastPurchase,_this.ordersPerMonth,_this.daysBetweenOrders,_this.creditLimit,_this.creditUtilization,_this.owedCompany,const DeepCollectionEquality().hash(_this.missingMonthEnds));
}

@override
String toString() {
  final _this = this as Customer360;
  return 'Customer360(asOf: ${_this.asOf}, customerId: ${_this.customerId}, customerName: ${_this.customerName}, start: ${_this.start}, end: ${_this.end}, sales: ${_this.sales}, aging: ${_this.aging}, topProducts: ${_this.topProducts}, lastPurchase: ${_this.lastPurchase}, ordersPerMonth: ${_this.ordersPerMonth}, daysBetweenOrders: ${_this.daysBetweenOrders}, creditLimit: ${_this.creditLimit}, creditUtilization: ${_this.creditUtilization}, owedCompany: ${_this.owedCompany}, missingMonthEnds: ${_this.missingMonthEnds})';
}


}

/// @nodoc
abstract mixin class $Customer360CopyWith<$Res>  {
  factory $Customer360CopyWith(Customer360 value, $Res Function(Customer360) _then) = _$Customer360CopyWithImpl;
@useResult
$Res call({
 DateTime asOf, int customerId, String customerName, DateTime start, DateTime end, Customer360Sales? sales, Customer360Aging? aging, Customer360TopProducts? topProducts, DateTime? lastPurchase, String? ordersPerMonth, String? daysBetweenOrders, String? creditLimit, String? creditUtilization, String? owedCompany, List<DateTime> missingMonthEnds
});


$Customer360SalesCopyWith<$Res>? get sales;$Customer360AgingCopyWith<$Res>? get aging;$Customer360TopProductsCopyWith<$Res>? get topProducts;

}
/// @nodoc
class _$Customer360CopyWithImpl<$Res>
    implements $Customer360CopyWith<$Res> {
  _$Customer360CopyWithImpl(this._self, this._then);

  final Customer360 _self;
  final $Res Function(Customer360) _then;

/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asOf = null,Object? customerId = null,Object? customerName = null,Object? start = null,Object? end = null,Object? sales = freezed,Object? aging = freezed,Object? topProducts = freezed,Object? lastPurchase = freezed,Object? ordersPerMonth = freezed,Object? daysBetweenOrders = freezed,Object? creditLimit = freezed,Object? creditUtilization = freezed,Object? owedCompany = freezed,Object? missingMonthEnds = null,}) {
  return _then(Customer360(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as Customer360Sales?,aging: freezed == aging ? _self.aging : aging // ignore: cast_nullable_to_non_nullable
as Customer360Aging?,topProducts: freezed == topProducts ? _self.topProducts : topProducts // ignore: cast_nullable_to_non_nullable
as Customer360TopProducts?,lastPurchase: freezed == lastPurchase ? _self.lastPurchase : lastPurchase // ignore: cast_nullable_to_non_nullable
as DateTime?,ordersPerMonth: freezed == ordersPerMonth ? _self.ordersPerMonth : ordersPerMonth // ignore: cast_nullable_to_non_nullable
as String?,daysBetweenOrders: freezed == daysBetweenOrders ? _self.daysBetweenOrders : daysBetweenOrders // ignore: cast_nullable_to_non_nullable
as String?,creditLimit: freezed == creditLimit ? _self.creditLimit : creditLimit // ignore: cast_nullable_to_non_nullable
as String?,creditUtilization: freezed == creditUtilization ? _self.creditUtilization : creditUtilization // ignore: cast_nullable_to_non_nullable
as String?,owedCompany: freezed == owedCompany ? _self.owedCompany : owedCompany // ignore: cast_nullable_to_non_nullable
as String?,missingMonthEnds: null == missingMonthEnds ? _self.missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}
/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360SalesCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $Customer360SalesCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360AgingCopyWith<$Res>? get aging {
    if (_self.aging == null) {
    return null;
  }

  return $Customer360AgingCopyWith<$Res>(_self.aging!, (value) {
    return _then(_self.copyWith(aging: value));
  });
}/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360TopProductsCopyWith<$Res>? get topProducts {
    if (_self.topProducts == null) {
    return null;
  }

  return $Customer360TopProductsCopyWith<$Res>(_self.topProducts!, (value) {
    return _then(_self.copyWith(topProducts: value));
  });
}
}


/// Adds pattern-matching-related methods to [Customer360].
extension Customer360Patterns on Customer360 {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer360 value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer360() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer360 value)  $default,){
final _that = this;
switch (_that) {
case _Customer360():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer360 value)?  $default,){
final _that = this;
switch (_that) {
case _Customer360() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime asOf,  int customerId,  String customerName,  DateTime start,  DateTime end,  Customer360Sales? sales,  Customer360Aging? aging,  Customer360TopProducts? topProducts,  DateTime? lastPurchase,  String? ordersPerMonth,  String? daysBetweenOrders,  String? creditLimit,  String? creditUtilization,  String? owedCompany,  List<DateTime> missingMonthEnds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer360() when $default != null:
return $default(_that.asOf,_that.customerId,_that.customerName,_that.start,_that.end,_that.sales,_that.aging,_that.topProducts,_that.lastPurchase,_that.ordersPerMonth,_that.daysBetweenOrders,_that.creditLimit,_that.creditUtilization,_that.owedCompany,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime asOf,  int customerId,  String customerName,  DateTime start,  DateTime end,  Customer360Sales? sales,  Customer360Aging? aging,  Customer360TopProducts? topProducts,  DateTime? lastPurchase,  String? ordersPerMonth,  String? daysBetweenOrders,  String? creditLimit,  String? creditUtilization,  String? owedCompany,  List<DateTime> missingMonthEnds)  $default,) {final _that = this;
switch (_that) {
case _Customer360():
return $default(_that.asOf,_that.customerId,_that.customerName,_that.start,_that.end,_that.sales,_that.aging,_that.topProducts,_that.lastPurchase,_that.ordersPerMonth,_that.daysBetweenOrders,_that.creditLimit,_that.creditUtilization,_that.owedCompany,_that.missingMonthEnds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime asOf,  int customerId,  String customerName,  DateTime start,  DateTime end,  Customer360Sales? sales,  Customer360Aging? aging,  Customer360TopProducts? topProducts,  DateTime? lastPurchase,  String? ordersPerMonth,  String? daysBetweenOrders,  String? creditLimit,  String? creditUtilization,  String? owedCompany,  List<DateTime> missingMonthEnds)?  $default,) {final _that = this;
switch (_that) {
case _Customer360() when $default != null:
return $default(_that.asOf,_that.customerId,_that.customerName,_that.start,_that.end,_that.sales,_that.aging,_that.topProducts,_that.lastPurchase,_that.ordersPerMonth,_that.daysBetweenOrders,_that.creditLimit,_that.creditUtilization,_that.owedCompany,_that.missingMonthEnds);case _:
  return null;

}
}

}

/// @nodoc


class _Customer360 implements Customer360 {
  const _Customer360({required this.asOf, required this.customerId, required this.customerName, required this.start, required this.end, required this.sales, required this.aging, required this.topProducts, required this.lastPurchase, required this.ordersPerMonth, required this.daysBetweenOrders, required this.creditLimit, required this.creditUtilization, required this.owedCompany,  List<DateTime> missingMonthEnds = const <DateTime>[]}): _missingMonthEnds = missingMonthEnds;
  

@override final  DateTime asOf;
@override final  int customerId;
@override final  String customerName;
@override final  DateTime start;
@override final  DateTime end;
@override final  Customer360Sales? sales;
@override final  Customer360Aging? aging;
@override final  Customer360TopProducts? topProducts;
@override final  DateTime? lastPurchase;
@override final  String? ordersPerMonth;
/// Null with fewer than two orders in the 12 months.
@override final  String? daysBetweenOrders;
/// Company-wide, whatever the user's branch scope, at [Customer360Aging.day].
@override final  String? creditLimit;
@override final  String? creditUtilization;
/// What the customer owes across every branch, the balance
/// [creditUtilization] reads; a branch's balance can be less.
@override final  String? owedCompany;
/// Receivable month-ends never recorded: figures read there are null (#556).
 final  List<DateTime> _missingMonthEnds;
/// Receivable month-ends never recorded: figures read there are null (#556).
@override@JsonKey() List<DateTime> get missingMonthEnds {
  if (_missingMonthEnds is EqualUnmodifiableListView) return _missingMonthEnds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingMonthEnds);
}


/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Customer360CopyWith<_Customer360> get copyWith => __$Customer360CopyWithImpl<_Customer360>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer360&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.sales, sales) || other.sales == sales)&&(identical(other.aging, aging) || other.aging == aging)&&(identical(other.topProducts, topProducts) || other.topProducts == topProducts)&&(identical(other.lastPurchase, lastPurchase) || other.lastPurchase == lastPurchase)&&(identical(other.ordersPerMonth, ordersPerMonth) || other.ordersPerMonth == ordersPerMonth)&&(identical(other.daysBetweenOrders, daysBetweenOrders) || other.daysBetweenOrders == daysBetweenOrders)&&(identical(other.creditLimit, creditLimit) || other.creditLimit == creditLimit)&&(identical(other.creditUtilization, creditUtilization) || other.creditUtilization == creditUtilization)&&(identical(other.owedCompany, owedCompany) || other.owedCompany == owedCompany)&&const DeepCollectionEquality().equals(other.missingMonthEnds, _missingMonthEnds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,asOf,customerId,customerName,start,end,sales,aging,topProducts,lastPurchase,ordersPerMonth,daysBetweenOrders,creditLimit,creditUtilization,owedCompany,const DeepCollectionEquality().hash(_missingMonthEnds));
}

@override
String toString() {
    return 'Customer360(asOf: $asOf, customerId: $customerId, customerName: $customerName, start: $start, end: $end, sales: $sales, aging: $aging, topProducts: $topProducts, lastPurchase: $lastPurchase, ordersPerMonth: $ordersPerMonth, daysBetweenOrders: $daysBetweenOrders, creditLimit: $creditLimit, creditUtilization: $creditUtilization, owedCompany: $owedCompany, missingMonthEnds: $missingMonthEnds)';
}


}

/// @nodoc
abstract mixin class _$Customer360CopyWith<$Res> implements $Customer360CopyWith<$Res> {
  factory _$Customer360CopyWith(_Customer360 value, $Res Function(_Customer360) _then) = __$Customer360CopyWithImpl;
@override @useResult
$Res call({
 DateTime asOf, int customerId, String customerName, DateTime start, DateTime end, Customer360Sales? sales, Customer360Aging? aging, Customer360TopProducts? topProducts, DateTime? lastPurchase, String? ordersPerMonth, String? daysBetweenOrders, String? creditLimit, String? creditUtilization, String? owedCompany, List<DateTime> missingMonthEnds
});


@override $Customer360SalesCopyWith<$Res>? get sales;@override $Customer360AgingCopyWith<$Res>? get aging;@override $Customer360TopProductsCopyWith<$Res>? get topProducts;

}
/// @nodoc
class __$Customer360CopyWithImpl<$Res>
    implements _$Customer360CopyWith<$Res> {
  __$Customer360CopyWithImpl(this._self, this._then);

  final _Customer360 _self;
  final $Res Function(_Customer360) _then;

/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asOf = null,Object? customerId = null,Object? customerName = null,Object? start = null,Object? end = null,Object? sales = freezed,Object? aging = freezed,Object? topProducts = freezed,Object? lastPurchase = freezed,Object? ordersPerMonth = freezed,Object? daysBetweenOrders = freezed,Object? creditLimit = freezed,Object? creditUtilization = freezed,Object? owedCompany = freezed,Object? missingMonthEnds = null,}) {
  return _then(_Customer360(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as Customer360Sales?,aging: freezed == aging ? _self.aging : aging // ignore: cast_nullable_to_non_nullable
as Customer360Aging?,topProducts: freezed == topProducts ? _self.topProducts : topProducts // ignore: cast_nullable_to_non_nullable
as Customer360TopProducts?,lastPurchase: freezed == lastPurchase ? _self.lastPurchase : lastPurchase // ignore: cast_nullable_to_non_nullable
as DateTime?,ordersPerMonth: freezed == ordersPerMonth ? _self.ordersPerMonth : ordersPerMonth // ignore: cast_nullable_to_non_nullable
as String?,daysBetweenOrders: freezed == daysBetweenOrders ? _self.daysBetweenOrders : daysBetweenOrders // ignore: cast_nullable_to_non_nullable
as String?,creditLimit: freezed == creditLimit ? _self.creditLimit : creditLimit // ignore: cast_nullable_to_non_nullable
as String?,creditUtilization: freezed == creditUtilization ? _self.creditUtilization : creditUtilization // ignore: cast_nullable_to_non_nullable
as String?,owedCompany: freezed == owedCompany ? _self.owedCompany : owedCompany // ignore: cast_nullable_to_non_nullable
as String?,missingMonthEnds: null == missingMonthEnds ? _self._missingMonthEnds : missingMonthEnds // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}

/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360SalesCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $Customer360SalesCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360AgingCopyWith<$Res>? get aging {
    if (_self.aging == null) {
    return null;
  }

  return $Customer360AgingCopyWith<$Res>(_self.aging!, (value) {
    return _then(_self.copyWith(aging: value));
  });
}/// Create a copy of Customer360
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$Customer360TopProductsCopyWith<$Res>? get topProducts {
    if (_self.topProducts == null) {
    return null;
  }

  return $Customer360TopProductsCopyWith<$Res>(_self.topProducts!, (value) {
    return _then(_self.copyWith(topProducts: value));
  });
}
}

// dart format on
