// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commission_analytics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommissionSummaryKey {

 CommissionMonth get month; int? get agentId; CommissionGroupBy get groupBy;
/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionSummaryKeyCopyWith<CommissionSummaryKey> get copyWith => _$CommissionSummaryKeyCopyWithImpl<CommissionSummaryKey>(this as CommissionSummaryKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionSummaryKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionSummaryKey&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.agentId, _this.agentId) || other.agentId == _this.agentId)&&(identical(other.groupBy, _this.groupBy) || other.groupBy == _this.groupBy));
}


@override
int get hashCode {
  final _this = this as CommissionSummaryKey;
  return Object.hash(runtimeType,_this.month,_this.agentId,_this.groupBy);
}

@override
String toString() {
  final _this = this as CommissionSummaryKey;
  return 'CommissionSummaryKey(month: ${_this.month}, agentId: ${_this.agentId}, groupBy: ${_this.groupBy})';
}


}

/// @nodoc
abstract mixin class $CommissionSummaryKeyCopyWith<$Res>  {
  factory $CommissionSummaryKeyCopyWith(CommissionSummaryKey value, $Res Function(CommissionSummaryKey) _then) = _$CommissionSummaryKeyCopyWithImpl;
@useResult
$Res call({
 CommissionMonth month, int? agentId, CommissionGroupBy groupBy
});


$CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class _$CommissionSummaryKeyCopyWithImpl<$Res>
    implements $CommissionSummaryKeyCopyWith<$Res> {
  _$CommissionSummaryKeyCopyWithImpl(this._self, this._then);

  final CommissionSummaryKey _self;
  final $Res Function(CommissionSummaryKey) _then;

/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? agentId = freezed,Object? groupBy = null,}) {
  return _then(CommissionSummaryKey(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,groupBy: null == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as CommissionGroupBy,
  ));
}
/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommissionSummaryKey].
extension CommissionSummaryKeyPatterns on CommissionSummaryKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionSummaryKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionSummaryKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionSummaryKey value)  $default,){
final _that = this;
switch (_that) {
case _CommissionSummaryKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionSummaryKey value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionSummaryKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CommissionMonth month,  int? agentId,  CommissionGroupBy groupBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionSummaryKey() when $default != null:
return $default(_that.month,_that.agentId,_that.groupBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CommissionMonth month,  int? agentId,  CommissionGroupBy groupBy)  $default,) {final _that = this;
switch (_that) {
case _CommissionSummaryKey():
return $default(_that.month,_that.agentId,_that.groupBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CommissionMonth month,  int? agentId,  CommissionGroupBy groupBy)?  $default,) {final _that = this;
switch (_that) {
case _CommissionSummaryKey() when $default != null:
return $default(_that.month,_that.agentId,_that.groupBy);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionSummaryKey implements CommissionSummaryKey {
  const _CommissionSummaryKey({required this.month, this.agentId, this.groupBy = CommissionGroupBy.agent});
  

@override final  CommissionMonth month;
@override final  int? agentId;
@override@JsonKey() final  CommissionGroupBy groupBy;

/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionSummaryKeyCopyWith<_CommissionSummaryKey> get copyWith => __$CommissionSummaryKeyCopyWithImpl<_CommissionSummaryKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionSummaryKey&&(identical(other.month, month) || other.month == month)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.groupBy, groupBy) || other.groupBy == groupBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,agentId,groupBy);
}

@override
String toString() {
    return 'CommissionSummaryKey(month: $month, agentId: $agentId, groupBy: $groupBy)';
}


}

/// @nodoc
abstract mixin class _$CommissionSummaryKeyCopyWith<$Res> implements $CommissionSummaryKeyCopyWith<$Res> {
  factory _$CommissionSummaryKeyCopyWith(_CommissionSummaryKey value, $Res Function(_CommissionSummaryKey) _then) = __$CommissionSummaryKeyCopyWithImpl;
@override @useResult
$Res call({
 CommissionMonth month, int? agentId, CommissionGroupBy groupBy
});


@override $CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class __$CommissionSummaryKeyCopyWithImpl<$Res>
    implements _$CommissionSummaryKeyCopyWith<$Res> {
  __$CommissionSummaryKeyCopyWithImpl(this._self, this._then);

  final _CommissionSummaryKey _self;
  final $Res Function(_CommissionSummaryKey) _then;

/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? agentId = freezed,Object? groupBy = null,}) {
  return _then(_CommissionSummaryKey(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,groupBy: null == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as CommissionGroupBy,
  ));
}

/// Create a copy of CommissionSummaryKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}

/// @nodoc
mixin _$CommissionGroupRow {

 String? get value; String? get label; String? get commission; String? get base; int? get lines;/// The row's `drill` filters, the drill-down's own (`""` for none).
 List<({String dimension, String value,})> get drill;
/// Create a copy of CommissionGroupRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionGroupRowCopyWith<CommissionGroupRow> get copyWith => _$CommissionGroupRowCopyWithImpl<CommissionGroupRow>(this as CommissionGroupRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionGroupRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionGroupRow&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.commission, _this.commission) || other.commission == _this.commission)&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.lines, _this.lines) || other.lines == _this.lines)&&const DeepCollectionEquality().equals(other.drill, _this.drill));
}


@override
int get hashCode {
  final _this = this as CommissionGroupRow;
  return Object.hash(runtimeType,_this.value,_this.label,_this.commission,_this.base,_this.lines,const DeepCollectionEquality().hash(_this.drill));
}

@override
String toString() {
  final _this = this as CommissionGroupRow;
  return 'CommissionGroupRow(value: ${_this.value}, label: ${_this.label}, commission: ${_this.commission}, base: ${_this.base}, lines: ${_this.lines}, drill: ${_this.drill})';
}


}

/// @nodoc
abstract mixin class $CommissionGroupRowCopyWith<$Res>  {
  factory $CommissionGroupRowCopyWith(CommissionGroupRow value, $Res Function(CommissionGroupRow) _then) = _$CommissionGroupRowCopyWithImpl;
@useResult
$Res call({
 String? value, String? label, String? commission, String? base, int? lines, List<({String dimension, String value,})> drill
});




}
/// @nodoc
class _$CommissionGroupRowCopyWithImpl<$Res>
    implements $CommissionGroupRowCopyWith<$Res> {
  _$CommissionGroupRowCopyWithImpl(this._self, this._then);

  final CommissionGroupRow _self;
  final $Res Function(CommissionGroupRow) _then;

/// Create a copy of CommissionGroupRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? label = freezed,Object? commission = freezed,Object? base = freezed,Object? lines = freezed,Object? drill = null,}) {
  return _then(CommissionGroupRow(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,commission: freezed == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,lines: freezed == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as int?,drill: null == drill ? _self.drill : drill // ignore: cast_nullable_to_non_nullable
as List<({String dimension, String value,})>,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionGroupRow].
extension CommissionGroupRowPatterns on CommissionGroupRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionGroupRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionGroupRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionGroupRow value)  $default,){
final _that = this;
switch (_that) {
case _CommissionGroupRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionGroupRow value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionGroupRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? value,  String? label,  String? commission,  String? base,  int? lines,  List<({String dimension, String value,})> drill)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionGroupRow() when $default != null:
return $default(_that.value,_that.label,_that.commission,_that.base,_that.lines,_that.drill);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? value,  String? label,  String? commission,  String? base,  int? lines,  List<({String dimension, String value,})> drill)  $default,) {final _that = this;
switch (_that) {
case _CommissionGroupRow():
return $default(_that.value,_that.label,_that.commission,_that.base,_that.lines,_that.drill);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? value,  String? label,  String? commission,  String? base,  int? lines,  List<({String dimension, String value,})> drill)?  $default,) {final _that = this;
switch (_that) {
case _CommissionGroupRow() when $default != null:
return $default(_that.value,_that.label,_that.commission,_that.base,_that.lines,_that.drill);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionGroupRow implements CommissionGroupRow {
  const _CommissionGroupRow({this.value, this.label, this.commission, this.base, this.lines,  List<({String dimension, String value,})> drill = const <({String dimension, String value})>[]}): _drill = drill;
  

@override final  String? value;
@override final  String? label;
@override final  String? commission;
@override final  String? base;
@override final  int? lines;
/// The row's `drill` filters, the drill-down's own (`""` for none).
 final  List<({String dimension, String value,})> _drill;
/// The row's `drill` filters, the drill-down's own (`""` for none).
@override@JsonKey() List<({String dimension, String value,})> get drill {
  if (_drill is EqualUnmodifiableListView) return _drill;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drill);
}


/// Create a copy of CommissionGroupRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionGroupRowCopyWith<_CommissionGroupRow> get copyWith => __$CommissionGroupRowCopyWithImpl<_CommissionGroupRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionGroupRow&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.base, base) || other.base == base)&&(identical(other.lines, lines) || other.lines == lines)&&const DeepCollectionEquality().equals(other.drill, _drill));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,label,commission,base,lines,const DeepCollectionEquality().hash(_drill));
}

@override
String toString() {
    return 'CommissionGroupRow(value: $value, label: $label, commission: $commission, base: $base, lines: $lines, drill: $drill)';
}


}

/// @nodoc
abstract mixin class _$CommissionGroupRowCopyWith<$Res> implements $CommissionGroupRowCopyWith<$Res> {
  factory _$CommissionGroupRowCopyWith(_CommissionGroupRow value, $Res Function(_CommissionGroupRow) _then) = __$CommissionGroupRowCopyWithImpl;
@override @useResult
$Res call({
 String? value, String? label, String? commission, String? base, int? lines, List<({String dimension, String value,})> drill
});




}
/// @nodoc
class __$CommissionGroupRowCopyWithImpl<$Res>
    implements _$CommissionGroupRowCopyWith<$Res> {
  __$CommissionGroupRowCopyWithImpl(this._self, this._then);

  final _CommissionGroupRow _self;
  final $Res Function(_CommissionGroupRow) _then;

/// Create a copy of CommissionGroupRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? label = freezed,Object? commission = freezed,Object? base = freezed,Object? lines = freezed,Object? drill = null,}) {
  return _then(_CommissionGroupRow(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,commission: freezed == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,lines: freezed == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as int?,drill: null == drill ? _self._drill : drill // ignore: cast_nullable_to_non_nullable
as List<({String dimension, String value,})>,
  ));
}


}

/// @nodoc
mixin _$CommissionSummary {

 String? get commission; String? get base; int? get lines; List<CommissionGroupRow> get rows;/// The server limited the answer to the user's branch although none was
/// asked (research R5).
 bool get branchOnly;
/// Create a copy of CommissionSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionSummaryCopyWith<CommissionSummary> get copyWith => _$CommissionSummaryCopyWithImpl<CommissionSummary>(this as CommissionSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionSummary&&(identical(other.commission, _this.commission) || other.commission == _this.commission)&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.lines, _this.lines) || other.lines == _this.lines)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.branchOnly, _this.branchOnly) || other.branchOnly == _this.branchOnly));
}


@override
int get hashCode {
  final _this = this as CommissionSummary;
  return Object.hash(runtimeType,_this.commission,_this.base,_this.lines,const DeepCollectionEquality().hash(_this.rows),_this.branchOnly);
}

@override
String toString() {
  final _this = this as CommissionSummary;
  return 'CommissionSummary(commission: ${_this.commission}, base: ${_this.base}, lines: ${_this.lines}, rows: ${_this.rows}, branchOnly: ${_this.branchOnly})';
}


}

/// @nodoc
abstract mixin class $CommissionSummaryCopyWith<$Res>  {
  factory $CommissionSummaryCopyWith(CommissionSummary value, $Res Function(CommissionSummary) _then) = _$CommissionSummaryCopyWithImpl;
@useResult
$Res call({
 String? commission, String? base, int? lines, List<CommissionGroupRow> rows, bool branchOnly
});




}
/// @nodoc
class _$CommissionSummaryCopyWithImpl<$Res>
    implements $CommissionSummaryCopyWith<$Res> {
  _$CommissionSummaryCopyWithImpl(this._self, this._then);

  final CommissionSummary _self;
  final $Res Function(CommissionSummary) _then;

/// Create a copy of CommissionSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? commission = freezed,Object? base = freezed,Object? lines = freezed,Object? rows = null,Object? branchOnly = null,}) {
  return _then(CommissionSummary(
commission: freezed == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,lines: freezed == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as int?,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<CommissionGroupRow>,branchOnly: null == branchOnly ? _self.branchOnly : branchOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionSummary].
extension CommissionSummaryPatterns on CommissionSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionSummary value)  $default,){
final _that = this;
switch (_that) {
case _CommissionSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? commission,  String? base,  int? lines,  List<CommissionGroupRow> rows,  bool branchOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionSummary() when $default != null:
return $default(_that.commission,_that.base,_that.lines,_that.rows,_that.branchOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? commission,  String? base,  int? lines,  List<CommissionGroupRow> rows,  bool branchOnly)  $default,) {final _that = this;
switch (_that) {
case _CommissionSummary():
return $default(_that.commission,_that.base,_that.lines,_that.rows,_that.branchOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? commission,  String? base,  int? lines,  List<CommissionGroupRow> rows,  bool branchOnly)?  $default,) {final _that = this;
switch (_that) {
case _CommissionSummary() when $default != null:
return $default(_that.commission,_that.base,_that.lines,_that.rows,_that.branchOnly);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionSummary implements CommissionSummary {
  const _CommissionSummary({this.commission, this.base, this.lines,  List<CommissionGroupRow> rows = const <CommissionGroupRow>[], this.branchOnly = false}): _rows = rows;
  

@override final  String? commission;
@override final  String? base;
@override final  int? lines;
 final  List<CommissionGroupRow> _rows;
@override@JsonKey() List<CommissionGroupRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

/// The server limited the answer to the user's branch although none was
/// asked (research R5).
@override@JsonKey() final  bool branchOnly;

/// Create a copy of CommissionSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionSummaryCopyWith<_CommissionSummary> get copyWith => __$CommissionSummaryCopyWithImpl<_CommissionSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionSummary&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.base, base) || other.base == base)&&(identical(other.lines, lines) || other.lines == lines)&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.branchOnly, branchOnly) || other.branchOnly == branchOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,commission,base,lines,const DeepCollectionEquality().hash(_rows),branchOnly);
}

@override
String toString() {
    return 'CommissionSummary(commission: $commission, base: $base, lines: $lines, rows: $rows, branchOnly: $branchOnly)';
}


}

/// @nodoc
abstract mixin class _$CommissionSummaryCopyWith<$Res> implements $CommissionSummaryCopyWith<$Res> {
  factory _$CommissionSummaryCopyWith(_CommissionSummary value, $Res Function(_CommissionSummary) _then) = __$CommissionSummaryCopyWithImpl;
@override @useResult
$Res call({
 String? commission, String? base, int? lines, List<CommissionGroupRow> rows, bool branchOnly
});




}
/// @nodoc
class __$CommissionSummaryCopyWithImpl<$Res>
    implements _$CommissionSummaryCopyWith<$Res> {
  __$CommissionSummaryCopyWithImpl(this._self, this._then);

  final _CommissionSummary _self;
  final $Res Function(_CommissionSummary) _then;

/// Create a copy of CommissionSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? commission = freezed,Object? base = freezed,Object? lines = freezed,Object? rows = null,Object? branchOnly = null,}) {
  return _then(_CommissionSummary(
commission: freezed == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,lines: freezed == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as int?,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<CommissionGroupRow>,branchOnly: null == branchOnly ? _self.branchOnly : branchOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CommissionSeriesKey {

 CommissionMonth get month; int? get agentId;
/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionSeriesKeyCopyWith<CommissionSeriesKey> get copyWith => _$CommissionSeriesKeyCopyWithImpl<CommissionSeriesKey>(this as CommissionSeriesKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionSeriesKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionSeriesKey&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.agentId, _this.agentId) || other.agentId == _this.agentId));
}


@override
int get hashCode {
  final _this = this as CommissionSeriesKey;
  return Object.hash(runtimeType,_this.month,_this.agentId);
}

@override
String toString() {
  final _this = this as CommissionSeriesKey;
  return 'CommissionSeriesKey(month: ${_this.month}, agentId: ${_this.agentId})';
}


}

/// @nodoc
abstract mixin class $CommissionSeriesKeyCopyWith<$Res>  {
  factory $CommissionSeriesKeyCopyWith(CommissionSeriesKey value, $Res Function(CommissionSeriesKey) _then) = _$CommissionSeriesKeyCopyWithImpl;
@useResult
$Res call({
 CommissionMonth month, int? agentId
});


$CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class _$CommissionSeriesKeyCopyWithImpl<$Res>
    implements $CommissionSeriesKeyCopyWith<$Res> {
  _$CommissionSeriesKeyCopyWithImpl(this._self, this._then);

  final CommissionSeriesKey _self;
  final $Res Function(CommissionSeriesKey) _then;

/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? agentId = freezed,}) {
  return _then(CommissionSeriesKey(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommissionSeriesKey].
extension CommissionSeriesKeyPatterns on CommissionSeriesKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionSeriesKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionSeriesKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionSeriesKey value)  $default,){
final _that = this;
switch (_that) {
case _CommissionSeriesKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionSeriesKey value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionSeriesKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CommissionMonth month,  int? agentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionSeriesKey() when $default != null:
return $default(_that.month,_that.agentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CommissionMonth month,  int? agentId)  $default,) {final _that = this;
switch (_that) {
case _CommissionSeriesKey():
return $default(_that.month,_that.agentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CommissionMonth month,  int? agentId)?  $default,) {final _that = this;
switch (_that) {
case _CommissionSeriesKey() when $default != null:
return $default(_that.month,_that.agentId);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionSeriesKey extends CommissionSeriesKey {
  const _CommissionSeriesKey({required this.month, this.agentId}): super._();
  

@override final  CommissionMonth month;
@override final  int? agentId;

/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionSeriesKeyCopyWith<_CommissionSeriesKey> get copyWith => __$CommissionSeriesKeyCopyWithImpl<_CommissionSeriesKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionSeriesKey&&(identical(other.month, month) || other.month == month)&&(identical(other.agentId, agentId) || other.agentId == agentId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,agentId);
}

@override
String toString() {
    return 'CommissionSeriesKey(month: $month, agentId: $agentId)';
}


}

/// @nodoc
abstract mixin class _$CommissionSeriesKeyCopyWith<$Res> implements $CommissionSeriesKeyCopyWith<$Res> {
  factory _$CommissionSeriesKeyCopyWith(_CommissionSeriesKey value, $Res Function(_CommissionSeriesKey) _then) = __$CommissionSeriesKeyCopyWithImpl;
@override @useResult
$Res call({
 CommissionMonth month, int? agentId
});


@override $CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class __$CommissionSeriesKeyCopyWithImpl<$Res>
    implements _$CommissionSeriesKeyCopyWith<$Res> {
  __$CommissionSeriesKeyCopyWithImpl(this._self, this._then);

  final _CommissionSeriesKey _self;
  final $Res Function(_CommissionSeriesKey) _then;

/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? agentId = freezed,}) {
  return _then(_CommissionSeriesKey(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CommissionSeriesKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}

/// @nodoc
mixin _$CommissionSeriesPoint {

 CommissionMonth get month; String get commission; bool get provisional;
/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionSeriesPointCopyWith<CommissionSeriesPoint> get copyWith => _$CommissionSeriesPointCopyWithImpl<CommissionSeriesPoint>(this as CommissionSeriesPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionSeriesPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionSeriesPoint&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.commission, _this.commission) || other.commission == _this.commission)&&(identical(other.provisional, _this.provisional) || other.provisional == _this.provisional));
}


@override
int get hashCode {
  final _this = this as CommissionSeriesPoint;
  return Object.hash(runtimeType,_this.month,_this.commission,_this.provisional);
}

@override
String toString() {
  final _this = this as CommissionSeriesPoint;
  return 'CommissionSeriesPoint(month: ${_this.month}, commission: ${_this.commission}, provisional: ${_this.provisional})';
}


}

/// @nodoc
abstract mixin class $CommissionSeriesPointCopyWith<$Res>  {
  factory $CommissionSeriesPointCopyWith(CommissionSeriesPoint value, $Res Function(CommissionSeriesPoint) _then) = _$CommissionSeriesPointCopyWithImpl;
@useResult
$Res call({
 CommissionMonth month, String commission, bool provisional
});


$CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class _$CommissionSeriesPointCopyWithImpl<$Res>
    implements $CommissionSeriesPointCopyWith<$Res> {
  _$CommissionSeriesPointCopyWithImpl(this._self, this._then);

  final CommissionSeriesPoint _self;
  final $Res Function(CommissionSeriesPoint) _then;

/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? commission = null,Object? provisional = null,}) {
  return _then(CommissionSeriesPoint(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String,provisional: null == provisional ? _self.provisional : provisional // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommissionSeriesPoint].
extension CommissionSeriesPointPatterns on CommissionSeriesPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionSeriesPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionSeriesPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionSeriesPoint value)  $default,){
final _that = this;
switch (_that) {
case _CommissionSeriesPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionSeriesPoint value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionSeriesPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CommissionMonth month,  String commission,  bool provisional)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionSeriesPoint() when $default != null:
return $default(_that.month,_that.commission,_that.provisional);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CommissionMonth month,  String commission,  bool provisional)  $default,) {final _that = this;
switch (_that) {
case _CommissionSeriesPoint():
return $default(_that.month,_that.commission,_that.provisional);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CommissionMonth month,  String commission,  bool provisional)?  $default,) {final _that = this;
switch (_that) {
case _CommissionSeriesPoint() when $default != null:
return $default(_that.month,_that.commission,_that.provisional);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionSeriesPoint implements CommissionSeriesPoint {
  const _CommissionSeriesPoint({required this.month, required this.commission, required this.provisional});
  

@override final  CommissionMonth month;
@override final  String commission;
@override final  bool provisional;

/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionSeriesPointCopyWith<_CommissionSeriesPoint> get copyWith => __$CommissionSeriesPointCopyWithImpl<_CommissionSeriesPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionSeriesPoint&&(identical(other.month, month) || other.month == month)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.provisional, provisional) || other.provisional == provisional));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,commission,provisional);
}

@override
String toString() {
    return 'CommissionSeriesPoint(month: $month, commission: $commission, provisional: $provisional)';
}


}

/// @nodoc
abstract mixin class _$CommissionSeriesPointCopyWith<$Res> implements $CommissionSeriesPointCopyWith<$Res> {
  factory _$CommissionSeriesPointCopyWith(_CommissionSeriesPoint value, $Res Function(_CommissionSeriesPoint) _then) = __$CommissionSeriesPointCopyWithImpl;
@override @useResult
$Res call({
 CommissionMonth month, String commission, bool provisional
});


@override $CommissionMonthCopyWith<$Res> get month;

}
/// @nodoc
class __$CommissionSeriesPointCopyWithImpl<$Res>
    implements _$CommissionSeriesPointCopyWith<$Res> {
  __$CommissionSeriesPointCopyWithImpl(this._self, this._then);

  final _CommissionSeriesPoint _self;
  final $Res Function(_CommissionSeriesPoint) _then;

/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? commission = null,Object? provisional = null,}) {
  return _then(_CommissionSeriesPoint(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as CommissionMonth,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as String,provisional: null == provisional ? _self.provisional : provisional // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CommissionSeriesPoint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommissionMonthCopyWith<$Res> get month {
  
  return $CommissionMonthCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}

/// @nodoc
mixin _$CommissionSeries {

 List<CommissionMonth> get months; List<CommissionSeriesPoint?> get slots;
/// Create a copy of CommissionSeries
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionSeriesCopyWith<CommissionSeries> get copyWith => _$CommissionSeriesCopyWithImpl<CommissionSeries>(this as CommissionSeries, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommissionSeries;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionSeries&&const DeepCollectionEquality().equals(other.months, _this.months)&&const DeepCollectionEquality().equals(other.slots, _this.slots));
}


@override
int get hashCode {
  final _this = this as CommissionSeries;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.months),const DeepCollectionEquality().hash(_this.slots));
}

@override
String toString() {
  final _this = this as CommissionSeries;
  return 'CommissionSeries(months: ${_this.months}, slots: ${_this.slots})';
}


}

/// @nodoc
abstract mixin class $CommissionSeriesCopyWith<$Res>  {
  factory $CommissionSeriesCopyWith(CommissionSeries value, $Res Function(CommissionSeries) _then) = _$CommissionSeriesCopyWithImpl;
@useResult
$Res call({
 List<CommissionMonth> months, List<CommissionSeriesPoint?> slots
});




}
/// @nodoc
class _$CommissionSeriesCopyWithImpl<$Res>
    implements $CommissionSeriesCopyWith<$Res> {
  _$CommissionSeriesCopyWithImpl(this._self, this._then);

  final CommissionSeries _self;
  final $Res Function(CommissionSeries) _then;

/// Create a copy of CommissionSeries
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? months = null,Object? slots = null,}) {
  return _then(CommissionSeries(
months: null == months ? _self.months : months // ignore: cast_nullable_to_non_nullable
as List<CommissionMonth>,slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<CommissionSeriesPoint?>,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionSeries].
extension CommissionSeriesPatterns on CommissionSeries {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionSeries value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionSeries() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionSeries value)  $default,){
final _that = this;
switch (_that) {
case _CommissionSeries():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionSeries value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionSeries() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CommissionMonth> months,  List<CommissionSeriesPoint?> slots)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionSeries() when $default != null:
return $default(_that.months,_that.slots);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CommissionMonth> months,  List<CommissionSeriesPoint?> slots)  $default,) {final _that = this;
switch (_that) {
case _CommissionSeries():
return $default(_that.months,_that.slots);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CommissionMonth> months,  List<CommissionSeriesPoint?> slots)?  $default,) {final _that = this;
switch (_that) {
case _CommissionSeries() when $default != null:
return $default(_that.months,_that.slots);case _:
  return null;

}
}

}

/// @nodoc


class _CommissionSeries implements CommissionSeries {
  const _CommissionSeries({required  List<CommissionMonth> months, required  List<CommissionSeriesPoint?> slots}): _months = months,_slots = slots;
  

 final  List<CommissionMonth> _months;
@override List<CommissionMonth> get months {
  if (_months is EqualUnmodifiableListView) return _months;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_months);
}

 final  List<CommissionSeriesPoint?> _slots;
@override List<CommissionSeriesPoint?> get slots {
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slots);
}


/// Create a copy of CommissionSeries
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionSeriesCopyWith<_CommissionSeries> get copyWith => __$CommissionSeriesCopyWithImpl<_CommissionSeries>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionSeries&&const DeepCollectionEquality().equals(other.months, _months)&&const DeepCollectionEquality().equals(other.slots, _slots));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_months),const DeepCollectionEquality().hash(_slots));
}

@override
String toString() {
    return 'CommissionSeries(months: $months, slots: $slots)';
}


}

/// @nodoc
abstract mixin class _$CommissionSeriesCopyWith<$Res> implements $CommissionSeriesCopyWith<$Res> {
  factory _$CommissionSeriesCopyWith(_CommissionSeries value, $Res Function(_CommissionSeries) _then) = __$CommissionSeriesCopyWithImpl;
@override @useResult
$Res call({
 List<CommissionMonth> months, List<CommissionSeriesPoint?> slots
});




}
/// @nodoc
class __$CommissionSeriesCopyWithImpl<$Res>
    implements _$CommissionSeriesCopyWith<$Res> {
  __$CommissionSeriesCopyWithImpl(this._self, this._then);

  final _CommissionSeries _self;
  final $Res Function(_CommissionSeries) _then;

/// Create a copy of CommissionSeries
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? months = null,Object? slots = null,}) {
  return _then(_CommissionSeries(
months: null == months ? _self._months : months // ignore: cast_nullable_to_non_nullable
as List<CommissionMonth>,slots: null == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<CommissionSeriesPoint?>,
  ));
}


}

// dart format on
