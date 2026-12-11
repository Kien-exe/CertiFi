// lib/features/profile/domain/repositories/profile_repository.dart
import 'dart:typed_data';
import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Stream<UserProfile?> watchMyProfile();

  /// Cho phép TẤT CẢ 3 role (Admin, Manager, Employee) tự cập nhật avatar của chính mình.
  Future<String> updateMyAvatar({
    required Uint8List imageBytes,
    required String mimeType,
    void Function(double progress)? onProgress,
  });

  Future<void> revokeLoginSessions(Set<String> sessionIds);
}
