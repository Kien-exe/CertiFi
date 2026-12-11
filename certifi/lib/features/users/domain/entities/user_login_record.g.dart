// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_login_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserLoginRecord _$UserLoginRecordFromJson(Map<String, dynamic> json) =>
    _UserLoginRecord(
      id: json['id'] as String,
      deviceName: json['deviceName'] as String,
      platform: json['platform'] as String,
      isWeb: json['isWeb'] as bool? ?? false,
      signedInAt: DateTime.parse(json['signedInAt'] as String),
    );

Map<String, dynamic> _$UserLoginRecordToJson(_UserLoginRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deviceName': instance.deviceName,
      'platform': instance.platform,
      'isWeb': instance.isWeb,
      'signedInAt': instance.signedInAt.toIso8601String(),
    };
