// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'detail_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DetailQuery {

 String? get alertKey; api.DetailKind get kind; api.DetailFlag? get flag; DateTime get start; DateTime get end; int? get facilityId; api.VatTreatment get vat; List<({api.DimensionKey dimension, String value,})> get filters; DetailSort get sort;/// Stock only: the server's products search (mbe-api#387).
 String get search; int get pageIndex;
/// Create a copy of DetailQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailQueryCopyWith<DetailQuery> get copyWith => _$DetailQueryCopyWithImpl<DetailQuery>(this as DetailQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DetailQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailQuery&&(identical(other.alertKey, _this.alertKey) || other.alertKey == _this.alertKey)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.flag, _this.flag) || other.flag == _this.flag)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.vat, _this.vat) || other.vat == _this.vat)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.search, _this.search) || other.search == _this.search)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex));
}


@override
int get hashCode {
  final _this = this as DetailQuery;
  return Object.hash(runtimeType,_this.alertKey,_this.kind,_this.flag,_this.start,_this.end,_this.facilityId,_this.vat,const DeepCollectionEquality().hash(_this.filters),_this.sort,_this.search,_this.pageIndex);
}

@override
String toString() {
  final _this = this as DetailQuery;
  return 'DetailQuery(alertKey: ${_this.alertKey}, kind: ${_this.kind}, flag: ${_this.flag}, start: ${_this.start}, end: ${_this.end}, facilityId: ${_this.facilityId}, vat: ${_this.vat}, filters: ${_this.filters}, sort: ${_this.sort}, search: ${_this.search}, pageIndex: ${_this.pageIndex})';
}


}

/// @nodoc
abstract mixin class $DetailQueryCopyWith<$Res>  {
  factory $DetailQueryCopyWith(DetailQuery value, $Res Function(DetailQuery) _then) = _$DetailQueryCopyWithImpl;
@useResult
$Res call({
 String? alertKey, api.DetailKind kind, api.DetailFlag? flag, DateTime start, DateTime end, int? facilityId, api.VatTreatment vat, List<({api.DimensionKey dimension, String value,})> filters, DetailSort sort, String search, int pageIndex
});




}
/// @nodoc
class _$DetailQueryCopyWithImpl<$Res>
    implements $DetailQueryCopyWith<$Res> {
  _$DetailQueryCopyWithImpl(this._self, this._then);

  final DetailQuery _self;
  final $Res Function(DetailQuery) _then;

/// Create a copy of DetailQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alertKey = freezed,Object? kind = null,Object? flag = freezed,Object? start = null,Object? end = null,Object? facilityId = freezed,Object? vat = null,Object? filters = null,Object? sort = null,Object? search = null,Object? pageIndex = null,}) {
  return _then(DetailQuery(
alertKey: freezed == alertKey ? _self.alertKey : alertKey // ignore: cast_nullable_to_non_nullable
as String?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as api.DetailKind,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as api.DetailFlag?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,vat: null == vat ? _self.vat : vat // ignore: cast_nullable_to_non_nullable
as api.VatTreatment,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<({api.DimensionKey dimension, String value,})>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as DetailSort,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DetailQuery].
extension DetailQueryPatterns on DetailQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DetailQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DetailQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DetailQuery value)  $default,){
final _that = this;
switch (_that) {
case _DetailQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DetailQuery value)?  $default,){
final _that = this;
switch (_that) {
case _DetailQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? alertKey,  api.DetailKind kind,  api.DetailFlag? flag,  DateTime start,  DateTime end,  int? facilityId,  api.VatTreatment vat,  List<({api.DimensionKey dimension, String value,})> filters,  DetailSort sort,  String search,  int pageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DetailQuery() when $default != null:
return $default(_that.alertKey,_that.kind,_that.flag,_that.start,_that.end,_that.facilityId,_that.vat,_that.filters,_that.sort,_that.search,_that.pageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? alertKey,  api.DetailKind kind,  api.DetailFlag? flag,  DateTime start,  DateTime end,  int? facilityId,  api.VatTreatment vat,  List<({api.DimensionKey dimension, String value,})> filters,  DetailSort sort,  String search,  int pageIndex)  $default,) {final _that = this;
switch (_that) {
case _DetailQuery():
return $default(_that.alertKey,_that.kind,_that.flag,_that.start,_that.end,_that.facilityId,_that.vat,_that.filters,_that.sort,_that.search,_that.pageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? alertKey,  api.DetailKind kind,  api.DetailFlag? flag,  DateTime start,  DateTime end,  int? facilityId,  api.VatTreatment vat,  List<({api.DimensionKey dimension, String value,})> filters,  DetailSort sort,  String search,  int pageIndex)?  $default,) {final _that = this;
switch (_that) {
case _DetailQuery() when $default != null:
return $default(_that.alertKey,_that.kind,_that.flag,_that.start,_that.end,_that.facilityId,_that.vat,_that.filters,_that.sort,_that.search,_that.pageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _DetailQuery extends DetailQuery {
  const _DetailQuery({this.alertKey, required this.kind, this.flag, required this.start, required this.end, this.facilityId, this.vat = api.VatTreatment.excluded,  List<({api.DimensionKey dimension, String value,})> filters = const <({api.DimensionKey dimension, String value})>[], this.sort = DetailSort.dateDesc, this.search = '', this.pageIndex = 0}): _filters = filters,super._();
  

@override final  String? alertKey;
@override final  api.DetailKind kind;
@override final  api.DetailFlag? flag;
@override final  DateTime start;
@override final  DateTime end;
@override final  int? facilityId;
@override@JsonKey() final  api.VatTreatment vat;
 final  List<({api.DimensionKey dimension, String value,})> _filters;
@override@JsonKey() List<({api.DimensionKey dimension, String value,})> get filters {
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filters);
}

@override@JsonKey() final  DetailSort sort;
/// Stock only: the server's products search (mbe-api#387).
@override@JsonKey() final  String search;
@override@JsonKey() final  int pageIndex;

/// Create a copy of DetailQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DetailQueryCopyWith<_DetailQuery> get copyWith => __$DetailQueryCopyWithImpl<_DetailQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DetailQuery&&(identical(other.alertKey, alertKey) || other.alertKey == alertKey)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.flag, flag) || other.flag == flag)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.vat, vat) || other.vat == vat)&&const DeepCollectionEquality().equals(other.filters, _filters)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.search, search) || other.search == search)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,alertKey,kind,flag,start,end,facilityId,vat,const DeepCollectionEquality().hash(_filters),sort,search,pageIndex);
}

@override
String toString() {
    return 'DetailQuery(alertKey: $alertKey, kind: $kind, flag: $flag, start: $start, end: $end, facilityId: $facilityId, vat: $vat, filters: $filters, sort: $sort, search: $search, pageIndex: $pageIndex)';
}


}

/// @nodoc
abstract mixin class _$DetailQueryCopyWith<$Res> implements $DetailQueryCopyWith<$Res> {
  factory _$DetailQueryCopyWith(_DetailQuery value, $Res Function(_DetailQuery) _then) = __$DetailQueryCopyWithImpl;
@override @useResult
$Res call({
 String? alertKey, api.DetailKind kind, api.DetailFlag? flag, DateTime start, DateTime end, int? facilityId, api.VatTreatment vat, List<({api.DimensionKey dimension, String value,})> filters, DetailSort sort, String search, int pageIndex
});




}
/// @nodoc
class __$DetailQueryCopyWithImpl<$Res>
    implements _$DetailQueryCopyWith<$Res> {
  __$DetailQueryCopyWithImpl(this._self, this._then);

  final _DetailQuery _self;
  final $Res Function(_DetailQuery) _then;

/// Create a copy of DetailQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alertKey = freezed,Object? kind = null,Object? flag = freezed,Object? start = null,Object? end = null,Object? facilityId = freezed,Object? vat = null,Object? filters = null,Object? sort = null,Object? search = null,Object? pageIndex = null,}) {
  return _then(_DetailQuery(
alertKey: freezed == alertKey ? _self.alertKey : alertKey // ignore: cast_nullable_to_non_nullable
as String?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as api.DetailKind,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as api.DetailFlag?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,vat: null == vat ? _self.vat : vat // ignore: cast_nullable_to_non_nullable
as api.VatTreatment,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<({api.DimensionKey dimension, String value,})>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as DetailSort,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
