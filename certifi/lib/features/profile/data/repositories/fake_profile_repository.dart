// lib/features/profile/data/repositories/fake_profile_repository.dart
import 'dart:async';
import 'dart:typed_data';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

/// Mock repository phục vụ kiểm thử 4 trạng thái DoD.
/// Khi cần dữ liệu Firebase thật, đổi `profileRepositoryProvider`
/// trong `core/providers/repository_providers.dart` sang `FirebaseProfileRepository`.
class FakeProfileRepository implements ProfileRepository {
  final ContractSimulationMode mode;

  FakeProfileRepository({required this.mode});

  static final List<LoginActivity> _sessions = [
    LoginActivity(
      id: 'sess_01',
      deviceName: 'Chrome trên Windows 11 — Hà Nội',
      ipAddress: '113.185.42.10',
      location: 'Hà Nội, Việt Nam',
      signedInAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    LoginActivity(
      id: 'sess_02',
      deviceName: 'Flutter Web trên macOS — Đà Nẵng',
      ipAddress: '171.244.18.77',
      location: 'Đà Nẵng, Việt Nam',
      signedInAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
    ),
    LoginActivity(
      id: 'sess_03',
      deviceName: 'Android 15 — Samsung Galaxy S24',
      ipAddress: '14.241.9.203',
      location: 'TP. Hồ Chí Minh, Việt Nam',
      signedInAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  UserProfile _buildProfile() => UserProfile(
        uid: 'uid_admin_01',
        employeeCode: 'EMP-0001',
        fullName: 'Quản trị viên hệ thống',
        email: 'admin@certifi.edu.vn',
        phoneNumber: '0901234567',
        department: 'Phòng Công nghệ Thông tin',
        role: UserRole.admin,
        age: 30,
        avatarUrl: '',
        createdAt: DateTime(2025, 8, 15),
        lastLoginAt: _sessions.first.signedInAt,
        recentLogins: List.unmodifiable(_sessions),
      );

  @override
  Stream<UserProfile?> watchMyProfile() {
    // Giả lập độ trễ mạng Firebase để kiểm thử Skeleton Loading
    return Stream<UserProfile?>.fromFuture(
      Future<UserProfile?>.delayed(
        const Duration(milliseconds: 650),
        () {
          if (mode == ContractSimulationMode.networkError) {
            throw const AppFailure.network();
          }
          if (mode == ContractSimulationMode.empty) return null;
          return _buildProfile();
        },
      ),
    );
  }

  @override
  Future<String> updateMyAvatar({
    required Uint8List imageBytes,
    required String mimeType,
    void Function(double progress)? onProgress,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mode == ContractSimulationMode.networkError) {
      throw const AppFailure.network();
    }
    // Avatar mẫu 1x1 px dạng data URL — mô phỏng đúng format Firestore thật
    return 'data:image/png;base64,'
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
  }

  @override
  Future<void> revokeLoginSessions(Set<String> sessionIds) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _sessions.removeWhere((s) => sessionIds.contains(s.id));
  }
}
