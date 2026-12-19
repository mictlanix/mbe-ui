// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_analytics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StockAnalyticsQuery {

 int? get warehouseId;/// "Todos los almacenes": no warehouse filter, chosen on purpose.
 bool get allWarehouses;/// The day to read the stock at; null means today.
 DateTime? get asOf; int? get productId;/// The server's products search (mbe-api#387): code, name, model, SKU or
/// brand containing it, or the exact barcode. Empty is no search.
 String get search; StockView get view; StockSort get sort; int get pageIndex;
/// Create a copy of StockAnalyticsQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockAnalyticsQueryCopyWith<StockAnalyticsQuery> get copyWith => _$StockAnalyticsQueryCopyWithImpl<StockAnalyticsQuery>(this as StockAnalyticsQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockAnalyticsQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockAnalyticsQuery&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId)&&(identical(other.allWarehouses, _this.allWarehouses) || other.allWarehouses == _this.allWarehouses)&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.search, _this.search) || other.search == _this.search)&&(identical(other.view, _this.view) || other.view == _this.view)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex));
}


@override
int get hashCode {
  final _this = this as StockAnalyticsQuery;
  return Object.hash(runtimeType,_this.warehouseId,_this.allWarehouses,_this.asOf,_this.productId,_this.search,_this.view,_this.sort,_this.pageIndex);
}

@override
String toString() {
  final _this = this as StockAnalyticsQuery;
  return 'StockAnalyticsQuery(warehouseId: ${_this.warehouseId}, allWarehouses: ${_this.allWarehouses}, asOf: ${_this.asOf}, productId: ${_this.productId}, search: ${_this.search}, view: ${_this.view}, sort: ${_this.sort}, pageIndex: ${_this.pageIndex})';
}


}

/// @nodoc
abstract mixin class $StockAnalyticsQueryCopyWith<$Res>  {
  factory $StockAnalyticsQueryCopyWith(StockAnalyticsQuery value, $Res Function(StockAnalyticsQuery) _then) = _$StockAnalyticsQueryCopyWithImpl;
@useResult
$Res call({
 int? warehouseId, bool allWarehouses, DateTime? asOf, int? productId, String search, StockView view, StockSort sort, int pageIndex
});




}
/// @nodoc
class _$StockAnalyticsQueryCopyWithImpl<$Res>
    implements $StockAnalyticsQueryCopyWith<$Res> {
  _$StockAnalyticsQueryCopyWithImpl(this._self, this._then);

  final StockAnalyticsQuery _self;
  final $Res Function(StockAnalyticsQuery) _then;

/// Create a copy of StockAnalyticsQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? warehouseId = freezed,Object? allWarehouses = null,Object? asOf = freezed,Object? productId = freezed,Object? search = null,Object? view = null,Object? sort = null,Object? pageIndex = null,}) {
  return _then(StockAnalyticsQuery(
warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int?,allWarehouses: null == allWarehouses ? _self.allWarehouses : allWarehouses // ignore: cast_nullable_to_non_nullable
as bool,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as StockView,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as StockSort,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StockAnalyticsQuery].
extension StockAnalyticsQueryPatterns on StockAnalyticsQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockAnalyticsQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockAnalyticsQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockAnalyticsQuery value)  $default,){
final _that = this;
switch (_that) {
case _StockAnalyticsQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockAnalyticsQuery value)?  $default,){
final _that = this;
switch (_that) {
case _StockAnalyticsQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? warehouseId,  bool allWarehouses,  DateTime? asOf,  int? productId,  String search,  StockView view,  StockSort sort,  int pageIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockAnalyticsQuery() when $default != null:
return $default(_that.warehouseId,_that.allWarehouses,_that.asOf,_that.productId,_that.search,_that.view,_that.sort,_that.pageIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? warehouseId,  bool allWarehouses,  DateTime? asOf,  int? productId,  String search,  StockView view,  StockSort sort,  int pageIndex)  $default,) {final _that = this;
switch (_that) {
case _StockAnalyticsQuery():
return $default(_that.warehouseId,_that.allWarehouses,_that.asOf,_that.productId,_that.search,_that.view,_that.sort,_that.pageIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? warehouseId,  bool allWarehouses,  DateTime? asOf,  int? productId,  String search,  StockView view,  StockSort sort,  int pageIndex)?  $default,) {final _that = this;
switch (_that) {
case _StockAnalyticsQuery() when $default != null:
return $default(_that.warehouseId,_that.allWarehouses,_that.asOf,_that.productId,_that.search,_that.view,_that.sort,_that.pageIndex);case _:
  return null;

}
}

}

/// @nodoc


class _StockAnalyticsQuery extends StockAnalyticsQuery {
  const _StockAnalyticsQuery({this.warehouseId, this.allWarehouses = false, this.asOf, this.productId, this.search = '', this.view = StockView.all, this.sort = StockSort.codeAsc, this.pageIndex = 0}): super._();
  

@override final  int? warehouseId;
/// "Todos los almacenes": no warehouse filter, chosen on purpose.
@override@JsonKey() final  bool allWarehouses;
/// The day to read the stock at; null means today.
@override final  DateTime? asOf;
@override final  int? productId;
/// The server's products search (mbe-api#387): code, name, model, SKU or
/// brand containing it, or the exact barcode. Empty is no search.
@override@JsonKey() final  String search;
@override@JsonKey() final  StockView view;
@override@JsonKey() final  StockSort sort;
@override@JsonKey() final  int pageIndex;

/// Create a copy of StockAnalyticsQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockAnalyticsQueryCopyWith<_StockAnalyticsQuery> get copyWith => __$StockAnalyticsQueryCopyWithImpl<_StockAnalyticsQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockAnalyticsQuery&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.allWarehouses, allWarehouses) || other.allWarehouses == allWarehouses)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.search, search) || other.search == search)&&(identical(other.view, view) || other.view == view)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,warehouseId,allWarehouses,asOf,productId,search,view,sort,pageIndex);
}

@override
String toString() {
    return 'StockAnalyticsQuery(warehouseId: $warehouseId, allWarehouses: $allWarehouses, asOf: $asOf, productId: $productId, search: $search, view: $view, sort: $sort, pageIndex: $pageIndex)';
}


}

/// @nodoc
abstract mixin class _$StockAnalyticsQueryCopyWith<$Res> implements $StockAnalyticsQueryCopyWith<$Res> {
  factory _$StockAnalyticsQueryCopyWith(_StockAnalyticsQuery value, $Res Function(_StockAnalyticsQuery) _then) = __$StockAnalyticsQueryCopyWithImpl;
@override @useResult
$Res call({
 int? warehouseId, bool allWarehouses, DateTime? asOf, int? productId, String search, StockView view, StockSort sort, int pageIndex
});




}
/// @nodoc
class __$StockAnalyticsQueryCopyWithImpl<$Res>
    implements _$StockAnalyticsQueryCopyWith<$Res> {
  __$StockAnalyticsQueryCopyWithImpl(this._self, this._then);

  final _StockAnalyticsQuery _self;
  final $Res Function(_StockAnalyticsQuery) _then;

/// Create a copy of StockAnalyticsQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? warehouseId = freezed,Object? allWarehouses = null,Object? asOf = freezed,Object? productId = freezed,Object? search = null,Object? view = null,Object? sort = null,Object? pageIndex = null,}) {
  return _then(_StockAnalyticsQuery(
warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int?,allWarehouses: null == allWarehouses ? _self.allWarehouses : allWarehouses // ignore: cast_nullable_to_non_nullable
as bool,asOf: freezed == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int?,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as StockView,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as StockSort,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$StockPair {

 int get productId;/// Empty when the server sends none.
 String get productCode; String get productName; int get warehouseId; int? get facilityId; String? get onHand; String? get reserved; String? get available; String? get inTransit; String? get velocity;/// In days.
 String? get cover; String? get reorderPoint; String? get suggested; DateTime? get lastMovement; bool get costVisible; String? get value; String? get unitCost;/// The flags the server says select the pair, at the default stock
/// options (mbe-api#387).
 Set<api.DetailFlag> get flags;
/// Create a copy of StockPair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockPairCopyWith<StockPair> get copyWith => _$StockPairCopyWithImpl<StockPair>(this as StockPair, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockPair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockPair&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.productCode, _this.productCode) || other.productCode == _this.productCode)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.onHand, _this.onHand) || other.onHand == _this.onHand)&&(identical(other.reserved, _this.reserved) || other.reserved == _this.reserved)&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.inTransit, _this.inTransit) || other.inTransit == _this.inTransit)&&(identical(other.velocity, _this.velocity) || other.velocity == _this.velocity)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&(identical(other.reorderPoint, _this.reorderPoint) || other.reorderPoint == _this.reorderPoint)&&(identical(other.suggested, _this.suggested) || other.suggested == _this.suggested)&&(identical(other.lastMovement, _this.lastMovement) || other.lastMovement == _this.lastMovement)&&(identical(other.costVisible, _this.costVisible) || other.costVisible == _this.costVisible)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.unitCost, _this.unitCost) || other.unitCost == _this.unitCost)&&const DeepCollectionEquality().equals(other.flags, _this.flags));
}


@override
int get hashCode {
  final _this = this as StockPair;
  return Object.hash(runtimeType,_this.productId,_this.productCode,_this.productName,_this.warehouseId,_this.facilityId,_this.onHand,_this.reserved,_this.available,_this.inTransit,_this.velocity,_this.cover,_this.reorderPoint,_this.suggested,_this.lastMovement,_this.costVisible,_this.value,_this.unitCost,const DeepCollectionEquality().hash(_this.flags));
}

@override
String toString() {
  final _this = this as StockPair;
  return 'StockPair(productId: ${_this.productId}, productCode: ${_this.productCode}, productName: ${_this.productName}, warehouseId: ${_this.warehouseId}, facilityId: ${_this.facilityId}, onHand: ${_this.onHand}, reserved: ${_this.reserved}, available: ${_this.available}, inTransit: ${_this.inTransit}, velocity: ${_this.velocity}, cover: ${_this.cover}, reorderPoint: ${_this.reorderPoint}, suggested: ${_this.suggested}, lastMovement: ${_this.lastMovement}, costVisible: ${_this.costVisible}, value: ${_this.value}, unitCost: ${_this.unitCost}, flags: ${_this.flags})';
}


}

/// @nodoc
abstract mixin class $StockPairCopyWith<$Res>  {
  factory $StockPairCopyWith(StockPair value, $Res Function(StockPair) _then) = _$StockPairCopyWithImpl;
@useResult
$Res call({
 int productId, String productCode, String productName, int warehouseId, int? facilityId, String? onHand, String? reserved, String? available, String? inTransit, String? velocity, String? cover, String? reorderPoint, String? suggested, DateTime? lastMovement, bool costVisible, String? value, String? unitCost, Set<api.DetailFlag> flags
});




}
/// @nodoc
class _$StockPairCopyWithImpl<$Res>
    implements $StockPairCopyWith<$Res> {
  _$StockPairCopyWithImpl(this._self, this._then);

  final StockPair _self;
  final $Res Function(StockPair) _then;

/// Create a copy of StockPair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? productCode = null,Object? productName = null,Object? warehouseId = null,Object? facilityId = freezed,Object? onHand = freezed,Object? reserved = freezed,Object? available = freezed,Object? inTransit = freezed,Object? velocity = freezed,Object? cover = freezed,Object? reorderPoint = freezed,Object? suggested = freezed,Object? lastMovement = freezed,Object? costVisible = null,Object? value = freezed,Object? unitCost = freezed,Object? flags = null,}) {
  return _then(StockPair(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,productCode: null == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,onHand: freezed == onHand ? _self.onHand : onHand // ignore: cast_nullable_to_non_nullable
as String?,reserved: freezed == reserved ? _self.reserved : reserved // ignore: cast_nullable_to_non_nullable
as String?,available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as String?,inTransit: freezed == inTransit ? _self.inTransit : inTransit // ignore: cast_nullable_to_non_nullable
as String?,velocity: freezed == velocity ? _self.velocity : velocity // ignore: cast_nullable_to_non_nullable
as String?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as String?,reorderPoint: freezed == reorderPoint ? _self.reorderPoint : reorderPoint // ignore: cast_nullable_to_non_nullable
as String?,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,lastMovement: freezed == lastMovement ? _self.lastMovement : lastMovement // ignore: cast_nullable_to_non_nullable
as DateTime?,costVisible: null == costVisible ? _self.costVisible : costVisible // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,flags: null == flags ? _self.flags : flags // ignore: cast_nullable_to_non_nullable
as Set<api.DetailFlag>,
  ));
}

}


/// Adds pattern-matching-related methods to [StockPair].
extension StockPairPatterns on StockPair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockPair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockPair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockPair value)  $default,){
final _that = this;
switch (_that) {
case _StockPair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockPair value)?  $default,){
final _that = this;
switch (_that) {
case _StockPair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int productId,  String productCode,  String productName,  int warehouseId,  int? facilityId,  String? onHand,  String? reserved,  String? available,  String? inTransit,  String? velocity,  String? cover,  String? reorderPoint,  String? suggested,  DateTime? lastMovement,  bool costVisible,  String? value,  String? unitCost,  Set<api.DetailFlag> flags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockPair() when $default != null:
return $default(_that.productId,_that.productCode,_that.productName,_that.warehouseId,_that.facilityId,_that.onHand,_that.reserved,_that.available,_that.inTransit,_that.velocity,_that.cover,_that.reorderPoint,_that.suggested,_that.lastMovement,_that.costVisible,_that.value,_that.unitCost,_that.flags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int productId,  String productCode,  String productName,  int warehouseId,  int? facilityId,  String? onHand,  String? reserved,  String? available,  String? inTransit,  String? velocity,  String? cover,  String? reorderPoint,  String? suggested,  DateTime? lastMovement,  bool costVisible,  String? value,  String? unitCost,  Set<api.DetailFlag> flags)  $default,) {final _that = this;
switch (_that) {
case _StockPair():
return $default(_that.productId,_that.productCode,_that.productName,_that.warehouseId,_that.facilityId,_that.onHand,_that.reserved,_that.available,_that.inTransit,_that.velocity,_that.cover,_that.reorderPoint,_that.suggested,_that.lastMovement,_that.costVisible,_that.value,_that.unitCost,_that.flags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int productId,  String productCode,  String productName,  int warehouseId,  int? facilityId,  String? onHand,  String? reserved,  String? available,  String? inTransit,  String? velocity,  String? cover,  String? reorderPoint,  String? suggested,  DateTime? lastMovement,  bool costVisible,  String? value,  String? unitCost,  Set<api.DetailFlag> flags)?  $default,) {final _that = this;
switch (_that) {
case _StockPair() when $default != null:
return $default(_that.productId,_that.productCode,_that.productName,_that.warehouseId,_that.facilityId,_that.onHand,_that.reserved,_that.available,_that.inTransit,_that.velocity,_that.cover,_that.reorderPoint,_that.suggested,_that.lastMovement,_that.costVisible,_that.value,_that.unitCost,_that.flags);case _:
  return null;

}
}

}

/// @nodoc


class _StockPair implements StockPair {
  const _StockPair({required this.productId, required this.productCode, required this.productName, required this.warehouseId, this.facilityId, this.onHand, this.reserved, this.available, this.inTransit, this.velocity, this.cover, this.reorderPoint, this.suggested, this.lastMovement, this.costVisible = false, this.value, this.unitCost,  Set<api.DetailFlag> flags = const <api.DetailFlag>{}}): _flags = flags;
  

@override final  int productId;
/// Empty when the server sends none.
@override final  String productCode;
@override final  String productName;
@override final  int warehouseId;
@override final  int? facilityId;
@override final  String? onHand;
@override final  String? reserved;
@override final  String? available;
@override final  String? inTransit;
@override final  String? velocity;
/// In days.
@override final  String? cover;
@override final  String? reorderPoint;
@override final  String? suggested;
@override final  DateTime? lastMovement;
@override@JsonKey() final  bool costVisible;
@override final  String? value;
@override final  String? unitCost;
/// The flags the server says select the pair, at the default stock
/// options (mbe-api#387).
 final  Set<api.DetailFlag> _flags;
/// The flags the server says select the pair, at the default stock
/// options (mbe-api#387).
@override@JsonKey() Set<api.DetailFlag> get flags {
  if (_flags is EqualUnmodifiableSetView) return _flags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_flags);
}


/// Create a copy of StockPair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockPairCopyWith<_StockPair> get copyWith => __$StockPairCopyWithImpl<_StockPair>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockPair&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productCode, productCode) || other.productCode == productCode)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.onHand, onHand) || other.onHand == onHand)&&(identical(other.reserved, reserved) || other.reserved == reserved)&&(identical(other.available, available) || other.available == available)&&(identical(other.inTransit, inTransit) || other.inTransit == inTransit)&&(identical(other.velocity, velocity) || other.velocity == velocity)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.reorderPoint, reorderPoint) || other.reorderPoint == reorderPoint)&&(identical(other.suggested, suggested) || other.suggested == suggested)&&(identical(other.lastMovement, lastMovement) || other.lastMovement == lastMovement)&&(identical(other.costVisible, costVisible) || other.costVisible == costVisible)&&(identical(other.value, value) || other.value == value)&&(identical(other.unitCost, unitCost) || other.unitCost == unitCost)&&const DeepCollectionEquality().equals(other.flags, _flags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,productCode,productName,warehouseId,facilityId,onHand,reserved,available,inTransit,velocity,cover,reorderPoint,suggested,lastMovement,costVisible,value,unitCost,const DeepCollectionEquality().hash(_flags));
}

@override
String toString() {
    return 'StockPair(productId: $productId, productCode: $productCode, productName: $productName, warehouseId: $warehouseId, facilityId: $facilityId, onHand: $onHand, reserved: $reserved, available: $available, inTransit: $inTransit, velocity: $velocity, cover: $cover, reorderPoint: $reorderPoint, suggested: $suggested, lastMovement: $lastMovement, costVisible: $costVisible, value: $value, unitCost: $unitCost, flags: $flags)';
}


}

/// @nodoc
abstract mixin class _$StockPairCopyWith<$Res> implements $StockPairCopyWith<$Res> {
  factory _$StockPairCopyWith(_StockPair value, $Res Function(_StockPair) _then) = __$StockPairCopyWithImpl;
@override @useResult
$Res call({
 int productId, String productCode, String productName, int warehouseId, int? facilityId, String? onHand, String? reserved, String? available, String? inTransit, String? velocity, String? cover, String? reorderPoint, String? suggested, DateTime? lastMovement, bool costVisible, String? value, String? unitCost, Set<api.DetailFlag> flags
});




}
/// @nodoc
class __$StockPairCopyWithImpl<$Res>
    implements _$StockPairCopyWith<$Res> {
  __$StockPairCopyWithImpl(this._self, this._then);

  final _StockPair _self;
  final $Res Function(_StockPair) _then;

/// Create a copy of StockPair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? productCode = null,Object? productName = null,Object? warehouseId = null,Object? facilityId = freezed,Object? onHand = freezed,Object? reserved = freezed,Object? available = freezed,Object? inTransit = freezed,Object? velocity = freezed,Object? cover = freezed,Object? reorderPoint = freezed,Object? suggested = freezed,Object? lastMovement = freezed,Object? costVisible = null,Object? value = freezed,Object? unitCost = freezed,Object? flags = null,}) {
  return _then(_StockPair(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,productCode: null == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,onHand: freezed == onHand ? _self.onHand : onHand // ignore: cast_nullable_to_non_nullable
as String?,reserved: freezed == reserved ? _self.reserved : reserved // ignore: cast_nullable_to_non_nullable
as String?,available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as String?,inTransit: freezed == inTransit ? _self.inTransit : inTransit // ignore: cast_nullable_to_non_nullable
as String?,velocity: freezed == velocity ? _self.velocity : velocity // ignore: cast_nullable_to_non_nullable
as String?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as String?,reorderPoint: freezed == reorderPoint ? _self.reorderPoint : reorderPoint // ignore: cast_nullable_to_non_nullable
as String?,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,lastMovement: freezed == lastMovement ? _self.lastMovement : lastMovement // ignore: cast_nullable_to_non_nullable
as DateTime?,costVisible: null == costVisible ? _self.costVisible : costVisible // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,flags: null == flags ? _self._flags : flags // ignore: cast_nullable_to_non_nullable
as Set<api.DetailFlag>,
  ));
}


}

/// @nodoc
mixin _$StockPage {

 DateTime get asOf; List<StockPair> get items;/// The pair count.
 int get total; int get pageIndex;/// The server's totals as sent: `quantity`, `suggested`, and `value`
/// (the last absent without the cost privilege).
 Map<String, String> get sums;
/// Create a copy of StockPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockPageCopyWith<StockPage> get copyWith => _$StockPageCopyWithImpl<StockPage>(this as StockPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockPage&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&const DeepCollectionEquality().equals(other.sums, _this.sums));
}


@override
int get hashCode {
  final _this = this as StockPage;
  return Object.hash(runtimeType,_this.asOf,const DeepCollectionEquality().hash(_this.items),_this.total,_this.pageIndex,const DeepCollectionEquality().hash(_this.sums));
}

@override
String toString() {
  final _this = this as StockPage;
  return 'StockPage(asOf: ${_this.asOf}, items: ${_this.items}, total: ${_this.total}, pageIndex: ${_this.pageIndex}, sums: ${_this.sums})';
}


}

/// @nodoc
abstract mixin class $StockPageCopyWith<$Res>  {
  factory $StockPageCopyWith(StockPage value, $Res Function(StockPage) _then) = _$StockPageCopyWithImpl;
@useResult
$Res call({
 DateTime asOf, List<StockPair> items, int total, int pageIndex, Map<String, String> sums
});




}
/// @nodoc
class _$StockPageCopyWithImpl<$Res>
    implements $StockPageCopyWith<$Res> {
  _$StockPageCopyWithImpl(this._self, this._then);

  final StockPage _self;
  final $Res Function(StockPage) _then;

/// Create a copy of StockPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asOf = null,Object? items = null,Object? total = null,Object? pageIndex = null,Object? sums = null,}) {
  return _then(StockPage(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<StockPair>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,sums: null == sums ? _self.sums : sums // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [StockPage].
extension StockPagePatterns on StockPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockPage value)  $default,){
final _that = this;
switch (_that) {
case _StockPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockPage value)?  $default,){
final _that = this;
switch (_that) {
case _StockPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime asOf,  List<StockPair> items,  int total,  int pageIndex,  Map<String, String> sums)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockPage() when $default != null:
return $default(_that.asOf,_that.items,_that.total,_that.pageIndex,_that.sums);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime asOf,  List<StockPair> items,  int total,  int pageIndex,  Map<String, String> sums)  $default,) {final _that = this;
switch (_that) {
case _StockPage():
return $default(_that.asOf,_that.items,_that.total,_that.pageIndex,_that.sums);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime asOf,  List<StockPair> items,  int total,  int pageIndex,  Map<String, String> sums)?  $default,) {final _that = this;
switch (_that) {
case _StockPage() when $default != null:
return $default(_that.asOf,_that.items,_that.total,_that.pageIndex,_that.sums);case _:
  return null;

}
}

}

/// @nodoc


class _StockPage extends StockPage {
  const _StockPage({required this.asOf, required  List<StockPair> items, required this.total, required this.pageIndex,  Map<String, String> sums = const <String, String>{}}): _items = items,_sums = sums,super._();
  

@override final  DateTime asOf;
 final  List<StockPair> _items;
@override List<StockPair> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The pair count.
@override final  int total;
@override final  int pageIndex;
/// The server's totals as sent: `quantity`, `suggested`, and `value`
/// (the last absent without the cost privilege).
 final  Map<String, String> _sums;
/// The server's totals as sent: `quantity`, `suggested`, and `value`
/// (the last absent without the cost privilege).
@override@JsonKey() Map<String, String> get sums {
  if (_sums is EqualUnmodifiableMapView) return _sums;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_sums);
}


/// Create a copy of StockPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockPageCopyWith<_StockPage> get copyWith => __$StockPageCopyWithImpl<_StockPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockPage&&(identical(other.asOf, asOf) || other.asOf == asOf)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&const DeepCollectionEquality().equals(other.sums, _sums));
}


@override
int get hashCode {
    return Object.hash(runtimeType,asOf,const DeepCollectionEquality().hash(_items),total,pageIndex,const DeepCollectionEquality().hash(_sums));
}

@override
String toString() {
    return 'StockPage(asOf: $asOf, items: $items, total: $total, pageIndex: $pageIndex, sums: $sums)';
}


}

/// @nodoc
abstract mixin class _$StockPageCopyWith<$Res> implements $StockPageCopyWith<$Res> {
  factory _$StockPageCopyWith(_StockPage value, $Res Function(_StockPage) _then) = __$StockPageCopyWithImpl;
@override @useResult
$Res call({
 DateTime asOf, List<StockPair> items, int total, int pageIndex, Map<String, String> sums
});




}
/// @nodoc
class __$StockPageCopyWithImpl<$Res>
    implements _$StockPageCopyWith<$Res> {
  __$StockPageCopyWithImpl(this._self, this._then);

  final _StockPage _self;
  final $Res Function(_StockPage) _then;

/// Create a copy of StockPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asOf = null,Object? items = null,Object? total = null,Object? pageIndex = null,Object? sums = null,}) {
  return _then(_StockPage(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<StockPair>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,sums: null == sums ? _self._sums : sums // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc
mixin _$StockKpis {

 String? get stockValue;/// A ratio.
 String? get costCoverage; String? get onHand; String? get suggestedQuantity;/// Over the 365 days ending on the day; the warehouse's own when one is
/// chosen.
 String? get turnover;
/// Create a copy of StockKpis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockKpisCopyWith<StockKpis> get copyWith => _$StockKpisCopyWithImpl<StockKpis>(this as StockKpis, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockKpis;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockKpis&&(identical(other.stockValue, _this.stockValue) || other.stockValue == _this.stockValue)&&(identical(other.costCoverage, _this.costCoverage) || other.costCoverage == _this.costCoverage)&&(identical(other.onHand, _this.onHand) || other.onHand == _this.onHand)&&(identical(other.suggestedQuantity, _this.suggestedQuantity) || other.suggestedQuantity == _this.suggestedQuantity)&&(identical(other.turnover, _this.turnover) || other.turnover == _this.turnover));
}


@override
int get hashCode {
  final _this = this as StockKpis;
  return Object.hash(runtimeType,_this.stockValue,_this.costCoverage,_this.onHand,_this.suggestedQuantity,_this.turnover);
}

@override
String toString() {
  final _this = this as StockKpis;
  return 'StockKpis(stockValue: ${_this.stockValue}, costCoverage: ${_this.costCoverage}, onHand: ${_this.onHand}, suggestedQuantity: ${_this.suggestedQuantity}, turnover: ${_this.turnover})';
}


}

/// @nodoc
abstract mixin class $StockKpisCopyWith<$Res>  {
  factory $StockKpisCopyWith(StockKpis value, $Res Function(StockKpis) _then) = _$StockKpisCopyWithImpl;
@useResult
$Res call({
 String? stockValue, String? costCoverage, String? onHand, String? suggestedQuantity, String? turnover
});




}
/// @nodoc
class _$StockKpisCopyWithImpl<$Res>
    implements $StockKpisCopyWith<$Res> {
  _$StockKpisCopyWithImpl(this._self, this._then);

  final StockKpis _self;
  final $Res Function(StockKpis) _then;

/// Create a copy of StockKpis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stockValue = freezed,Object? costCoverage = freezed,Object? onHand = freezed,Object? suggestedQuantity = freezed,Object? turnover = freezed,}) {
  return _then(StockKpis(
stockValue: freezed == stockValue ? _self.stockValue : stockValue // ignore: cast_nullable_to_non_nullable
as String?,costCoverage: freezed == costCoverage ? _self.costCoverage : costCoverage // ignore: cast_nullable_to_non_nullable
as String?,onHand: freezed == onHand ? _self.onHand : onHand // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuantity: freezed == suggestedQuantity ? _self.suggestedQuantity : suggestedQuantity // ignore: cast_nullable_to_non_nullable
as String?,turnover: freezed == turnover ? _self.turnover : turnover // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StockKpis].
extension StockKpisPatterns on StockKpis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockKpis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockKpis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockKpis value)  $default,){
final _that = this;
switch (_that) {
case _StockKpis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockKpis value)?  $default,){
final _that = this;
switch (_that) {
case _StockKpis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? stockValue,  String? costCoverage,  String? onHand,  String? suggestedQuantity,  String? turnover)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockKpis() when $default != null:
return $default(_that.stockValue,_that.costCoverage,_that.onHand,_that.suggestedQuantity,_that.turnover);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? stockValue,  String? costCoverage,  String? onHand,  String? suggestedQuantity,  String? turnover)  $default,) {final _that = this;
switch (_that) {
case _StockKpis():
return $default(_that.stockValue,_that.costCoverage,_that.onHand,_that.suggestedQuantity,_that.turnover);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? stockValue,  String? costCoverage,  String? onHand,  String? suggestedQuantity,  String? turnover)?  $default,) {final _that = this;
switch (_that) {
case _StockKpis() when $default != null:
return $default(_that.stockValue,_that.costCoverage,_that.onHand,_that.suggestedQuantity,_that.turnover);case _:
  return null;

}
}

}

/// @nodoc


class _StockKpis implements StockKpis {
  const _StockKpis({this.stockValue, this.costCoverage, this.onHand, this.suggestedQuantity, this.turnover});
  

@override final  String? stockValue;
/// A ratio.
@override final  String? costCoverage;
@override final  String? onHand;
@override final  String? suggestedQuantity;
/// Over the 365 days ending on the day; the warehouse's own when one is
/// chosen.
@override final  String? turnover;

/// Create a copy of StockKpis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockKpisCopyWith<_StockKpis> get copyWith => __$StockKpisCopyWithImpl<_StockKpis>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockKpis&&(identical(other.stockValue, stockValue) || other.stockValue == stockValue)&&(identical(other.costCoverage, costCoverage) || other.costCoverage == costCoverage)&&(identical(other.onHand, onHand) || other.onHand == onHand)&&(identical(other.suggestedQuantity, suggestedQuantity) || other.suggestedQuantity == suggestedQuantity)&&(identical(other.turnover, turnover) || other.turnover == turnover));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stockValue,costCoverage,onHand,suggestedQuantity,turnover);
}

@override
String toString() {
    return 'StockKpis(stockValue: $stockValue, costCoverage: $costCoverage, onHand: $onHand, suggestedQuantity: $suggestedQuantity, turnover: $turnover)';
}


}

/// @nodoc
abstract mixin class _$StockKpisCopyWith<$Res> implements $StockKpisCopyWith<$Res> {
  factory _$StockKpisCopyWith(_StockKpis value, $Res Function(_StockKpis) _then) = __$StockKpisCopyWithImpl;
@override @useResult
$Res call({
 String? stockValue, String? costCoverage, String? onHand, String? suggestedQuantity, String? turnover
});




}
/// @nodoc
class __$StockKpisCopyWithImpl<$Res>
    implements _$StockKpisCopyWith<$Res> {
  __$StockKpisCopyWithImpl(this._self, this._then);

  final _StockKpis _self;
  final $Res Function(_StockKpis) _then;

/// Create a copy of StockKpis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stockValue = freezed,Object? costCoverage = freezed,Object? onHand = freezed,Object? suggestedQuantity = freezed,Object? turnover = freezed,}) {
  return _then(_StockKpis(
stockValue: freezed == stockValue ? _self.stockValue : stockValue // ignore: cast_nullable_to_non_nullable
as String?,costCoverage: freezed == costCoverage ? _self.costCoverage : costCoverage // ignore: cast_nullable_to_non_nullable
as String?,onHand: freezed == onHand ? _self.onHand : onHand // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuantity: freezed == suggestedQuantity ? _self.suggestedQuantity : suggestedQuantity // ignore: cast_nullable_to_non_nullable
as String?,turnover: freezed == turnover ? _self.turnover : turnover // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$StockRowLabels {

 bool get stockOut; bool get belowReorder; bool get slow;
/// Create a copy of StockRowLabels
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockRowLabelsCopyWith<StockRowLabels> get copyWith => _$StockRowLabelsCopyWithImpl<StockRowLabels>(this as StockRowLabels, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockRowLabels;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockRowLabels&&(identical(other.stockOut, _this.stockOut) || other.stockOut == _this.stockOut)&&(identical(other.belowReorder, _this.belowReorder) || other.belowReorder == _this.belowReorder)&&(identical(other.slow, _this.slow) || other.slow == _this.slow));
}


@override
int get hashCode {
  final _this = this as StockRowLabels;
  return Object.hash(runtimeType,_this.stockOut,_this.belowReorder,_this.slow);
}

@override
String toString() {
  final _this = this as StockRowLabels;
  return 'StockRowLabels(stockOut: ${_this.stockOut}, belowReorder: ${_this.belowReorder}, slow: ${_this.slow})';
}


}

/// @nodoc
abstract mixin class $StockRowLabelsCopyWith<$Res>  {
  factory $StockRowLabelsCopyWith(StockRowLabels value, $Res Function(StockRowLabels) _then) = _$StockRowLabelsCopyWithImpl;
@useResult
$Res call({
 bool stockOut, bool belowReorder, bool slow
});




}
/// @nodoc
class _$StockRowLabelsCopyWithImpl<$Res>
    implements $StockRowLabelsCopyWith<$Res> {
  _$StockRowLabelsCopyWithImpl(this._self, this._then);

  final StockRowLabels _self;
  final $Res Function(StockRowLabels) _then;

/// Create a copy of StockRowLabels
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stockOut = null,Object? belowReorder = null,Object? slow = null,}) {
  return _then(StockRowLabels(
stockOut: null == stockOut ? _self.stockOut : stockOut // ignore: cast_nullable_to_non_nullable
as bool,belowReorder: null == belowReorder ? _self.belowReorder : belowReorder // ignore: cast_nullable_to_non_nullable
as bool,slow: null == slow ? _self.slow : slow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StockRowLabels].
extension StockRowLabelsPatterns on StockRowLabels {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockRowLabels value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockRowLabels() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockRowLabels value)  $default,){
final _that = this;
switch (_that) {
case _StockRowLabels():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockRowLabels value)?  $default,){
final _that = this;
switch (_that) {
case _StockRowLabels() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool stockOut,  bool belowReorder,  bool slow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockRowLabels() when $default != null:
return $default(_that.stockOut,_that.belowReorder,_that.slow);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool stockOut,  bool belowReorder,  bool slow)  $default,) {final _that = this;
switch (_that) {
case _StockRowLabels():
return $default(_that.stockOut,_that.belowReorder,_that.slow);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool stockOut,  bool belowReorder,  bool slow)?  $default,) {final _that = this;
switch (_that) {
case _StockRowLabels() when $default != null:
return $default(_that.stockOut,_that.belowReorder,_that.slow);case _:
  return null;

}
}

}

/// @nodoc


class _StockRowLabels extends StockRowLabels {
  const _StockRowLabels({this.stockOut = false, this.belowReorder = false, this.slow = false}): super._();
  

@override@JsonKey() final  bool stockOut;
@override@JsonKey() final  bool belowReorder;
@override@JsonKey() final  bool slow;

/// Create a copy of StockRowLabels
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockRowLabelsCopyWith<_StockRowLabels> get copyWith => __$StockRowLabelsCopyWithImpl<_StockRowLabels>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockRowLabels&&(identical(other.stockOut, stockOut) || other.stockOut == stockOut)&&(identical(other.belowReorder, belowReorder) || other.belowReorder == belowReorder)&&(identical(other.slow, slow) || other.slow == slow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stockOut,belowReorder,slow);
}

@override
String toString() {
    return 'StockRowLabels(stockOut: $stockOut, belowReorder: $belowReorder, slow: $slow)';
}


}

/// @nodoc
abstract mixin class _$StockRowLabelsCopyWith<$Res> implements $StockRowLabelsCopyWith<$Res> {
  factory _$StockRowLabelsCopyWith(_StockRowLabels value, $Res Function(_StockRowLabels) _then) = __$StockRowLabelsCopyWithImpl;
@override @useResult
$Res call({
 bool stockOut, bool belowReorder, bool slow
});




}
/// @nodoc
class __$StockRowLabelsCopyWithImpl<$Res>
    implements _$StockRowLabelsCopyWith<$Res> {
  __$StockRowLabelsCopyWithImpl(this._self, this._then);

  final _StockRowLabels _self;
  final $Res Function(_StockRowLabels) _then;

/// Create a copy of StockRowLabels
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stockOut = null,Object? belowReorder = null,Object? slow = null,}) {
  return _then(_StockRowLabels(
stockOut: null == stockOut ? _self.stockOut : stockOut // ignore: cast_nullable_to_non_nullable
as bool,belowReorder: null == belowReorder ? _self.belowReorder : belowReorder // ignore: cast_nullable_to_non_nullable
as bool,slow: null == slow ? _self.slow : slow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
