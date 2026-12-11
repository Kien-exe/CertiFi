// lib/features/users/presentation/providers/user_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_login_record.dart';

final userSearchQueryProvider = StateProvider<String>((ref) => '');
final userRoleFilterProvider = StateProvider<UserRole?>((ref) => null);
final userStatusFilterProvider =
    StateProvider<UserAccountStatus?>((ref) => null);
final selectedUserIdsProvider = StateProvider<Set<String>>((ref) => {});

/// Stream realtime danh sách User (chỉ gọi qua UserRepository interface)
final userListStreamProvider = StreamProvider<List<AppUser>>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  final query = ref.watch(userSearchQueryProvider);
  final role = ref.watch(userRoleFilterProvider);
  final status = ref.watch(userStatusFilterProvider);

  return repo.watchUsers(
    searchQuery: query,
    roleFilter: role,
    statusFilter: status,
  );
});

/// Stream realtime lịch sử đăng nhập theo từng userId
final userLoginHistoryProvider =
    StreamProvider.family<List<UserLoginRecord>, String>((ref, userId) {
  return ref.watch(userRepositoryProvider).watchLoginHistory(userId);
});

final userActionControllerProvider =
    AsyncNotifierProvider<UserActionController, void>(UserActionController.new);

class UserActionController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<void> createUser(AppUser user, {required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(userRepositoryProvider)
          .createUser(user, initialPassword: password);
    });
    if (state.hasError) throw state.error!;
  }

  Future<void> updateUser(AppUser user) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(userRepositoryProvider).updateUser(user),
    );
    if (state.hasError) throw state.error!;
  }

  Future<BulkActionResult> updateStatusBulk(
    Set<String> ids,
    UserAccountStatus status,
  ) async {
    final result = await ref
        .read(userRepositoryProvider)
        .updateStatusBulk(userIds: ids, status: status);
    ref.read(selectedUserIdsProvider.notifier).state = {};
    return result;
  }

  Future<BulkActionResult> deleteBulk(Set<String> ids) async {
    final result = await ref.read(userRepositoryProvider).deleteUsersBulk(ids);
    ref.read(selectedUserIdsProvider.notifier).state = {};
    return result;
  }
}
