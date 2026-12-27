// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'accounts_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountsFilter {

 AccountsSort get sort; bool get overdueOnly;/// The customer id the server filters by.
 int? get partyId;/// The customer's sales agent (an employee id).
 int? get salesAgentId;/// Honoured only in the wide scope; a scoped user's own facility is always
/// sent instead (research R6).
 int? get facilityId;/// The period the collection figures measure (spec 088, URL `collection`).
/// It changes the figures, never the list.
 CollectionPeriod get collectionPeriod;/// Receivables only (mbe-api#388, URL `as-of`): the balances at the end of
/// this day, which the server reads at the stored month-end on or
/// before it. Null is today.
 DateTime? get asOf; int get pageIndex;
/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountsFilterCopyWith<AccountsFilter> get copyWith => _$AccountsFilterCopyWithImpl<AccountsFilter>(this as AccountsFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountsFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountsFilter&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.overdueOnly, _this.overdueOnly) || other.overdueOnly == _this.overdueOnly)&&(identical(other.partyId, _this.partyId) || other.partyId == _this.partyId)&&(identical(other.salesAgentId, _this.salesAgentId) || other.salesAgentId == _this.salesAgentId)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.collectionPeriod, _this.collectionPeriod) || other.collectionPeriod == _this.collectionPeriod)&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex));
}


@override
int get hashCode {
  final _this = this as AccountsFilter;
  return Object.hash(runtimeType,_this.sort,_this.overdueOnly,_this.partyId,_this.salesAgentId,_this.facilityId,_this.collectionPeriod,_this.asOf,_this.pageIndex);
}

@override
String toString() {
  final _this = this as AccountsFilter;
  return 'AccountsFilter(sort: ${_this.sort}, overdueOnly: ${_this.overdueOnly}, partyId: ${_this.partyId}, salesAgentId: ${_this.salesAgentId}, facilityId: ${_this.facilityId}, collectionPeriod: ${_this.collectionPeriod}, asOf: ${_this.asOf}, pageIndex: ${_this.pageIndex})';
}


}

/// @nodoc
abstract mixin class $AccountsFilterCopyWith<$Res>  {
  factory $AccountsFilterCopyWith(AccountsFilter value, $Res Function(AccountsFilter) _then) = _$AccountsFilterCopyWithImpl;
@useResult
$Res call({
 AccountsSort sort, bool overdueOnly, int? partyId, int? salesAgentId, int? facilityId, CollectionPeriod collectionPeriod, DateTime? asOf, int pageIndex
});


$CollectionPeriodCopyWith<$Res> get collectionPeriod;

}
/// @nodoc
class _$AccountsFilterCopyWithImpl<$Res>
    implements $AccountsFilterCopyWith<$Res> {
  _$AccountsFilterCopyWithImpl(this._self, this._then);

  final AccountsFilter _self;
  final $Res Function(AccountsFilter) _then;

/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sort = null,Object? overdueOnly = null,Object? partyId = freezed,Object? salesAgentId = freezed,Object? facilityId = freezed,Object? collectionPeriod = null,Object? asOf = freezed,Object? pageIndex = null,}) {
  return _then(AccountsFilter(
sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AccountsSort,overdueOnly: null == overdueOnly ? _self.overdueOnly : overdueOnly // ignore: cast_nullable_to_non_nullable
as bool,partyId: freezed == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,collectionPeriod: null == collectionPeriod ? _self.collectionPeriod : collectionPeriod // ignore: cast_nullable_to_non_nullable
as CollectionPeriod,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollectionPeriodCopyWith<$Res> get collectionPeriod {
  
  return $CollectionPeriodCopyWith<$Res>(_self.collectionPeriod, (value) {
    return _then(_self.copyWith(collectionPeriod: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccountsFilter].
extension AccountsFilterPatterns on AccountsFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountsFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountsFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountsFilter value)  $default,){
final _that = this;
switch (_that) {
case _AccountsFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountsFilter value)?  $default,){
final _that = this;
switch (_that) {
case _AccountsFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AccountsSort sort,  bool overdueOnly,  int? partyId,  int? salesAgentId,  int? facilityId,  CollectionPeriod collectionPeriod,  DateTime? asOf,  int pageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountsFilter() when $default != null:
return $default(_that.sort,_that.overdueOnly,_that.partyId,_that.salesAgentId,_that.facilityId,_that.collectionPeriod,_that.asOf,_that.pageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AccountsSort sort,  bool overdueOnly,  int? partyId,  int? salesAgentId,  int? facilityId,  CollectionPeriod collectionPeriod,  DateTime? asOf,  int pageIndex)  $default,) {final _that = this;
switch (_that) {
case _AccountsFilter():
return $default(_that.sort,_that.overdueOnly,_that.partyId,_that.salesAgentId,_that.facilityId,_that.collectionPeriod,_that.asOf,_that.pageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AccountsSort sort,  bool overdueOnly,  int? partyId,  int? salesAgentId,  int? facilityId,  CollectionPeriod collectionPeriod,  DateTime? asOf,  int pageIndex)?  $default,) {final _that = this;
switch (_that) {
case _AccountsFilter() when $default != null:
return $default(_that.sort,_that.overdueOnly,_that.partyId,_that.salesAgentId,_that.facilityId,_that.collectionPeriod,_that.asOf,_that.pageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _AccountsFilter extends AccountsFilter {
  const _AccountsFilter({this.sort = AccountsSort.owed, this.overdueOnly = false, this.partyId, this.salesAgentId, this.facilityId, this.collectionPeriod = const CollectionPeriod.lastMonth(), this.asOf, this.pageIndex = 0}): super._();
  

@override@JsonKey() final  AccountsSort sort;
@override@JsonKey() final  bool overdueOnly;
/// The customer id the server filters by.
@override final  int? partyId;
/// The customer's sales agent (an employee id).
@override final  int? salesAgentId;
/// Honoured only in the wide scope; a scoped user's own facility is always
/// sent instead (research R6).
@override final  int? facilityId;
/// The period the collection figures measure (spec 088, URL `collection`).
/// It changes the figures, never the list.
@override@JsonKey() final  CollectionPeriod collectionPeriod;
/// Receivables only (mbe-api#388, URL `as-of`): the balances at the end of
/// this day, which the server reads at the stored month-end on or
/// before it. Null is today.
@override final  DateTime? asOf;
@override@JsonKey() final  int pageIndex;

/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountsFilterCopyWith<_AccountsFilter> get copyWith => __$AccountsFilterCopyWithImpl<_AccountsFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountsFilter&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.overdueOnly, overdueOnly) || other.overdueOnly == overdueOnly)&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.salesAgentId, salesAgentId) || other.salesAgentId == salesAgentId)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.collectionPeriod, collectionPeriod) || other.collectionPeriod == collectionPeriod)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sort,overdueOnly,partyId,salesAgentId,facilityId,collectionPeriod,asOf,pageIndex);
}

@override
String toString() {
    return 'AccountsFilter(sort: $sort, overdueOnly: $overdueOnly, partyId: $partyId, salesAgentId: $salesAgentId, facilityId: $facilityId, collectionPeriod: $collectionPeriod, asOf: $asOf, pageIndex: $pageIndex)';
}


}

/// @nodoc
abstract mixin class _$AccountsFilterCopyWith<$Res> implements $AccountsFilterCopyWith<$Res> {
  factory _$AccountsFilterCopyWith(_AccountsFilter value, $Res Function(_AccountsFilter) _then) = __$AccountsFilterCopyWithImpl;
@override @useResult
$Res call({
 AccountsSort sort, bool overdueOnly, int? partyId, int? salesAgentId, int? facilityId, CollectionPeriod collectionPeriod, DateTime? asOf, int pageIndex
});


@override $CollectionPeriodCopyWith<$Res> get collectionPeriod;

}
/// @nodoc
class __$AccountsFilterCopyWithImpl<$Res>
    implements _$AccountsFilterCopyWith<$Res> {
  __$AccountsFilterCopyWithImpl(this._self, this._then);

  final _AccountsFilter _self;
  final $Res Function(_AccountsFilter) _then;

/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sort = null,Object? overdueOnly = null,Object? partyId = freezed,Object? salesAgentId = freezed,Object? facilityId = freezed,Object? collectionPeriod = null,Object? asOf = freezed,Object? pageIndex = null,}) {
  return _then(_AccountsFilter(
sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AccountsSort,overdueOnly: null == overdueOnly ? _self.overdueOnly : overdueOnly // ignore: cast_nullable_to_non_nullable
as bool,partyId: freezed == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as int?,salesAgentId: freezed == salesAgentId ? _self.salesAgentId : salesAgentId // ignore: cast_nullable_to_non_nullable
as int?,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,collectionPeriod: null == collectionPeriod ? _self.collectionPeriod : collectionPeriod // ignore: cast_nullable_to_non_nullable
as CollectionPeriod,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of AccountsFilter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollectionPeriodCopyWith<$Res> get collectionPeriod {
  
  return $CollectionPeriodCopyWith<$Res>(_self.collectionPeriod, (value) {
    return _then(_self.copyWith(collectionPeriod: value));
  });
}
}

// dart format on
