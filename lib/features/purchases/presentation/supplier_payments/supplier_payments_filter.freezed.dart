// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supplier_payments_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupplierPaymentsFilter {

 int? get supplierId; int? get facilityId;/// The wire method code.
 int? get method; SupplierPaymentStatus? get status;/// Both ends or neither: a half-open or reversed range is dropped.
 DateTime? get from; DateTime? get to; int get pageIndex;
/// Create a copy of SupplierPaymentsFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierPaymentsFilterCopyWith<SupplierPaymentsFilter> get copyWith => _$SupplierPaymentsFilterCopyWithImpl<SupplierPaymentsFilter>(this as SupplierPaymentsFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SupplierPaymentsFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierPaymentsFilter&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex));
}


@override
int get hashCode {
  final _this = this as SupplierPaymentsFilter;
  return Object.hash(runtimeType,_this.supplierId,_this.facilityId,_this.method,_this.status,_this.from,_this.to,_this.pageIndex);
}

@override
String toString() {
  final _this = this as SupplierPaymentsFilter;
  return 'SupplierPaymentsFilter(supplierId: ${_this.supplierId}, facilityId: ${_this.facilityId}, method: ${_this.method}, status: ${_this.status}, from: ${_this.from}, to: ${_this.to}, pageIndex: ${_this.pageIndex})';
}


}

/// @nodoc
abstract mixin class $SupplierPaymentsFilterCopyWith<$Res>  {
  factory $SupplierPaymentsFilterCopyWith(SupplierPaymentsFilter value, $Res Function(SupplierPaymentsFilter) _then) = _$SupplierPaymentsFilterCopyWithImpl;
@useResult
$Res call({
 int? supplierId, int? facilityId, int? method, SupplierPaymentStatus? status, DateTime? from, DateTime? to, int pageIndex
});




}
/// @nodoc
class _$SupplierPaymentsFilterCopyWithImpl<$Res>
    implements $SupplierPaymentsFilterCopyWith<$Res> {
  _$SupplierPaymentsFilterCopyWithImpl(this._self, this._then);

  final SupplierPaymentsFilter _self;
  final $Res Function(SupplierPaymentsFilter) _then;

/// Create a copy of SupplierPaymentsFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supplierId = freezed,Object? facilityId = freezed,Object? method = freezed,Object? status = freezed,Object? from = freezed,Object? to = freezed,Object? pageIndex = null,}) {
  return _then(SupplierPaymentsFilter(
supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierPaymentStatus?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierPaymentsFilter].
extension SupplierPaymentsFilterPatterns on SupplierPaymentsFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierPaymentsFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierPaymentsFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierPaymentsFilter value)  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentsFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierPaymentsFilter value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierPaymentsFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? supplierId,  int? facilityId,  int? method,  SupplierPaymentStatus? status,  DateTime? from,  DateTime? to,  int pageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierPaymentsFilter() when $default != null:
return $default(_that.supplierId,_that.facilityId,_that.method,_that.status,_that.from,_that.to,_that.pageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? supplierId,  int? facilityId,  int? method,  SupplierPaymentStatus? status,  DateTime? from,  DateTime? to,  int pageIndex)  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentsFilter():
return $default(_that.supplierId,_that.facilityId,_that.method,_that.status,_that.from,_that.to,_that.pageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? supplierId,  int? facilityId,  int? method,  SupplierPaymentStatus? status,  DateTime? from,  DateTime? to,  int pageIndex)?  $default,) {final _that = this;
switch (_that) {
case _SupplierPaymentsFilter() when $default != null:
return $default(_that.supplierId,_that.facilityId,_that.method,_that.status,_that.from,_that.to,_that.pageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierPaymentsFilter extends SupplierPaymentsFilter {
  const _SupplierPaymentsFilter({this.supplierId, this.facilityId, this.method, this.status, this.from, this.to, this.pageIndex = 0}): super._();
  

@override final  int? supplierId;
@override final  int? facilityId;
/// The wire method code.
@override final  int? method;
@override final  SupplierPaymentStatus? status;
/// Both ends or neither: a half-open or reversed range is dropped.
@override final  DateTime? from;
@override final  DateTime? to;
@override@JsonKey() final  int pageIndex;

/// Create a copy of SupplierPaymentsFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierPaymentsFilterCopyWith<_SupplierPaymentsFilter> get copyWith => __$SupplierPaymentsFilterCopyWithImpl<_SupplierPaymentsFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierPaymentsFilter&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.method, method) || other.method == method)&&(identical(other.status, status) || other.status == status)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,supplierId,facilityId,method,status,from,to,pageIndex);
}

@override
String toString() {
    return 'SupplierPaymentsFilter(supplierId: $supplierId, facilityId: $facilityId, method: $method, status: $status, from: $from, to: $to, pageIndex: $pageIndex)';
}


}

/// @nodoc
abstract mixin class _$SupplierPaymentsFilterCopyWith<$Res> implements $SupplierPaymentsFilterCopyWith<$Res> {
  factory _$SupplierPaymentsFilterCopyWith(_SupplierPaymentsFilter value, $Res Function(_SupplierPaymentsFilter) _then) = __$SupplierPaymentsFilterCopyWithImpl;
@override @useResult
$Res call({
 int? supplierId, int? facilityId, int? method, SupplierPaymentStatus? status, DateTime? from, DateTime? to, int pageIndex
});




}
/// @nodoc
class __$SupplierPaymentsFilterCopyWithImpl<$Res>
    implements _$SupplierPaymentsFilterCopyWith<$Res> {
  __$SupplierPaymentsFilterCopyWithImpl(this._self, this._then);

  final _SupplierPaymentsFilter _self;
  final $Res Function(_SupplierPaymentsFilter) _then;

/// Create a copy of SupplierPaymentsFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supplierId = freezed,Object? facilityId = freezed,Object? method = freezed,Object? status = freezed,Object? from = freezed,Object? to = freezed,Object? pageIndex = null,}) {
  return _then(_SupplierPaymentsFilter(
supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierPaymentStatus?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
