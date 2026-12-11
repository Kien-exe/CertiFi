// lib/features/profile/domain/entities/user_profile.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/domain/entities/auth_session.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
abstract class LoginActivity with _$LoginActivity {
  const factory LoginActivity({
    required String id,
    required String deviceName,
    required String ipAddress,
    required String location,
    required DateTime signedInAt,
  }) = _LoginActivity;

  factory LoginActivity.fromJson(Map<String, dynamic> json) =>
      _$LoginActivityFromJson(json);
}

@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String employeeCode,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String department,
    required UserRole role,
    required int age,
    @Default('') String avatarUrl,
    required DateTime createdAt,
    required DateTime lastLoginAt,
    @Default([]) List<LoginActivity> recentLogins,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
