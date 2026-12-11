// lib/features/auth/presentation/screens/auth_bootstrap_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../domain/entities/auth_session.dart';
import '../providers/auth_providers.dart';

/// Màn hình kiểm tra phiên đăng nhập khi mở app.
/// Đáp ứng đủ 4 trạng thái DoD:
/// 1. Loading: Skeleton mô phỏng khung ứng dụng (Cấm dùng Spinner).
/// 2. Empty (session == null): Nút CTA chuyển sang màn hình đăng nhập.
/// 3. Error (mất mạng / tài khoản bị khóa): Thông báo rõ + nút "Thử lại".
/// 4. Happy Path: GoRouter tự động chuyển sang màn hình tương ứng Role.
class AuthBootstrapScreen extends ConsumerWidget {
  const AuthBootstrapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authSessionStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: DoDStateBuilder<AuthSession?>(
            asyncValue: authAsync,
            isEmpty: (session) => session == null,
            loadingSkeleton: const _BootstrapShellSkeleton(),
            emptyIcon: Icons.lock_person_outlined,
            emptyTitle: 'Phiên làm việc chưa được kích hoạt',
            emptySubtitle:
                'Vui lòng đăng nhập bằng tài khoản nội bộ để tiếp tục sử dụng hệ thống.',
            emptyCtaLabel: 'Đi tới đăng nhập',
            onEmptyCtaPressed: () => ref.invalidate(authSessionStreamProvider),
            onRetry: () => ref.invalidate(authSessionStreamProvider),
            dataBuilder: (session) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Đang điều hướng theo vai trò ${session!.role.name.toUpperCase()}...',
                    style: AppTypography.subHeading,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    session.employeeCode,
                    style: AppTypography.monoBody, // JetBrains Mono tabular-nums
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BootstrapShellSkeleton extends StatelessWidget {
  const _BootstrapShellSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            AppSkeletonBox(width: 36, height: 36, borderRadius: AppSpacing.xs),
            SizedBox(width: AppSpacing.sm),
            AppSkeletonBox(width: 160, height: 20),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const Expanded(
          child: AppDataTableSkeleton(rowCount: 7, columnCount: 5),
        ),
      ],
    );
  }
}
