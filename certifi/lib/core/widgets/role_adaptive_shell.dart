// lib/core/widgets/role_adaptive_shell.dart
import 'package:flutter/material.dart';
import '../../features/auth/domain/entities/auth_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'confirm_dialog.dart';

class AppNavItem {
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Set<UserRole> allowedRoles;

  const AppNavItem({
    required this.route,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.allowedRoles,
  });
}

/// App Shell chuẩn Standard Layout:
/// - Desktop/Tablet (>= 600px): NavigationRail
/// - Mobile (< 600px): Bottom NavigationBar + Drawer hiển thị linh hoạt theo UserRole
class RoleAdaptiveShell extends StatelessWidget {
  final AuthSession session;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSignOut;
  final Widget child;

  const RoleAdaptiveShell({
    super.key,
    required this.session,
    required this.currentRoute,
    required this.onNavigate,
    required this.onSignOut,
    required this.child,
  });

  static const List<AppNavItem> _allDestinations = [
    AppNavItem(
      route: '/home',
      label: 'Tổng quan',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      allowedRoles: {UserRole.admin, UserRole.manager, UserRole.employee},
    ),
    AppNavItem(
      route: '/students',
      label: 'Sinh viên',
      icon: Icons.school_outlined,
      selectedIcon: Icons.school,
      allowedRoles: {UserRole.admin, UserRole.manager, UserRole.employee},
    ),
    AppNavItem(
      route: '/certificates',
      label: 'Chứng chỉ',
      icon: Icons.workspace_premium_outlined,
      selectedIcon: Icons.workspace_premium,
      allowedRoles: {UserRole.admin, UserRole.manager, UserRole.employee},
    ),
    AppNavItem(
      route: '/users',
      label: 'Người dùng',
      icon: Icons.badge_outlined,
      selectedIcon: Icons.badge,
      // Chỉ Admin mới thấy mục quản lý User (khớp AppRoutes.canAccess)
      allowedRoles: {UserRole.admin},
    ),
    AppNavItem(
      route: '/profile',
      label: 'Hồ sơ',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      allowedRoles: {UserRole.admin, UserRole.manager, UserRole.employee},
    ),
  ];

  List<AppNavItem> get _visibleItems => _allDestinations
      .where((item) => item.allowedRoles.contains(session.role))
      .toList();

  String get _roleBadgeLabel => switch (session.role) {
        UserRole.admin => 'Quản trị viên (Admin)',
        UserRole.manager => 'Quản lý (Manager)',
        UserRole.employee => 'Nhân viên (Employee)',
      };

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Đăng xuất khỏi hệ thống',
      message: 'Bạn có chắc chắn muốn kết thúc phiên làm việc hiện tại không?',
      confirmLabel: 'Đăng xuất',
      isDestructive: true,
    );
    if (confirmed) onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;
    // Phòng ngừa RangeError khi đổi role mà route hiện tại không còn hợp lệ
    final rawIndex = items.indexWhere((e) => e.route == currentRoute);
    final safeIndex = rawIndex >= 0 ? rawIndex : 0;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < AppSpacing.tabletBreakpoint;
    final isExtendedDesktop = screenWidth >= AppSpacing.desktopBreakpoint;

    if (isMobile) {
      // Bottom Navigation tối đa 4 tab gọn gàng trên Mobile; mục phụ + đăng xuất đặt trong Drawer
      final bottomItems = items.take(4).toList();
      final bottomIndex = bottomItems.indexWhere((e) => e.route == currentRoute);

      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(items[safeIndex].label, style: AppTypography.subHeading),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1),
          ),
        ),
        drawer: _buildMobileDrawer(context, items),
        body: SafeArea(child: child),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: NavigationBar(
            selectedIndex: bottomIndex >= 0 ? bottomIndex : 0,
            onDestinationSelected: (idx) => onNavigate(bottomItems[idx].route),
            destinations: bottomItems
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: isExtendedDesktop,
              selectedIndex: safeIndex,
              onDestinationSelected: (idx) => onNavigate(items[idx].route),
              leading: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppSpacing.xs),
                          ),
                          child: const Icon(
                            Icons.school,
                            color: AppColors.onPrimary,
                            size: 18,
                          ),
                        ),
                        if (isExtendedDesktop) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text('CertiFi', style: AppTypography.subHeading),
                        ],
                      ],
                    ),
                    if (isExtendedDesktop) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(_roleBadgeLabel, style: AppTypography.small),
                    ],
                  ],
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: IconButton(
                      tooltip: 'Đăng xuất',
                      onPressed: () => _confirmSignOut(context),
                      icon: const Icon(
                        Icons.logout_outlined,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),
              ),
              destinations: items
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileDrawer(BuildContext context, List<AppNavItem> items) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.displayName, style: AppTypography.subHeading),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    session.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.small,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.xxs),
                    ),
                    child: Text(
                      _roleBadgeLabel,
                      style: AppTypography.smallMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                children: items.map((item) {
                  final selected = item.route == currentRoute;
                  return ListTile(
                    selected: selected,
                    selectedTileColor: AppColors.rowSelected,
                    leading: Icon(
                      selected ? item.selectedIcon : item.icon,
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: selected ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onNavigate(item.route);
                    },
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_outlined, color: AppColors.error),
              title: Text(
                'Đăng xuất',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
              ),
              onTap: () {
                Navigator.of(context).pop();
                _confirmSignOut(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
