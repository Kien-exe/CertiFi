// lib/features/users/presentation/screens/user_login_history_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_login_record.dart';
import '../providers/user_providers.dart';

class UserLoginHistoryScreen extends ConsumerWidget {
  final AppUser user;

  const UserLoginHistoryScreen({super.key, required this.user});

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final sec = dt.second.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min:$sec';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(userLoginHistoryProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lịch sử đăng nhập', style: AppTypography.subHeading),
            Text(
              '${user.fullName} (${user.employeeCode})',
              style: AppTypography.monoSmall, // JetBrains Mono tabular-nums
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: DoDStateBuilder<List<UserLoginRecord>>(
          asyncValue: historyAsync,
          isEmpty: (items) => items.isEmpty,
          loadingSkeleton: const _TimelineSkeleton(),
          emptyIcon: Icons.history_toggle_off,
          emptyTitle: 'Chưa có lịch sử đăng nhập',
          emptySubtitle:
              'Tài khoản ${user.fullName} chưa thực hiện lượt đăng nhập nào trên hệ thống.',
          emptyCtaLabel: 'Làm mới lịch sử',
          onEmptyCtaPressed: () =>
              ref.invalidate(userLoginHistoryProvider(user.id)),
          onRetry: () => ref.invalidate(userLoginHistoryProvider(user.id)),
          dataBuilder: (records) => ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final rec = records[index];
              final isLatest = index == 0;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Cột trục Timeline
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: 16),
                            decoration: BoxDecoration(
                              color: isLatest
                                  ? AppColors.primary
                                  : AppColors.borderStrong,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (index < records.length - 1)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: AppColors.border,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Thẻ chi tiết phiên đăng nhập
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSpacing.xs),
                          border: Border.all(
                            color:
                                isLatest ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    rec.deviceName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMedium,
                                  ),
                                ),
                                if (isLatest)
                                  Text(
                                    'Gần nhất',
                                    style: AppTypography.smallMedium.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              _formatDateTime(rec.signedInAt),
                              style: AppTypography.monoBody, // JetBrains Mono tabular-nums
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'Nền tảng: ${rec.platform.toUpperCase()}${rec.isWeb ? ' (Web)' : ' (Mobile)'}',
                              style: AppTypography.small,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TimelineSkeleton extends StatelessWidget {
  const _TimelineSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeletonBox(width: 180, height: 14),
            SizedBox(height: AppSpacing.xs),
            AppSkeletonBox(width: 140, height: 14),
            SizedBox(height: AppSpacing.xs),
            AppSkeletonBox(width: 100, height: 12),
          ],
        ),
      ),
    );
  }
}
