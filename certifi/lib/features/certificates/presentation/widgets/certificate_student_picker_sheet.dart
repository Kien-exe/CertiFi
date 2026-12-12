// lib/features/certificates/presentation/widgets/certificate_student_picker_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/search_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../../../core/widgets/modal_sheet_wrapper.dart';
import '../../../students/domain/entities/student.dart';
import '../providers/certificate_providers.dart';

/// Bottom-sheet chọn sinh viên trước khi mở [CertificateFormDialog]
/// từ màn danh sách chứng chỉ tổng (chứng chỉ luôn thuộc về 1 SV).
/// Trả về [Student] đã chọn, hoặc `null` nếu user đóng mà không chọn.
class CertificateStudentPickerSheet extends ConsumerStatefulWidget {
  const CertificateStudentPickerSheet({super.key});

  static Future<Student?> show(BuildContext context) {
    return showGeneralDialog<Student?>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'CertificateStudentPickerSheet',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: AppDurations.medium, // 200ms
      pageBuilder: (_, __, ___) =>
          const Center(child: CertificateStudentPickerSheet()),
      transitionBuilder: (_, anim, __, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<CertificateStudentPickerSheet> createState() =>
      _CertificateStudentPickerSheetState();
}

class _CertificateStudentPickerSheetState
    extends ConsumerState<CertificateStudentPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Student> _filter(List<Student> students) {
    if (_query.trim().isEmpty) return students;
    return students.where((s) {
      final haystack =
          '${s.studentCode} ${s.fullName} ${s.email} ${s.major} ${s.className}';
      return matchesSearchText(haystack, _query);
    }).toList();
  }

  Widget _buildSkeleton() {
    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 7,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, __) => SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const AppSkeletonBox(width: 90, height: 14),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: AppSkeletonBox(height: 14, width: 160)),
                const SizedBox(width: AppSpacing.md),
                AppSkeletonBox(height: 12, width: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoMatch() {
    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 32,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Không tìm thấy sinh viên phù hợp',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentTile(Student s) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(s),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(
                s.studentCode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.monoBody,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium,
                  ),
                  Text(
                    [s.major, s.className].where((e) => e.isNotEmpty).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.small.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(certificateStudentPickerProvider);

    return ResponsiveModalFrame(
      maxWidth: 560,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Chọn sinh viên', style: AppTypography.heading),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Chứng chỉ sẽ được cấp cho sinh viên bạn chọn.',
            style: AppTypography.small.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            style: AppTypography.body,
            decoration: const InputDecoration(
              hintText: 'Tìm theo mã SV, tên, email, ngành...',
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Đủ 4 trạng thái DoD: Skeleton / Empty / Error / Happy Path
          DoDStateBuilder<List<Student>>(
            asyncValue: studentsAsync,
            isEmpty: (items) => items.isEmpty,
            loadingSkeleton: _buildSkeleton(),
            emptyIcon: Icons.school_outlined,
            emptyTitle: 'Chưa có sinh viên nào',
            emptySubtitle:
                'Hãy thêm sinh viên trước khi cấp chứng chỉ.',
            emptyCtaLabel: 'Đóng',
            onEmptyCtaPressed: () => Navigator.of(context).pop(),
            onRetry: () =>
                ref.invalidate(certificateStudentPickerProvider),
            dataBuilder: (items) {
              final filtered = _filter(items);
              if (filtered.isEmpty) return _buildNoMatch();
              return Container(
                height: 380,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _buildStudentTile(filtered[i]),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Hủy', style: AppTypography.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
