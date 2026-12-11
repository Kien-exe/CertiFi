// lib/core/widgets/global_error_boundary.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Bắt toàn bộ lỗi Flutter Framework & Async không được catch
/// để tuyệt đối không hiện màn hình lỗi đỏ/xám khi quay Video Demo.
class GlobalErrorBoundary {
  GlobalErrorBoundary._();

  /// Đăng ký trong `main()` trước `runApp`.
  static void install() {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      debugPrint('[GlobalErrorBoundary] Unhandled async error: $error');
      return true;
    };

    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Material(
        color: AppColors.background,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              border: Border.all(color: AppColors.error),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 32,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Đã xảy ra sự cố hiển thị',
                  style: AppTypography.subHeading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Một thành phần giao diện gặp lỗi ngoài ý muốn. Vui lòng thử tải lại màn hình.',
                  style: AppTypography.small,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    };
  }
}
