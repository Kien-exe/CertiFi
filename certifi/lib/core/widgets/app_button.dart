// lib/core/widgets/app_button.dart
import 'package:flutter/material.dart';
import '../constants/app_durations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_skeleton.dart';

enum AppButtonVariant { primary, outlined, destructive }

class AppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;
  DateTime? _lastTap;

  bool get _isInteractive => widget.onPressed != null && !widget.isLoading;

  void _handleTap() {
    if (!_isInteractive) return;
    final now = DateTime.now();
    if (_lastTap != null &&
        now.difference(_lastTap!) < const Duration(milliseconds: 300)) {
      return;
    }
    _lastTap = now;
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, borderSide) = switch (widget.variant) {
      AppButtonVariant.primary => (
          AppColors.primary,
          AppColors.onPrimary,
          BorderSide.none,
        ),
      AppButtonVariant.outlined => (
          Colors.transparent,
          AppColors.textPrimary,
          const BorderSide(color: AppColors.borderStrong),
        ),
      AppButtonVariant.destructive => (
          AppColors.error,
          AppColors.onPrimary,
          BorderSide.none,
        ),
    };

    // Khi đang xử lý: thay nội dung bằng Skeleton bar, tuyệt đối không dùng Spinner
    final content = widget.isLoading
        ? const SizedBox(
            height: 20,
            child: Center(
              child: AppSkeletonBox(width: 96, height: 12),
            ),
          )
        : Row(
            mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 16, color: fgColor),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(color: fgColor),
                ),
              ),
            ],
          );

    return GestureDetector(
      onTapDown: _isInteractive ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isInteractive ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isInteractive ? () => setState(() => _isPressed = false) : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: AppDurations.fast, // 150ms
        curve: Curves.easeOutCubic,
        child: Opacity(
          opacity: widget.onPressed == null ? 0.55 : 1.0,
          child: Material(
            color: widget.isLoading ? AppColors.surfaceVariant : bgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              side: borderSide,
            ),
            child: InkWell(
              onTap: _isInteractive ? _handleTap : null,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              child: Container(
                width: widget.fullWidth ? double.infinity : null,
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
