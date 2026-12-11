// lib/features/users/domain/entities/user_login_record.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_login_record.freezed.dart';
part 'user_login_record.g.dart';

@freezed
abstract class UserLoginRecord with _$UserLoginRecord {
  const factory UserLoginRecord({
    required String id,
    required String deviceName,
    required String platform,
    @Default(false) bool isWeb,
    required DateTime signedInAt,
  }) = _UserLoginRecord;

  factory UserLoginRecord.fromJson(Map<String, dynamic> json) =>
      _$UserLoginRecordFromJson(json);
}
