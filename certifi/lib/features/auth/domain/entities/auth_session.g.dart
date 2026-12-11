// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthSession _$AuthSessionFromJson(Map<String, dynamic> json) => _AuthSession(
  uid: json['uid'] as String,
  employeeCode: json['employeeCode'] as String,
  email: json['email'] as String,
  displayName: json['displayName'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  status: $enumDecode(_$UserAccountStatusEnumMap, json['status']),
  avatarUrl: json['avatarUrl'] as String? ?? '',
  signedInAt: DateTime.parse(json['signedInAt'] as String),
);

Map<String, dynamic> _$AuthSessionToJson(_AuthSession instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'employeeCode': instance.employeeCode,
      'email': instance.email,
      'displayName': instance.displayName,
      'role': _$UserRoleEnumMap[instance.role]!,
      'status': _$UserAccountStatusEnumMap[instance.status]!,
      'avatarUrl': instance.avatarUrl,
      'signedInAt': instance.signedInAt.toIso8601String(),
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.manager: 'manager',
  UserRole.employee: 'employee',
};

const _$UserAccountStatusEnumMap = {
  UserAccountStatus.normal: 'normal',
  UserAccountStatus.locked: 'locked',
};
