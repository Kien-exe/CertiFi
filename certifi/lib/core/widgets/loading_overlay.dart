// lib/core/widgets/loading_overlay.dart
import 'package:flutter/material.dart';
import '../constants/app_durations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_skeleton.dart';

/// Lớp phủ trạng thái chờ chuẩn dự án:
/// Cấm dùng CircularProgressIndicator; sử dụng Skeleton Card + Shimmer Bars.
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final String message;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message = 'Đang đồng bộ dữ liệu...',
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AbsorbPointer(absorbing: isLoading, child: child),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !isLoading,
            child: AnimatedOpacity(
              opacity: isLoading ? 1.0 : 0.0,
              duration: AppDurations.medium, // 200ms
              curve: Curves.easeOutCubic,
              child: Container(
                color: AppColors.background.withValues(alpha: 0.72),
                alignment: Alignment.center,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message, style: AppTypography.bodyMedium),
                      const SizedBox(height: AppSpacing.md),
                      const AppSkeletonBox(width: double.infinity, height: 12),
                      const SizedBox(height: AppSpacing.xs),
                      const AppSkeletonBox(width: 210, height: 12),
                      const SizedBox(height: AppSpacing.xs),
                      const AppSkeletonBox(width: 150, height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
