// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoginActivity {

 String get id; String get deviceName; String get ipAddress; String get location; DateTime get signedInAt;
/// Create a copy of LoginActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginActivityCopyWith<LoginActivity> get copyWith => _$LoginActivityCopyWithImpl<LoginActivity>(this as LoginActivity, _$identity);

  /// Serializes this LoginActivity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginActivity&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.location, location) || other.location == location)&&(identical(other.signedInAt, signedInAt) || other.signedInAt == signedInAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,deviceName,ipAddress,location,signedInAt);

@override
String toString() {
  return 'LoginActivity(id: $id, deviceName: $deviceName, ipAddress: $ipAddress, location: $location, signedInAt: $signedInAt)';
}


}

/// @nodoc
abstract mixin class $LoginActivityCopyWith<$Res>  {
  factory $LoginActivityCopyWith(LoginActivity value, $Res Function(LoginActivity) _then) = _$LoginActivityCopyWithImpl;
@useResult
$Res call({
 String id, String deviceName, String ipAddress, String location, DateTime signedInAt
});




}
/// @nodoc
class _$LoginActivityCopyWithImpl<$Res>
    implements $LoginActivityCopyWith<$Res> {
  _$LoginActivityCopyWithImpl(this._self, this._then);

  final LoginActivity _self;
  final $Res Function(LoginActivity) _then;

/// Create a copy of LoginActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deviceName = null,Object? ipAddress = null,Object? location = null,Object? signedInAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,ipAddress: null == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,signedInAt: null == signedInAt ? _self.signedInAt : signedInAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginActivity].
extension LoginActivityPatterns on LoginActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginActivity value)  $default,){
final _that = this;
switch (_that) {
case _LoginActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginActivity value)?  $default,){
final _that = this;
switch (_that) {
case _LoginActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String deviceName,  String ipAddress,  String location,  DateTime signedInAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginActivity() when $default != null:
return $default(_that.id,_that.deviceName,_that.ipAddress,_that.location,_that.signedInAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String deviceName,  String ipAddress,  String location,  DateTime signedInAt)  $default,) {final _that = this;
switch (_that) {
case _LoginActivity():
return $default(_that.id,_that.deviceName,_that.ipAddress,_that.location,_that.signedInAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String deviceName,  String ipAddress,  String location,  DateTime signedInAt)?  $default,) {final _that = this;
switch (_that) {
case _LoginActivity() when $default != null:
return $default(_that.id,_that.deviceName,_that.ipAddress,_that.location,_that.signedInAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoginActivity implements LoginActivity {
  const _LoginActivity({required this.id, required this.deviceName, required this.ipAddress, required this.location, required this.signedInAt});
  factory _LoginActivity.fromJson(Map<String, dynamic> json) => _$LoginActivityFromJson(json);

@override final  String id;
@override final  String deviceName;
@override final  String ipAddress;
@override final  String location;
@override final  DateTime signedInAt;

/// Create a copy of LoginActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginActivityCopyWith<_LoginActivity> get copyWith => __$LoginActivityCopyWithImpl<_LoginActivity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginActivityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginActivity&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.location, location) || other.location == location)&&(identical(other.signedInAt, signedInAt) || other.signedInAt == signedInAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,deviceName,ipAddress,location,signedInAt);

@override
String toString() {
  return 'LoginActivity(id: $id, deviceName: $deviceName, ipAddress: $ipAddress, location: $location, signedInAt: $signedInAt)';
}


}

/// @nodoc
abstract mixin class _$LoginActivityCopyWith<$Res> implements $LoginActivityCopyWith<$Res> {
  factory _$LoginActivityCopyWith(_LoginActivity value, $Res Function(_LoginActivity) _then) = __$LoginActivityCopyWithImpl;
@override @useResult
$Res call({
 String id, String deviceName, String ipAddress, String location, DateTime signedInAt
});




}
/// @nodoc
class __$LoginActivityCopyWithImpl<$Res>
    implements _$LoginActivityCopyWith<$Res> {
  __$LoginActivityCopyWithImpl(this._self, this._then);

  final _LoginActivity _self;
  final $Res Function(_LoginActivity) _then;

/// Create a copy of LoginActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deviceName = null,Object? ipAddress = null,Object? location = null,Object? signedInAt = null,}) {
  return _then(_LoginActivity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,ipAddress: null == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,signedInAt: null == signedInAt ? _self.signedInAt : signedInAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$UserProfile {

 String get uid; String get employeeCode; String get fullName; String get email; String get phoneNumber; String get department; UserRole get role; int get age; String get avatarUrl; DateTime get createdAt; DateTime get lastLoginAt; List<LoginActivity> get recentLogins;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.department, department) || other.department == department)&&(identical(other.role, role) || other.role == role)&&(identical(other.age, age) || other.age == age)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt)&&const DeepCollectionEquality().equals(other.recentLogins, recentLogins));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,employeeCode,fullName,email,phoneNumber,department,role,age,avatarUrl,createdAt,lastLoginAt,const DeepCollectionEquality().hash(recentLogins));

@override
String toString() {
  return 'UserProfile(uid: $uid, employeeCode: $employeeCode, fullName: $fullName, email: $email, phoneNumber: $phoneNumber, department: $department, role: $role, age: $age, avatarUrl: $avatarUrl, createdAt: $createdAt, lastLoginAt: $lastLoginAt, recentLogins: $recentLogins)';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String employeeCode, String fullName, String email, String phoneNumber, String department, UserRole role, int age, String avatarUrl, DateTime createdAt, DateTime lastLoginAt, List<LoginActivity> recentLogins
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? employeeCode = null,Object? fullName = null,Object? email = null,Object? phoneNumber = null,Object? department = null,Object? role = null,Object? age = null,Object? avatarUrl = null,Object? createdAt = null,Object? lastLoginAt = null,Object? recentLogins = null,}) {
  return _then(_self.copyWith(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,employeeCode: null == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,department: null == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastLoginAt: null == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime,recentLogins: null == recentLogins ? _self.recentLogins : recentLogins // ignore: cast_nullable_to_non_nullable
as List<LoginActivity>,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String employeeCode,  String fullName,  String email,  String phoneNumber,  String department,  UserRole role,  int age,  String avatarUrl,  DateTime createdAt,  DateTime lastLoginAt,  List<LoginActivity> recentLogins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.employeeCode,_that.fullName,_that.email,_that.phoneNumber,_that.department,_that.role,_that.age,_that.avatarUrl,_that.createdAt,_that.lastLoginAt,_that.recentLogins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String employeeCode,  String fullName,  String email,  String phoneNumber,  String department,  UserRole role,  int age,  String avatarUrl,  DateTime createdAt,  DateTime lastLoginAt,  List<LoginActivity> recentLogins)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.uid,_that.employeeCode,_that.fullName,_that.email,_that.phoneNumber,_that.department,_that.role,_that.age,_that.avatarUrl,_that.createdAt,_that.lastLoginAt,_that.recentLogins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String employeeCode,  String fullName,  String email,  String phoneNumber,  String department,  UserRole role,  int age,  String avatarUrl,  DateTime createdAt,  DateTime lastLoginAt,  List<LoginActivity> recentLogins)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.employeeCode,_that.fullName,_that.email,_that.phoneNumber,_that.department,_that.role,_that.age,_that.avatarUrl,_that.createdAt,_that.lastLoginAt,_that.recentLogins);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile implements UserProfile {
  const _UserProfile({required this.uid, required this.employeeCode, required this.fullName, required this.email, required this.phoneNumber, required this.department, required this.role, required this.age, this.avatarUrl = '', required this.createdAt, required this.lastLoginAt, final  List<LoginActivity> recentLogins = const []}): _recentLogins = recentLogins;
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override final  String uid;
@override final  String employeeCode;
@override final  String fullName;
@override final  String email;
@override final  String phoneNumber;
@override final  String department;
@override final  UserRole role;
@override final  int age;
@override@JsonKey() final  String avatarUrl;
@override final  DateTime createdAt;
@override final  DateTime lastLoginAt;
 final  List<LoginActivity> _recentLogins;
@override@JsonKey() List<LoginActivity> get recentLogins {
  if (_recentLogins is EqualUnmodifiableListView) return _recentLogins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentLogins);
}


/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.department, department) || other.department == department)&&(identical(other.role, role) || other.role == role)&&(identical(other.age, age) || other.age == age)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt)&&const DeepCollectionEquality().equals(other._recentLogins, _recentLogins));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,employeeCode,fullName,email,phoneNumber,department,role,age,avatarUrl,createdAt,lastLoginAt,const DeepCollectionEquality().hash(_recentLogins));

@override
String toString() {
  return 'UserProfile(uid: $uid, employeeCode: $employeeCode, fullName: $fullName, email: $email, phoneNumber: $phoneNumber, department: $department, role: $role, age: $age, avatarUrl: $avatarUrl, createdAt: $createdAt, lastLoginAt: $lastLoginAt, recentLogins: $recentLogins)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String employeeCode, String fullName, String email, String phoneNumber, String department, UserRole role, int age, String avatarUrl, DateTime createdAt, DateTime lastLoginAt, List<LoginActivity> recentLogins
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? employeeCode = null,Object? fullName = null,Object? email = null,Object? phoneNumber = null,Object? department = null,Object? role = null,Object? age = null,Object? avatarUrl = null,Object? createdAt = null,Object? lastLoginAt = null,Object? recentLogins = null,}) {
  return _then(_UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,employeeCode: null == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,department: null == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastLoginAt: null == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime,recentLogins: null == recentLogins ? _self._recentLogins : recentLogins // ignore: cast_nullable_to_non_nullable
as List<LoginActivity>,
  ));
}


}

// dart format on
