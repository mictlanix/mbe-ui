// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'explore_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExploreFilter {

 api.DimensionKey get dimension; String get value; String? get label;
/// Create a copy of ExploreFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreFilterCopyWith<ExploreFilter> get copyWith => _$ExploreFilterCopyWithImpl<ExploreFilter>(this as ExploreFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExploreFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreFilter&&(identical(other.dimension, _this.dimension) || other.dimension == _this.dimension)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as ExploreFilter;
  return Object.hash(runtimeType,_this.dimension,_this.value,_this.label);
}

@override
String toString() {
  final _this = this as ExploreFilter;
  return 'ExploreFilter(dimension: ${_this.dimension}, value: ${_this.value}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $ExploreFilterCopyWith<$Res>  {
  factory $ExploreFilterCopyWith(ExploreFilter value, $Res Function(ExploreFilter) _then) = _$ExploreFilterCopyWithImpl;
@useResult
$Res call({
 api.DimensionKey dimension, String value, String? label
});




}
/// @nodoc
class _$ExploreFilterCopyWithImpl<$Res>
    implements $ExploreFilterCopyWith<$Res> {
  _$ExploreFilterCopyWithImpl(this._self, this._then);

  final ExploreFilter _self;
  final $Res Function(ExploreFilter) _then;

/// Create a copy of ExploreFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dimension = null,Object? value = null,Object? label = freezed,}) {
  return _then(ExploreFilter(
dimension: null == dimension ? _self.dimension : dimension // ignore: cast_nullable_to_non_nullable
as api.DimensionKey,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExploreFilter].
extension ExploreFilterPatterns on ExploreFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreFilter value)  $default,){
final _that = this;
switch (_that) {
case _ExploreFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreFilter value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( api.DimensionKey dimension,  String value,  String? label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExploreFilter() when $default != null:
return $default(_that.dimension,_that.value,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( api.DimensionKey dimension,  String value,  String? label)  $default,) {final _that = this;
switch (_that) {
case _ExploreFilter():
return $default(_that.dimension,_that.value,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( api.DimensionKey dimension,  String value,  String? label)?  $default,) {final _that = this;
switch (_that) {
case _ExploreFilter() when $default != null:
return $default(_that.dimension,_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _ExploreFilter implements ExploreFilter {
  const _ExploreFilter({required this.dimension, required this.value, this.label});
  

@override final  api.DimensionKey dimension;
@override final  String value;
@override final  String? label;

/// Create a copy of ExploreFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreFilterCopyWith<_ExploreFilter> get copyWith => __$ExploreFilterCopyWithImpl<_ExploreFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreFilter&&(identical(other.dimension, dimension) || other.dimension == dimension)&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dimension,value,label);
}

@override
String toString() {
    return 'ExploreFilter(dimension: $dimension, value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$ExploreFilterCopyWith<$Res> implements $ExploreFilterCopyWith<$Res> {
  factory _$ExploreFilterCopyWith(_ExploreFilter value, $Res Function(_ExploreFilter) _then) = __$ExploreFilterCopyWithImpl;
@override @useResult
$Res call({
 api.DimensionKey dimension, String value, String? label
});




}
/// @nodoc
class __$ExploreFilterCopyWithImpl<$Res>
    implements _$ExploreFilterCopyWith<$Res> {
  __$ExploreFilterCopyWithImpl(this._self, this._then);

  final _ExploreFilter _self;
  final $Res Function(_ExploreFilter) _then;

/// Create a copy of ExploreFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dimension = null,Object? value = null,Object? label = freezed,}) {
  return _then(_ExploreFilter(
dimension: null == dimension ? _self.dimension : dimension // ignore: cast_nullable_to_non_nullable
as api.DimensionKey,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ExploreSort {

 String get key; bool get descending;
/// Create a copy of ExploreSort
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreSortCopyWith<ExploreSort> get copyWith => _$ExploreSortCopyWithImpl<ExploreSort>(this as ExploreSort, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExploreSort;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreSort&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.descending, _this.descending) || other.descending == _this.descending));
}


@override
int get hashCode {
  final _this = this as ExploreSort;
  return Object.hash(runtimeType,_this.key,_this.descending);
}

@override
String toString() {
  final _this = this as ExploreSort;
  return 'ExploreSort(key: ${_this.key}, descending: ${_this.descending})';
}


}

/// @nodoc
abstract mixin class $ExploreSortCopyWith<$Res>  {
  factory $ExploreSortCopyWith(ExploreSort value, $Res Function(ExploreSort) _then) = _$ExploreSortCopyWithImpl;
@useResult
$Res call({
 String key, bool descending
});




}
/// @nodoc
class _$ExploreSortCopyWithImpl<$Res>
    implements $ExploreSortCopyWith<$Res> {
  _$ExploreSortCopyWithImpl(this._self, this._then);

  final ExploreSort _self;
  final $Res Function(ExploreSort) _then;

/// Create a copy of ExploreSort
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? descending = null,}) {
  return _then(ExploreSort(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ExploreSort].
extension ExploreSortPatterns on ExploreSort {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreSort value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreSort() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreSort value)  $default,){
final _that = this;
switch (_that) {
case _ExploreSort():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreSort value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreSort() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  bool descending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExploreSort() when $default != null:
return $default(_that.key,_that.descending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  bool descending)  $default,) {final _that = this;
switch (_that) {
case _ExploreSort():
return $default(_that.key,_that.descending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  bool descending)?  $default,) {final _that = this;
switch (_that) {
case _ExploreSort() when $default != null:
return $default(_that.key,_that.descending);case _:
  return null;

}
}

}

/// @nodoc


class _ExploreSort extends ExploreSort {
  const _ExploreSort({required this.key, this.descending = false}): super._();
  

@override final  String key;
@override@JsonKey() final  bool descending;

/// Create a copy of ExploreSort
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreSortCopyWith<_ExploreSort> get copyWith => __$ExploreSortCopyWithImpl<_ExploreSort>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreSort&&(identical(other.key, key) || other.key == key)&&(identical(other.descending, descending) || other.descending == descending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,descending);
}

@override
String toString() {
    return 'ExploreSort(key: $key, descending: $descending)';
}


}

/// @nodoc
abstract mixin class _$ExploreSortCopyWith<$Res> implements $ExploreSortCopyWith<$Res> {
  factory _$ExploreSortCopyWith(_ExploreSort value, $Res Function(_ExploreSort) _then) = __$ExploreSortCopyWithImpl;
@override @useResult
$Res call({
 String key, bool descending
});




}
/// @nodoc
class __$ExploreSortCopyWithImpl<$Res>
    implements _$ExploreSortCopyWith<$Res> {
  __$ExploreSortCopyWithImpl(this._self, this._then);

  final _ExploreSort _self;
  final $Res Function(_ExploreSort) _then;

/// Create a copy of ExploreSort
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? descending = null,}) {
  return _then(_ExploreSort(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$StockOptionsChoice {

 int? get velocityDays; int? get deadDays; int? get slowCoverDays; int? get leadDays; int? get coverDays;
/// Create a copy of StockOptionsChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockOptionsChoiceCopyWith<StockOptionsChoice> get copyWith => _$StockOptionsChoiceCopyWithImpl<StockOptionsChoice>(this as StockOptionsChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StockOptionsChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockOptionsChoice&&(identical(other.velocityDays, _this.velocityDays) || other.velocityDays == _this.velocityDays)&&(identical(other.deadDays, _this.deadDays) || other.deadDays == _this.deadDays)&&(identical(other.slowCoverDays, _this.slowCoverDays) || other.slowCoverDays == _this.slowCoverDays)&&(identical(other.leadDays, _this.leadDays) || other.leadDays == _this.leadDays)&&(identical(other.coverDays, _this.coverDays) || other.coverDays == _this.coverDays));
}


@override
int get hashCode {
  final _this = this as StockOptionsChoice;
  return Object.hash(runtimeType,_this.velocityDays,_this.deadDays,_this.slowCoverDays,_this.leadDays,_this.coverDays);
}

@override
String toString() {
  final _this = this as StockOptionsChoice;
  return 'StockOptionsChoice(velocityDays: ${_this.velocityDays}, deadDays: ${_this.deadDays}, slowCoverDays: ${_this.slowCoverDays}, leadDays: ${_this.leadDays}, coverDays: ${_this.coverDays})';
}


}

/// @nodoc
abstract mixin class $StockOptionsChoiceCopyWith<$Res>  {
  factory $StockOptionsChoiceCopyWith(StockOptionsChoice value, $Res Function(StockOptionsChoice) _then) = _$StockOptionsChoiceCopyWithImpl;
@useResult
$Res call({
 int? velocityDays, int? deadDays, int? slowCoverDays, int? leadDays, int? coverDays
});




}
/// @nodoc
class _$StockOptionsChoiceCopyWithImpl<$Res>
    implements $StockOptionsChoiceCopyWith<$Res> {
  _$StockOptionsChoiceCopyWithImpl(this._self, this._then);

  final StockOptionsChoice _self;
  final $Res Function(StockOptionsChoice) _then;

/// Create a copy of StockOptionsChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? velocityDays = freezed,Object? deadDays = freezed,Object? slowCoverDays = freezed,Object? leadDays = freezed,Object? coverDays = freezed,}) {
  return _then(StockOptionsChoice(
velocityDays: freezed == velocityDays ? _self.velocityDays : velocityDays // ignore: cast_nullable_to_non_nullable
as int?,deadDays: freezed == deadDays ? _self.deadDays : deadDays // ignore: cast_nullable_to_non_nullable
as int?,slowCoverDays: freezed == slowCoverDays ? _self.slowCoverDays : slowCoverDays // ignore: cast_nullable_to_non_nullable
as int?,leadDays: freezed == leadDays ? _self.leadDays : leadDays // ignore: cast_nullable_to_non_nullable
as int?,coverDays: freezed == coverDays ? _self.coverDays : coverDays // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [StockOptionsChoice].
extension StockOptionsChoicePatterns on StockOptionsChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockOptionsChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockOptionsChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockOptionsChoice value)  $default,){
final _that = this;
switch (_that) {
case _StockOptionsChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockOptionsChoice value)?  $default,){
final _that = this;
switch (_that) {
case _StockOptionsChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? velocityDays,  int? deadDays,  int? slowCoverDays,  int? leadDays,  int? coverDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockOptionsChoice() when $default != null:
return $default(_that.velocityDays,_that.deadDays,_that.slowCoverDays,_that.leadDays,_that.coverDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? velocityDays,  int? deadDays,  int? slowCoverDays,  int? leadDays,  int? coverDays)  $default,) {final _that = this;
switch (_that) {
case _StockOptionsChoice():
return $default(_that.velocityDays,_that.deadDays,_that.slowCoverDays,_that.leadDays,_that.coverDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? velocityDays,  int? deadDays,  int? slowCoverDays,  int? leadDays,  int? coverDays)?  $default,) {final _that = this;
switch (_that) {
case _StockOptionsChoice() when $default != null:
return $default(_that.velocityDays,_that.deadDays,_that.slowCoverDays,_that.leadDays,_that.coverDays);case _:
  return null;

}
}

}

/// @nodoc


class _StockOptionsChoice extends StockOptionsChoice {
  const _StockOptionsChoice({this.velocityDays, this.deadDays, this.slowCoverDays, this.leadDays, this.coverDays}): super._();
  

@override final  int? velocityDays;
@override final  int? deadDays;
@override final  int? slowCoverDays;
@override final  int? leadDays;
@override final  int? coverDays;

/// Create a copy of StockOptionsChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockOptionsChoiceCopyWith<_StockOptionsChoice> get copyWith => __$StockOptionsChoiceCopyWithImpl<_StockOptionsChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockOptionsChoice&&(identical(other.velocityDays, velocityDays) || other.velocityDays == velocityDays)&&(identical(other.deadDays, deadDays) || other.deadDays == deadDays)&&(identical(other.slowCoverDays, slowCoverDays) || other.slowCoverDays == slowCoverDays)&&(identical(other.leadDays, leadDays) || other.leadDays == leadDays)&&(identical(other.coverDays, coverDays) || other.coverDays == coverDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,velocityDays,deadDays,slowCoverDays,leadDays,coverDays);
}

@override
String toString() {
    return 'StockOptionsChoice(velocityDays: $velocityDays, deadDays: $deadDays, slowCoverDays: $slowCoverDays, leadDays: $leadDays, coverDays: $coverDays)';
}


}

/// @nodoc
abstract mixin class _$StockOptionsChoiceCopyWith<$Res> implements $StockOptionsChoiceCopyWith<$Res> {
  factory _$StockOptionsChoiceCopyWith(_StockOptionsChoice value, $Res Function(_StockOptionsChoice) _then) = __$StockOptionsChoiceCopyWithImpl;
@override @useResult
$Res call({
 int? velocityDays, int? deadDays, int? slowCoverDays, int? leadDays, int? coverDays
});




}
/// @nodoc
class __$StockOptionsChoiceCopyWithImpl<$Res>
    implements _$StockOptionsChoiceCopyWith<$Res> {
  __$StockOptionsChoiceCopyWithImpl(this._self, this._then);

  final _StockOptionsChoice _self;
  final $Res Function(_StockOptionsChoice) _then;

/// Create a copy of StockOptionsChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? velocityDays = freezed,Object? deadDays = freezed,Object? slowCoverDays = freezed,Object? leadDays = freezed,Object? coverDays = freezed,}) {
  return _then(_StockOptionsChoice(
velocityDays: freezed == velocityDays ? _self.velocityDays : velocityDays // ignore: cast_nullable_to_non_nullable
as int?,deadDays: freezed == deadDays ? _self.deadDays : deadDays // ignore: cast_nullable_to_non_nullable
as int?,slowCoverDays: freezed == slowCoverDays ? _self.slowCoverDays : slowCoverDays // ignore: cast_nullable_to_non_nullable
as int?,leadDays: freezed == leadDays ? _self.leadDays : leadDays // ignore: cast_nullable_to_non_nullable
as int?,coverDays: freezed == coverDays ? _self.coverDays : coverDays // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$DefinitionNote {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DefinitionNote);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DefinitionNote()';
}


}

/// @nodoc
class $DefinitionNoteCopyWith<$Res>  {
$DefinitionNoteCopyWith(DefinitionNote _, $Res Function(DefinitionNote) __);
}


/// Adds pattern-matching-related methods to [DefinitionNote].
extension DefinitionNotePatterns on DefinitionNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DroppedMeasures value)?  droppedMeasures,TResult Function( DroppedDimensions value)?  droppedDimensions,TResult Function( DroppedFilters value)?  droppedFilters,TResult Function( ClampedPeriod value)?  clampedPeriod,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DroppedMeasures() when droppedMeasures != null:
return droppedMeasures(_that);case DroppedDimensions() when droppedDimensions != null:
return droppedDimensions(_that);case DroppedFilters() when droppedFilters != null:
return droppedFilters(_that);case ClampedPeriod() when clampedPeriod != null:
return clampedPeriod(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DroppedMeasures value)  droppedMeasures,required TResult Function( DroppedDimensions value)  droppedDimensions,required TResult Function( DroppedFilters value)  droppedFilters,required TResult Function( ClampedPeriod value)  clampedPeriod,}){
final _that = this;
switch (_that) {
case DroppedMeasures():
return droppedMeasures(_that);case DroppedDimensions():
return droppedDimensions(_that);case DroppedFilters():
return droppedFilters(_that);case ClampedPeriod():
return clampedPeriod(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DroppedMeasures value)?  droppedMeasures,TResult? Function( DroppedDimensions value)?  droppedDimensions,TResult? Function( DroppedFilters value)?  droppedFilters,TResult? Function( ClampedPeriod value)?  clampedPeriod,}){
final _that = this;
switch (_that) {
case DroppedMeasures() when droppedMeasures != null:
return droppedMeasures(_that);case DroppedDimensions() when droppedDimensions != null:
return droppedDimensions(_that);case DroppedFilters() when droppedFilters != null:
return droppedFilters(_that);case ClampedPeriod() when clampedPeriod != null:
return clampedPeriod(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int count)?  droppedMeasures,TResult Function( int count)?  droppedDimensions,TResult Function( int count)?  droppedFilters,TResult Function()?  clampedPeriod,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DroppedMeasures() when droppedMeasures != null:
return droppedMeasures(_that.count);case DroppedDimensions() when droppedDimensions != null:
return droppedDimensions(_that.count);case DroppedFilters() when droppedFilters != null:
return droppedFilters(_that.count);case ClampedPeriod() when clampedPeriod != null:
return clampedPeriod();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int count)  droppedMeasures,required TResult Function( int count)  droppedDimensions,required TResult Function( int count)  droppedFilters,required TResult Function()  clampedPeriod,}) {final _that = this;
switch (_that) {
case DroppedMeasures():
return droppedMeasures(_that.count);case DroppedDimensions():
return droppedDimensions(_that.count);case DroppedFilters():
return droppedFilters(_that.count);case ClampedPeriod():
return clampedPeriod();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int count)?  droppedMeasures,TResult? Function( int count)?  droppedDimensions,TResult? Function( int count)?  droppedFilters,TResult? Function()?  clampedPeriod,}) {final _that = this;
switch (_that) {
case DroppedMeasures() when droppedMeasures != null:
return droppedMeasures(_that.count);case DroppedDimensions() when droppedDimensions != null:
return droppedDimensions(_that.count);case DroppedFilters() when droppedFilters != null:
return droppedFilters(_that.count);case ClampedPeriod() when clampedPeriod != null:
return clampedPeriod();case _:
  return null;

}
}

}

/// @nodoc


class DroppedMeasures implements DefinitionNote {
  const DroppedMeasures(this.count);
  

 final  int count;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DroppedMeasuresCopyWith<DroppedMeasures> get copyWith => _$DroppedMeasuresCopyWithImpl<DroppedMeasures>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DroppedMeasures&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'DefinitionNote.droppedMeasures(count: $count)';
}


}

/// @nodoc
abstract mixin class $DroppedMeasuresCopyWith<$Res> implements $DefinitionNoteCopyWith<$Res> {
  factory $DroppedMeasuresCopyWith(DroppedMeasures value, $Res Function(DroppedMeasures) _then) = _$DroppedMeasuresCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$DroppedMeasuresCopyWithImpl<$Res>
    implements $DroppedMeasuresCopyWith<$Res> {
  _$DroppedMeasuresCopyWithImpl(this._self, this._then);

  final DroppedMeasures _self;
  final $Res Function(DroppedMeasures) _then;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(DroppedMeasures(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DroppedDimensions implements DefinitionNote {
  const DroppedDimensions(this.count);
  

 final  int count;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DroppedDimensionsCopyWith<DroppedDimensions> get copyWith => _$DroppedDimensionsCopyWithImpl<DroppedDimensions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DroppedDimensions&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'DefinitionNote.droppedDimensions(count: $count)';
}


}

/// @nodoc
abstract mixin class $DroppedDimensionsCopyWith<$Res> implements $DefinitionNoteCopyWith<$Res> {
  factory $DroppedDimensionsCopyWith(DroppedDimensions value, $Res Function(DroppedDimensions) _then) = _$DroppedDimensionsCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$DroppedDimensionsCopyWithImpl<$Res>
    implements $DroppedDimensionsCopyWith<$Res> {
  _$DroppedDimensionsCopyWithImpl(this._self, this._then);

  final DroppedDimensions _self;
  final $Res Function(DroppedDimensions) _then;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(DroppedDimensions(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DroppedFilters implements DefinitionNote {
  const DroppedFilters(this.count);
  

 final  int count;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DroppedFiltersCopyWith<DroppedFilters> get copyWith => _$DroppedFiltersCopyWithImpl<DroppedFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DroppedFilters&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'DefinitionNote.droppedFilters(count: $count)';
}


}

/// @nodoc
abstract mixin class $DroppedFiltersCopyWith<$Res> implements $DefinitionNoteCopyWith<$Res> {
  factory $DroppedFiltersCopyWith(DroppedFilters value, $Res Function(DroppedFilters) _then) = _$DroppedFiltersCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$DroppedFiltersCopyWithImpl<$Res>
    implements $DroppedFiltersCopyWith<$Res> {
  _$DroppedFiltersCopyWithImpl(this._self, this._then);

  final DroppedFilters _self;
  final $Res Function(DroppedFilters) _then;

/// Create a copy of DefinitionNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(DroppedFilters(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ClampedPeriod implements DefinitionNote {
  const ClampedPeriod();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClampedPeriod);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DefinitionNote.clampedPeriod()';
}


}




/// @nodoc
mixin _$ExploreDefinition {

 PeriodChoice get period;/// Null means every facility the user may see; ignored for scoped users.
 int? get facility; ExploreComparison get comparison; List<api.MeasureKey> get measures; List<api.DimensionKey> get dimensions; api.Grain get grain; List<ExploreFilter> get filters;/// 1 to 100; null means every row.
 int? get top;/// Hides the received "Otros" row only.
 bool get showOthers; bool get vatIncluded; ExploreSort? get sort; StockOptionsChoice get stock; ExploreView get view; Set<NeedChoice> get needs;
/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreDefinitionCopyWith<ExploreDefinition> get copyWith => _$ExploreDefinitionCopyWithImpl<ExploreDefinition>(this as ExploreDefinition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExploreDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreDefinition&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.facility, _this.facility) || other.facility == _this.facility)&&(identical(other.comparison, _this.comparison) || other.comparison == _this.comparison)&&const DeepCollectionEquality().equals(other.measures, _this.measures)&&const DeepCollectionEquality().equals(other.dimensions, _this.dimensions)&&(identical(other.grain, _this.grain) || other.grain == _this.grain)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&(identical(other.top, _this.top) || other.top == _this.top)&&(identical(other.showOthers, _this.showOthers) || other.showOthers == _this.showOthers)&&(identical(other.vatIncluded, _this.vatIncluded) || other.vatIncluded == _this.vatIncluded)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.stock, _this.stock) || other.stock == _this.stock)&&(identical(other.view, _this.view) || other.view == _this.view)&&const DeepCollectionEquality().equals(other.needs, _this.needs));
}


@override
int get hashCode {
  final _this = this as ExploreDefinition;
  return Object.hash(runtimeType,_this.period,_this.facility,_this.comparison,const DeepCollectionEquality().hash(_this.measures),const DeepCollectionEquality().hash(_this.dimensions),_this.grain,const DeepCollectionEquality().hash(_this.filters),_this.top,_this.showOthers,_this.vatIncluded,_this.sort,_this.stock,_this.view,const DeepCollectionEquality().hash(_this.needs));
}

@override
String toString() {
  final _this = this as ExploreDefinition;
  return 'ExploreDefinition(period: ${_this.period}, facility: ${_this.facility}, comparison: ${_this.comparison}, measures: ${_this.measures}, dimensions: ${_this.dimensions}, grain: ${_this.grain}, filters: ${_this.filters}, top: ${_this.top}, showOthers: ${_this.showOthers}, vatIncluded: ${_this.vatIncluded}, sort: ${_this.sort}, stock: ${_this.stock}, view: ${_this.view}, needs: ${_this.needs})';
}


}

/// @nodoc
abstract mixin class $ExploreDefinitionCopyWith<$Res>  {
  factory $ExploreDefinitionCopyWith(ExploreDefinition value, $Res Function(ExploreDefinition) _then) = _$ExploreDefinitionCopyWithImpl;
@useResult
$Res call({
 PeriodChoice period, int? facility, ExploreComparison comparison, List<api.MeasureKey> measures, List<api.DimensionKey> dimensions, api.Grain grain, List<ExploreFilter> filters, int? top, bool showOthers, bool vatIncluded, ExploreSort? sort, StockOptionsChoice stock, ExploreView view, Set<NeedChoice> needs
});


$ExploreSortCopyWith<$Res>? get sort;$StockOptionsChoiceCopyWith<$Res> get stock;

}
/// @nodoc
class _$ExploreDefinitionCopyWithImpl<$Res>
    implements $ExploreDefinitionCopyWith<$Res> {
  _$ExploreDefinitionCopyWithImpl(this._self, this._then);

  final ExploreDefinition _self;
  final $Res Function(ExploreDefinition) _then;

/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? facility = freezed,Object? comparison = null,Object? measures = null,Object? dimensions = null,Object? grain = null,Object? filters = null,Object? top = freezed,Object? showOthers = null,Object? vatIncluded = null,Object? sort = freezed,Object? stock = null,Object? view = null,Object? needs = null,}) {
  return _then(ExploreDefinition(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PeriodChoice,facility: freezed == facility ? _self.facility : facility // ignore: cast_nullable_to_non_nullable
as int?,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as ExploreComparison,measures: null == measures ? _self.measures : measures // ignore: cast_nullable_to_non_nullable
as List<api.MeasureKey>,dimensions: null == dimensions ? _self.dimensions : dimensions // ignore: cast_nullable_to_non_nullable
as List<api.DimensionKey>,grain: null == grain ? _self.grain : grain // ignore: cast_nullable_to_non_nullable
as api.Grain,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<ExploreFilter>,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as int?,showOthers: null == showOthers ? _self.showOthers : showOthers // ignore: cast_nullable_to_non_nullable
as bool,vatIncluded: null == vatIncluded ? _self.vatIncluded : vatIncluded // ignore: cast_nullable_to_non_nullable
as bool,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ExploreSort?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as StockOptionsChoice,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as ExploreView,needs: null == needs ? _self.needs : needs // ignore: cast_nullable_to_non_nullable
as Set<NeedChoice>,
  ));
}
/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExploreSortCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $ExploreSortCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockOptionsChoiceCopyWith<$Res> get stock {
  
  return $StockOptionsChoiceCopyWith<$Res>(_self.stock, (value) {
    return _then(_self.copyWith(stock: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExploreDefinition].
extension ExploreDefinitionPatterns on ExploreDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ExploreDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PeriodChoice period,  int? facility,  ExploreComparison comparison,  List<api.MeasureKey> measures,  List<api.DimensionKey> dimensions,  api.Grain grain,  List<ExploreFilter> filters,  int? top,  bool showOthers,  bool vatIncluded,  ExploreSort? sort,  StockOptionsChoice stock,  ExploreView view,  Set<NeedChoice> needs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExploreDefinition() when $default != null:
return $default(_that.period,_that.facility,_that.comparison,_that.measures,_that.dimensions,_that.grain,_that.filters,_that.top,_that.showOthers,_that.vatIncluded,_that.sort,_that.stock,_that.view,_that.needs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PeriodChoice period,  int? facility,  ExploreComparison comparison,  List<api.MeasureKey> measures,  List<api.DimensionKey> dimensions,  api.Grain grain,  List<ExploreFilter> filters,  int? top,  bool showOthers,  bool vatIncluded,  ExploreSort? sort,  StockOptionsChoice stock,  ExploreView view,  Set<NeedChoice> needs)  $default,) {final _that = this;
switch (_that) {
case _ExploreDefinition():
return $default(_that.period,_that.facility,_that.comparison,_that.measures,_that.dimensions,_that.grain,_that.filters,_that.top,_that.showOthers,_that.vatIncluded,_that.sort,_that.stock,_that.view,_that.needs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PeriodChoice period,  int? facility,  ExploreComparison comparison,  List<api.MeasureKey> measures,  List<api.DimensionKey> dimensions,  api.Grain grain,  List<ExploreFilter> filters,  int? top,  bool showOthers,  bool vatIncluded,  ExploreSort? sort,  StockOptionsChoice stock,  ExploreView view,  Set<NeedChoice> needs)?  $default,) {final _that = this;
switch (_that) {
case _ExploreDefinition() when $default != null:
return $default(_that.period,_that.facility,_that.comparison,_that.measures,_that.dimensions,_that.grain,_that.filters,_that.top,_that.showOthers,_that.vatIncluded,_that.sort,_that.stock,_that.view,_that.needs);case _:
  return null;

}
}

}

/// @nodoc


class _ExploreDefinition extends ExploreDefinition {
  const _ExploreDefinition({this.period = _defaultPeriod, this.facility, this.comparison = ExploreComparison.previous,  List<api.MeasureKey> measures = const <api.MeasureKey>[],  List<api.DimensionKey> dimensions = const <api.DimensionKey>[], this.grain = api.Grain.month,  List<ExploreFilter> filters = const <ExploreFilter>[], this.top, this.showOthers = true, this.vatIncluded = false, this.sort, this.stock = const StockOptionsChoice(), this.view = ExploreView.chartAndTable,  Set<NeedChoice> needs = const <NeedChoice>{}}): _measures = measures,_dimensions = dimensions,_filters = filters,_needs = needs,super._();
  

@override@JsonKey() final  PeriodChoice period;
/// Null means every facility the user may see; ignored for scoped users.
@override final  int? facility;
@override@JsonKey() final  ExploreComparison comparison;
 final  List<api.MeasureKey> _measures;
@override@JsonKey() List<api.MeasureKey> get measures {
  if (_measures is EqualUnmodifiableListView) return _measures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_measures);
}

 final  List<api.DimensionKey> _dimensions;
@override@JsonKey() List<api.DimensionKey> get dimensions {
  if (_dimensions is EqualUnmodifiableListView) return _dimensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dimensions);
}

@override@JsonKey() final  api.Grain grain;
 final  List<ExploreFilter> _filters;
@override@JsonKey() List<ExploreFilter> get filters {
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filters);
}

/// 1 to 100; null means every row.
@override final  int? top;
/// Hides the received "Otros" row only.
@override@JsonKey() final  bool showOthers;
@override@JsonKey() final  bool vatIncluded;
@override final  ExploreSort? sort;
@override@JsonKey() final  StockOptionsChoice stock;
@override@JsonKey() final  ExploreView view;
 final  Set<NeedChoice> _needs;
@override@JsonKey() Set<NeedChoice> get needs {
  if (_needs is EqualUnmodifiableSetView) return _needs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_needs);
}


/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreDefinitionCopyWith<_ExploreDefinition> get copyWith => __$ExploreDefinitionCopyWithImpl<_ExploreDefinition>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreDefinition&&(identical(other.period, period) || other.period == period)&&(identical(other.facility, facility) || other.facility == facility)&&(identical(other.comparison, comparison) || other.comparison == comparison)&&const DeepCollectionEquality().equals(other.measures, _measures)&&const DeepCollectionEquality().equals(other.dimensions, _dimensions)&&(identical(other.grain, grain) || other.grain == grain)&&const DeepCollectionEquality().equals(other.filters, _filters)&&(identical(other.top, top) || other.top == top)&&(identical(other.showOthers, showOthers) || other.showOthers == showOthers)&&(identical(other.vatIncluded, vatIncluded) || other.vatIncluded == vatIncluded)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other.needs, _needs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,period,facility,comparison,const DeepCollectionEquality().hash(_measures),const DeepCollectionEquality().hash(_dimensions),grain,const DeepCollectionEquality().hash(_filters),top,showOthers,vatIncluded,sort,stock,view,const DeepCollectionEquality().hash(_needs));
}

@override
String toString() {
    return 'ExploreDefinition(period: $period, facility: $facility, comparison: $comparison, measures: $measures, dimensions: $dimensions, grain: $grain, filters: $filters, top: $top, showOthers: $showOthers, vatIncluded: $vatIncluded, sort: $sort, stock: $stock, view: $view, needs: $needs)';
}


}

/// @nodoc
abstract mixin class _$ExploreDefinitionCopyWith<$Res> implements $ExploreDefinitionCopyWith<$Res> {
  factory _$ExploreDefinitionCopyWith(_ExploreDefinition value, $Res Function(_ExploreDefinition) _then) = __$ExploreDefinitionCopyWithImpl;
@override @useResult
$Res call({
 PeriodChoice period, int? facility, ExploreComparison comparison, List<api.MeasureKey> measures, List<api.DimensionKey> dimensions, api.Grain grain, List<ExploreFilter> filters, int? top, bool showOthers, bool vatIncluded, ExploreSort? sort, StockOptionsChoice stock, ExploreView view, Set<NeedChoice> needs
});


@override $ExploreSortCopyWith<$Res>? get sort;@override $StockOptionsChoiceCopyWith<$Res> get stock;

}
/// @nodoc
class __$ExploreDefinitionCopyWithImpl<$Res>
    implements _$ExploreDefinitionCopyWith<$Res> {
  __$ExploreDefinitionCopyWithImpl(this._self, this._then);

  final _ExploreDefinition _self;
  final $Res Function(_ExploreDefinition) _then;

/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? facility = freezed,Object? comparison = null,Object? measures = null,Object? dimensions = null,Object? grain = null,Object? filters = null,Object? top = freezed,Object? showOthers = null,Object? vatIncluded = null,Object? sort = freezed,Object? stock = null,Object? view = null,Object? needs = null,}) {
  return _then(_ExploreDefinition(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PeriodChoice,facility: freezed == facility ? _self.facility : facility // ignore: cast_nullable_to_non_nullable
as int?,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as ExploreComparison,measures: null == measures ? _self._measures : measures // ignore: cast_nullable_to_non_nullable
as List<api.MeasureKey>,dimensions: null == dimensions ? _self._dimensions : dimensions // ignore: cast_nullable_to_non_nullable
as List<api.DimensionKey>,grain: null == grain ? _self.grain : grain // ignore: cast_nullable_to_non_nullable
as api.Grain,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<ExploreFilter>,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as int?,showOthers: null == showOthers ? _self.showOthers : showOthers // ignore: cast_nullable_to_non_nullable
as bool,vatIncluded: null == vatIncluded ? _self.vatIncluded : vatIncluded // ignore: cast_nullable_to_non_nullable
as bool,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ExploreSort?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as StockOptionsChoice,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as ExploreView,needs: null == needs ? _self._needs : needs // ignore: cast_nullable_to_non_nullable
as Set<NeedChoice>,
  ));
}

/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExploreSortCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $ExploreSortCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of ExploreDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockOptionsChoiceCopyWith<$Res> get stock {
  
  return $StockOptionsChoiceCopyWith<$Res>(_self.stock, (value) {
    return _then(_self.copyWith(stock: value));
  });
}
}

// dart format on
