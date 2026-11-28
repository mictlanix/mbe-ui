// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_voucher_detail_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExpenseVoucherDetail {

 ExpenseVoucher get voucher;/// The voucher's own session: closed when `end != null`. `null` when it
/// could not be read.
 CashSession? get voucherSession;/// The caller's current session, read for a draft only (a draft can move
/// to it on confirm). `null` for any other state or when it could not be
/// read.
 CurrentSession? get callerSession;
/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseVoucherDetailCopyWith<ExpenseVoucherDetail> get copyWith => _$ExpenseVoucherDetailCopyWithImpl<ExpenseVoucherDetail>(this as ExpenseVoucherDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseVoucherDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseVoucherDetail&&(identical(other.voucher, _this.voucher) || other.voucher == _this.voucher)&&(identical(other.voucherSession, _this.voucherSession) || other.voucherSession == _this.voucherSession)&&(identical(other.callerSession, _this.callerSession) || other.callerSession == _this.callerSession));
}


@override
int get hashCode {
  final _this = this as ExpenseVoucherDetail;
  return Object.hash(runtimeType,_this.voucher,_this.voucherSession,_this.callerSession);
}

@override
String toString() {
  final _this = this as ExpenseVoucherDetail;
  return 'ExpenseVoucherDetail(voucher: ${_this.voucher}, voucherSession: ${_this.voucherSession}, callerSession: ${_this.callerSession})';
}


}

/// @nodoc
abstract mixin class $ExpenseVoucherDetailCopyWith<$Res>  {
  factory $ExpenseVoucherDetailCopyWith(ExpenseVoucherDetail value, $Res Function(ExpenseVoucherDetail) _then) = _$ExpenseVoucherDetailCopyWithImpl;
@useResult
$Res call({
 ExpenseVoucher voucher, CashSession? voucherSession, CurrentSession? callerSession
});


$ExpenseVoucherCopyWith<$Res> get voucher;$CashSessionCopyWith<$Res>? get voucherSession;$CurrentSessionCopyWith<$Res>? get callerSession;

}
/// @nodoc
class _$ExpenseVoucherDetailCopyWithImpl<$Res>
    implements $ExpenseVoucherDetailCopyWith<$Res> {
  _$ExpenseVoucherDetailCopyWithImpl(this._self, this._then);

  final ExpenseVoucherDetail _self;
  final $Res Function(ExpenseVoucherDetail) _then;

/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? voucher = null,Object? voucherSession = freezed,Object? callerSession = freezed,}) {
  return _then(ExpenseVoucherDetail(
voucher: null == voucher ? _self.voucher : voucher // ignore: cast_nullable_to_non_nullable
as ExpenseVoucher,voucherSession: freezed == voucherSession ? _self.voucherSession : voucherSession // ignore: cast_nullable_to_non_nullable
as CashSession?,callerSession: freezed == callerSession ? _self.callerSession : callerSession // ignore: cast_nullable_to_non_nullable
as CurrentSession?,
  ));
}
/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseVoucherCopyWith<$Res> get voucher {
  
  return $ExpenseVoucherCopyWith<$Res>(_self.voucher, (value) {
    return _then(_self.copyWith(voucher: value));
  });
}/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashSessionCopyWith<$Res>? get voucherSession {
    if (_self.voucherSession == null) {
    return null;
  }

  return $CashSessionCopyWith<$Res>(_self.voucherSession!, (value) {
    return _then(_self.copyWith(voucherSession: value));
  });
}/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentSessionCopyWith<$Res>? get callerSession {
    if (_self.callerSession == null) {
    return null;
  }

  return $CurrentSessionCopyWith<$Res>(_self.callerSession!, (value) {
    return _then(_self.copyWith(callerSession: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExpenseVoucherDetail].
extension ExpenseVoucherDetailPatterns on ExpenseVoucherDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseVoucherDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseVoucherDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseVoucherDetail value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseVoucherDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseVoucherDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExpenseVoucher voucher,  CashSession? voucherSession,  CurrentSession? callerSession)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseVoucherDetail() when $default != null:
return $default(_that.voucher,_that.voucherSession,_that.callerSession);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExpenseVoucher voucher,  CashSession? voucherSession,  CurrentSession? callerSession)  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherDetail():
return $default(_that.voucher,_that.voucherSession,_that.callerSession);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExpenseVoucher voucher,  CashSession? voucherSession,  CurrentSession? callerSession)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseVoucherDetail() when $default != null:
return $default(_that.voucher,_that.voucherSession,_that.callerSession);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseVoucherDetail implements ExpenseVoucherDetail {
  const _ExpenseVoucherDetail({required this.voucher, this.voucherSession, this.callerSession});
  

@override final  ExpenseVoucher voucher;
/// The voucher's own session: closed when `end != null`. `null` when it
/// could not be read.
@override final  CashSession? voucherSession;
/// The caller's current session, read for a draft only (a draft can move
/// to it on confirm). `null` for any other state or when it could not be
/// read.
@override final  CurrentSession? callerSession;

/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseVoucherDetailCopyWith<_ExpenseVoucherDetail> get copyWith => __$ExpenseVoucherDetailCopyWithImpl<_ExpenseVoucherDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseVoucherDetail&&(identical(other.voucher, voucher) || other.voucher == voucher)&&(identical(other.voucherSession, voucherSession) || other.voucherSession == voucherSession)&&(identical(other.callerSession, callerSession) || other.callerSession == callerSession));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voucher,voucherSession,callerSession);
}

@override
String toString() {
    return 'ExpenseVoucherDetail(voucher: $voucher, voucherSession: $voucherSession, callerSession: $callerSession)';
}


}

/// @nodoc
abstract mixin class _$ExpenseVoucherDetailCopyWith<$Res> implements $ExpenseVoucherDetailCopyWith<$Res> {
  factory _$ExpenseVoucherDetailCopyWith(_ExpenseVoucherDetail value, $Res Function(_ExpenseVoucherDetail) _then) = __$ExpenseVoucherDetailCopyWithImpl;
@override @useResult
$Res call({
 ExpenseVoucher voucher, CashSession? voucherSession, CurrentSession? callerSession
});


@override $ExpenseVoucherCopyWith<$Res> get voucher;@override $CashSessionCopyWith<$Res>? get voucherSession;@override $CurrentSessionCopyWith<$Res>? get callerSession;

}
/// @nodoc
class __$ExpenseVoucherDetailCopyWithImpl<$Res>
    implements _$ExpenseVoucherDetailCopyWith<$Res> {
  __$ExpenseVoucherDetailCopyWithImpl(this._self, this._then);

  final _ExpenseVoucherDetail _self;
  final $Res Function(_ExpenseVoucherDetail) _then;

/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? voucher = null,Object? voucherSession = freezed,Object? callerSession = freezed,}) {
  return _then(_ExpenseVoucherDetail(
voucher: null == voucher ? _self.voucher : voucher // ignore: cast_nullable_to_non_nullable
as ExpenseVoucher,voucherSession: freezed == voucherSession ? _self.voucherSession : voucherSession // ignore: cast_nullable_to_non_nullable
as CashSession?,callerSession: freezed == callerSession ? _self.callerSession : callerSession // ignore: cast_nullable_to_non_nullable
as CurrentSession?,
  ));
}

/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExpenseVoucherCopyWith<$Res> get voucher {
  
  return $ExpenseVoucherCopyWith<$Res>(_self.voucher, (value) {
    return _then(_self.copyWith(voucher: value));
  });
}/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashSessionCopyWith<$Res>? get voucherSession {
    if (_self.voucherSession == null) {
    return null;
  }

  return $CashSessionCopyWith<$Res>(_self.voucherSession!, (value) {
    return _then(_self.copyWith(voucherSession: value));
  });
}/// Create a copy of ExpenseVoucherDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentSessionCopyWith<$Res>? get callerSession {
    if (_self.callerSession == null) {
    return null;
  }

  return $CurrentSessionCopyWith<$Res>(_self.callerSession!, (value) {
    return _then(_self.copyWith(callerSession: value));
  });
}
}

// dart format on
