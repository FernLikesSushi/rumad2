// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionError()';
}


}

/// @nodoc
class $SessionErrorCopyWith<$Res>  {
$SessionErrorCopyWith(SessionError _, $Res Function(SessionError) __);
}


/// Adds pattern-matching-related methods to [SessionError].
extension SessionErrorPatterns on SessionError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionError_NotConnected value)?  notConnected,TResult Function( SessionError_Unavailable value)?  unavailable,TResult Function( SessionError_CredentialsRejected value)?  credentialsRejected,TResult Function( SessionError_Failed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionError_NotConnected() when notConnected != null:
return notConnected(_that);case SessionError_Unavailable() when unavailable != null:
return unavailable(_that);case SessionError_CredentialsRejected() when credentialsRejected != null:
return credentialsRejected(_that);case SessionError_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionError_NotConnected value)  notConnected,required TResult Function( SessionError_Unavailable value)  unavailable,required TResult Function( SessionError_CredentialsRejected value)  credentialsRejected,required TResult Function( SessionError_Failed value)  failed,}){
final _that = this;
switch (_that) {
case SessionError_NotConnected():
return notConnected(_that);case SessionError_Unavailable():
return unavailable(_that);case SessionError_CredentialsRejected():
return credentialsRejected(_that);case SessionError_Failed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionError_NotConnected value)?  notConnected,TResult? Function( SessionError_Unavailable value)?  unavailable,TResult? Function( SessionError_CredentialsRejected value)?  credentialsRejected,TResult? Function( SessionError_Failed value)?  failed,}){
final _that = this;
switch (_that) {
case SessionError_NotConnected() when notConnected != null:
return notConnected(_that);case SessionError_Unavailable() when unavailable != null:
return unavailable(_that);case SessionError_CredentialsRejected() when credentialsRejected != null:
return credentialsRejected(_that);case SessionError_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  notConnected,TResult Function( String field0)?  unavailable,TResult Function( String field0)?  credentialsRejected,TResult Function( String field0)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionError_NotConnected() when notConnected != null:
return notConnected();case SessionError_Unavailable() when unavailable != null:
return unavailable(_that.field0);case SessionError_CredentialsRejected() when credentialsRejected != null:
return credentialsRejected(_that.field0);case SessionError_Failed() when failed != null:
return failed(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  notConnected,required TResult Function( String field0)  unavailable,required TResult Function( String field0)  credentialsRejected,required TResult Function( String field0)  failed,}) {final _that = this;
switch (_that) {
case SessionError_NotConnected():
return notConnected();case SessionError_Unavailable():
return unavailable(_that.field0);case SessionError_CredentialsRejected():
return credentialsRejected(_that.field0);case SessionError_Failed():
return failed(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  notConnected,TResult? Function( String field0)?  unavailable,TResult? Function( String field0)?  credentialsRejected,TResult? Function( String field0)?  failed,}) {final _that = this;
switch (_that) {
case SessionError_NotConnected() when notConnected != null:
return notConnected();case SessionError_Unavailable() when unavailable != null:
return unavailable(_that.field0);case SessionError_CredentialsRejected() when credentialsRejected != null:
return credentialsRejected(_that.field0);case SessionError_Failed() when failed != null:
return failed(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class SessionError_NotConnected extends SessionError {
  const SessionError_NotConnected(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionError_NotConnected);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionError.notConnected()';
}


}




/// @nodoc


class SessionError_Unavailable extends SessionError {
  const SessionError_Unavailable(this.field0): super._();
  

 final  String field0;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionError_UnavailableCopyWith<SessionError_Unavailable> get copyWith => _$SessionError_UnavailableCopyWithImpl<SessionError_Unavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionError_Unavailable&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'SessionError.unavailable(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SessionError_UnavailableCopyWith<$Res> implements $SessionErrorCopyWith<$Res> {
  factory $SessionError_UnavailableCopyWith(SessionError_Unavailable value, $Res Function(SessionError_Unavailable) _then) = _$SessionError_UnavailableCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$SessionError_UnavailableCopyWithImpl<$Res>
    implements $SessionError_UnavailableCopyWith<$Res> {
  _$SessionError_UnavailableCopyWithImpl(this._self, this._then);

  final SessionError_Unavailable _self;
  final $Res Function(SessionError_Unavailable) _then;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SessionError_Unavailable(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SessionError_CredentialsRejected extends SessionError {
  const SessionError_CredentialsRejected(this.field0): super._();
  

 final  String field0;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionError_CredentialsRejectedCopyWith<SessionError_CredentialsRejected> get copyWith => _$SessionError_CredentialsRejectedCopyWithImpl<SessionError_CredentialsRejected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionError_CredentialsRejected&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'SessionError.credentialsRejected(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SessionError_CredentialsRejectedCopyWith<$Res> implements $SessionErrorCopyWith<$Res> {
  factory $SessionError_CredentialsRejectedCopyWith(SessionError_CredentialsRejected value, $Res Function(SessionError_CredentialsRejected) _then) = _$SessionError_CredentialsRejectedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$SessionError_CredentialsRejectedCopyWithImpl<$Res>
    implements $SessionError_CredentialsRejectedCopyWith<$Res> {
  _$SessionError_CredentialsRejectedCopyWithImpl(this._self, this._then);

  final SessionError_CredentialsRejected _self;
  final $Res Function(SessionError_CredentialsRejected) _then;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SessionError_CredentialsRejected(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SessionError_Failed extends SessionError {
  const SessionError_Failed(this.field0): super._();
  

 final  String field0;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionError_FailedCopyWith<SessionError_Failed> get copyWith => _$SessionError_FailedCopyWithImpl<SessionError_Failed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionError_Failed&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'SessionError.failed(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SessionError_FailedCopyWith<$Res> implements $SessionErrorCopyWith<$Res> {
  factory $SessionError_FailedCopyWith(SessionError_Failed value, $Res Function(SessionError_Failed) _then) = _$SessionError_FailedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$SessionError_FailedCopyWithImpl<$Res>
    implements $SessionError_FailedCopyWith<$Res> {
  _$SessionError_FailedCopyWithImpl(this._self, this._then);

  final SessionError_Failed _self;
  final $Res Function(SessionError_Failed) _then;

/// Create a copy of SessionError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SessionError_Failed(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$TransactionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransactionEvent()';
}


}

/// @nodoc
class $TransactionEventCopyWith<$Res>  {
$TransactionEventCopyWith(TransactionEvent _, $Res Function(TransactionEvent) __);
}


/// Adds pattern-matching-related methods to [TransactionEvent].
extension TransactionEventPatterns on TransactionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TransactionEvent_Progress value)?  progress,TResult Function( TransactionEvent_Failed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TransactionEvent_Progress() when progress != null:
return progress(_that);case TransactionEvent_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TransactionEvent_Progress value)  progress,required TResult Function( TransactionEvent_Failed value)  failed,}){
final _that = this;
switch (_that) {
case TransactionEvent_Progress():
return progress(_that);case TransactionEvent_Failed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TransactionEvent_Progress value)?  progress,TResult? Function( TransactionEvent_Failed value)?  failed,}){
final _that = this;
switch (_that) {
case TransactionEvent_Progress() when progress != null:
return progress(_that);case TransactionEvent_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( OperationProgress update)?  progress,TResult Function( SessionError error)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TransactionEvent_Progress() when progress != null:
return progress(_that.update);case TransactionEvent_Failed() when failed != null:
return failed(_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( OperationProgress update)  progress,required TResult Function( SessionError error)  failed,}) {final _that = this;
switch (_that) {
case TransactionEvent_Progress():
return progress(_that.update);case TransactionEvent_Failed():
return failed(_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( OperationProgress update)?  progress,TResult? Function( SessionError error)?  failed,}) {final _that = this;
switch (_that) {
case TransactionEvent_Progress() when progress != null:
return progress(_that.update);case TransactionEvent_Failed() when failed != null:
return failed(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class TransactionEvent_Progress extends TransactionEvent {
  const TransactionEvent_Progress({required this.update}): super._();
  

 final  OperationProgress update;

/// Create a copy of TransactionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionEvent_ProgressCopyWith<TransactionEvent_Progress> get copyWith => _$TransactionEvent_ProgressCopyWithImpl<TransactionEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEvent_Progress&&(identical(other.update, update) || other.update == update));
}


@override
int get hashCode {
    return Object.hash(runtimeType,update);
}

@override
String toString() {
    return 'TransactionEvent.progress(update: $update)';
}


}

/// @nodoc
abstract mixin class $TransactionEvent_ProgressCopyWith<$Res> implements $TransactionEventCopyWith<$Res> {
  factory $TransactionEvent_ProgressCopyWith(TransactionEvent_Progress value, $Res Function(TransactionEvent_Progress) _then) = _$TransactionEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 OperationProgress update
});




}
/// @nodoc
class _$TransactionEvent_ProgressCopyWithImpl<$Res>
    implements $TransactionEvent_ProgressCopyWith<$Res> {
  _$TransactionEvent_ProgressCopyWithImpl(this._self, this._then);

  final TransactionEvent_Progress _self;
  final $Res Function(TransactionEvent_Progress) _then;

/// Create a copy of TransactionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? update = null,}) {
  return _then(TransactionEvent_Progress(
update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as OperationProgress,
  ));
}


}

/// @nodoc


class TransactionEvent_Failed extends TransactionEvent {
  const TransactionEvent_Failed({required this.error}): super._();
  

 final  SessionError error;

/// Create a copy of TransactionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionEvent_FailedCopyWith<TransactionEvent_Failed> get copyWith => _$TransactionEvent_FailedCopyWithImpl<TransactionEvent_Failed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEvent_Failed&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error);
}

@override
String toString() {
    return 'TransactionEvent.failed(error: $error)';
}


}

/// @nodoc
abstract mixin class $TransactionEvent_FailedCopyWith<$Res> implements $TransactionEventCopyWith<$Res> {
  factory $TransactionEvent_FailedCopyWith(TransactionEvent_Failed value, $Res Function(TransactionEvent_Failed) _then) = _$TransactionEvent_FailedCopyWithImpl;
@useResult
$Res call({
 SessionError error
});


$SessionErrorCopyWith<$Res> get error;

}
/// @nodoc
class _$TransactionEvent_FailedCopyWithImpl<$Res>
    implements $TransactionEvent_FailedCopyWith<$Res> {
  _$TransactionEvent_FailedCopyWithImpl(this._self, this._then);

  final TransactionEvent_Failed _self;
  final $Res Function(TransactionEvent_Failed) _then;

/// Create a copy of TransactionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(TransactionEvent_Failed(
error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as SessionError,
  ));
}

/// Create a copy of TransactionEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionErrorCopyWith<$Res> get error {
  
  return $SessionErrorCopyWith<$Res>(_self.error, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}

// dart format on
