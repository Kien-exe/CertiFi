// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_login_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserLoginRecord {

 String get id; String get deviceName; String get platform; bool get isWeb; DateTime get signedInAt;
/// Create a copy of UserLoginRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserLoginRecordCopyWith<UserLoginRecord> get copyWith => _$UserLoginRecordCopyWithImpl<UserLoginRecord>(this as UserLoginRecord, _$identity);

  /// Serializes this UserLoginRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserLoginRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.isWeb, isWeb) || other.isWeb == isWeb)&&(identical(other.signedInAt, signedInAt) || other.signedInAt == signedInAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,deviceName,platform,isWeb,signedInAt);

@override
String toString() {
  return 'UserLoginRecord(id: $id, deviceName: $deviceName, platform: $platform, isWeb: $isWeb, signedInAt: $signedInAt)';
}


}

/// @nodoc
abstract mixin class $UserLoginRecordCopyWith<$Res>  {
  factory $UserLoginRecordCopyWith(UserLoginRecord value, $Res Function(UserLoginRecord) _then) = _$UserLoginRecordCopyWithImpl;
@useResult
$Res call({
 String id, String deviceName, String platform, bool isWeb, DateTime signedInAt
});




}
/// @nodoc
class _$UserLoginRecordCopyWithImpl<$Res>
    implements $UserLoginRecordCopyWith<$Res> {
  _$UserLoginRecordCopyWithImpl(this._self, this._then);

  final UserLoginRecord _self;
  final $Res Function(UserLoginRecord) _then;

/// Create a copy of UserLoginRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deviceName = null,Object? platform = null,Object? isWeb = null,Object? signedInAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,isWeb: null == isWeb ? _self.isWeb : isWeb // ignore: cast_nullable_to_non_nullable
as bool,signedInAt: null == signedInAt ? _self.signedInAt : signedInAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UserLoginRecord].
extension UserLoginRecordPatterns on UserLoginRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserLoginRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserLoginRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserLoginRecord value)  $default,){
final _that = this;
switch (_that) {
case _UserLoginRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserLoginRecord value)?  $default,){
final _that = this;
switch (_that) {
case _UserLoginRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String deviceName,  String platform,  bool isWeb,  DateTime signedInAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserLoginRecord() when $default != null:
return $default(_that.id,_that.deviceName,_that.platform,_that.isWeb,_that.signedInAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String deviceName,  String platform,  bool isWeb,  DateTime signedInAt)  $default,) {final _that = this;
switch (_that) {
case _UserLoginRecord():
return $default(_that.id,_that.deviceName,_that.platform,_that.isWeb,_that.signedInAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String deviceName,  String platform,  bool isWeb,  DateTime signedInAt)?  $default,) {final _that = this;
switch (_that) {
case _UserLoginRecord() when $default != null:
return $default(_that.id,_that.deviceName,_that.platform,_that.isWeb,_that.signedInAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserLoginRecord implements UserLoginRecord {
  const _UserLoginRecord({required this.id, required this.deviceName, required this.platform, this.isWeb = false, required this.signedInAt});
  factory _UserLoginRecord.fromJson(Map<String, dynamic> json) => _$UserLoginRecordFromJson(json);

@override final  String id;
@override final  String deviceName;
@override final  String platform;
@override@JsonKey() final  bool isWeb;
@override final  DateTime signedInAt;

/// Create a copy of UserLoginRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserLoginRecordCopyWith<_UserLoginRecord> get copyWith => __$UserLoginRecordCopyWithImpl<_UserLoginRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserLoginRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserLoginRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.isWeb, isWeb) || other.isWeb == isWeb)&&(identical(other.signedInAt, signedInAt) || other.signedInAt == signedInAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,deviceName,platform,isWeb,signedInAt);

@override
String toString() {
  return 'UserLoginRecord(id: $id, deviceName: $deviceName, platform: $platform, isWeb: $isWeb, signedInAt: $signedInAt)';
}


}

/// @nodoc
abstract mixin class _$UserLoginRecordCopyWith<$Res> implements $UserLoginRecordCopyWith<$Res> {
  factory _$UserLoginRecordCopyWith(_UserLoginRecord value, $Res Function(_UserLoginRecord) _then) = __$UserLoginRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String deviceName, String platform, bool isWeb, DateTime signedInAt
});




}
/// @nodoc
class __$UserLoginRecordCopyWithImpl<$Res>
    implements _$UserLoginRecordCopyWith<$Res> {
  __$UserLoginRecordCopyWithImpl(this._self, this._then);

  final _UserLoginRecord _self;
  final $Res Function(_UserLoginRecord) _then;

/// Create a copy of UserLoginRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deviceName = null,Object? platform = null,Object? isWeb = null,Object? signedInAt = null,}) {
  return _then(_UserLoginRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,isWeb: null == isWeb ? _self.isWeb : isWeb // ignore: cast_nullable_to_non_nullable
as bool,signedInAt: null == signedInAt ? _self.signedInAt : signedInAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
