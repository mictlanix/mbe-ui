// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fiscal_suppliers_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FiscalSuppliersQuery {

 DateTime get start; DateTime get end;/// The pressed preset, when the dates alone would mean another (#564).
 RangePeriod? get period;/// Null: the server scopes.
 int? get facilityId;/// An issuer's RFC; null: every issuer.
 String? get issuer; PurchasesGroupBy get groupBy; int? get productId; int? get supplierId;
/// Create a copy of FiscalSuppliersQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiscalSuppliersQueryCopyWith<FiscalSuppliersQuery> get copyWith => _$FiscalSuppliersQueryCopyWithImpl<FiscalSuppliersQuery>(this as FiscalSuppliersQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FiscalSuppliersQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiscalSuppliersQuery&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.issuer, _this.issuer) || other.issuer == _this.issuer)&&(identical(other.groupBy, _this.groupBy) || other.groupBy == _this.groupBy)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId));
}


@override
int get hashCode {
  final _this = this as FiscalSuppliersQuery;
  return Object.hash(runtimeType,_this.start,_this.end,_this.period,_this.facilityId,_this.issuer,_this.groupBy,_this.productId,_this.supplierId);
}

@override
String toString() {
  final _this = this as FiscalSuppliersQuery;
  return 'FiscalSuppliersQuery(start: ${_this.start}, end: ${_this.end}, period: ${_this.period}, facilityId: ${_this.facilityId}, issuer: ${_this.issuer}, groupBy: ${_this.groupBy}, productId: ${_this.productId}, supplierId: ${_this.supplierId})';
}


}

/// @nodoc
abstract mixin class $FiscalSuppliersQueryCopyWith<$Res>  {
  factory $FiscalSuppliersQueryCopyWith(FiscalSuppliersQuery value, $Res Function(FiscalSuppliersQuery) _then) = _$FiscalSuppliersQueryCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, RangePeriod? period, int? facilityId, String? issuer, PurchasesGroupBy groupBy, int? productId, int? supplierId
});




}
/// @nodoc
class _$FiscalSuppliersQueryCopyWithImpl<$Res>
    implements $FiscalSuppliersQueryCopyWith<$Res> {
  _$FiscalSuppliersQueryCopyWithImpl(this._self, this._then);

  final FiscalSuppliersQuery _self;
  final $Res Function(FiscalSuppliersQuery) _then;

/// Create a copy of FiscalSuppliersQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? period = freezed,Object? facilityId = freezed,Object? issuer = freezed,Object? groupBy = null,Object? productId = freezed,Object? supplierId = freezed,}) {
  return _then(FiscalSuppliersQuery(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as RangePeriod?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,issuer: freezed == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String?,groupBy: null == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as PurchasesGroupBy,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FiscalSuppliersQuery].
extension FiscalSuppliersQueryPatterns on FiscalSuppliersQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiscalSuppliersQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiscalSuppliersQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiscalSuppliersQuery value)  $default,){
final _that = this;
switch (_that) {
case _FiscalSuppliersQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiscalSuppliersQuery value)?  $default,){
final _that = this;
switch (_that) {
case _FiscalSuppliersQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId,  String? issuer,  PurchasesGroupBy groupBy,  int? productId,  int? supplierId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiscalSuppliersQuery() when $default != null:
return $default(_that.start,_that.end,_that.period,_that.facilityId,_that.issuer,_that.groupBy,_that.productId,_that.supplierId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId,  String? issuer,  PurchasesGroupBy groupBy,  int? productId,  int? supplierId)  $default,) {final _that = this;
switch (_that) {
case _FiscalSuppliersQuery():
return $default(_that.start,_that.end,_that.period,_that.facilityId,_that.issuer,_that.groupBy,_that.productId,_that.supplierId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  DateTime end,  RangePeriod? period,  int? facilityId,  String? issuer,  PurchasesGroupBy groupBy,  int? productId,  int? supplierId)?  $default,) {final _that = this;
switch (_that) {
case _FiscalSuppliersQuery() when $default != null:
return $default(_that.start,_that.end,_that.period,_that.facilityId,_that.issuer,_that.groupBy,_that.productId,_that.supplierId);case _:
  return null;

}
}

}

/// @nodoc


class _FiscalSuppliersQuery extends FiscalSuppliersQuery {
  const _FiscalSuppliersQuery({required this.start, required this.end, this.period, this.facilityId, this.issuer, this.groupBy = PurchasesGroupBy.supplier, this.productId, this.supplierId}): super._();
  

@override final  DateTime start;
@override final  DateTime end;
/// The pressed preset, when the dates alone would mean another (#564).
@override final  RangePeriod? period;
/// Null: the server scopes.
@override final  int? facilityId;
/// An issuer's RFC; null: every issuer.
@override final  String? issuer;
@override@JsonKey() final  PurchasesGroupBy groupBy;
@override final  int? productId;
@override final  int? supplierId;

/// Create a copy of FiscalSuppliersQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiscalSuppliersQueryCopyWith<_FiscalSuppliersQuery> get copyWith => __$FiscalSuppliersQueryCopyWithImpl<_FiscalSuppliersQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiscalSuppliersQuery&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.period, period) || other.period == period)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.groupBy, groupBy) || other.groupBy == groupBy)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end,period,facilityId,issuer,groupBy,productId,supplierId);
}

@override
String toString() {
    return 'FiscalSuppliersQuery(start: $start, end: $end, period: $period, facilityId: $facilityId, issuer: $issuer, groupBy: $groupBy, productId: $productId, supplierId: $supplierId)';
}


}

/// @nodoc
abstract mixin class _$FiscalSuppliersQueryCopyWith<$Res> implements $FiscalSuppliersQueryCopyWith<$Res> {
  factory _$FiscalSuppliersQueryCopyWith(_FiscalSuppliersQuery value, $Res Function(_FiscalSuppliersQuery) _then) = __$FiscalSuppliersQueryCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, DateTime end, RangePeriod? period, int? facilityId, String? issuer, PurchasesGroupBy groupBy, int? productId, int? supplierId
});




}
/// @nodoc
class __$FiscalSuppliersQueryCopyWithImpl<$Res>
    implements _$FiscalSuppliersQueryCopyWith<$Res> {
  __$FiscalSuppliersQueryCopyWithImpl(this._self, this._then);

  final _FiscalSuppliersQuery _self;
  final $Res Function(_FiscalSuppliersQuery) _then;

/// Create a copy of FiscalSuppliersQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? period = freezed,Object? facilityId = freezed,Object? issuer = freezed,Object? groupBy = null,Object? productId = freezed,Object? supplierId = freezed,}) {
  return _then(_FiscalSuppliersQuery(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as RangePeriod?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,issuer: freezed == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String?,groupBy: null == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as PurchasesGroupBy,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
