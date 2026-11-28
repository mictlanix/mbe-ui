// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_vouchers_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExpenseVouchersFilter {

/// "Mis tickets" instead of "Todos". Never set together with
/// [creatorId].
 bool get mine;/// A creator picked by name (an employee id). Wins over [mine].
 int? get creatorId; ExpenseVoucherStatusFilter? get status;/// Administrators only; the screen drops it for anyone else.
 int? get facilityId;/// Both ends or neither: a half-open or reversed range is dropped.
 DateTime? get from; DateTime? get to; int get pageIndex;
/// Create a copy of ExpenseVouchersFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseVouchersFilterCopyWith<ExpenseVouchersFilter> get copyWith => _$ExpenseVouchersFilterCopyWithImpl<ExpenseVouchersFilter>(this as ExpenseVouchersFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseVouchersFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseVouchersFilter&&(identical(other.mine, _this.mine) || other.mine == _this.mine)&&(identical(other.creatorId, _this.creatorId) || other.creatorId == _this.creatorId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex));
}


@override
int get hashCode {
  final _this = this as ExpenseVouchersFilter;
  return Object.hash(runtimeType,_this.mine,_this.creatorId,_this.status,_this.facilityId,_this.from,_this.to,_this.pageIndex);
}

@override
String toString() {
  final _this = this as ExpenseVouchersFilter;
  return 'ExpenseVouchersFilter(mine: ${_this.mine}, creatorId: ${_this.creatorId}, status: ${_this.status}, facilityId: ${_this.facilityId}, from: ${_this.from}, to: ${_this.to}, pageIndex: ${_this.pageIndex})';
}


}

/// @nodoc
abstract mixin class $ExpenseVouchersFilterCopyWith<$Res>  {
  factory $ExpenseVouchersFilterCopyWith(ExpenseVouchersFilter value, $Res Function(ExpenseVouchersFilter) _then) = _$ExpenseVouchersFilterCopyWithImpl;
@useResult
$Res call({
 bool mine, int? creatorId, ExpenseVoucherStatusFilter? status, int? facilityId, DateTime? from, DateTime? to, int pageIndex
});




}
/// @nodoc
class _$ExpenseVouchersFilterCopyWithImpl<$Res>
    implements $ExpenseVouchersFilterCopyWith<$Res> {
  _$ExpenseVouchersFilterCopyWithImpl(this._self, this._then);

  final ExpenseVouchersFilter _self;
  final $Res Function(ExpenseVouchersFilter) _then;

/// Create a copy of ExpenseVouchersFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mine = null,Object? creatorId = freezed,Object? status = freezed,Object? facilityId = freezed,Object? from = freezed,Object? to = freezed,Object? pageIndex = null,}) {
  return _then(ExpenseVouchersFilter(
mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,creatorId: freezed == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherStatusFilter?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseVouchersFilter].
extension ExpenseVouchersFilterPatterns on ExpenseVouchersFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseVouchersFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseVouchersFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseVouchersFilter value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseVouchersFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseVouchersFilter value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseVouchersFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool mine,  int? creatorId,  ExpenseVoucherStatusFilter? status,  int? facilityId,  DateTime? from,  DateTime? to,  int pageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseVouchersFilter() when $default != null:
return $default(_that.mine,_that.creatorId,_that.status,_that.facilityId,_that.from,_that.to,_that.pageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool mine,  int? creatorId,  ExpenseVoucherStatusFilter? status,  int? facilityId,  DateTime? from,  DateTime? to,  int pageIndex)  $default,) {final _that = this;
switch (_that) {
case _ExpenseVouchersFilter():
return $default(_that.mine,_that.creatorId,_that.status,_that.facilityId,_that.from,_that.to,_that.pageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool mine,  int? creatorId,  ExpenseVoucherStatusFilter? status,  int? facilityId,  DateTime? from,  DateTime? to,  int pageIndex)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseVouchersFilter() when $default != null:
return $default(_that.mine,_that.creatorId,_that.status,_that.facilityId,_that.from,_that.to,_that.pageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseVouchersFilter extends ExpenseVouchersFilter {
  const _ExpenseVouchersFilter({this.mine = false, this.creatorId, this.status, this.facilityId, this.from, this.to, this.pageIndex = 0}): super._();
  

/// "Mis tickets" instead of "Todos". Never set together with
/// [creatorId].
@override@JsonKey() final  bool mine;
/// A creator picked by name (an employee id). Wins over [mine].
@override final  int? creatorId;
@override final  ExpenseVoucherStatusFilter? status;
/// Administrators only; the screen drops it for anyone else.
@override final  int? facilityId;
/// Both ends or neither: a half-open or reversed range is dropped.
@override final  DateTime? from;
@override final  DateTime? to;
@override@JsonKey() final  int pageIndex;

/// Create a copy of ExpenseVouchersFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseVouchersFilterCopyWith<_ExpenseVouchersFilter> get copyWith => __$ExpenseVouchersFilterCopyWithImpl<_ExpenseVouchersFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseVouchersFilter&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.status, status) || other.status == status)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mine,creatorId,status,facilityId,from,to,pageIndex);
}

@override
String toString() {
    return 'ExpenseVouchersFilter(mine: $mine, creatorId: $creatorId, status: $status, facilityId: $facilityId, from: $from, to: $to, pageIndex: $pageIndex)';
}


}

/// @nodoc
abstract mixin class _$ExpenseVouchersFilterCopyWith<$Res> implements $ExpenseVouchersFilterCopyWith<$Res> {
  factory _$ExpenseVouchersFilterCopyWith(_ExpenseVouchersFilter value, $Res Function(_ExpenseVouchersFilter) _then) = __$ExpenseVouchersFilterCopyWithImpl;
@override @useResult
$Res call({
 bool mine, int? creatorId, ExpenseVoucherStatusFilter? status, int? facilityId, DateTime? from, DateTime? to, int pageIndex
});




}
/// @nodoc
class __$ExpenseVouchersFilterCopyWithImpl<$Res>
    implements _$ExpenseVouchersFilterCopyWith<$Res> {
  __$ExpenseVouchersFilterCopyWithImpl(this._self, this._then);

  final _ExpenseVouchersFilter _self;
  final $Res Function(_ExpenseVouchersFilter) _then;

/// Create a copy of ExpenseVouchersFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mine = null,Object? creatorId = freezed,Object? status = freezed,Object? facilityId = freezed,Object? from = freezed,Object? to = freezed,Object? pageIndex = null,}) {
  return _then(_ExpenseVouchersFilter(
mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,creatorId: freezed == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherStatusFilter?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
