// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'kardex.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KardexPage {

 DateTime get asOf; String? get warehouseName; String get opening; String get closing;/// The row count of the whole range, for paging.
 int get total; int get pageIndex; List<KardexEntry> get rows; String? get unitCost;
/// Create a copy of KardexPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KardexPageCopyWith<KardexPage> get copyWith => _$KardexPageCopyWithImpl<KardexPage>(this as KardexPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KardexPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KardexPage&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.warehouseName, _this.warehouseName) || other.warehouseName == _this.warehouseName)&&(identical(other.opening, _this.opening) || other.opening == _this.opening)&&(identical(other.closing, _this.closing) || other.closing == _this.closing)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.unitCost, _this.unitCost) || other.unitCost == _this.unitCost));
}


@override
int get hashCode {
  final _this = this as KardexPage;
  return Object.hash(runtimeType,_this.asOf,_this.warehouseName,_this.opening,_this.closing,_this.total,_this.pageIndex,const DeepCollectionEquality().hash(_this.rows),_this.unitCost);
}

@override
String toString() {
  final _this = this as KardexPage;
  return 'KardexPage(asOf: ${_this.asOf}, warehouseName: ${_this.warehouseName}, opening: ${_this.opening}, closing: ${_this.closing}, total: ${_this.total}, pageIndex: ${_this.pageIndex}, rows: ${_this.rows}, unitCost: ${_this.unitCost})';
}


}

/// @nodoc
abstract mixin class $KardexPageCopyWith<$Res>  {
  factory $KardexPageCopyWith(KardexPage value, $Res Function(KardexPage) _then) = _$KardexPageCopyWithImpl;
@useResult
$Res call({
 DateTime asOf, String? warehouseName, String opening, String closing, int total, int pageIndex, List<KardexEntry> rows, String? unitCost
});




}
/// @nodoc
class _$KardexPageCopyWithImpl<$Res>
    implements $KardexPageCopyWith<$Res> {
  _$KardexPageCopyWithImpl(this._self, this._then);

  final KardexPage _self;
  final $Res Function(KardexPage) _then;

/// Create a copy of KardexPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asOf = null,Object? warehouseName = freezed,Object? opening = null,Object? closing = null,Object? total = null,Object? pageIndex = null,Object? rows = null,Object? unitCost = freezed,}) {
  return _then(KardexPage(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,warehouseName: freezed == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String?,opening: null == opening ? _self.opening : opening // ignore: cast_nullable_to_non_nullable
as String,closing: null == closing ? _self.closing : closing // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<KardexEntry>,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [KardexPage].
extension KardexPagePatterns on KardexPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KardexPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KardexPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KardexPage value)  $default,){
final _that = this;
switch (_that) {
case _KardexPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KardexPage value)?  $default,){
final _that = this;
switch (_that) {
case _KardexPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime asOf,  String? warehouseName,  String opening,  String closing,  int total,  int pageIndex,  List<KardexEntry> rows,  String? unitCost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KardexPage() when $default != null:
return $default(_that.asOf,_that.warehouseName,_that.opening,_that.closing,_that.total,_that.pageIndex,_that.rows,_that.unitCost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime asOf,  String? warehouseName,  String opening,  String closing,  int total,  int pageIndex,  List<KardexEntry> rows,  String? unitCost)  $default,) {final _that = this;
switch (_that) {
case _KardexPage():
return $default(_that.asOf,_that.warehouseName,_that.opening,_that.closing,_that.total,_that.pageIndex,_that.rows,_that.unitCost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime asOf,  String? warehouseName,  String opening,  String closing,  int total,  int pageIndex,  List<KardexEntry> rows,  String? unitCost)?  $default,) {final _that = this;
switch (_that) {
case _KardexPage() when $default != null:
return $default(_that.asOf,_that.warehouseName,_that.opening,_that.closing,_that.total,_that.pageIndex,_that.rows,_that.unitCost);case _:
  return null;

}
}

}

/// @nodoc


class _KardexPage implements KardexPage {
  const _KardexPage({required this.asOf, this.warehouseName, required this.opening, required this.closing, required this.total, required this.pageIndex, required  List<KardexEntry> rows, this.unitCost}): _rows = rows;
  

@override final  DateTime asOf;
@override final  String? warehouseName;
@override final  String opening;
@override final  String closing;
/// The row count of the whole range, for paging.
@override final  int total;
@override final  int pageIndex;
 final  List<KardexEntry> _rows;
@override List<KardexEntry> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  String? unitCost;

/// Create a copy of KardexPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KardexPageCopyWith<_KardexPage> get copyWith => __$KardexPageCopyWithImpl<_KardexPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KardexPage&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.warehouseName, warehouseName) || other.warehouseName == warehouseName)&&(identical(other.opening, opening) || other.opening == opening)&&(identical(other.closing, closing) || other.closing == closing)&&(identical(other.total, total) || other.total == total)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.unitCost, unitCost) || other.unitCost == unitCost));
}


@override
int get hashCode {
    return Object.hash(runtimeType,asOf,warehouseName,opening,closing,total,pageIndex,const DeepCollectionEquality().hash(_rows),unitCost);
}

@override
String toString() {
    return 'KardexPage(asOf: $asOf, warehouseName: $warehouseName, opening: $opening, closing: $closing, total: $total, pageIndex: $pageIndex, rows: $rows, unitCost: $unitCost)';
}


}

/// @nodoc
abstract mixin class _$KardexPageCopyWith<$Res> implements $KardexPageCopyWith<$Res> {
  factory _$KardexPageCopyWith(_KardexPage value, $Res Function(_KardexPage) _then) = __$KardexPageCopyWithImpl;
@override @useResult
$Res call({
 DateTime asOf, String? warehouseName, String opening, String closing, int total, int pageIndex, List<KardexEntry> rows, String? unitCost
});




}
/// @nodoc
class __$KardexPageCopyWithImpl<$Res>
    implements _$KardexPageCopyWith<$Res> {
  __$KardexPageCopyWithImpl(this._self, this._then);

  final _KardexPage _self;
  final $Res Function(_KardexPage) _then;

/// Create a copy of KardexPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asOf = null,Object? warehouseName = freezed,Object? opening = null,Object? closing = null,Object? total = null,Object? pageIndex = null,Object? rows = null,Object? unitCost = freezed,}) {
  return _then(_KardexPage(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,warehouseName: freezed == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String?,opening: null == opening ? _self.opening : opening // ignore: cast_nullable_to_non_nullable
as String,closing: null == closing ? _self.closing : closing // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<KardexEntry>,unitCost: freezed == unitCost ? _self.unitCost : unitCost // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$KardexEntry {

/// Wall-clock time (spec 043).
 DateTime get date;/// The transaction type number.
 int get movementType;/// Null means there is no document to link.
 int? get documentId; int get reference;/// Signed: an entry when positive, an exit when negative.
 String get quantity; String get balance;/// The running balance at today's unit cost; null when uncosted, and
/// not shown without the cost privilege.
 String? get balanceValue;
/// Create a copy of KardexEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KardexEntryCopyWith<KardexEntry> get copyWith => _$KardexEntryCopyWithImpl<KardexEntry>(this as KardexEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KardexEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KardexEntry&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.movementType, _this.movementType) || other.movementType == _this.movementType)&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.balanceValue, _this.balanceValue) || other.balanceValue == _this.balanceValue));
}


@override
int get hashCode {
  final _this = this as KardexEntry;
  return Object.hash(runtimeType,_this.date,_this.movementType,_this.documentId,_this.reference,_this.quantity,_this.balance,_this.balanceValue);
}

@override
String toString() {
  final _this = this as KardexEntry;
  return 'KardexEntry(date: ${_this.date}, movementType: ${_this.movementType}, documentId: ${_this.documentId}, reference: ${_this.reference}, quantity: ${_this.quantity}, balance: ${_this.balance}, balanceValue: ${_this.balanceValue})';
}


}

/// @nodoc
abstract mixin class $KardexEntryCopyWith<$Res>  {
  factory $KardexEntryCopyWith(KardexEntry value, $Res Function(KardexEntry) _then) = _$KardexEntryCopyWithImpl;
@useResult
$Res call({
 DateTime date, int movementType, int? documentId, int reference, String quantity, String balance, String? balanceValue
});




}
/// @nodoc
class _$KardexEntryCopyWithImpl<$Res>
    implements $KardexEntryCopyWith<$Res> {
  _$KardexEntryCopyWithImpl(this._self, this._then);

  final KardexEntry _self;
  final $Res Function(KardexEntry) _then;

/// Create a copy of KardexEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? movementType = null,Object? documentId = freezed,Object? reference = null,Object? quantity = null,Object? balance = null,Object? balanceValue = freezed,}) {
  return _then(KardexEntry(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,movementType: null == movementType ? _self.movementType : movementType // ignore: cast_nullable_to_non_nullable
as int,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as int?,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as String,balanceValue: freezed == balanceValue ? _self.balanceValue : balanceValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [KardexEntry].
extension KardexEntryPatterns on KardexEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KardexEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KardexEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KardexEntry value)  $default,){
final _that = this;
switch (_that) {
case _KardexEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KardexEntry value)?  $default,){
final _that = this;
switch (_that) {
case _KardexEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  int movementType,  int? documentId,  int reference,  String quantity,  String balance,  String? balanceValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KardexEntry() when $default != null:
return $default(_that.date,_that.movementType,_that.documentId,_that.reference,_that.quantity,_that.balance,_that.balanceValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  int movementType,  int? documentId,  int reference,  String quantity,  String balance,  String? balanceValue)  $default,) {final _that = this;
switch (_that) {
case _KardexEntry():
return $default(_that.date,_that.movementType,_that.documentId,_that.reference,_that.quantity,_that.balance,_that.balanceValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  int movementType,  int? documentId,  int reference,  String quantity,  String balance,  String? balanceValue)?  $default,) {final _that = this;
switch (_that) {
case _KardexEntry() when $default != null:
return $default(_that.date,_that.movementType,_that.documentId,_that.reference,_that.quantity,_that.balance,_that.balanceValue);case _:
  return null;

}
}

}

/// @nodoc


class _KardexEntry implements KardexEntry {
  const _KardexEntry({required this.date, required this.movementType, this.documentId, required this.reference, required this.quantity, required this.balance, this.balanceValue});
  

/// Wall-clock time (spec 043).
@override final  DateTime date;
/// The transaction type number.
@override final  int movementType;
/// Null means there is no document to link.
@override final  int? documentId;
@override final  int reference;
/// Signed: an entry when positive, an exit when negative.
@override final  String quantity;
@override final  String balance;
/// The running balance at today's unit cost; null when uncosted, and
/// not shown without the cost privilege.
@override final  String? balanceValue;

/// Create a copy of KardexEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KardexEntryCopyWith<_KardexEntry> get copyWith => __$KardexEntryCopyWithImpl<_KardexEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KardexEntry&&(identical(other.date, date) || other.date == date)&&(identical(other.movementType, movementType) || other.movementType == movementType)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.balanceValue, balanceValue) || other.balanceValue == balanceValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,movementType,documentId,reference,quantity,balance,balanceValue);
}

@override
String toString() {
    return 'KardexEntry(date: $date, movementType: $movementType, documentId: $documentId, reference: $reference, quantity: $quantity, balance: $balance, balanceValue: $balanceValue)';
}


}

/// @nodoc
abstract mixin class _$KardexEntryCopyWith<$Res> implements $KardexEntryCopyWith<$Res> {
  factory _$KardexEntryCopyWith(_KardexEntry value, $Res Function(_KardexEntry) _then) = __$KardexEntryCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, int movementType, int? documentId, int reference, String quantity, String balance, String? balanceValue
});




}
/// @nodoc
class __$KardexEntryCopyWithImpl<$Res>
    implements _$KardexEntryCopyWith<$Res> {
  __$KardexEntryCopyWithImpl(this._self, this._then);

  final _KardexEntry _self;
  final $Res Function(_KardexEntry) _then;

/// Create a copy of KardexEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? movementType = null,Object? documentId = freezed,Object? reference = null,Object? quantity = null,Object? balance = null,Object? balanceValue = freezed,}) {
  return _then(_KardexEntry(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,movementType: null == movementType ? _self.movementType : movementType // ignore: cast_nullable_to_non_nullable
as int,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as int?,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as String,balanceValue: freezed == balanceValue ? _self.balanceValue : balanceValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$KardexTotals {

 String? get unitsIn; String? get unitsOut;
/// Create a copy of KardexTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KardexTotalsCopyWith<KardexTotals> get copyWith => _$KardexTotalsCopyWithImpl<KardexTotals>(this as KardexTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KardexTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KardexTotals&&(identical(other.unitsIn, _this.unitsIn) || other.unitsIn == _this.unitsIn)&&(identical(other.unitsOut, _this.unitsOut) || other.unitsOut == _this.unitsOut));
}


@override
int get hashCode {
  final _this = this as KardexTotals;
  return Object.hash(runtimeType,_this.unitsIn,_this.unitsOut);
}

@override
String toString() {
  final _this = this as KardexTotals;
  return 'KardexTotals(unitsIn: ${_this.unitsIn}, unitsOut: ${_this.unitsOut})';
}


}

/// @nodoc
abstract mixin class $KardexTotalsCopyWith<$Res>  {
  factory $KardexTotalsCopyWith(KardexTotals value, $Res Function(KardexTotals) _then) = _$KardexTotalsCopyWithImpl;
@useResult
$Res call({
 String? unitsIn, String? unitsOut
});




}
/// @nodoc
class _$KardexTotalsCopyWithImpl<$Res>
    implements $KardexTotalsCopyWith<$Res> {
  _$KardexTotalsCopyWithImpl(this._self, this._then);

  final KardexTotals _self;
  final $Res Function(KardexTotals) _then;

/// Create a copy of KardexTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unitsIn = freezed,Object? unitsOut = freezed,}) {
  return _then(KardexTotals(
unitsIn: freezed == unitsIn ? _self.unitsIn : unitsIn // ignore: cast_nullable_to_non_nullable
as String?,unitsOut: freezed == unitsOut ? _self.unitsOut : unitsOut // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [KardexTotals].
extension KardexTotalsPatterns on KardexTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KardexTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KardexTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KardexTotals value)  $default,){
final _that = this;
switch (_that) {
case _KardexTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KardexTotals value)?  $default,){
final _that = this;
switch (_that) {
case _KardexTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? unitsIn,  String? unitsOut)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KardexTotals() when $default != null:
return $default(_that.unitsIn,_that.unitsOut);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? unitsIn,  String? unitsOut)  $default,) {final _that = this;
switch (_that) {
case _KardexTotals():
return $default(_that.unitsIn,_that.unitsOut);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? unitsIn,  String? unitsOut)?  $default,) {final _that = this;
switch (_that) {
case _KardexTotals() when $default != null:
return $default(_that.unitsIn,_that.unitsOut);case _:
  return null;

}
}

}

/// @nodoc


class _KardexTotals implements KardexTotals {
  const _KardexTotals({this.unitsIn, this.unitsOut});
  

@override final  String? unitsIn;
@override final  String? unitsOut;

/// Create a copy of KardexTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KardexTotalsCopyWith<_KardexTotals> get copyWith => __$KardexTotalsCopyWithImpl<_KardexTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KardexTotals&&(identical(other.unitsIn, unitsIn) || other.unitsIn == unitsIn)&&(identical(other.unitsOut, unitsOut) || other.unitsOut == unitsOut));
}


@override
int get hashCode {
    return Object.hash(runtimeType,unitsIn,unitsOut);
}

@override
String toString() {
    return 'KardexTotals(unitsIn: $unitsIn, unitsOut: $unitsOut)';
}


}

/// @nodoc
abstract mixin class _$KardexTotalsCopyWith<$Res> implements $KardexTotalsCopyWith<$Res> {
  factory _$KardexTotalsCopyWith(_KardexTotals value, $Res Function(_KardexTotals) _then) = __$KardexTotalsCopyWithImpl;
@override @useResult
$Res call({
 String? unitsIn, String? unitsOut
});




}
/// @nodoc
class __$KardexTotalsCopyWithImpl<$Res>
    implements _$KardexTotalsCopyWith<$Res> {
  __$KardexTotalsCopyWithImpl(this._self, this._then);

  final _KardexTotals _self;
  final $Res Function(_KardexTotals) _then;

/// Create a copy of KardexTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unitsIn = freezed,Object? unitsOut = freezed,}) {
  return _then(_KardexTotals(
unitsIn: freezed == unitsIn ? _self.unitsIn : unitsIn // ignore: cast_nullable_to_non_nullable
as String?,unitsOut: freezed == unitsOut ? _self.unitsOut : unitsOut // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$KardexDocumentRef {

 int get type; int get id; int? get facilityId; int? get serial;
/// Create a copy of KardexDocumentRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KardexDocumentRefCopyWith<KardexDocumentRef> get copyWith => _$KardexDocumentRefCopyWithImpl<KardexDocumentRef>(this as KardexDocumentRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KardexDocumentRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KardexDocumentRef&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.serial, _this.serial) || other.serial == _this.serial));
}


@override
int get hashCode {
  final _this = this as KardexDocumentRef;
  return Object.hash(runtimeType,_this.type,_this.id,_this.facilityId,_this.serial);
}

@override
String toString() {
  final _this = this as KardexDocumentRef;
  return 'KardexDocumentRef(type: ${_this.type}, id: ${_this.id}, facilityId: ${_this.facilityId}, serial: ${_this.serial})';
}


}

/// @nodoc
abstract mixin class $KardexDocumentRefCopyWith<$Res>  {
  factory $KardexDocumentRefCopyWith(KardexDocumentRef value, $Res Function(KardexDocumentRef) _then) = _$KardexDocumentRefCopyWithImpl;
@useResult
$Res call({
 int type, int id, int? facilityId, int? serial
});




}
/// @nodoc
class _$KardexDocumentRefCopyWithImpl<$Res>
    implements $KardexDocumentRefCopyWith<$Res> {
  _$KardexDocumentRefCopyWithImpl(this._self, this._then);

  final KardexDocumentRef _self;
  final $Res Function(KardexDocumentRef) _then;

/// Create a copy of KardexDocumentRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? id = null,Object? facilityId = freezed,Object? serial = freezed,}) {
  return _then(KardexDocumentRef(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [KardexDocumentRef].
extension KardexDocumentRefPatterns on KardexDocumentRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KardexDocumentRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KardexDocumentRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KardexDocumentRef value)  $default,){
final _that = this;
switch (_that) {
case _KardexDocumentRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KardexDocumentRef value)?  $default,){
final _that = this;
switch (_that) {
case _KardexDocumentRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int type,  int id,  int? facilityId,  int? serial)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KardexDocumentRef() when $default != null:
return $default(_that.type,_that.id,_that.facilityId,_that.serial);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int type,  int id,  int? facilityId,  int? serial)  $default,) {final _that = this;
switch (_that) {
case _KardexDocumentRef():
return $default(_that.type,_that.id,_that.facilityId,_that.serial);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int type,  int id,  int? facilityId,  int? serial)?  $default,) {final _that = this;
switch (_that) {
case _KardexDocumentRef() when $default != null:
return $default(_that.type,_that.id,_that.facilityId,_that.serial);case _:
  return null;

}
}

}

/// @nodoc


class _KardexDocumentRef implements KardexDocumentRef {
  const _KardexDocumentRef({required this.type, required this.id, this.facilityId, this.serial});
  

@override final  int type;
@override final  int id;
@override final  int? facilityId;
@override final  int? serial;

/// Create a copy of KardexDocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KardexDocumentRefCopyWith<_KardexDocumentRef> get copyWith => __$KardexDocumentRefCopyWithImpl<_KardexDocumentRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KardexDocumentRef&&(identical(other.type, type) || other.type == type)&&(identical(other.id, id) || other.id == id)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.serial, serial) || other.serial == serial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,id,facilityId,serial);
}

@override
String toString() {
    return 'KardexDocumentRef(type: $type, id: $id, facilityId: $facilityId, serial: $serial)';
}


}

/// @nodoc
abstract mixin class _$KardexDocumentRefCopyWith<$Res> implements $KardexDocumentRefCopyWith<$Res> {
  factory _$KardexDocumentRefCopyWith(_KardexDocumentRef value, $Res Function(_KardexDocumentRef) _then) = __$KardexDocumentRefCopyWithImpl;
@override @useResult
$Res call({
 int type, int id, int? facilityId, int? serial
});




}
/// @nodoc
class __$KardexDocumentRefCopyWithImpl<$Res>
    implements _$KardexDocumentRefCopyWith<$Res> {
  __$KardexDocumentRefCopyWithImpl(this._self, this._then);

  final _KardexDocumentRef _self;
  final $Res Function(_KardexDocumentRef) _then;

/// Create a copy of KardexDocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? id = null,Object? facilityId = freezed,Object? serial = freezed,}) {
  return _then(_KardexDocumentRef(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,facilityId: freezed == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
