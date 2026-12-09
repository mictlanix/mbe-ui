// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_voucher.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExpenseVoucherSummary {

/// The voucher number: global, with no serial.
 int get id; ExpenseVoucherState get state; int get facilityId; int get cashSessionId;/// An employee id.
 int get creatorId; String? get creatorName;/// Creation time, then confirmation time.
 DateTime get date; String? get comment; Decimal get total; int get lineCount;
/// Create a copy of ExpenseVoucherSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseVoucherSummaryCopyWith<ExpenseVoucherSummary> get copyWith => _$ExpenseVoucherSummaryCopyWithImpl<ExpenseVoucherSummary>(this as ExpenseVoucherSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseVoucherSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseVoucherSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.cashSessionId, _this.cashSessionId) || other.cashSessionId == _this.cashSessionId)&&(identical(other.creatorId, _this.creatorId) || other.creatorId == _this.creatorId)&&(identical(other.creatorName, _this.creatorName) || other.creatorName == _this.creatorName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lineCount, _this.lineCount) || other.lineCount == _this.lineCount));
}


@override
int get hashCode {
  final _this = this as ExpenseVoucherSummary;
  return Object.hash(runtimeType,_this.id,_this.state,_this.facilityId,_this.cashSessionId,_this.creatorId,_this.creatorName,_this.date,_this.comment,_this.total,_this.lineCount);
}

@override
String toString() {
  final _this = this as ExpenseVoucherSummary;
  return 'ExpenseVoucherSummary(id: ${_this.id}, state: ${_this.state}, facilityId: ${_this.facilityId}, cashSessionId: ${_this.cashSessionId}, creatorId: ${_this.creatorId}, creatorName: ${_this.creatorName}, date: ${_this.date}, comment: ${_this.comment}, total: ${_this.total}, lineCount: ${_this.lineCount})';
}


}

/// @nodoc
abstract mixin class $ExpenseVoucherSummaryCopyWith<$Res>  {
  factory $ExpenseVoucherSummaryCopyWith(ExpenseVoucherSummary value, $Res Function(ExpenseVoucherSummary) _then) = _$ExpenseVoucherSummaryCopyWithImpl;
@useResult
$Res call({
 int id, ExpenseVoucherState state, int facilityId, int cashSessionId, int creatorId, String? creatorName, DateTime date, String? comment, Decimal total, int lineCount
});




}
/// @nodoc
class _$ExpenseVoucherSummaryCopyWithImpl<$Res>
    implements $ExpenseVoucherSummaryCopyWith<$Res> {
  _$ExpenseVoucherSummaryCopyWithImpl(this._self, this._then);

  final ExpenseVoucherSummary _self;
  final $Res Function(ExpenseVoucherSummary) _then;

/// Create a copy of ExpenseVoucherSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? state = null,Object? facilityId = null,Object? cashSessionId = null,Object? creatorId = null,Object? creatorName = freezed,Object? date = null,Object? comment = freezed,Object? total = null,Object? lineCount = null,}) {
  return _then(ExpenseVoucherSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherState,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,cashSessionId: null == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,lineCount: null == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseVoucherSummary].
extension ExpenseVoucherSummaryPatterns on ExpenseVoucherSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseVoucherSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseVoucherSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseVoucherSummary value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseVoucherSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseVoucherSummary() when $default != null:
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount)  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherSummary():
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherSummary() when $default != null:
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseVoucherSummary implements ExpenseVoucherSummary {
  const _ExpenseVoucherSummary({required this.id, required this.state, required this.facilityId, required this.cashSessionId, required this.creatorId, this.creatorName, required this.date, this.comment, required this.total, required this.lineCount});
  

/// The voucher number: global, with no serial.
@override final  int id;
@override final  ExpenseVoucherState state;
@override final  int facilityId;
@override final  int cashSessionId;
/// An employee id.
@override final  int creatorId;
@override final  String? creatorName;
/// Creation time, then confirmation time.
@override final  DateTime date;
@override final  String? comment;
@override final  Decimal total;
@override final  int lineCount;

/// Create a copy of ExpenseVoucherSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseVoucherSummaryCopyWith<_ExpenseVoucherSummary> get copyWith => __$ExpenseVoucherSummaryCopyWithImpl<_ExpenseVoucherSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseVoucherSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.state, state) || other.state == state)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.cashSessionId, cashSessionId) || other.cashSessionId == cashSessionId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.date, date) || other.date == date)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.total, total) || other.total == total)&&(identical(other.lineCount, lineCount) || other.lineCount == lineCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,state,facilityId,cashSessionId,creatorId,creatorName,date,comment,total,lineCount);
}

@override
String toString() {
    return 'ExpenseVoucherSummary(id: $id, state: $state, facilityId: $facilityId, cashSessionId: $cashSessionId, creatorId: $creatorId, creatorName: $creatorName, date: $date, comment: $comment, total: $total, lineCount: $lineCount)';
}


}

/// @nodoc
abstract mixin class _$ExpenseVoucherSummaryCopyWith<$Res> implements $ExpenseVoucherSummaryCopyWith<$Res> {
  factory _$ExpenseVoucherSummaryCopyWith(_ExpenseVoucherSummary value, $Res Function(_ExpenseVoucherSummary) _then) = __$ExpenseVoucherSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, ExpenseVoucherState state, int facilityId, int cashSessionId, int creatorId, String? creatorName, DateTime date, String? comment, Decimal total, int lineCount
});




}
/// @nodoc
class __$ExpenseVoucherSummaryCopyWithImpl<$Res>
    implements _$ExpenseVoucherSummaryCopyWith<$Res> {
  __$ExpenseVoucherSummaryCopyWithImpl(this._self, this._then);

  final _ExpenseVoucherSummary _self;
  final $Res Function(_ExpenseVoucherSummary) _then;

/// Create a copy of ExpenseVoucherSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? state = null,Object? facilityId = null,Object? cashSessionId = null,Object? creatorId = null,Object? creatorName = freezed,Object? date = null,Object? comment = freezed,Object? total = null,Object? lineCount = null,}) {
  return _then(_ExpenseVoucherSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherState,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,cashSessionId: null == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,lineCount: null == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ExpenseVoucherLine {

 int get id; int get expenseId; String? get expenseName;/// Above 0, 2 decimals.
 Decimal get amount; String? get comment;
/// Create a copy of ExpenseVoucherLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseVoucherLineCopyWith<ExpenseVoucherLine> get copyWith => _$ExpenseVoucherLineCopyWithImpl<ExpenseVoucherLine>(this as ExpenseVoucherLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseVoucherLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseVoucherLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.expenseId, _this.expenseId) || other.expenseId == _this.expenseId)&&(identical(other.expenseName, _this.expenseName) || other.expenseName == _this.expenseName)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.comment, _this.comment) || other.comment == _this.comment));
}


@override
int get hashCode {
  final _this = this as ExpenseVoucherLine;
  return Object.hash(runtimeType,_this.id,_this.expenseId,_this.expenseName,_this.amount,_this.comment);
}

@override
String toString() {
  final _this = this as ExpenseVoucherLine;
  return 'ExpenseVoucherLine(id: ${_this.id}, expenseId: ${_this.expenseId}, expenseName: ${_this.expenseName}, amount: ${_this.amount}, comment: ${_this.comment})';
}


}

/// @nodoc
abstract mixin class $ExpenseVoucherLineCopyWith<$Res>  {
  factory $ExpenseVoucherLineCopyWith(ExpenseVoucherLine value, $Res Function(ExpenseVoucherLine) _then) = _$ExpenseVoucherLineCopyWithImpl;
@useResult
$Res call({
 int id, int expenseId, String? expenseName, Decimal amount, String? comment
});




}
/// @nodoc
class _$ExpenseVoucherLineCopyWithImpl<$Res>
    implements $ExpenseVoucherLineCopyWith<$Res> {
  _$ExpenseVoucherLineCopyWithImpl(this._self, this._then);

  final ExpenseVoucherLine _self;
  final $Res Function(ExpenseVoucherLine) _then;

/// Create a copy of ExpenseVoucherLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? expenseId = null,Object? expenseName = freezed,Object? amount = null,Object? comment = freezed,}) {
  return _then(ExpenseVoucherLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as int,expenseName: freezed == expenseName ? _self.expenseName : expenseName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseVoucherLine].
extension ExpenseVoucherLinePatterns on ExpenseVoucherLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseVoucherLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseVoucherLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseVoucherLine value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseVoucherLine value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int expenseId,  String? expenseName,  Decimal amount,  String? comment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseVoucherLine() when $default != null:
return $default(_that.id,_that.expenseId,_that.expenseName,_that.amount,_that.comment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int expenseId,  String? expenseName,  Decimal amount,  String? comment)  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherLine():
return $default(_that.id,_that.expenseId,_that.expenseName,_that.amount,_that.comment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int expenseId,  String? expenseName,  Decimal amount,  String? comment)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherLine() when $default != null:
return $default(_that.id,_that.expenseId,_that.expenseName,_that.amount,_that.comment);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseVoucherLine implements ExpenseVoucherLine {
  const _ExpenseVoucherLine({required this.id, required this.expenseId, this.expenseName, required this.amount, this.comment});
  

@override final  int id;
@override final  int expenseId;
@override final  String? expenseName;
/// Above 0, 2 decimals.
@override final  Decimal amount;
@override final  String? comment;

/// Create a copy of ExpenseVoucherLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseVoucherLineCopyWith<_ExpenseVoucherLine> get copyWith => __$ExpenseVoucherLineCopyWithImpl<_ExpenseVoucherLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseVoucherLine&&(identical(other.id, id) || other.id == id)&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.expenseName, expenseName) || other.expenseName == expenseName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.comment, comment) || other.comment == comment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,expenseId,expenseName,amount,comment);
}

@override
String toString() {
    return 'ExpenseVoucherLine(id: $id, expenseId: $expenseId, expenseName: $expenseName, amount: $amount, comment: $comment)';
}


}

/// @nodoc
abstract mixin class _$ExpenseVoucherLineCopyWith<$Res> implements $ExpenseVoucherLineCopyWith<$Res> {
  factory _$ExpenseVoucherLineCopyWith(_ExpenseVoucherLine value, $Res Function(_ExpenseVoucherLine) _then) = __$ExpenseVoucherLineCopyWithImpl;
@override @useResult
$Res call({
 int id, int expenseId, String? expenseName, Decimal amount, String? comment
});




}
/// @nodoc
class __$ExpenseVoucherLineCopyWithImpl<$Res>
    implements _$ExpenseVoucherLineCopyWith<$Res> {
  __$ExpenseVoucherLineCopyWithImpl(this._self, this._then);

  final _ExpenseVoucherLine _self;
  final $Res Function(_ExpenseVoucherLine) _then;

/// Create a copy of ExpenseVoucherLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? expenseId = null,Object? expenseName = freezed,Object? amount = null,Object? comment = freezed,}) {
  return _then(_ExpenseVoucherLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as int,expenseName: freezed == expenseName ? _self.expenseName : expenseName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Decimal,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ExpenseVoucher {

 int get id; ExpenseVoucherState get state; int get facilityId; int get cashSessionId; int get creatorId; String? get creatorName; DateTime get date; String? get comment; Decimal get total; int get lineCount; List<ExpenseVoucherLine> get lines;/// The server's joined facility name (mbe-api#374); null when none.
 String? get facilityName;
/// Create a copy of ExpenseVoucher
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseVoucherCopyWith<ExpenseVoucher> get copyWith => _$ExpenseVoucherCopyWithImpl<ExpenseVoucher>(this as ExpenseVoucher, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseVoucher;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseVoucher&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.facilityId, _this.facilityId) || other.facilityId == _this.facilityId)&&(identical(other.cashSessionId, _this.cashSessionId) || other.cashSessionId == _this.cashSessionId)&&(identical(other.creatorId, _this.creatorId) || other.creatorId == _this.creatorId)&&(identical(other.creatorName, _this.creatorName) || other.creatorName == _this.creatorName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lineCount, _this.lineCount) || other.lineCount == _this.lineCount)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.facilityName, _this.facilityName) || other.facilityName == _this.facilityName));
}


@override
int get hashCode {
  final _this = this as ExpenseVoucher;
  return Object.hash(runtimeType,_this.id,_this.state,_this.facilityId,_this.cashSessionId,_this.creatorId,_this.creatorName,_this.date,_this.comment,_this.total,_this.lineCount,const DeepCollectionEquality().hash(_this.lines),_this.facilityName);
}

@override
String toString() {
  final _this = this as ExpenseVoucher;
  return 'ExpenseVoucher(id: ${_this.id}, state: ${_this.state}, facilityId: ${_this.facilityId}, cashSessionId: ${_this.cashSessionId}, creatorId: ${_this.creatorId}, creatorName: ${_this.creatorName}, date: ${_this.date}, comment: ${_this.comment}, total: ${_this.total}, lineCount: ${_this.lineCount}, lines: ${_this.lines}, facilityName: ${_this.facilityName})';
}


}

/// @nodoc
abstract mixin class $ExpenseVoucherCopyWith<$Res>  {
  factory $ExpenseVoucherCopyWith(ExpenseVoucher value, $Res Function(ExpenseVoucher) _then) = _$ExpenseVoucherCopyWithImpl;
@useResult
$Res call({
 int id, ExpenseVoucherState state, int facilityId, int cashSessionId, int creatorId, String? creatorName, DateTime date, String? comment, Decimal total, int lineCount, List<ExpenseVoucherLine> lines, String? facilityName
});




}
/// @nodoc
class _$ExpenseVoucherCopyWithImpl<$Res>
    implements $ExpenseVoucherCopyWith<$Res> {
  _$ExpenseVoucherCopyWithImpl(this._self, this._then);

  final ExpenseVoucher _self;
  final $Res Function(ExpenseVoucher) _then;

/// Create a copy of ExpenseVoucher
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? state = null,Object? facilityId = null,Object? cashSessionId = null,Object? creatorId = null,Object? creatorName = freezed,Object? date = null,Object? comment = freezed,Object? total = null,Object? lineCount = null,Object? lines = null,Object? facilityName = freezed,}) {
  return _then(ExpenseVoucher(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherState,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,cashSessionId: null == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,lineCount: null == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<ExpenseVoucherLine>,facilityName: freezed == facilityName ? _self.facilityName : facilityName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseVoucher].
extension ExpenseVoucherPatterns on ExpenseVoucher {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseVoucher value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseVoucher() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseVoucher value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucher():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseVoucher value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucher() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount,  List<ExpenseVoucherLine> lines,  String? facilityName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseVoucher() when $default != null:
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount,_that.lines,_that.facilityName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount,  List<ExpenseVoucherLine> lines,  String? facilityName)  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucher():
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount,_that.lines,_that.facilityName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ExpenseVoucherState state,  int facilityId,  int cashSessionId,  int creatorId,  String? creatorName,  DateTime date,  String? comment,  Decimal total,  int lineCount,  List<ExpenseVoucherLine> lines,  String? facilityName)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucher() when $default != null:
return $default(_that.id,_that.state,_that.facilityId,_that.cashSessionId,_that.creatorId,_that.creatorName,_that.date,_that.comment,_that.total,_that.lineCount,_that.lines,_that.facilityName);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseVoucher implements ExpenseVoucher {
  const _ExpenseVoucher({required this.id, required this.state, required this.facilityId, required this.cashSessionId, required this.creatorId, this.creatorName, required this.date, this.comment, required this.total, required this.lineCount, required  List<ExpenseVoucherLine> lines, this.facilityName}): _lines = lines;
  

@override final  int id;
@override final  ExpenseVoucherState state;
@override final  int facilityId;
@override final  int cashSessionId;
@override final  int creatorId;
@override final  String? creatorName;
@override final  DateTime date;
@override final  String? comment;
@override final  Decimal total;
@override final  int lineCount;
 final  List<ExpenseVoucherLine> _lines;
@override List<ExpenseVoucherLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// The server's joined facility name (mbe-api#374); null when none.
@override final  String? facilityName;

/// Create a copy of ExpenseVoucher
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseVoucherCopyWith<_ExpenseVoucher> get copyWith => __$ExpenseVoucherCopyWithImpl<_ExpenseVoucher>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseVoucher&&(identical(other.id, id) || other.id == id)&&(identical(other.state, state) || other.state == state)&&(identical(other.facilityId, facilityId) || other.facilityId == facilityId)&&(identical(other.cashSessionId, cashSessionId) || other.cashSessionId == cashSessionId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.date, date) || other.date == date)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.total, total) || other.total == total)&&(identical(other.lineCount, lineCount) || other.lineCount == lineCount)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.facilityName, facilityName) || other.facilityName == facilityName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,state,facilityId,cashSessionId,creatorId,creatorName,date,comment,total,lineCount,const DeepCollectionEquality().hash(_lines),facilityName);
}

@override
String toString() {
    return 'ExpenseVoucher(id: $id, state: $state, facilityId: $facilityId, cashSessionId: $cashSessionId, creatorId: $creatorId, creatorName: $creatorName, date: $date, comment: $comment, total: $total, lineCount: $lineCount, lines: $lines, facilityName: $facilityName)';
}


}

/// @nodoc
abstract mixin class _$ExpenseVoucherCopyWith<$Res> implements $ExpenseVoucherCopyWith<$Res> {
  factory _$ExpenseVoucherCopyWith(_ExpenseVoucher value, $Res Function(_ExpenseVoucher) _then) = __$ExpenseVoucherCopyWithImpl;
@override @useResult
$Res call({
 int id, ExpenseVoucherState state, int facilityId, int cashSessionId, int creatorId, String? creatorName, DateTime date, String? comment, Decimal total, int lineCount, List<ExpenseVoucherLine> lines, String? facilityName
});




}
/// @nodoc
class __$ExpenseVoucherCopyWithImpl<$Res>
    implements _$ExpenseVoucherCopyWith<$Res> {
  __$ExpenseVoucherCopyWithImpl(this._self, this._then);

  final _ExpenseVoucher _self;
  final $Res Function(_ExpenseVoucher) _then;

/// Create a copy of ExpenseVoucher
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? state = null,Object? facilityId = null,Object? cashSessionId = null,Object? creatorId = null,Object? creatorName = freezed,Object? date = null,Object? comment = freezed,Object? total = null,Object? lineCount = null,Object? lines = null,Object? facilityName = freezed,}) {
  return _then(_ExpenseVoucher(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ExpenseVoucherState,facilityId: null == facilityId ? _self.facilityId : facilityId // ignore: cast_nullable_to_non_nullable
as int,cashSessionId: null == cashSessionId ? _self.cashSessionId : cashSessionId // ignore: cast_nullable_to_non_nullable
as int,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as int,creatorName: freezed == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Decimal,lineCount: null == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<ExpenseVoucherLine>,facilityName: freezed == facilityName ? _self.facilityName : facilityName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
