// lib/features/auth/presentation/providers/auth_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../certificates/presentation/providers/certificate_providers.dart';
import '../../../students/presentation/providers/student_providers.dart';
import '../../../users/presentation/providers/user_providers.dart';
import '../../domain/entities/auth_session.dart';

/// Stream realtime trạng thái phiên hiện tại (tự động phản hồi khi đổi role / bị khóa)
final authSessionStreamProvider = StreamProvider<AuthSession?>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});

/// Controller xử lý hành động đăng nhập / đăng xuất / thử lại
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password);
    });
    return !state.hasError;
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signOut(),
    );

    // Dọn selection/filter của phiên cũ: tài khoản đăng nhập tiếp theo
    // (kể cả đổi role Admin -> Employee) không được thấy dữ liệu chọn trước đó.
    ref.invalidate(selectedStudentIdsProvider);
    ref.invalidate(studentFilterProvider);
    ref.invalidate(selectedUserIdsProvider);
    ref.invalidate(selectedCertificateIdsProvider);
  }
}
