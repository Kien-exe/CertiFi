// lib/core/widgets/modal_sheet_wrapper.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Bọc toàn bộ Dialog/Form nhập liệu (Student, Certificate, User)
/// để khi mở bàn phím ảo Android, nội dung tự đẩy lên theo `viewInsets.bottom`
/// và cuộn mượt mà không bao giờ báo "Bottom overflowed by XX pixels".
/// Lưu ý: chỉ dùng cho form scroll dọc — KHÔNG dùng cho dialog có Expanded
/// (ví dụ ImportPreviewDialog đã có vùng scroll riêng).
class ResponsiveModalFrame extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const ResponsiveModalFrame({
    super.key,
    required this.child,
    this.maxWidth = 480,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final maxHeight = (media.size.height - bottomInset - AppSpacing.xl * 2)
        .clamp(280.0, 740.0);

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            ),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }
}
