// lib/features/users/presentation/screens/user_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/avatar_image.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/app_user.dart';
import '../providers/user_providers.dart';
import '../widgets/user_form_dialog.dart';
import 'user_login_history_screen.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Future<void> _openForm({AppUser? editingUser}) async {
    await UserFormDialog.show(context, initialUser: editingUser);
  }

  Future<void> _openHistory(AppUser user) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserLoginHistoryScreen(user: user),
      ),
    );
  }

  Future<void> _handleBulkStatus(
    Set<String> ids,
    UserAccountStatus targetStatus,
  ) async {
    final isLock = targetStatus == UserAccountStatus.locked;
    final ok = await ConfirmDialog.show(
      context,
      title: isLock ? 'Khóa tài khoản đã chọn' : 'Mở khóa tài khoản đã chọn',
      message: isLock
          ? 'Khóa ${ids.length} tài khoản? Các tài khoản bị khóa sẽ bị đăng xuất ngay lập tức.'
          : 'Khôi phục trạng thái Normal cho ${ids.length} tài khoản đã chọn?',
      confirmLabel: isLock ? 'Khóa ngay' : 'Mở khóa',
      isDestructive: isLock,
    );
    if (!ok) return;

    try {
      final res = await ref
          .read(userActionControllerProvider.notifier)
          .updateStatusBulk(ids, targetStatus);
      if (!mounted) return;

      final msg = res.isFullSuccess
          ? 'Đã cập nhật trạng thái cho ${res.succeededIds.length} tài khoản.'
          : 'Thành công ${res.succeededIds.length}/${res.totalRequested} (${res.failedReasons.values.first}).';
      AppToast.show(
        context,
        message: msg,
        type: res.isFullSuccess ? ToastType.success : ToastType.error,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  Future<void> _handleBulkDelete(Set<String> ids) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Xóa tài khoản người dùng',
      message:
          'Xác nhận xóa ${ids.length} tài khoản? Các tài khoản này sẽ bị khóa vĩnh viễn và ẩn khỏi hệ thống.',
      confirmLabel: 'Xóa tài khoản',
      isDestructive: true,
    );
    if (!ok) return;

    try {
      final res =
          await ref.read(userActionControllerProvider.notifier).deleteBulk(ids);
      if (!mounted) return;

      final msg = res.isFullSuccess
          ? 'Đã xóa ${res.succeededIds.length} tài khoản thành công.'
          : 'Đã xóa ${res.succeededIds.length}/${res.totalRequested} (${res.failedReasons.values.first}).';
      AppToast.show(
        context,
        message: msg,
        type: res.isFullSuccess ? ToastType.success : ToastType.error,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  Widget _buildRoleBadge(UserRole role) {
    final (label, fg, bg) = switch (role) {
      UserRole.admin => ('Admin', AppColors.primary, AppColors.primaryContainer),
      UserRole.manager => ('Manager', AppColors.warning, AppColors.warningBg),
      UserRole.employee => (
          'Employee',
          AppColors.textSecondary,
          AppColors.surfaceVariant,
        ),
    };
    return _Badge(label: label, fg: fg, bg: bg);
  }

  Widget _buildStatusBadge(UserAccountStatus status) {
    final isNormal = status == UserAccountStatus.normal;
    return _Badge(
      label: isNormal ? 'Normal' : 'Locked',
      fg: isNormal ? AppColors.success : AppColors.error,
      bg: isNormal ? AppColors.successBg : AppColors.errorBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(userListStreamProvider);
    final selectedIds = ref.watch(selectedUserIdsProvider);
    // Phòng thủ nhiều lớp: route /users đã giới hạn Admin, UI vẫn ẩn action
    // nếu session không phải admin (VD session đổi realtime).
    final isAdmin =
        ref.watch(authSessionStreamProvider).valueOrNull?.isAdmin ?? false;

    final columns = <AppTableColumn<AppUser>>[
      AppTableColumn<AppUser>(
        title: 'MÃ NV',
        width: 110,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (u) => u.employeeCode,
      ),
      AppTableColumn<AppUser>(
        title: 'HỌ VÀ TÊN',
        width: 195,
        valueGetter: (u) => u.fullName,
        customCellBuilder: (u) {
          final avatar = avatarImageProvider(u.avatarUrl);
          return Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: AppColors.primaryContainer,
                backgroundImage: avatar,
                child: avatar == null
                    ? Text(
                        u.fullName.isNotEmpty ? u.fullName[0].toUpperCase() : '?',
                        style: AppTypography.smallMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                u.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium,
              ),
            ),
          ],
          );
        },
      ),
      AppTableColumn<AppUser>(
        title: 'TUỔI',
        width: 75,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (u) => u.age.toString(),
      ),
      AppTableColumn<AppUser>(
        title: 'SỐ ĐIỆN THOẠI',
        width: 135,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (u) => u.phoneNumber,
      ),
      AppTableColumn<AppUser>(
        title: 'VAI TRÒ',
        width: 110,
        valueGetter: (u) => u.role.name,
        customCellBuilder: (u) => _buildRoleBadge(u.role),
      ),
      AppTableColumn<AppUser>(
        title: 'TRẠNG THÁI',
        width: 105,
        valueGetter: (u) => u.status.name,
        customCellBuilder: (u) => _buildStatusBadge(u.status),
      ),
      AppTableColumn<AppUser>(
        title: 'ĐĂNG NHẬP CUỐI',
        width: 155,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (u) => _formatDateTime(u.lastLoginAt),
      ),
      AppTableColumn<AppUser>(
        title: 'THAO TÁC',
        width: 150,
        valueGetter: (_) => 'Lịch sử / Sửa / Xóa',
        customCellBuilder: (u) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionIcon(
              tooltip: 'Lịch sử đăng nhập',
              icon: Icons.history,
              color: AppColors.primary,
              onTap: () => _openHistory(u),
            ),
            if (isAdmin) ...[
              _ActionIcon(
                tooltip: 'Chỉnh sửa',
                icon: Icons.edit_outlined,
                color: AppColors.textSecondary,
                onTap: () => _openForm(editingUser: u),
              ),
              _ActionIcon(
                tooltip: 'Xóa tài khoản',
                icon: Icons.delete_outline,
                color: AppColors.error,
                onTap: () => _handleBulkDelete({u.id}),
              ),
            ],
          ],
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mobile-first Wrap header: không bao giờ overflow trên màn hình điện thoại dọc
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quản lý Người dùng', style: AppTypography.headingLarge),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Đồng bộ realtime từ Firestore • Phân quyền & lịch sử truy cập',
                    style: AppTypography.small,
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) =>
                          ref.read(userSearchQueryProvider.notifier).state = v,
                      style: AppTypography.body,
                      decoration: const InputDecoration(
                        hintText: 'Tìm tên, email, SĐT...',
                        prefixIcon: Icon(Icons.search, size: 18),
                      ),
                    ),
                  ),
                  if (isAdmin)
                    AppButton(
                      label: 'Thêm người dùng',
                      icon: Icons.person_add_outlined,
                      onPressed: () => _openForm(),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Đủ 4 trạng thái DoD: Loading Skeleton, Empty, Error + Retry, Happy Path
          Expanded(
            child: DoDStateBuilder<List<AppUser>>(
              asyncValue: usersAsync,
              isEmpty: (list) => list.isEmpty,
              loadingSkeleton: const AppDataTableSkeleton(
                rowCount: 8,
                columnCount: 7,
              ),
              emptyIcon: Icons.group_off_outlined,
              emptyTitle: 'Chưa có tài khoản người dùng nào',
              emptySubtitle:
                  'Không tìm thấy người dùng khớp bộ lọc. Hãy tạo tài khoản Manager hoặc Employee mới.',
              emptyCtaLabel: 'Tạo tài khoản mới',
              onEmptyCtaPressed: () {
                _searchCtrl.clear();
                ref.read(userSearchQueryProvider.notifier).state = '';
                if (isAdmin) _openForm();
              },
              onRetry: () => ref.invalidate(userListStreamProvider),
              dataBuilder: (users) => AppDataTable<AppUser>(
                items: users,
                idGetter: (u) => u.id,
                columns: columns,
                selectedIds: selectedIds,
                selectionEnabled: isAdmin,
                onSelectionChanged: (updated) {
                  ref.read(selectedUserIdsProvider.notifier).state = updated;
                },
                bulkActionsBuilder: isAdmin
                    ? (ids) => [
                          AppButton(
                            label: 'Khóa (${ids.length})',
                            icon: Icons.lock_outline,
                            variant: AppButtonVariant.outlined,
                            onPressed: () =>
                                _handleBulkStatus(ids, UserAccountStatus.locked),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppButton(
                            label: 'Mở khóa',
                            icon: Icons.lock_open_outlined,
                            variant: AppButtonVariant.outlined,
                            onPressed: () =>
                                _handleBulkStatus(ids, UserAccountStatus.normal),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppButton(
                            label: 'Xóa',
                            icon: Icons.delete_outline,
                            variant: AppButtonVariant.destructive,
                            onPressed: () => _handleBulkDelete(ids),
                          ),
                        ]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nút icon compact 34px cho cột THAO TÁC — IconButton mặc định ép
/// min 48px nên dễ overflow trong cột hẹp.
class _ActionIcon extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color fg;
  final Color bg;

  const _Badge({required this.label, required this.fg, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.xxs),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.smallMedium.copyWith(color: fg),
      ),
    );
  }
}
