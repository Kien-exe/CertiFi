// lib/features/profile/presentation/screens/profile_screen.dart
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
import '../../domain/entities/user_profile.dart';
import '../providers/profile_providers.dart';
import '../widgets/avatar_picker_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  final VoidCallback onSignOut;

  const ProfileScreen({super.key, required this.onSignOut});

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  String _roleLabel(UserRole role) => switch (role) {
        UserRole.admin => 'Quản trị viên (Admin)',
        UserRole.manager => 'Quản lý (Manager)',
        UserRole.employee => 'Nhân viên (Employee)',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(myProfileStreamProvider);
    final selectedSessions = ref.watch(selectedLoginSessionIdsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: DoDStateBuilder<UserProfile?>(
        asyncValue: profileAsync,
        isEmpty: (profile) => profile == null,
        loadingSkeleton: const _ProfileSkeletonView(),
        emptyIcon: Icons.person_off_outlined,
        emptyTitle: 'Chưa có thông tin hồ sơ cá nhân',
        emptySubtitle:
            'Tài khoản của bạn chưa được đồng bộ thông tin hồ sơ nhân sự trên hệ thống.',
        emptyCtaLabel: 'Tải lại hồ sơ',
        onEmptyCtaPressed: () {
          ref.invalidate(myProfileStreamProvider);
        },
        onRetry: () {
          ref.invalidate(myProfileStreamProvider);
        },
        dataBuilder: (profile) {
          final data = profile!;
          // SingleChildScrollView: trên mobile các khối phía trên (avatar +
          // card thông tin) chiếm nhiều chiều cao, Expanded cho bảng chỉ còn
          // ~3px gây vertical overflow. Bảng dùng chiều cao cố định + tự
          // cuộn ngang trong AppDataTable.
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Mobile-first Header: tự động xuống dòng khi màn hình hẹp (< 600px)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hồ sơ cá nhân', style: AppTypography.headingLarge),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Thông tin tài khoản định danh và lịch sử phiên đăng nhập',
                        style: AppTypography.small,
                      ),
                    ],
                  ),
                  AppButton(
                    label: 'Đăng xuất',
                    icon: Icons.logout_outlined,
                    variant: AppButtonVariant.destructive,
                    onPressed: () async {
                      final ok = await ConfirmDialog.show(
                        context,
                        title: 'Đăng xuất khỏi hệ thống',
                        message: 'Bạn có chắc muốn đăng xuất khỏi thiết bị này?',
                        confirmLabel: 'Đăng xuất',
                        isDestructive: true,
                      );
                      if (ok) onSignOut();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Khối thông tin định danh tài khoản
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Khối Avatar — mở cho cả 3 role (Admin/Manager/Employee)
                    ProfileAvatarHeader(
                      avatarUrl: data.avatarUrl,
                      fullName: data.fullName,
                      employeeCode: data.employeeCode,
                      roleLabel: _roleLabel(data.role),
                      onChangeAvatar: () => AvatarPickerSheet.show(
                        context,
                        currentAvatarUrl: data.avatarUrl,
                        displayName: data.fullName,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xl,
                      runSpacing: AppSpacing.md,
                      children: [
                        _ProfileField(
                          label: 'MÃ NHÂN VIÊN',
                          value: data.employeeCode,
                          isNumeric: true, // JetBrains Mono + tabular-nums
                        ),
                        _ProfileField(
                          label: 'HỌ VÀ TÊN',
                          value: data.fullName,
                        ),
                        _ProfileField(label: 'EMAIL', value: data.email),
                        _ProfileField(
                          label: 'SỐ ĐIỆN THOẠI',
                          value: data.phoneNumber,
                          isNumeric: true, // JetBrains Mono + tabular-nums
                        ),
                        _ProfileField(
                          label: 'PHÒNG BAN',
                          value: data.department,
                        ),
                        _ProfileField(
                          label: 'VAI TRÒ',
                          value: _roleLabel(data.role),
                        ),
                        _ProfileField(
                          label: 'ĐĂNG NHẬP GẦN NHẤT',
                          value: _formatDateTime(data.lastLoginAt),
                          isNumeric: true, // JetBrains Mono + tabular-nums
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Lịch sử phiên đăng nhập dùng AppDataTable chuẩn (Sticky Header, Truncation, Bulk Actions)
              Text('Lịch sử phiên đăng nhập', style: AppTypography.subHeading),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 420,
                child: AppDataTable<LoginActivity>(
                  items: data.recentLogins,
                  idGetter: (s) => s.id,
                  selectedIds: selectedSessions,
                  onSelectionChanged: (updated) {
                    ref.read(selectedLoginSessionIdsProvider.notifier).state =
                        updated;
                  },
                  columns: [
                    AppTableColumn<LoginActivity>(
                      title: 'THIẾT BỊ',
                      width: 210,
                      valueGetter: (s) => s.deviceName,
                    ),
                    AppTableColumn<LoginActivity>(
                      title: 'ĐỊA CHỈ IP',
                      width: 145,
                      isNumeric: true, // JetBrains Mono + tabular-nums
                      valueGetter: (s) => s.ipAddress,
                    ),
                    AppTableColumn<LoginActivity>(
                      title: 'VỊ TRÍ',
                      width: 190,
                      valueGetter: (s) => s.location,
                    ),
                    AppTableColumn<LoginActivity>(
                      title: 'THỜI GIAN',
                      width: 165,
                      isNumeric: true, // JetBrains Mono + tabular-nums
                      valueGetter: (s) => _formatDateTime(s.signedInAt),
                    ),
                  ],
                  bulkActionsBuilder: (ids) => [
                    AppButton(
                      label: 'Thu hồi phiên (${ids.length})',
                      icon: Icons.phonelink_erase_outlined,
                      variant: AppButtonVariant.destructive,
                      onPressed: () async {
                        final ok = await ConfirmDialog.show(
                          context,
                          title: 'Thu hồi phiên đăng nhập',
                          message:
                              'Đăng xuất từ xa khỏi ${ids.length} thiết bị đã chọn?',
                          confirmLabel: 'Thu hồi',
                          isDestructive: true,
                        );
                        if (!ok) return;
                        try {
                          await ref
                              .read(profileActionControllerProvider.notifier)
                              .revokeLoginSessions(ids);
                          if (context.mounted) {
                            AppToast.show(
                              context,
                              message:
                                  'Đã thu hồi ${ids.length} phiên đăng nhập.',
                              type: ToastType.success,
                            );
                          }
                        } on AppFailure catch (f) {
                          if (context.mounted) {
                            AppToast.show(
                              context,
                              message: f.userMessage,
                              type: ToastType.error,
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final bool isNumeric;

  const _ProfileField({
    required this.label,
    required this.value,
    this.isNumeric = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.smallMedium),
          const SizedBox(height: AppSpacing.xxs),
          Tooltip(
            message: value,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: isNumeric ? AppTypography.monoBody : AppTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Khối Avatar hồ sơ: ảnh mạng + skeleton khi tải + badge camera, mở cho cả 3 role
class ProfileAvatarHeader extends StatelessWidget {
  final String avatarUrl;
  final String fullName;
  final String employeeCode;
  final String roleLabel;
  final VoidCallback onChangeAvatar;

  const ProfileAvatarHeader({
    super.key,
    required this.avatarUrl,
    required this.fullName,
    required this.employeeCode,
    required this.roleLabel,
    required this.onChangeAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final avatarProvider = avatarImageProvider(avatarUrl);
    return Row(
      children: [
        InkWell(
          onTap: onChangeAvatar,
          borderRadius: BorderRadius.circular(40),
          child: Tooltip(
            message: 'Đổi ảnh đại diện',
            child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipOval(
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: avatarProvider != null
                      ? Image(
                          image: avatarProvider,
                          fit: BoxFit.cover,
                          // Skeleton Loading khi chờ tải ảnh mạng (Cấm Spinner)
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const AppSkeletonBox(
                              width: 68,
                              height: 68,
                              borderRadius: 34,
                            );
                          },
                          errorBuilder: (_, __, ___) =>
                              _InitialAvatar(fullName: fullName),
                        )
                      : _InitialAvatar(fullName: fullName),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 14,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subHeading,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                employeeCode,
                style: AppTypography.monoSmall, // JetBrains Mono tabular-nums
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(roleLabel, style: AppTypography.small),
            ],
          ),
        ),
      ],
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String fullName;
  const _InitialAvatar({required this.fullName});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
        style: AppTypography.headingLarge.copyWith(color: AppColors.primary),
      ),
    );
  }
}

/// Skeleton Loading riêng cho màn hình Profile (Cấm dùng Spinner)
class _ProfileSkeletonView extends StatelessWidget {
  const _ProfileSkeletonView();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSkeletonBox(width: 180, height: 24),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            border: Border.all(color: AppColors.border),
          ),
          child: const Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              AppSkeletonBox(width: 180, height: 36),
              AppSkeletonBox(width: 200, height: 36),
              AppSkeletonBox(width: 200, height: 36),
              AppSkeletonBox(width: 160, height: 36),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Expanded(
          child: AppDataTableSkeleton(rowCount: 5, columnCount: 4),
        ),
      ],
    );
  }
}
