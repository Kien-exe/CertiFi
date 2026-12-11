// lib/features/users/domain/repositories/user_repository.dart
import '../../../../core/models/bulk_action_result.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../entities/app_user.dart';
import '../entities/user_login_record.dart';

/// Hợp đồng tầng Domain: Tầng Presentation chỉ giao tiếp qua interface này.
abstract class UserRepository {
  Stream<List<AppUser>> watchUsers({
    String? searchQuery,
    UserRole? roleFilter,
    UserAccountStatus? statusFilter,
  });

  Stream<List<UserLoginRecord>> watchLoginHistory(
    String userId, {
    int limit = 50,
  });

  Future<AppUser> createUser(
    AppUser user, {
    required String initialPassword,
  });

  Future<AppUser> updateUser(AppUser user);

  Future<BulkActionResult> updateStatusBulk({
    required Set<String> userIds,
    required UserAccountStatus status,
  });

  Future<BulkActionResult> deleteUsersBulk(Set<String> userIds);
}
