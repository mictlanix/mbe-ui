// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ViewPeriod {

 ViewPeriodKey get key;/// `lastNDays` only.
 int? get days;/// `fixed` only.
 DateTime? get start; DateTime? get end;
/// Create a copy of ViewPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ViewPeriodCopyWith<ViewPeriod> get copyWith => _$ViewPeriodCopyWithImpl<ViewPeriod>(this as ViewPeriod, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ViewPeriod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ViewPeriod&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as ViewPeriod;
  return Object.hash(runtimeType,_this.key,_this.days,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as ViewPeriod;
  return 'ViewPeriod(key: ${_this.key}, days: ${_this.days}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $ViewPeriodCopyWith<$Res>  {
  factory $ViewPeriodCopyWith(ViewPeriod value, $Res Function(ViewPeriod) _then) = _$ViewPeriodCopyWithImpl;
@useResult
$Res call({
 ViewPeriodKey key, int? days, DateTime? start, DateTime? end
});




}
/// @nodoc
class _$ViewPeriodCopyWithImpl<$Res>
    implements $ViewPeriodCopyWith<$Res> {
  _$ViewPeriodCopyWithImpl(this._self, this._then);

  final ViewPeriod _self;
  final $Res Function(ViewPeriod) _then;

/// Create a copy of ViewPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? days = freezed,Object? start = freezed,Object? end = freezed,}) {
  return _then(ViewPeriod(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as ViewPeriodKey,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ViewPeriod].
extension ViewPeriodPatterns on ViewPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ViewPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ViewPeriod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ViewPeriod value)  $default,){
final _that = this;
switch (_that) {
case _ViewPeriod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ViewPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _ViewPeriod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewPeriodKey key,  int? days,  DateTime? start,  DateTime? end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ViewPeriod() when $default != null:
return $default(_that.key,_that.days,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewPeriodKey key,  int? days,  DateTime? start,  DateTime? end)  $default,) {final _that = this;
switch (_that) {
case _ViewPeriod():
return $default(_that.key,_that.days,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewPeriodKey key,  int? days,  DateTime? start,  DateTime? end)?  $default,) {final _that = this;
switch (_that) {
case _ViewPeriod() when $default != null:
return $default(_that.key,_that.days,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class _ViewPeriod extends ViewPeriod {
  const _ViewPeriod({required this.key, this.days, this.start, this.end}): super._();
  

@override final  ViewPeriodKey key;
/// `lastNDays` only.
@override final  int? days;
/// `fixed` only.
@override final  DateTime? start;
@override final  DateTime? end;

/// Create a copy of ViewPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ViewPeriodCopyWith<_ViewPeriod> get copyWith => __$ViewPeriodCopyWithImpl<_ViewPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ViewPeriod&&(identical(other.key, key) || other.key == key)&&(identical(other.days, days) || other.days == days)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,days,start,end);
}

@override
String toString() {
    return 'ViewPeriod(key: $key, days: $days, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$ViewPeriodCopyWith<$Res> implements $ViewPeriodCopyWith<$Res> {
  factory _$ViewPeriodCopyWith(_ViewPeriod value, $Res Function(_ViewPeriod) _then) = __$ViewPeriodCopyWithImpl;
@override @useResult
$Res call({
 ViewPeriodKey key, int? days, DateTime? start, DateTime? end
});




}
/// @nodoc
class __$ViewPeriodCopyWithImpl<$Res>
    implements _$ViewPeriodCopyWith<$Res> {
  __$ViewPeriodCopyWithImpl(this._self, this._then);

  final _ViewPeriod _self;
  final $Res Function(_ViewPeriod) _then;

/// Create a copy of ViewPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? days = freezed,Object? start = freezed,Object? end = freezed,}) {
  return _then(_ViewPeriod(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as ViewPeriodKey,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$SavedView {

 int get id; String get name; SavedViewKind get kind;/// A user id.
 String get owner;/// The kind's request without dates, as plain JSON. Only
/// `SavedViewTarget` reads it.
 Map<String, Object?> get definition; ViewPeriod get period;/// Shown to the owner only; empty for everyone else.
 List<String> get sharedWith; DateTime get modifiedAt;/// The screen-only settings kept with the view; the server never reads
/// them. Null for a view without any.
 Map<String, Object?>? get presentation;/// Why the view would no longer run (a refusal's code); null when it would.
 String? get problem;
/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedViewCopyWith<SavedView> get copyWith => _$SavedViewCopyWithImpl<SavedView>(this as SavedView, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedView&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&const DeepCollectionEquality().equals(other.definition, _this.definition)&&(identical(other.period, _this.period) || other.period == _this.period)&&const DeepCollectionEquality().equals(other.sharedWith, _this.sharedWith)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt)&&const DeepCollectionEquality().equals(other.presentation, _this.presentation)&&(identical(other.problem, _this.problem) || other.problem == _this.problem));
}


@override
int get hashCode {
  final _this = this as SavedView;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind,_this.owner,const DeepCollectionEquality().hash(_this.definition),_this.period,const DeepCollectionEquality().hash(_this.sharedWith),_this.modifiedAt,const DeepCollectionEquality().hash(_this.presentation),_this.problem);
}

@override
String toString() {
  final _this = this as SavedView;
  return 'SavedView(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind}, owner: ${_this.owner}, definition: ${_this.definition}, period: ${_this.period}, sharedWith: ${_this.sharedWith}, modifiedAt: ${_this.modifiedAt}, presentation: ${_this.presentation}, problem: ${_this.problem})';
}


}

/// @nodoc
abstract mixin class $SavedViewCopyWith<$Res>  {
  factory $SavedViewCopyWith(SavedView value, $Res Function(SavedView) _then) = _$SavedViewCopyWithImpl;
@useResult
$Res call({
 int id, String name, SavedViewKind kind, String owner, Map<String, Object?> definition, ViewPeriod period, List<String> sharedWith, DateTime modifiedAt, Map<String, Object?>? presentation, String? problem
});


$ViewPeriodCopyWith<$Res> get period;

}
/// @nodoc
class _$SavedViewCopyWithImpl<$Res>
    implements $SavedViewCopyWith<$Res> {
  _$SavedViewCopyWithImpl(this._self, this._then);

  final SavedView _self;
  final $Res Function(SavedView) _then;

/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? owner = null,Object? definition = null,Object? period = null,Object? sharedWith = null,Object? modifiedAt = null,Object? presentation = freezed,Object? problem = freezed,}) {
  return _then(SavedView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SavedViewKind,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ViewPeriod,sharedWith: null == sharedWith ? _self.sharedWith : sharedWith // ignore: cast_nullable_to_non_nullable
as List<String>,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,presentation: freezed == presentation ? _self.presentation : presentation // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewPeriodCopyWith<$Res> get period {
  
  return $ViewPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedView].
extension SavedViewPatterns on SavedView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedView value)  $default,){
final _that = this;
switch (_that) {
case _SavedView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedView value)?  $default,){
final _that = this;
switch (_that) {
case _SavedView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  SavedViewKind kind,  String owner,  Map<String, Object?> definition,  ViewPeriod period,  List<String> sharedWith,  DateTime modifiedAt,  Map<String, Object?>? presentation,  String? problem)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedView() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.owner,_that.definition,_that.period,_that.sharedWith,_that.modifiedAt,_that.presentation,_that.problem);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  SavedViewKind kind,  String owner,  Map<String, Object?> definition,  ViewPeriod period,  List<String> sharedWith,  DateTime modifiedAt,  Map<String, Object?>? presentation,  String? problem)  $default,) {final _that = this;
switch (_that) {
case _SavedView():
return $default(_that.id,_that.name,_that.kind,_that.owner,_that.definition,_that.period,_that.sharedWith,_that.modifiedAt,_that.presentation,_that.problem);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  SavedViewKind kind,  String owner,  Map<String, Object?> definition,  ViewPeriod period,  List<String> sharedWith,  DateTime modifiedAt,  Map<String, Object?>? presentation,  String? problem)?  $default,) {final _that = this;
switch (_that) {
case _SavedView() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.owner,_that.definition,_that.period,_that.sharedWith,_that.modifiedAt,_that.presentation,_that.problem);case _:
  return null;

}
}

}

/// @nodoc


class _SavedView extends SavedView {
  const _SavedView({required this.id, required this.name, required this.kind, required this.owner, required  Map<String, Object?> definition, required this.period,  List<String> sharedWith = const <String>[], required this.modifiedAt,  Map<String, Object?>? presentation, this.problem}): _definition = definition,_sharedWith = sharedWith,_presentation = presentation,super._();
  

@override final  int id;
@override final  String name;
@override final  SavedViewKind kind;
/// A user id.
@override final  String owner;
/// The kind's request without dates, as plain JSON. Only
/// `SavedViewTarget` reads it.
 final  Map<String, Object?> _definition;
/// The kind's request without dates, as plain JSON. Only
/// `SavedViewTarget` reads it.
@override Map<String, Object?> get definition {
  if (_definition is EqualUnmodifiableMapView) return _definition;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_definition);
}

@override final  ViewPeriod period;
/// Shown to the owner only; empty for everyone else.
 final  List<String> _sharedWith;
/// Shown to the owner only; empty for everyone else.
@override@JsonKey() List<String> get sharedWith {
  if (_sharedWith is EqualUnmodifiableListView) return _sharedWith;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sharedWith);
}

@override final  DateTime modifiedAt;
/// The screen-only settings kept with the view; the server never reads
/// them. Null for a view without any.
 final  Map<String, Object?>? _presentation;
/// The screen-only settings kept with the view; the server never reads
/// them. Null for a view without any.
@override Map<String, Object?>? get presentation {
  final value = _presentation;
  if (value == null) return null;
  if (_presentation is EqualUnmodifiableMapView) return _presentation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Why the view would no longer run (a refusal's code); null when it would.
@override final  String? problem;

/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedViewCopyWith<_SavedView> get copyWith => __$SavedViewCopyWithImpl<_SavedView>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedView&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.owner, owner) || other.owner == owner)&&const DeepCollectionEquality().equals(other.definition, _definition)&&(identical(other.period, period) || other.period == period)&&const DeepCollectionEquality().equals(other.sharedWith, _sharedWith)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt)&&const DeepCollectionEquality().equals(other.presentation, _presentation)&&(identical(other.problem, problem) || other.problem == problem));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind,owner,const DeepCollectionEquality().hash(_definition),period,const DeepCollectionEquality().hash(_sharedWith),modifiedAt,const DeepCollectionEquality().hash(_presentation),problem);
}

@override
String toString() {
    return 'SavedView(id: $id, name: $name, kind: $kind, owner: $owner, definition: $definition, period: $period, sharedWith: $sharedWith, modifiedAt: $modifiedAt, presentation: $presentation, problem: $problem)';
}


}

/// @nodoc
abstract mixin class _$SavedViewCopyWith<$Res> implements $SavedViewCopyWith<$Res> {
  factory _$SavedViewCopyWith(_SavedView value, $Res Function(_SavedView) _then) = __$SavedViewCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, SavedViewKind kind, String owner, Map<String, Object?> definition, ViewPeriod period, List<String> sharedWith, DateTime modifiedAt, Map<String, Object?>? presentation, String? problem
});


@override $ViewPeriodCopyWith<$Res> get period;

}
/// @nodoc
class __$SavedViewCopyWithImpl<$Res>
    implements _$SavedViewCopyWith<$Res> {
  __$SavedViewCopyWithImpl(this._self, this._then);

  final _SavedView _self;
  final $Res Function(_SavedView) _then;

/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? owner = null,Object? definition = null,Object? period = null,Object? sharedWith = null,Object? modifiedAt = null,Object? presentation = freezed,Object? problem = freezed,}) {
  return _then(_SavedView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SavedViewKind,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self._definition : definition // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ViewPeriod,sharedWith: null == sharedWith ? _self._sharedWith : sharedWith // ignore: cast_nullable_to_non_nullable
as List<String>,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,presentation: freezed == presentation ? _self._presentation : presentation // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SavedView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewPeriodCopyWith<$Res> get period {
  
  return $ViewPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}

/// @nodoc
mixin _$SavedViewDraft {

 String get name; ViewPeriod get period;
/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedViewDraftCopyWith<SavedViewDraft> get copyWith => _$SavedViewDraftCopyWithImpl<SavedViewDraft>(this as SavedViewDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedViewDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedViewDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.period, _this.period) || other.period == _this.period));
}


@override
int get hashCode {
  final _this = this as SavedViewDraft;
  return Object.hash(runtimeType,_this.name,_this.period);
}

@override
String toString() {
  final _this = this as SavedViewDraft;
  return 'SavedViewDraft(name: ${_this.name}, period: ${_this.period})';
}


}

/// @nodoc
abstract mixin class $SavedViewDraftCopyWith<$Res>  {
  factory $SavedViewDraftCopyWith(SavedViewDraft value, $Res Function(SavedViewDraft) _then) = _$SavedViewDraftCopyWithImpl;
@useResult
$Res call({
 String name, ViewPeriod period
});


$ViewPeriodCopyWith<$Res> get period;

}
/// @nodoc
class _$SavedViewDraftCopyWithImpl<$Res>
    implements $SavedViewDraftCopyWith<$Res> {
  _$SavedViewDraftCopyWithImpl(this._self, this._then);

  final SavedViewDraft _self;
  final $Res Function(SavedViewDraft) _then;

/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? period = null,}) {
  return _then(SavedViewDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ViewPeriod,
  ));
}
/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewPeriodCopyWith<$Res> get period {
  
  return $ViewPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedViewDraft].
extension SavedViewDraftPatterns on SavedViewDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedViewDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedViewDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedViewDraft value)  $default,){
final _that = this;
switch (_that) {
case _SavedViewDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedViewDraft value)?  $default,){
final _that = this;
switch (_that) {
case _SavedViewDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ViewPeriod period)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedViewDraft() when $default != null:
return $default(_that.name,_that.period);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ViewPeriod period)  $default,) {final _that = this;
switch (_that) {
case _SavedViewDraft():
return $default(_that.name,_that.period);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ViewPeriod period)?  $default,) {final _that = this;
switch (_that) {
case _SavedViewDraft() when $default != null:
return $default(_that.name,_that.period);case _:
  return null;

}
}

}

/// @nodoc


class _SavedViewDraft implements SavedViewDraft {
  const _SavedViewDraft({required this.name, required this.period});
  

@override final  String name;
@override final  ViewPeriod period;

/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedViewDraftCopyWith<_SavedViewDraft> get copyWith => __$SavedViewDraftCopyWithImpl<_SavedViewDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedViewDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,period);
}

@override
String toString() {
    return 'SavedViewDraft(name: $name, period: $period)';
}


}

/// @nodoc
abstract mixin class _$SavedViewDraftCopyWith<$Res> implements $SavedViewDraftCopyWith<$Res> {
  factory _$SavedViewDraftCopyWith(_SavedViewDraft value, $Res Function(_SavedViewDraft) _then) = __$SavedViewDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, ViewPeriod period
});


@override $ViewPeriodCopyWith<$Res> get period;

}
/// @nodoc
class __$SavedViewDraftCopyWithImpl<$Res>
    implements _$SavedViewDraftCopyWith<$Res> {
  __$SavedViewDraftCopyWithImpl(this._self, this._then);

  final _SavedViewDraft _self;
  final $Res Function(_SavedViewDraft) _then;

/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? period = null,}) {
  return _then(_SavedViewDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ViewPeriod,
  ));
}

/// Create a copy of SavedViewDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewPeriodCopyWith<$Res> get period {
  
  return $ViewPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}

// dart format on
