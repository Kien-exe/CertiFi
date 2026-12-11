// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginActivity _$LoginActivityFromJson(Map<String, dynamic> json) =>
    _LoginActivity(
      id: json['id'] as String,
      deviceName: json['deviceName'] as String,
      ipAddress: json['ipAddress'] as String,
      location: json['location'] as String,
      signedInAt: DateTime.parse(json['signedInAt'] as String),
    );

Map<String, dynamic> _$LoginActivityToJson(_LoginActivity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deviceName': instance.deviceName,
      'ipAddress': instance.ipAddress,
      'location': instance.location,
      'signedInAt': instance.signedInAt.toIso8601String(),
    };

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  employeeCode: json['employeeCode'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  phoneNumber: json['phoneNumber'] as String,
  department: json['department'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  age: (json['age'] as num).toInt(),
  avatarUrl: json['avatarUrl'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastLoginAt: DateTime.parse(json['lastLoginAt'] as String),
  recentLogins:
      (json['recentLogins'] as List<dynamic>?)
          ?.map((e) => LoginActivity.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'employeeCode': instance.employeeCode,
      'fullName': instance.fullName,
      'email': instance.email,
      'phoneNumber': instance.phoneNumber,
      'department': instance.department,
      'role': _$UserRoleEnumMap[instance.role]!,
      'age': instance.age,
      'avatarUrl': instance.avatarUrl,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastLoginAt': instance.lastLoginAt.toIso8601String(),
      'recentLogins': instance.recentLogins,
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.manager: 'manager',
  UserRole.employee: 'employee',
};
