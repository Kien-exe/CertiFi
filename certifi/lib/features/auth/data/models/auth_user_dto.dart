// lib/features/auth/data/models/auth_user_dto.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/auth_session.dart';

part 'auth_user_dto.freezed.dart';
part 'auth_user_dto.g.dart';

@freezed
abstract class AuthUserDto with _$AuthUserDto {
  const AuthUserDto._();

  const factory AuthUserDto({
    required String uid,
    @Default('N/A') String employeeCode,
    required String fullName,
    required String email,
    @Default('employee') String role,
    @Default('normal') String status,
    @Default('') String avatarUrl,
    String? lastLoginAt,
  }) = _AuthUserDto;

  factory AuthUserDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawLastLogin = data['lastLoginAt'];
    final isoLastLogin = rawLastLogin is Timestamp
        ? rawLastLogin.toDate().toIso8601String()
        : rawLastLogin?.toString();

    return AuthUserDto.fromJson({
      ...data,
      'uid': doc.id,
      'lastLoginAt': isoLastLogin,
    });
  }

  factory AuthUserDto.fromJson(Map<String, dynamic> json) =>
      _$AuthUserDtoFromJson(json);

  AuthSession toDomain() {
    final parsedRole = switch (role.toLowerCase()) {
      'admin' => UserRole.admin,
      'manager' => UserRole.manager,
      _ => UserRole.employee,
    };

    final parsedStatus = status.toLowerCase() == 'locked'
        ? UserAccountStatus.locked
        : UserAccountStatus.normal;

    return AuthSession(
      uid: uid,
      employeeCode: employeeCode,
      email: email,
      displayName: fullName,
      role: parsedRole,
      status: parsedStatus,
      avatarUrl: avatarUrl,
      signedInAt: DateTime.tryParse(lastLoginAt ?? '') ?? DateTime.now(),
    );
  }
}
