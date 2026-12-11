// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  id: json['id'] as String,
  employeeCode: json['employeeCode'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  age: (json['age'] as num).toInt(),
  phoneNumber: json['phoneNumber'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  status: $enumDecode(_$UserAccountStatusEnumMap, json['status']),
  avatarUrl: json['avatarUrl'] as String? ?? '',
  isDeleted: json['isDeleted'] as bool? ?? false,
  lastLoginAt: DateTime.parse(json['lastLoginAt'] as String),
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'id': instance.id,
  'employeeCode': instance.employeeCode,
  'fullName': instance.fullName,
  'email': instance.email,
  'age': instance.age,
  'phoneNumber': instance.phoneNumber,
  'role': _$UserRoleEnumMap[instance.role]!,
  'status': _$UserAccountStatusEnumMap[instance.status]!,
  'avatarUrl': instance.avatarUrl,
  'isDeleted': instance.isDeleted,
  'lastLoginAt': instance.lastLoginAt.toIso8601String(),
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
