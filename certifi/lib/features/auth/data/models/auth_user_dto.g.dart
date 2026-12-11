// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthUserDto _$AuthUserDtoFromJson(Map<String, dynamic> json) => _AuthUserDto(
  uid: json['uid'] as String,
  employeeCode: json['employeeCode'] as String? ?? 'N/A',
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  role: json['role'] as String? ?? 'employee',
  status: json['status'] as String? ?? 'normal',
  avatarUrl: json['avatarUrl'] as String? ?? '',
  lastLoginAt: json['lastLoginAt'] as String?,
);

Map<String, dynamic> _$AuthUserDtoToJson(_AuthUserDto instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'employeeCode': instance.employeeCode,
      'fullName': instance.fullName,
      'email': instance.email,
      'role': instance.role,
      'status': instance.status,
      'avatarUrl': instance.avatarUrl,
      'lastLoginAt': instance.lastLoginAt,
    };
