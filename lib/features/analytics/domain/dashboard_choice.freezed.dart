// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_choice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DashboardChoice {

 PeriodChoice get period; DashboardComparison get comparison;/// Null means every facility the user may see; ignored for scoped users.
 int? get facilityId;
/// Create a copy of DashboardChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardChoiceCopyWith<DashboardChoice> get copyWith => _$DashboardChoiceCopyWithImpl<DashboardChoice>(this as DashboardChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DashboardChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardChoice&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.comparison, _this.comparison) || other.comparison == _this.comparison)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId));
}


@override
int get hashCode {
  final _this = this as DashboardChoice;
  return Object.hash(runtimeType,_this.period,_this.comparison,_this.facilityId);
}

@override
String toString() {
  final _this = this as DashboardChoice;
  return 'DashboardChoice(period: ${_this.period}, comparison: ${_this.comparison}, facilityId: ${_this.facilityId})';
}


}

/// @nodoc
abstract mixin class $DashboardChoiceCopyWith<$Res>  {
  factory $DashboardChoiceCopyWith(DashboardChoice value, $Res Function(DashboardChoice) _then) = _$DashboardChoiceCopyWithImpl;
@useResult
$Res call({
 PeriodChoice period, DashboardComparison comparison, int? facilityId
});




}
/// @nodoc
class _$DashboardChoiceCopyWithImpl<$Res>
    implements $DashboardChoiceCopyWith<$Res> {
  _$DashboardChoiceCopyWithImpl(this._self, this._then);

  final DashboardChoice _self;
  final $Res Function(DashboardChoice) _then;

/// Create a copy of DashboardChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? comparison = null,Object? facilityId = freezed,}) {
  return _then(DashboardChoice(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PeriodChoice,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as DashboardComparison,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardChoice].
extension DashboardChoicePatterns on DashboardChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardChoice value)  $default,){
final _that = this;
switch (_that) {
case _DashboardChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardChoice value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PeriodChoice period,  DashboardComparison comparison,  int? facilityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardChoice() when $default != null:
return $default(_that.period,_that.comparison,_that.facilityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PeriodChoice period,  DashboardComparison comparison,  int? facilityId)  $default,) {final _that = this;
switch (_that) {
case _DashboardChoice():
return $default(_that.period,_that.comparison,_that.facilityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PeriodChoice period,  DashboardComparison comparison,  int? facilityId)?  $default,) {final _that = this;
switch (_that) {
case _DashboardChoice() when $default != null:
return $default(_that.period,_that.comparison,_that.facilityId);case _:
  return null;

}
}

}

/// @nodoc


class _DashboardChoice extends DashboardChoice {
  const _DashboardChoice({this.period = _defaultPeriod, this.comparison = DashboardComparison.previousPeriod, this.facilityId}): super._();
  

@override@JsonKey() final  PeriodChoice period;
@override@JsonKey() final  DashboardComparison comparison;
/// Null means every facility the user may see; ignored for scoped users.
@override final  int? facilityId;

/// Create a copy of DashboardChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardChoiceCopyWith<_DashboardChoice> get copyWith => __$DashboardChoiceCopyWithImpl<_DashboardChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardChoice&&(identical(other.period, period) || other.period == period)&&(identical(other.comparison, comparison) || other.comparison == comparison)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,period,comparison,facilityId);
}

@override
String toString() {
    return 'DashboardChoice(period: $period, comparison: $comparison, facilityId: $facilityId)';
}


}

/// @nodoc
abstract mixin class _$DashboardChoiceCopyWith<$Res> implements $DashboardChoiceCopyWith<$Res> {
  factory _$DashboardChoiceCopyWith(_DashboardChoice value, $Res Function(_DashboardChoice) _then) = __$DashboardChoiceCopyWithImpl;
@override @useResult
$Res call({
 PeriodChoice period, DashboardComparison comparison, int? facilityId
});




}
/// @nodoc
class __$DashboardChoiceCopyWithImpl<$Res>
    implements _$DashboardChoiceCopyWith<$Res> {
  __$DashboardChoiceCopyWithImpl(this._self, this._then);

  final _DashboardChoice _self;
  final $Res Function(_DashboardChoice) _then;

/// Create a copy of DashboardChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? comparison = null,Object? facilityId = freezed,}) {
  return _then(_DashboardChoice(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PeriodChoice,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as DashboardComparison,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$DashboardRequest {

 DateTime get start; DateTime get end; DashboardComparison get comparison; int? get facilityId;
/// Create a copy of DashboardRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardRequestCopyWith<DashboardRequest> get copyWith => _$DashboardRequestCopyWithImpl<DashboardRequest>(this as DashboardRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DashboardRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardRequest&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.comparison, _this.comparison) || other.comparison == _this.comparison)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId));
}


@override
int get hashCode {
  final _this = this as DashboardRequest;
  return Object.hash(runtimeType,_this.start,_this.end,_this.comparison,_this.facilityId);
}

@override
String toString() {
  final _this = this as DashboardRequest;
  return 'DashboardRequest(start: ${_this.start}, end: ${_this.end}, comparison: ${_this.comparison}, facilityId: ${_this.facilityId})';
}


}

/// @nodoc
abstract mixin class $DashboardRequestCopyWith<$Res>  {
  factory $DashboardRequestCopyWith(DashboardRequest value, $Res Function(DashboardRequest) _then) = _$DashboardRequestCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, DashboardComparison comparison, int? facilityId
});




}
/// @nodoc
class _$DashboardRequestCopyWithImpl<$Res>
    implements $DashboardRequestCopyWith<$Res> {
  _$DashboardRequestCopyWithImpl(this._self, this._then);

  final DashboardRequest _self;
  final $Res Function(DashboardRequest) _then;

/// Create a copy of DashboardRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? comparison = null,Object? facilityId = freezed,}) {
  return _then(DashboardRequest(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as DashboardComparison,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardRequest].
extension DashboardRequestPatterns on DashboardRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardRequest value)  $default,){
final _that = this;
switch (_that) {
case _DashboardRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  DashboardComparison comparison,  int? facilityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardRequest() when $default != null:
return $default(_that.start,_that.end,_that.comparison,_that.facilityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  DashboardComparison comparison,  int? facilityId)  $default,) {final _that = this;
switch (_that) {
case _DashboardRequest():
return $default(_that.start,_that.end,_that.comparison,_that.facilityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  DateTime end,  DashboardComparison comparison,  int? facilityId)?  $default,) {final _that = this;
switch (_that) {
case _DashboardRequest() when $default != null:
return $default(_that.start,_that.end,_that.comparison,_that.facilityId);case _:
  return null;

}
}

}

/// @nodoc


class _DashboardRequest implements DashboardRequest {
  const _DashboardRequest({required this.start, required this.end, required this.comparison, this.facilityId});
  

@override final  DateTime start;
@override final  DateTime end;
@override final  DashboardComparison comparison;
@override final  int? facilityId;

/// Create a copy of DashboardRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardRequestCopyWith<_DashboardRequest> get copyWith => __$DashboardRequestCopyWithImpl<_DashboardRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardRequest&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.comparison, comparison) || other.comparison == comparison)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end,comparison,facilityId);
}

@override
String toString() {
    return 'DashboardRequest(start: $start, end: $end, comparison: $comparison, facilityId: $facilityId)';
}


}

/// @nodoc
abstract mixin class _$DashboardRequestCopyWith<$Res> implements $DashboardRequestCopyWith<$Res> {
  factory _$DashboardRequestCopyWith(_DashboardRequest value, $Res Function(_DashboardRequest) _then) = __$DashboardRequestCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, DateTime end, DashboardComparison comparison, int? facilityId
});




}
/// @nodoc
class __$DashboardRequestCopyWithImpl<$Res>
    implements _$DashboardRequestCopyWith<$Res> {
  __$DashboardRequestCopyWithImpl(this._self, this._then);

  final _DashboardRequest _self;
  final $Res Function(_DashboardRequest) _then;

/// Create a copy of DashboardRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? comparison = null,Object? facilityId = freezed,}) {
  return _then(_DashboardRequest(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as DashboardComparison,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
