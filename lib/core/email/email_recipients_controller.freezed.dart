// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'email_recipients_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EmailRecipientsState {

/// The party's contacts first, then the typed addresses.
 List<RecipientChip> get chips;/// The [RecipientChip.key]s the email will go to.
 Set<String> get selected; bool get sending;/// The server's refusal of the last send, for the banner.
 AppError? get failure;
/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmailRecipientsStateCopyWith<EmailRecipientsState> get copyWith => _$EmailRecipientsStateCopyWithImpl<EmailRecipientsState>(this as EmailRecipientsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EmailRecipientsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailRecipientsState&&const DeepCollectionEquality().equals(other.chips, _this.chips)&&const DeepCollectionEquality().equals(other.selected, _this.selected)&&(identical(other.sending, _this.sending) || other.sending == _this.sending)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as EmailRecipientsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.chips),const DeepCollectionEquality().hash(_this.selected),_this.sending,_this.failure);
}

@override
String toString() {
  final _this = this as EmailRecipientsState;
  return 'EmailRecipientsState(chips: ${_this.chips}, selected: ${_this.selected}, sending: ${_this.sending}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $EmailRecipientsStateCopyWith<$Res>  {
  factory $EmailRecipientsStateCopyWith(EmailRecipientsState value, $Res Function(EmailRecipientsState) _then) = _$EmailRecipientsStateCopyWithImpl;
@useResult
$Res call({
 List<RecipientChip> chips, Set<String> selected, bool sending, AppError? failure
});


$AppErrorCopyWith<$Res>? get failure;

}
/// @nodoc
class _$EmailRecipientsStateCopyWithImpl<$Res>
    implements $EmailRecipientsStateCopyWith<$Res> {
  _$EmailRecipientsStateCopyWithImpl(this._self, this._then);

  final EmailRecipientsState _self;
  final $Res Function(EmailRecipientsState) _then;

/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chips = null,Object? selected = null,Object? sending = null,Object? failure = freezed,}) {
  return _then(EmailRecipientsState(
chips: null == chips ? _self.chips : chips // ignore: cast_nullable_to_non_nullable
as List<RecipientChip>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Set<String>,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppError?,
  ));
}
/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [EmailRecipientsState].
extension EmailRecipientsStatePatterns on EmailRecipientsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmailRecipientsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmailRecipientsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmailRecipientsState value)  $default,){
final _that = this;
switch (_that) {
case _EmailRecipientsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmailRecipientsState value)?  $default,){
final _that = this;
switch (_that) {
case _EmailRecipientsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<RecipientChip> chips,  Set<String> selected,  bool sending,  AppError? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmailRecipientsState() when $default != null:
return $default(_that.chips,_that.selected,_that.sending,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<RecipientChip> chips,  Set<String> selected,  bool sending,  AppError? failure)  $default,) {final _that = this;
switch (_that) {
case _EmailRecipientsState():
return $default(_that.chips,_that.selected,_that.sending,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<RecipientChip> chips,  Set<String> selected,  bool sending,  AppError? failure)?  $default,) {final _that = this;
switch (_that) {
case _EmailRecipientsState() when $default != null:
return $default(_that.chips,_that.selected,_that.sending,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _EmailRecipientsState extends EmailRecipientsState {
  const _EmailRecipientsState({ List<RecipientChip> chips = const <RecipientChip>[],  Set<String> selected = const <String>{}, this.sending = false, this.failure}): _chips = chips,_selected = selected,super._();
  

/// The party's contacts first, then the typed addresses.
 final  List<RecipientChip> _chips;
/// The party's contacts first, then the typed addresses.
@override@JsonKey() List<RecipientChip> get chips {
  if (_chips is EqualUnmodifiableListView) return _chips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chips);
}

/// The [RecipientChip.key]s the email will go to.
 final  Set<String> _selected;
/// The [RecipientChip.key]s the email will go to.
@override@JsonKey() Set<String> get selected {
  if (_selected is EqualUnmodifiableSetView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selected);
}

@override@JsonKey() final  bool sending;
/// The server's refusal of the last send, for the banner.
@override final  AppError? failure;

/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmailRecipientsStateCopyWith<_EmailRecipientsState> get copyWith => __$EmailRecipientsStateCopyWithImpl<_EmailRecipientsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmailRecipientsState&&const DeepCollectionEquality().equals(other.chips, _chips)&&const DeepCollectionEquality().equals(other.selected, _selected)&&(identical(other.sending, sending) || other.sending == sending)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_chips),const DeepCollectionEquality().hash(_selected),sending,failure);
}

@override
String toString() {
    return 'EmailRecipientsState(chips: $chips, selected: $selected, sending: $sending, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$EmailRecipientsStateCopyWith<$Res> implements $EmailRecipientsStateCopyWith<$Res> {
  factory _$EmailRecipientsStateCopyWith(_EmailRecipientsState value, $Res Function(_EmailRecipientsState) _then) = __$EmailRecipientsStateCopyWithImpl;
@override @useResult
$Res call({
 List<RecipientChip> chips, Set<String> selected, bool sending, AppError? failure
});


@override $AppErrorCopyWith<$Res>? get failure;

}
/// @nodoc
class __$EmailRecipientsStateCopyWithImpl<$Res>
    implements _$EmailRecipientsStateCopyWith<$Res> {
  __$EmailRecipientsStateCopyWithImpl(this._self, this._then);

  final _EmailRecipientsState _self;
  final $Res Function(_EmailRecipientsState) _then;

/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chips = null,Object? selected = null,Object? sending = null,Object? failure = freezed,}) {
  return _then(_EmailRecipientsState(
chips: null == chips ? _self._chips : chips // ignore: cast_nullable_to_non_nullable
as List<RecipientChip>,selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as Set<String>,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppError?,
  ));
}

/// Create a copy of EmailRecipientsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
