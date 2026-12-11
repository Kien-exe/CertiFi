// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/entities/auth_session.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/auth_bootstrap_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/unauthorized_screen.dart';
import '../../features/certificates/presentation/screens/certificate_list_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/students/presentation/screens/student_detail_screen.dart';
import '../../features/students/presentation/screens/student_list_screen.dart';
import '../../features/users/presentation/screens/user_list_screen.dart';
import '../constants/app_durations.dart';
import '../widgets/role_adaptive_shell.dart';
import 'app_routes.dart';

/// Cầu nối thông báo cho GoRouter chạy lại `redirect` mỗi khi phiên Auth thay đổi
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<AuthSession?>>(
      authSessionStreamProvider,
      (_, __) => notifyListeners(),
    );
  }
}

CustomTransitionPage<void> _buildFastPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: AppDurations.medium, // 200ms (đạt chuẩn 150ms–250ms)
    reverseTransitionDuration: AppDurations.fast, // 150ms
    child: child,
    transitionsBuilder: (_, animation, __, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeOutCubic).animate(animation),
        child: child,
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.bootstrap,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authSessionStreamProvider);
      final location = state.matchedLocation;

      // 1. Đang tải phiên hoặc lỗi mạng khi khởi động -> giữ ở BootstrapScreen (Skeleton / Error DoD)
      if (authAsync.isLoading || authAsync.hasError) {
        return location == AppRoutes.bootstrap ? null : AppRoutes.bootstrap;
      }

      final session = authAsync.valueOrNull;

      // 2. Chưa đăng nhập -> ép về /login
      if (session == null) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      // 3. Đã đăng nhập nhưng đang ở /login hoặc /bootstrap -> điều hướng chuẩn theo Role
      if (location == AppRoutes.login || location == AppRoutes.bootstrap) {
        return AppRoutes.defaultLandingRoute(session.role);
      }

      // 4. Chặn vượt quyền (VD: Manager hoặc Employee cố truy cập /users)
      if (!AppRoutes.canAccess(location, session.role)) {
        return AppRoutes.unauthorized;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.bootstrap,
        pageBuilder: (context, state) => _buildFastPage(
          state: state,
          child: const AuthBootstrapScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _buildFastPage(
          state: state,
          child: LoginScreen(
            onLoginSuccess: () {
              // GoRouter tự động redirect theo authSessionStreamProvider
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.unauthorized,
        pageBuilder: (context, state) => _buildFastPage(
          state: state,
          child: const UnauthorizedScreen(),
        ),
      ),
      // Trang chi tiết sinh viên mở toàn màn hình (không qua App Shell)
      GoRoute(
        path: '/students/:id',
        pageBuilder: (context, state) => _buildFastPage(
          state: state,
          child: StudentDetailScreen(
            studentId: state.pathParameters['id']!,
          ),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final session = ref.watch(authSessionStreamProvider).valueOrNull;
          if (session == null) {
            return const AuthBootstrapScreen();
          }
          return RoleAdaptiveShell(
            session: session,
            currentRoute: state.matchedLocation,
            onNavigate: (route) => context.go(route),
            onSignOut: () =>
                ref.read(authControllerProvider.notifier).signOut(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => _buildFastPage(
              state: state,
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.students,
            pageBuilder: (context, state) => _buildFastPage(
              state: state,
              child: const StudentListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.certificates,
            pageBuilder: (context, state) => _buildFastPage(
              state: state,
              child: CertificateListScreen(
                initialStudentCode: state.uri.queryParameters['studentCode'],
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.users,
            pageBuilder: (context, state) => _buildFastPage(
              state: state,
              child: const UserListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => _buildFastPage(
              state: state,
              child: ProfileScreen(
                onSignOut: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ),
          ),
        ],
      ),
    ],
  );
});
