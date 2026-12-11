// lib/features/profile/presentation/providers/profile_providers.dart
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/user_profile.dart';

final selectedLoginSessionIdsProvider =
    StateProvider<Set<String>>((ref) => {});

/// Stream realtime hồ sơ cá nhân: ngay khi cập nhật avatarUrl, UI tự đồng bộ
final myProfileStreamProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(profileRepositoryProvider).watchMyProfile();
});

final avatarUploadControllerProvider =
    AsyncNotifierProvider<AvatarUploadController, void>(
  AvatarUploadController.new,
);

class AvatarUploadController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String mimeType,
    void Function(double progress)? onProgress,
  }) async {
    state = const AsyncLoading();
    String? uploadedUrl;
    state = await AsyncValue.guard(() async {
      uploadedUrl = await ref.read(profileRepositoryProvider).updateMyAvatar(
            imageBytes: bytes,
            mimeType: mimeType,
            onProgress: onProgress,
          );
    });
    if (state.hasError) throw state.error!;
    return uploadedUrl!;
  }
}

/// Controller cho các hành động hồ sơ khác (thu hồi phiên đăng nhập)
final profileActionControllerProvider =
    AsyncNotifierProvider<ProfileActionController, void>(
  ProfileActionController.new,
);

class ProfileActionController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<void> revokeLoginSessions(Set<String> sessionIds) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(profileRepositoryProvider)
          .revokeLoginSessions(sessionIds),
    );
    if (state.hasError) throw state.error!;
    ref.read(selectedLoginSessionIdsProvider.notifier).state = {};
  }
}
