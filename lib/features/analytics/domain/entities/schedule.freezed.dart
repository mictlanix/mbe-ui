// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Schedule {

 int get id;/// Fixed for the schedule's life.
 int get viewId; String get viewName;/// The view's owner: a user id, and their employee name.
 String get owner; String? get ownerName; ScheduleCadence get cadence;/// 1 (Monday) to 7; `weekly` only.
 List<int> get weekdays;/// 1 to 31; `monthly` only.
 int? get monthDay; ScheduleTime get time; ScheduleFormat get format; String get subject;/// User ids. Empty: each send goes to the owner alone.
 List<String> get recipients; bool get enabled;/// Business time, shown as the server sends it.
 DateTime get nextRunAt;/// The latest attempt; null before any.
 LastSend? get lastSend;
/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleCopyWith<Schedule> get copyWith => _$ScheduleCopyWithImpl<Schedule>(this as Schedule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Schedule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Schedule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.viewId, _this.viewId) || other.viewId == _this.viewId)&&(identical(other.viewName, _this.viewName) || other.viewName == _this.viewName)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.ownerName, _this.ownerName) || other.ownerName == _this.ownerName)&&(identical(other.cadence, _this.cadence) || other.cadence == _this.cadence)&&const DeepCollectionEquality().equals(other.weekdays, _this.weekdays)&&(identical(other.monthDay, _this.monthDay) || other.monthDay == _this.monthDay)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.subject, _this.subject) || other.subject == _this.subject)&&const DeepCollectionEquality().equals(other.recipients, _this.recipients)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.nextRunAt, _this.nextRunAt) || other.nextRunAt == _this.nextRunAt)&&(identical(other.lastSend, _this.lastSend) || other.lastSend == _this.lastSend));
}


@override
int get hashCode {
  final _this = this as Schedule;
  return Object.hash(runtimeType,_this.id,_this.viewId,_this.viewName,_this.owner,_this.ownerName,_this.cadence,const DeepCollectionEquality().hash(_this.weekdays),_this.monthDay,_this.time,_this.format,_this.subject,const DeepCollectionEquality().hash(_this.recipients),_this.enabled,_this.nextRunAt,_this.lastSend);
}

@override
String toString() {
  final _this = this as Schedule;
  return 'Schedule(id: ${_this.id}, viewId: ${_this.viewId}, viewName: ${_this.viewName}, owner: ${_this.owner}, ownerName: ${_this.ownerName}, cadence: ${_this.cadence}, weekdays: ${_this.weekdays}, monthDay: ${_this.monthDay}, time: ${_this.time}, format: ${_this.format}, subject: ${_this.subject}, recipients: ${_this.recipients}, enabled: ${_this.enabled}, nextRunAt: ${_this.nextRunAt}, lastSend: ${_this.lastSend})';
}


}

/// @nodoc
abstract mixin class $ScheduleCopyWith<$Res>  {
  factory $ScheduleCopyWith(Schedule value, $Res Function(Schedule) _then) = _$ScheduleCopyWithImpl;
@useResult
$Res call({
 int id, int viewId, String viewName, String owner, String? ownerName, ScheduleCadence cadence, List<int> weekdays, int? monthDay, ScheduleTime time, ScheduleFormat format, String subject, List<String> recipients, bool enabled, DateTime nextRunAt, LastSend? lastSend
});




}
/// @nodoc
class _$ScheduleCopyWithImpl<$Res>
    implements $ScheduleCopyWith<$Res> {
  _$ScheduleCopyWithImpl(this._self, this._then);

  final Schedule _self;
  final $Res Function(Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? viewId = null,Object? viewName = null,Object? owner = null,Object? ownerName = freezed,Object? cadence = null,Object? weekdays = null,Object? monthDay = freezed,Object? time = null,Object? format = null,Object? subject = null,Object? recipients = null,Object? enabled = null,Object? nextRunAt = null,Object? lastSend = freezed,}) {
  return _then(Schedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,viewId: null == viewId ? _self.viewId : viewId // ignore: cast_nullable_to_non_nullable
as int,viewName: null == viewName ? _self.viewName : viewName // ignore: cast_nullable_to_non_nullable
as String,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,ownerName: freezed == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String?,cadence: null == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,recipients: null == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,nextRunAt: null == nextRunAt ? _self.nextRunAt : nextRunAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSend: freezed == lastSend ? _self.lastSend : lastSend // ignore: cast_nullable_to_non_nullable
as LastSend?,
  ));
}

}


/// Adds pattern-matching-related methods to [Schedule].
extension SchedulePatterns on Schedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Schedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Schedule value)  $default,){
final _that = this;
switch (_that) {
case _Schedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Schedule value)?  $default,){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int viewId,  String viewName,  String owner,  String? ownerName,  ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled,  DateTime nextRunAt,  LastSend? lastSend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.id,_that.viewId,_that.viewName,_that.owner,_that.ownerName,_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled,_that.nextRunAt,_that.lastSend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int viewId,  String viewName,  String owner,  String? ownerName,  ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled,  DateTime nextRunAt,  LastSend? lastSend)  $default,) {final _that = this;
switch (_that) {
case _Schedule():
return $default(_that.id,_that.viewId,_that.viewName,_that.owner,_that.ownerName,_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled,_that.nextRunAt,_that.lastSend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int viewId,  String viewName,  String owner,  String? ownerName,  ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled,  DateTime nextRunAt,  LastSend? lastSend)?  $default,) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.id,_that.viewId,_that.viewName,_that.owner,_that.ownerName,_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled,_that.nextRunAt,_that.lastSend);case _:
  return null;

}
}

}

/// @nodoc


class _Schedule implements Schedule {
  const _Schedule({required this.id, required this.viewId, required this.viewName, required this.owner, this.ownerName, required this.cadence,  List<int> weekdays = const <int>[], this.monthDay, required this.time, required this.format, required this.subject,  List<String> recipients = const <String>[], required this.enabled, required this.nextRunAt, this.lastSend}): _weekdays = weekdays,_recipients = recipients;
  

@override final  int id;
/// Fixed for the schedule's life.
@override final  int viewId;
@override final  String viewName;
/// The view's owner: a user id, and their employee name.
@override final  String owner;
@override final  String? ownerName;
@override final  ScheduleCadence cadence;
/// 1 (Monday) to 7; `weekly` only.
 final  List<int> _weekdays;
/// 1 (Monday) to 7; `weekly` only.
@override@JsonKey() List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}

/// 1 to 31; `monthly` only.
@override final  int? monthDay;
@override final  ScheduleTime time;
@override final  ScheduleFormat format;
@override final  String subject;
/// User ids. Empty: each send goes to the owner alone.
 final  List<String> _recipients;
/// User ids. Empty: each send goes to the owner alone.
@override@JsonKey() List<String> get recipients {
  if (_recipients is EqualUnmodifiableListView) return _recipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipients);
}

@override final  bool enabled;
/// Business time, shown as the server sends it.
@override final  DateTime nextRunAt;
/// The latest attempt; null before any.
@override final  LastSend? lastSend;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleCopyWith<_Schedule> get copyWith => __$ScheduleCopyWithImpl<_Schedule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Schedule&&(identical(other.id, id) || other.id == id)&&(identical(other.viewId, viewId) || other.viewId == viewId)&&(identical(other.viewName, viewName) || other.viewName == viewName)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.ownerName, ownerName) || other.ownerName == ownerName)&&(identical(other.cadence, cadence) || other.cadence == cadence)&&const DeepCollectionEquality().equals(other.weekdays, _weekdays)&&(identical(other.monthDay, monthDay) || other.monthDay == monthDay)&&(identical(other.time, time) || other.time == time)&&(identical(other.format, format) || other.format == format)&&(identical(other.subject, subject) || other.subject == subject)&&const DeepCollectionEquality().equals(other.recipients, _recipients)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.nextRunAt, nextRunAt) || other.nextRunAt == nextRunAt)&&(identical(other.lastSend, lastSend) || other.lastSend == lastSend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,viewId,viewName,owner,ownerName,cadence,const DeepCollectionEquality().hash(_weekdays),monthDay,time,format,subject,const DeepCollectionEquality().hash(_recipients),enabled,nextRunAt,lastSend);
}

@override
String toString() {
    return 'Schedule(id: $id, viewId: $viewId, viewName: $viewName, owner: $owner, ownerName: $ownerName, cadence: $cadence, weekdays: $weekdays, monthDay: $monthDay, time: $time, format: $format, subject: $subject, recipients: $recipients, enabled: $enabled, nextRunAt: $nextRunAt, lastSend: $lastSend)';
}


}

/// @nodoc
abstract mixin class _$ScheduleCopyWith<$Res> implements $ScheduleCopyWith<$Res> {
  factory _$ScheduleCopyWith(_Schedule value, $Res Function(_Schedule) _then) = __$ScheduleCopyWithImpl;
@override @useResult
$Res call({
 int id, int viewId, String viewName, String owner, String? ownerName, ScheduleCadence cadence, List<int> weekdays, int? monthDay, ScheduleTime time, ScheduleFormat format, String subject, List<String> recipients, bool enabled, DateTime nextRunAt, LastSend? lastSend
});




}
/// @nodoc
class __$ScheduleCopyWithImpl<$Res>
    implements _$ScheduleCopyWith<$Res> {
  __$ScheduleCopyWithImpl(this._self, this._then);

  final _Schedule _self;
  final $Res Function(_Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? viewId = null,Object? viewName = null,Object? owner = null,Object? ownerName = freezed,Object? cadence = null,Object? weekdays = null,Object? monthDay = freezed,Object? time = null,Object? format = null,Object? subject = null,Object? recipients = null,Object? enabled = null,Object? nextRunAt = null,Object? lastSend = freezed,}) {
  return _then(_Schedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,viewId: null == viewId ? _self.viewId : viewId // ignore: cast_nullable_to_non_nullable
as int,viewName: null == viewName ? _self.viewName : viewName // ignore: cast_nullable_to_non_nullable
as String,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,ownerName: freezed == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String?,cadence: null == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,recipients: null == recipients ? _self._recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,nextRunAt: null == nextRunAt ? _self.nextRunAt : nextRunAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSend: freezed == lastSend ? _self.lastSend : lastSend // ignore: cast_nullable_to_non_nullable
as LastSend?,
  ));
}


}

/// @nodoc
mixin _$ScheduleDraft {

 ScheduleCadence get cadence; List<int> get weekdays; int? get monthDay; ScheduleTime get time; ScheduleFormat get format; String get subject; List<String> get recipients; bool get enabled;
/// Create a copy of ScheduleDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleDraftCopyWith<ScheduleDraft> get copyWith => _$ScheduleDraftCopyWithImpl<ScheduleDraft>(this as ScheduleDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleDraft&&(identical(other.cadence, _this.cadence) || other.cadence == _this.cadence)&&const DeepCollectionEquality().equals(other.weekdays, _this.weekdays)&&(identical(other.monthDay, _this.monthDay) || other.monthDay == _this.monthDay)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.subject, _this.subject) || other.subject == _this.subject)&&const DeepCollectionEquality().equals(other.recipients, _this.recipients)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}


@override
int get hashCode {
  final _this = this as ScheduleDraft;
  return Object.hash(runtimeType,_this.cadence,const DeepCollectionEquality().hash(_this.weekdays),_this.monthDay,_this.time,_this.format,_this.subject,const DeepCollectionEquality().hash(_this.recipients),_this.enabled);
}

@override
String toString() {
  final _this = this as ScheduleDraft;
  return 'ScheduleDraft(cadence: ${_this.cadence}, weekdays: ${_this.weekdays}, monthDay: ${_this.monthDay}, time: ${_this.time}, format: ${_this.format}, subject: ${_this.subject}, recipients: ${_this.recipients}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $ScheduleDraftCopyWith<$Res>  {
  factory $ScheduleDraftCopyWith(ScheduleDraft value, $Res Function(ScheduleDraft) _then) = _$ScheduleDraftCopyWithImpl;
@useResult
$Res call({
 ScheduleCadence cadence, List<int> weekdays, int? monthDay, ScheduleTime time, ScheduleFormat format, String subject, List<String> recipients, bool enabled
});




}
/// @nodoc
class _$ScheduleDraftCopyWithImpl<$Res>
    implements $ScheduleDraftCopyWith<$Res> {
  _$ScheduleDraftCopyWithImpl(this._self, this._then);

  final ScheduleDraft _self;
  final $Res Function(ScheduleDraft) _then;

/// Create a copy of ScheduleDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cadence = null,Object? weekdays = null,Object? monthDay = freezed,Object? time = null,Object? format = null,Object? subject = null,Object? recipients = null,Object? enabled = null,}) {
  return _then(ScheduleDraft(
cadence: null == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,recipients: null == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleDraft].
extension ScheduleDraftPatterns on ScheduleDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleDraft value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleDraft() when $default != null:
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _ScheduleDraft():
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScheduleCadence cadence,  List<int> weekdays,  int? monthDay,  ScheduleTime time,  ScheduleFormat format,  String subject,  List<String> recipients,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleDraft() when $default != null:
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleDraft extends ScheduleDraft {
  const _ScheduleDraft({required this.cadence,  List<int> weekdays = const <int>[], this.monthDay, required this.time, required this.format, required this.subject,  List<String> recipients = const <String>[], this.enabled = true}): _weekdays = weekdays,_recipients = recipients,super._();
  

@override final  ScheduleCadence cadence;
 final  List<int> _weekdays;
@override@JsonKey() List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}

@override final  int? monthDay;
@override final  ScheduleTime time;
@override final  ScheduleFormat format;
@override final  String subject;
 final  List<String> _recipients;
@override@JsonKey() List<String> get recipients {
  if (_recipients is EqualUnmodifiableListView) return _recipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipients);
}

@override@JsonKey() final  bool enabled;

/// Create a copy of ScheduleDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleDraftCopyWith<_ScheduleDraft> get copyWith => __$ScheduleDraftCopyWithImpl<_ScheduleDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleDraft&&(identical(other.cadence, cadence) || other.cadence == cadence)&&const DeepCollectionEquality().equals(other.weekdays, _weekdays)&&(identical(other.monthDay, monthDay) || other.monthDay == monthDay)&&(identical(other.time, time) || other.time == time)&&(identical(other.format, format) || other.format == format)&&(identical(other.subject, subject) || other.subject == subject)&&const DeepCollectionEquality().equals(other.recipients, _recipients)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cadence,const DeepCollectionEquality().hash(_weekdays),monthDay,time,format,subject,const DeepCollectionEquality().hash(_recipients),enabled);
}

@override
String toString() {
    return 'ScheduleDraft(cadence: $cadence, weekdays: $weekdays, monthDay: $monthDay, time: $time, format: $format, subject: $subject, recipients: $recipients, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$ScheduleDraftCopyWith<$Res> implements $ScheduleDraftCopyWith<$Res> {
  factory _$ScheduleDraftCopyWith(_ScheduleDraft value, $Res Function(_ScheduleDraft) _then) = __$ScheduleDraftCopyWithImpl;
@override @useResult
$Res call({
 ScheduleCadence cadence, List<int> weekdays, int? monthDay, ScheduleTime time, ScheduleFormat format, String subject, List<String> recipients, bool enabled
});




}
/// @nodoc
class __$ScheduleDraftCopyWithImpl<$Res>
    implements _$ScheduleDraftCopyWith<$Res> {
  __$ScheduleDraftCopyWithImpl(this._self, this._then);

  final _ScheduleDraft _self;
  final $Res Function(_ScheduleDraft) _then;

/// Create a copy of ScheduleDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cadence = null,Object? weekdays = null,Object? monthDay = freezed,Object? time = null,Object? format = null,Object? subject = null,Object? recipients = null,Object? enabled = null,}) {
  return _then(_ScheduleDraft(
cadence: null == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,recipients: null == recipients ? _self._recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ScheduleChanges {

 ScheduleCadence? get cadence; List<int>? get weekdays; int? get monthDay; ScheduleTime? get time; ScheduleFormat? get format; String? get subject; List<String>? get recipients; bool? get enabled;
/// Create a copy of ScheduleChanges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleChangesCopyWith<ScheduleChanges> get copyWith => _$ScheduleChangesCopyWithImpl<ScheduleChanges>(this as ScheduleChanges, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleChanges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleChanges&&(identical(other.cadence, _this.cadence) || other.cadence == _this.cadence)&&const DeepCollectionEquality().equals(other.weekdays, _this.weekdays)&&(identical(other.monthDay, _this.monthDay) || other.monthDay == _this.monthDay)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.subject, _this.subject) || other.subject == _this.subject)&&const DeepCollectionEquality().equals(other.recipients, _this.recipients)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}


@override
int get hashCode {
  final _this = this as ScheduleChanges;
  return Object.hash(runtimeType,_this.cadence,const DeepCollectionEquality().hash(_this.weekdays),_this.monthDay,_this.time,_this.format,_this.subject,const DeepCollectionEquality().hash(_this.recipients),_this.enabled);
}

@override
String toString() {
  final _this = this as ScheduleChanges;
  return 'ScheduleChanges(cadence: ${_this.cadence}, weekdays: ${_this.weekdays}, monthDay: ${_this.monthDay}, time: ${_this.time}, format: ${_this.format}, subject: ${_this.subject}, recipients: ${_this.recipients}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $ScheduleChangesCopyWith<$Res>  {
  factory $ScheduleChangesCopyWith(ScheduleChanges value, $Res Function(ScheduleChanges) _then) = _$ScheduleChangesCopyWithImpl;
@useResult
$Res call({
 ScheduleCadence? cadence, List<int>? weekdays, int? monthDay, ScheduleTime? time, ScheduleFormat? format, String? subject, List<String>? recipients, bool? enabled
});




}
/// @nodoc
class _$ScheduleChangesCopyWithImpl<$Res>
    implements $ScheduleChangesCopyWith<$Res> {
  _$ScheduleChangesCopyWithImpl(this._self, this._then);

  final ScheduleChanges _self;
  final $Res Function(ScheduleChanges) _then;

/// Create a copy of ScheduleChanges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cadence = freezed,Object? weekdays = freezed,Object? monthDay = freezed,Object? time = freezed,Object? format = freezed,Object? subject = freezed,Object? recipients = freezed,Object? enabled = freezed,}) {
  return _then(ScheduleChanges(
cadence: freezed == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence?,weekdays: freezed == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>?,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat?,subject: freezed == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String?,recipients: freezed == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>?,enabled: freezed == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleChanges].
extension ScheduleChangesPatterns on ScheduleChanges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleChanges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleChanges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleChanges value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleChanges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleChanges value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleChanges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScheduleCadence? cadence,  List<int>? weekdays,  int? monthDay,  ScheduleTime? time,  ScheduleFormat? format,  String? subject,  List<String>? recipients,  bool? enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleChanges() when $default != null:
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScheduleCadence? cadence,  List<int>? weekdays,  int? monthDay,  ScheduleTime? time,  ScheduleFormat? format,  String? subject,  List<String>? recipients,  bool? enabled)  $default,) {final _that = this;
switch (_that) {
case _ScheduleChanges():
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScheduleCadence? cadence,  List<int>? weekdays,  int? monthDay,  ScheduleTime? time,  ScheduleFormat? format,  String? subject,  List<String>? recipients,  bool? enabled)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleChanges() when $default != null:
return $default(_that.cadence,_that.weekdays,_that.monthDay,_that.time,_that.format,_that.subject,_that.recipients,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleChanges extends ScheduleChanges {
  const _ScheduleChanges({this.cadence,  List<int>? weekdays, this.monthDay, this.time, this.format, this.subject,  List<String>? recipients, this.enabled}): _weekdays = weekdays,_recipients = recipients,super._();
  

@override final  ScheduleCadence? cadence;
 final  List<int>? _weekdays;
@override List<int>? get weekdays {
  final value = _weekdays;
  if (value == null) return null;
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? monthDay;
@override final  ScheduleTime? time;
@override final  ScheduleFormat? format;
@override final  String? subject;
 final  List<String>? _recipients;
@override List<String>? get recipients {
  final value = _recipients;
  if (value == null) return null;
  if (_recipients is EqualUnmodifiableListView) return _recipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  bool? enabled;

/// Create a copy of ScheduleChanges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleChangesCopyWith<_ScheduleChanges> get copyWith => __$ScheduleChangesCopyWithImpl<_ScheduleChanges>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleChanges&&(identical(other.cadence, cadence) || other.cadence == cadence)&&const DeepCollectionEquality().equals(other.weekdays, _weekdays)&&(identical(other.monthDay, monthDay) || other.monthDay == monthDay)&&(identical(other.time, time) || other.time == time)&&(identical(other.format, format) || other.format == format)&&(identical(other.subject, subject) || other.subject == subject)&&const DeepCollectionEquality().equals(other.recipients, _recipients)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cadence,const DeepCollectionEquality().hash(_weekdays),monthDay,time,format,subject,const DeepCollectionEquality().hash(_recipients),enabled);
}

@override
String toString() {
    return 'ScheduleChanges(cadence: $cadence, weekdays: $weekdays, monthDay: $monthDay, time: $time, format: $format, subject: $subject, recipients: $recipients, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$ScheduleChangesCopyWith<$Res> implements $ScheduleChangesCopyWith<$Res> {
  factory _$ScheduleChangesCopyWith(_ScheduleChanges value, $Res Function(_ScheduleChanges) _then) = __$ScheduleChangesCopyWithImpl;
@override @useResult
$Res call({
 ScheduleCadence? cadence, List<int>? weekdays, int? monthDay, ScheduleTime? time, ScheduleFormat? format, String? subject, List<String>? recipients, bool? enabled
});




}
/// @nodoc
class __$ScheduleChangesCopyWithImpl<$Res>
    implements _$ScheduleChangesCopyWith<$Res> {
  __$ScheduleChangesCopyWithImpl(this._self, this._then);

  final _ScheduleChanges _self;
  final $Res Function(_ScheduleChanges) _then;

/// Create a copy of ScheduleChanges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cadence = freezed,Object? weekdays = freezed,Object? monthDay = freezed,Object? time = freezed,Object? format = freezed,Object? subject = freezed,Object? recipients = freezed,Object? enabled = freezed,}) {
  return _then(_ScheduleChanges(
cadence: freezed == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as ScheduleCadence?,weekdays: freezed == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>?,monthDay: freezed == monthDay ? _self.monthDay : monthDay // ignore: cast_nullable_to_non_nullable
as int?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ScheduleTime?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ScheduleFormat?,subject: freezed == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String?,recipients: freezed == recipients ? _self._recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>?,enabled: freezed == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$ScheduleSend {

 int get id;/// The run the send was for, in business time.
 DateTime get occurrence; DateTime get startedAt; DateTime? get finishedAt;/// A run left over 10 minutes already comes as failed.
 SendOutcomeKind get outcome;/// A failure's or skip's code, localized through `localizeProblem`.
 String? get code; List<String> get sentTo; List<String> get dropped;/// Bytes.
 int? get size; int? get rowCount;
/// Create a copy of ScheduleSend
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleSendCopyWith<ScheduleSend> get copyWith => _$ScheduleSendCopyWithImpl<ScheduleSend>(this as ScheduleSend, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleSend;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleSend&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.occurrence, _this.occurrence) || other.occurrence == _this.occurrence)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.code, _this.code) || other.code == _this.code)&&const DeepCollectionEquality().equals(other.sentTo, _this.sentTo)&&const DeepCollectionEquality().equals(other.dropped, _this.dropped)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.rowCount, _this.rowCount) || other.rowCount == _this.rowCount));
}


@override
int get hashCode {
  final _this = this as ScheduleSend;
  return Object.hash(runtimeType,_this.id,_this.occurrence,_this.startedAt,_this.finishedAt,_this.outcome,_this.code,const DeepCollectionEquality().hash(_this.sentTo),const DeepCollectionEquality().hash(_this.dropped),_this.size,_this.rowCount);
}

@override
String toString() {
  final _this = this as ScheduleSend;
  return 'ScheduleSend(id: ${_this.id}, occurrence: ${_this.occurrence}, startedAt: ${_this.startedAt}, finishedAt: ${_this.finishedAt}, outcome: ${_this.outcome}, code: ${_this.code}, sentTo: ${_this.sentTo}, dropped: ${_this.dropped}, size: ${_this.size}, rowCount: ${_this.rowCount})';
}


}

/// @nodoc
abstract mixin class $ScheduleSendCopyWith<$Res>  {
  factory $ScheduleSendCopyWith(ScheduleSend value, $Res Function(ScheduleSend) _then) = _$ScheduleSendCopyWithImpl;
@useResult
$Res call({
 int id, DateTime occurrence, DateTime startedAt, DateTime? finishedAt, SendOutcomeKind outcome, String? code, List<String> sentTo, List<String> dropped, int? size, int? rowCount
});




}
/// @nodoc
class _$ScheduleSendCopyWithImpl<$Res>
    implements $ScheduleSendCopyWith<$Res> {
  _$ScheduleSendCopyWithImpl(this._self, this._then);

  final ScheduleSend _self;
  final $Res Function(ScheduleSend) _then;

/// Create a copy of ScheduleSend
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? occurrence = null,Object? startedAt = null,Object? finishedAt = freezed,Object? outcome = null,Object? code = freezed,Object? sentTo = null,Object? dropped = null,Object? size = freezed,Object? rowCount = freezed,}) {
  return _then(ScheduleSend(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,occurrence: null == occurrence ? _self.occurrence : occurrence // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SendOutcomeKind,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,sentTo: null == sentTo ? _self.sentTo : sentTo // ignore: cast_nullable_to_non_nullable
as List<String>,dropped: null == dropped ? _self.dropped : dropped // ignore: cast_nullable_to_non_nullable
as List<String>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,rowCount: freezed == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleSend].
extension ScheduleSendPatterns on ScheduleSend {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleSend value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleSend() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleSend value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleSend():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleSend value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleSend() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime occurrence,  DateTime startedAt,  DateTime? finishedAt,  SendOutcomeKind outcome,  String? code,  List<String> sentTo,  List<String> dropped,  int? size,  int? rowCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleSend() when $default != null:
return $default(_that.id,_that.occurrence,_that.startedAt,_that.finishedAt,_that.outcome,_that.code,_that.sentTo,_that.dropped,_that.size,_that.rowCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime occurrence,  DateTime startedAt,  DateTime? finishedAt,  SendOutcomeKind outcome,  String? code,  List<String> sentTo,  List<String> dropped,  int? size,  int? rowCount)  $default,) {final _that = this;
switch (_that) {
case _ScheduleSend():
return $default(_that.id,_that.occurrence,_that.startedAt,_that.finishedAt,_that.outcome,_that.code,_that.sentTo,_that.dropped,_that.size,_that.rowCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime occurrence,  DateTime startedAt,  DateTime? finishedAt,  SendOutcomeKind outcome,  String? code,  List<String> sentTo,  List<String> dropped,  int? size,  int? rowCount)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleSend() when $default != null:
return $default(_that.id,_that.occurrence,_that.startedAt,_that.finishedAt,_that.outcome,_that.code,_that.sentTo,_that.dropped,_that.size,_that.rowCount);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleSend implements ScheduleSend {
  const _ScheduleSend({required this.id, required this.occurrence, required this.startedAt, this.finishedAt, required this.outcome, this.code,  List<String> sentTo = const <String>[],  List<String> dropped = const <String>[], this.size, this.rowCount}): _sentTo = sentTo,_dropped = dropped;
  

@override final  int id;
/// The run the send was for, in business time.
@override final  DateTime occurrence;
@override final  DateTime startedAt;
@override final  DateTime? finishedAt;
/// A run left over 10 minutes already comes as failed.
@override final  SendOutcomeKind outcome;
/// A failure's or skip's code, localized through `localizeProblem`.
@override final  String? code;
 final  List<String> _sentTo;
@override@JsonKey() List<String> get sentTo {
  if (_sentTo is EqualUnmodifiableListView) return _sentTo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sentTo);
}

 final  List<String> _dropped;
@override@JsonKey() List<String> get dropped {
  if (_dropped is EqualUnmodifiableListView) return _dropped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dropped);
}

/// Bytes.
@override final  int? size;
@override final  int? rowCount;

/// Create a copy of ScheduleSend
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleSendCopyWith<_ScheduleSend> get copyWith => __$ScheduleSendCopyWithImpl<_ScheduleSend>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleSend&&(identical(other.id, id) || other.id == id)&&(identical(other.occurrence, occurrence) || other.occurrence == occurrence)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.sentTo, _sentTo)&&const DeepCollectionEquality().equals(other.dropped, _dropped)&&(identical(other.size, size) || other.size == size)&&(identical(other.rowCount, rowCount) || other.rowCount == rowCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,occurrence,startedAt,finishedAt,outcome,code,const DeepCollectionEquality().hash(_sentTo),const DeepCollectionEquality().hash(_dropped),size,rowCount);
}

@override
String toString() {
    return 'ScheduleSend(id: $id, occurrence: $occurrence, startedAt: $startedAt, finishedAt: $finishedAt, outcome: $outcome, code: $code, sentTo: $sentTo, dropped: $dropped, size: $size, rowCount: $rowCount)';
}


}

/// @nodoc
abstract mixin class _$ScheduleSendCopyWith<$Res> implements $ScheduleSendCopyWith<$Res> {
  factory _$ScheduleSendCopyWith(_ScheduleSend value, $Res Function(_ScheduleSend) _then) = __$ScheduleSendCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime occurrence, DateTime startedAt, DateTime? finishedAt, SendOutcomeKind outcome, String? code, List<String> sentTo, List<String> dropped, int? size, int? rowCount
});




}
/// @nodoc
class __$ScheduleSendCopyWithImpl<$Res>
    implements _$ScheduleSendCopyWith<$Res> {
  __$ScheduleSendCopyWithImpl(this._self, this._then);

  final _ScheduleSend _self;
  final $Res Function(_ScheduleSend) _then;

/// Create a copy of ScheduleSend
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? occurrence = null,Object? startedAt = null,Object? finishedAt = freezed,Object? outcome = null,Object? code = freezed,Object? sentTo = null,Object? dropped = null,Object? size = freezed,Object? rowCount = freezed,}) {
  return _then(_ScheduleSend(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,occurrence: null == occurrence ? _self.occurrence : occurrence // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SendOutcomeKind,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,sentTo: null == sentTo ? _self._sentTo : sentTo // ignore: cast_nullable_to_non_nullable
as List<String>,dropped: null == dropped ? _self._dropped : dropped // ignore: cast_nullable_to_non_nullable
as List<String>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,rowCount: freezed == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$SendPage {

 List<ScheduleSend> get items; int get total;
/// Create a copy of SendPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendPageCopyWith<SendPage> get copyWith => _$SendPageCopyWithImpl<SendPage>(this as SendPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SendPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as SendPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total);
}

@override
String toString() {
  final _this = this as SendPage;
  return 'SendPage(items: ${_this.items}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $SendPageCopyWith<$Res>  {
  factory $SendPageCopyWith(SendPage value, $Res Function(SendPage) _then) = _$SendPageCopyWithImpl;
@useResult
$Res call({
 List<ScheduleSend> items, int total
});




}
/// @nodoc
class _$SendPageCopyWithImpl<$Res>
    implements $SendPageCopyWith<$Res> {
  _$SendPageCopyWithImpl(this._self, this._then);

  final SendPage _self;
  final $Res Function(SendPage) _then;

/// Create a copy of SendPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,}) {
  return _then(SendPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ScheduleSend>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SendPage].
extension SendPagePatterns on SendPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendPage value)  $default,){
final _that = this;
switch (_that) {
case _SendPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendPage value)?  $default,){
final _that = this;
switch (_that) {
case _SendPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ScheduleSend> items,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendPage() when $default != null:
return $default(_that.items,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ScheduleSend> items,  int total)  $default,) {final _that = this;
switch (_that) {
case _SendPage():
return $default(_that.items,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ScheduleSend> items,  int total)?  $default,) {final _that = this;
switch (_that) {
case _SendPage() when $default != null:
return $default(_that.items,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _SendPage implements SendPage {
  const _SendPage({required  List<ScheduleSend> items, required this.total}): _items = items;
  

 final  List<ScheduleSend> _items;
@override List<ScheduleSend> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;

/// Create a copy of SendPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendPageCopyWith<_SendPage> get copyWith => __$SendPageCopyWithImpl<_SendPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total);
}

@override
String toString() {
    return 'SendPage(items: $items, total: $total)';
}


}

/// @nodoc
abstract mixin class _$SendPageCopyWith<$Res> implements $SendPageCopyWith<$Res> {
  factory _$SendPageCopyWith(_SendPage value, $Res Function(_SendPage) _then) = __$SendPageCopyWithImpl;
@override @useResult
$Res call({
 List<ScheduleSend> items, int total
});




}
/// @nodoc
class __$SendPageCopyWithImpl<$Res>
    implements _$SendPageCopyWith<$Res> {
  __$SendPageCopyWithImpl(this._self, this._then);

  final _SendPage _self;
  final $Res Function(_SendPage) _then;

/// Create a copy of SendPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,}) {
  return _then(_SendPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ScheduleSend>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
