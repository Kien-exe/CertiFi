// lib/features/users/domain/entities/app_user.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/domain/entities/auth_session.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

@freezed
abstract class AppUser with _$AppUser {
  const AppUser._();

  const factory AppUser({
    required String id,
    required String employeeCode,
    required String fullName,
    required String email,
    required int age,
    required String phoneNumber,
    required UserRole role,
    required UserAccountStatus status,
    @Default('') String avatarUrl,
    @Default(false) bool isDeleted,
    required DateTime lastLoginAt,
  }) = _AppUser;

  bool get isLocked => status == UserAccountStatus.locked;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);
}
