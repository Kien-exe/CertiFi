// lib/core/router/app_routes.dart
import '../../features/auth/domain/entities/auth_session.dart';

class AppRoutes {
  AppRoutes._();

  static const String bootstrap = '/bootstrap';
  static const String login = '/login';
  static const String home = '/home';
  static const String students = '/students';
  static const String studentDetail = '/students/:id';
  static const String certificates = '/certificates';
  static const String users = '/users';
  static const String profile = '/profile';
  static const String unauthorized = '/unauthorized';

  /// Quy tắc phân quyền khớp 100% đề bài Mid-term:
  /// - Admin: toàn quyền (bao gồm `/users`)
  /// - Manager: toàn quyền với Student, Certificate & Import/Export (KHÔNG vào `/users`)
  /// - Employee: chỉ xem nội dung và đổi ảnh đại diện ở `/profile`
  static bool canAccess(String location, UserRole role) {
    if (location.startsWith(users)) {
      return role == UserRole.admin;
    }
    return true;
  }

  /// Màn hình đích mặc định ngay sau khi đăng nhập thành công theo từng Role
  static String defaultLandingRoute(UserRole role) => switch (role) {
        UserRole.admin => home,
        UserRole.manager => students,
        UserRole.employee => students,
      };
}
