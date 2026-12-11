// lib/features/auth/domain/entities/auth_session.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_session.freezed.dart';
part 'auth_session.g.dart';

enum UserRole { admin, manager, employee }

enum UserAccountStatus { normal, locked }

@freezed
abstract class AuthSession with _$AuthSession {
  const AuthSession._();

  const factory AuthSession({
    required String uid,
    required String employeeCode,
    required String email,
    required String displayName,
    required UserRole role,
    required UserAccountStatus status,
    @Default('') String avatarUrl,
    required DateTime signedInAt,
  }) = _AuthSession;

  bool get isAdmin => role == UserRole.admin;
  bool get canManageStudents =>
      role == UserRole.admin || role == UserRole.manager;
  bool get isLocked => status == UserAccountStatus.locked;

  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);
}
