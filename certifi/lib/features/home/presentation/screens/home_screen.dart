// lib/features/home/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/providers/student_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentListStreamProvider);

    // Đủ 4 trạng thái DoD qua DoDStateBuilder: Skeleton / Empty+CTA / Error+Thử lại / Happy Path
    return DoDStateBuilder<List<Student>>(
      asyncValue: studentsAsync,
      isEmpty: (students) => students.isEmpty,
      loadingSkeleton: const _HomeSkeleton(),
      emptyIcon: Icons.school_outlined,
      emptyTitle: 'Chưa có dữ liệu sinh viên',
      emptySubtitle: 'Danh sách sinh viên đang trống. Thêm mới để bắt đầu.',
      emptyCtaLabel: 'Tải lại',
      onEmptyCtaPressed: () => ref.invalidate(studentListStreamProvider),
      onRetry: () => ref.invalidate(studentListStreamProvider),
      dataBuilder: (students) {
        final avgGpa = students.isEmpty
            ? 0.0
            : students.map((s) => s.gpa).reduce((a, b) => a + b) /
                students.length;

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Tổng quan', style: AppTypography.headingLarge),
            const SizedBox(height: AppSpacing.md),

            // Tầng 1: 4 thẻ chỉ số tổng quan — lưới 2 hàng x 2 cột,
            // số liệu JetBrains Mono tabular-nums
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'TỔNG SINH VIÊN',
                        value: '${students.length}',
                        icon: Icons.school_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _StatCard(
                        title: 'GPA TRUNG BÌNH',
                        value: avgGpa.toStringAsFixed(2),
                        icon: Icons.workspace_premium_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'CHUYÊN NGÀNH',
                        value:
                            '${students.map((s) => s.major).toSet().length}',
                        icon: Icons.category_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _StatCard(
                        title: 'EMAIL HỢP LỆ',
                        value:
                            '${students.where((s) => s.email.contains('@')).length}',
                        icon: Icons.mark_email_read_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Tầng 2: Bảng sinh viên mới cập nhật gần nhất (top 5)
            Text('SINH VIÊN MỚI NHẤT', style: AppTypography.smallMedium),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: students.take(5).map((s) {
                  return Container(
                    height: AppSpacing.tableRowHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            s.studentCode,
                            style: AppTypography.monoBody,
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            s.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            s.major,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.small,
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            s.gpa.toStringAsFixed(2),
                            textAlign: TextAlign.right,
                            style: AppTypography.monoBody,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Skeleton mô phỏng layout Home: 4 stat cards + bảng mini — Cấm Spinner.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const AppSkeletonBox(width: 140, height: 24),
        const SizedBox(height: AppSpacing.md),
        // Lưới skeleton 2 hàng x 2 cột — khớp layout stat cards thật
        Column(
          children: List.generate(
            2,
            (row) => Padding(
              padding: EdgeInsets.only(
                bottom: row == 0 ? AppSpacing.md : 0,
              ),
              child: Row(
                children: List.generate(
                  2,
                  (col) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: col == 0 ? AppSpacing.md : 0,
                      ),
                      child: Container(
                        height: 96,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.xs),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSkeletonBox(width: 110, height: 12),
                            SizedBox(height: AppSpacing.sm),
                            AppSkeletonBox(width: 70, height: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const AppSkeletonBox(width: 160, height: 12),
        const SizedBox(height: AppSpacing.sm),
        const SizedBox(
          height: 300,
          child: AppDataTableSkeleton(rowCount: 5, columnCount: 4),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(title, style: AppTypography.smallMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.monoHeading),
        ],
      ),
    );
  }
}
