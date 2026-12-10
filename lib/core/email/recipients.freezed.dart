// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipients.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipientChip {

/// Trimmed, in the case it was entered or stored.
 String get address;/// The contact's or fiscal recipient's name; null for a typed address.
 String? get owner; RecipientOrigin get origin;/// The contact's id, for a dialog that sends contacts by id; null for a
/// typed address and wherever the dialog sends addresses.
 int? get contactId;
/// Create a copy of RecipientChip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipientChipCopyWith<RecipientChip> get copyWith => _$RecipientChipCopyWithImpl<RecipientChip>(this as RecipientChip, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipientChip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipientChip&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.contactId, _this.contactId) || other.contactId == _this.contactId));
}


@override
int get hashCode {
  final _this = this as RecipientChip;
  return Object.hash(runtimeType,_this.address,_this.owner,_this.origin,_this.contactId);
}

@override
String toString() {
  final _this = this as RecipientChip;
  return 'RecipientChip(address: ${_this.address}, owner: ${_this.owner}, origin: ${_this.origin}, contactId: ${_this.contactId})';
}


}

/// @nodoc
abstract mixin class $RecipientChipCopyWith<$Res>  {
  factory $RecipientChipCopyWith(RecipientChip value, $Res Function(RecipientChip) _then) = _$RecipientChipCopyWithImpl;
@useResult
$Res call({
 String address, String? owner, RecipientOrigin origin, int? contactId
});




}
/// @nodoc
class _$RecipientChipCopyWithImpl<$Res>
    implements $RecipientChipCopyWith<$Res> {
  _$RecipientChipCopyWithImpl(this._self, this._then);

  final RecipientChip _self;
  final $Res Function(RecipientChip) _then;

/// Create a copy of RecipientChip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = null,Object? owner = freezed,Object? origin = null,Object? contactId = freezed,}) {
  return _then(RecipientChip(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as RecipientOrigin,contactId: freezed == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipientChip].
extension RecipientChipPatterns on RecipientChip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipientChip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipientChip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipientChip value)  $default,){
final _that = this;
switch (_that) {
case _RecipientChip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipientChip value)?  $default,){
final _that = this;
switch (_that) {
case _RecipientChip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String address,  String? owner,  RecipientOrigin origin,  int? contactId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipientChip() when $default != null:
return $default(_that.address,_that.owner,_that.origin,_that.contactId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String address,  String? owner,  RecipientOrigin origin,  int? contactId)  $default,) {final _that = this;
switch (_that) {
case _RecipientChip():
return $default(_that.address,_that.owner,_that.origin,_that.contactId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String address,  String? owner,  RecipientOrigin origin,  int? contactId)?  $default,) {final _that = this;
switch (_that) {
case _RecipientChip() when $default != null:
return $default(_that.address,_that.owner,_that.origin,_that.contactId);case _:
  return null;

}
}

}

/// @nodoc


class _RecipientChip extends RecipientChip {
  const _RecipientChip({required this.address, required this.owner, required this.origin, this.contactId}): super._();
  

/// Trimmed, in the case it was entered or stored.
@override final  String address;
/// The contact's or fiscal recipient's name; null for a typed address.
@override final  String? owner;
@override final  RecipientOrigin origin;
/// The contact's id, for a dialog that sends contacts by id; null for a
/// typed address and wherever the dialog sends addresses.
@override final  int? contactId;

/// Create a copy of RecipientChip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipientChipCopyWith<_RecipientChip> get copyWith => __$RecipientChipCopyWithImpl<_RecipientChip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipientChip&&(identical(other.address, address) || other.address == address)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.contactId, contactId) || other.contactId == contactId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,address,owner,origin,contactId);
}

@override
String toString() {
    return 'RecipientChip(address: $address, owner: $owner, origin: $origin, contactId: $contactId)';
}


}

/// @nodoc
abstract mixin class _$RecipientChipCopyWith<$Res> implements $RecipientChipCopyWith<$Res> {
  factory _$RecipientChipCopyWith(_RecipientChip value, $Res Function(_RecipientChip) _then) = __$RecipientChipCopyWithImpl;
@override @useResult
$Res call({
 String address, String? owner, RecipientOrigin origin, int? contactId
});




}
/// @nodoc
class __$RecipientChipCopyWithImpl<$Res>
    implements _$RecipientChipCopyWith<$Res> {
  __$RecipientChipCopyWithImpl(this._self, this._then);

  final _RecipientChip _self;
  final $Res Function(_RecipientChip) _then;

/// Create a copy of RecipientChip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = null,Object? owner = freezed,Object? origin = null,Object? contactId = freezed,}) {
  return _then(_RecipientChip(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as RecipientOrigin,contactId: freezed == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
