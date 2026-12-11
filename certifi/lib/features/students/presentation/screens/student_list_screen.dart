// lib/features/students/presentation/screens/student_list_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_icon_action.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/dod_state_builder.dart';
import '../../../data_transfer/domain/entities/import_models.dart';
import '../../../data_transfer/presentation/providers/data_transfer_providers.dart';
import '../../../data_transfer/presentation/widgets/import_preview_dialog.dart';
import '../../../../core/services/file_export_helper.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_filter.dart';
import '../../domain/repositories/student_repository.dart';
import '../providers/student_providers.dart';
import '../widgets/student_filter_sheet.dart';
import '../widgets/student_form_dialog.dart';

class StudentListScreen extends ConsumerStatefulWidget {
  final ValueChanged<Student>? onOpenDetail;

  const StudentListScreen({super.key, this.onOpenDetail});

  @override
  ConsumerState<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends ConsumerState<StudentListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Khôi phục từ khóa search nếu filter đã có sẵn
    _searchCtrl.text = ref.read(studentFilterProvider).searchQuery;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Debounce 300ms: chỉ đẩy searchQuery vào filter sau khi user ngừng gõ,
  /// tránh rebuild stream + query Firestore liên tục mỗi keystroke.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final current = ref.read(studentFilterProvider);
      if (current.searchQuery != value) {
        ref.read(studentFilterProvider.notifier).state =
            current.copyWith(searchQuery: value);
      }
    });
  }

  Future<void> _openFilterSheet() async {
    final current = ref.read(studentFilterProvider);
    final result = await showStudentFilterSheet(context, current);
    if (result != null && mounted) {
      ref.read(studentFilterProvider.notifier).state = result;
    }
  }

  /// Export đúng danh sách SV ĐANG hiển thị (đã qua filter/search/sort hiện tại).
  Future<void> _exportStudents(ExportFileFormat format) async {
    final students =
        ref.read(studentListStreamProvider).valueOrNull ?? const <Student>[];
    if (students.isEmpty) {
      AppToast.show(
        context,
        message: 'Không có dữ liệu sinh viên để xuất.',
        type: ToastType.error,
      );
      return;
    }
    try {
      final bytes = await ref
          .read(dataTransferRepositoryProvider)
          .exportStudentsBytes(students, format: format);
      if (!mounted) return;
      await FileExportHelper.shareExportedFile(
        bytes: bytes,
        baseName: 'students',
        format: format,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  void _resetFilters() {
    _searchCtrl.clear();
    ref.read(studentFilterProvider.notifier).state = const StudentFilter();
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _sortLabel(StudentSortField field) => switch (field) {
        StudentSortField.studentCode => 'Mã SV',
        StudentSortField.fullName => 'Họ tên',
        StudentSortField.gpa => 'GPA',
        StudentSortField.age => 'Tuổi',
        StudentSortField.enrolledAt => 'Ngày nhập học',
      };

  /// Chips hiển thị các bộ lọc đang áp dụng (trừ search — đã có ô input).
  List<Widget> _activeFilterChips(StudentFilter filter) {
    final chips = <Widget>[];

    void addChip(String label, VoidCallback onRemove) {
      chips.add(
        InputChip(
          label: Text(label, style: AppTypography.smallMedium),
          onDeleted: onRemove,
          deleteIconColor: AppColors.textSecondary,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }

    if (filter.major != null && filter.major!.isNotEmpty) {
      addChip('Ngành: ${filter.major}', () {
        ref.read(studentFilterProvider.notifier).state =
            filter.copyWith(major: null, className: null);
      });
    }
    if (filter.className != null && filter.className!.isNotEmpty) {
      addChip('Lớp: ${filter.className}', () {
        ref.read(studentFilterProvider.notifier).state =
            filter.copyWith(className: null);
      });
    }
    if (filter.hasGpaFilter) {
      addChip(
        'GPA: ${filter.minGpa.toStringAsFixed(1)}–${filter.maxGpa.toStringAsFixed(1)}',
        () {
          ref.read(studentFilterProvider.notifier).state = filter.copyWith(
                minGpa: 0.0,
                maxGpa: 4.0,
              );
        },
      );
    }
    if (filter.sortBy != StudentSortField.studentCode || filter.descending) {
      addChip(
        'Sắp xếp: ${_sortLabel(filter.sortBy)} ${filter.descending ? '↓' : '↑'}',
        () {
          ref.read(studentFilterProvider.notifier).state = filter.copyWith(
                sortBy: StudentSortField.studentCode,
                descending: false,
              );
        },
      );
    }

    return chips;
  }

  Future<void> _handleDelete(Set<String> ids) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Xóa hồ sơ sinh viên',
      message:
          'Bạn có chắc muốn xóa ${ids.length} sinh viên đã chọn? Toàn bộ chứng chỉ của các sinh viên này cũng sẽ bị xóa (cascade). Thao tác này không thể hoàn tác.',
      confirmLabel: 'Xóa ngay',
      isDestructive: true,
    );
    if (!ok) return;

    try {
      final res = await ref
          .read(studentActionControllerProvider.notifier)
          .deleteBulk(ids);
      if (!mounted) return;
      if (res.isFullSuccess) {
        AppToast.show(
          context,
          message: 'Đã xóa ${res.succeededIds.length} hồ sơ sinh viên.',
          type: ToastType.success,
        );
      } else {
        AppToast.show(
          context,
          message:
              'Xóa thành công ${res.succeededIds.length}/${res.totalRequested} mục (${res.failedReasons.length} mục lỗi).',
          type: ToastType.error,
        );
      }
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentListStreamProvider);
    final selectedIds = ref.watch(selectedStudentIdsProvider);
    final filter = ref.watch(studentFilterProvider);
    // Role Employee -> canEdit = false -> ẩn toàn bộ nút Thêm / Sửa / Xóa
    final canEdit = ref.watch(canEditStudentsProvider);

    final columns = <AppTableColumn<Student>>[
      AppTableColumn<Student>(
        title: 'MÃ SV',
        width: 115,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (s) => s.studentCode,
      ),
      AppTableColumn<Student>(
        title: 'HỌ VÀ TÊN',
        width: 195,
        valueGetter: (s) => s.fullName,
      ),
      AppTableColumn<Student>(
        title: 'LỚP',
        width: 95,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (s) => s.className,
      ),
      AppTableColumn<Student>(
        title: 'NGÀNH HỌC',
        width: 185,
        valueGetter: (s) => s.major,
      ),
      AppTableColumn<Student>(
        title: 'TUỔI',
        width: 75,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (s) => s.age.toString(),
      ),
      AppTableColumn<Student>(
        title: 'GPA',
        width: 85,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (s) => s.gpa.toStringAsFixed(2),
      ),
      AppTableColumn<Student>(
        title: 'NGÀY NHẬP HỌC',
        width: 130,
        isNumeric: true, // JetBrains Mono + tabular-nums
        valueGetter: (s) => _formatDate(s.enrolledAt),
      ),
      if (canEdit)
        AppTableColumn<Student>(
          title: 'THAO TÁC',
          width: 108,
          valueGetter: (_) => 'Sửa / Xóa',
          customCellBuilder: (s) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconAction(
                tooltip: 'Chỉnh sửa sinh viên',
                icon: Icons.edit_outlined,
                color: AppColors.textSecondary,
                onTap: () =>
                    StudentFormDialog.show(context, initialStudent: s),
              ),
              AppIconAction(
                tooltip: 'Xóa sinh viên',
                icon: Icons.delete_outline,
                color: AppColors.error,
                onTap: () => _handleDelete({s.id}),
              ),
            ],
          ),
        ),
    ];

    final chips = _activeFilterChips(filter);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Danh sách Sinh viên', style: AppTypography.headingLarge),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    canEdit
                        ? 'Đồng bộ realtime Firestore • Quản lý hồ sơ & GPA'
                        : 'Chế độ chỉ xem (Employee) • Đồng bộ realtime Firestore',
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
                      onChanged: _onSearchChanged,
                      style: AppTypography.body,
                      decoration: const InputDecoration(
                        hintText: 'Tìm mã SV, tên, lớp...',
                        prefixIcon: Icon(Icons.search, size: 18),
                      ),
                    ),
                  ),
                  // Nút mở Filter Sheet kèm badge số filter đang áp dụng
                  Badge(
                    isLabelVisible: filter.activeFilterCount > 0,
                    label: Text('${filter.activeFilterCount}'),
                    child: AppButton(
                      label: 'Bộ lọc',
                      icon: Icons.tune,
                      variant: AppButtonVariant.outlined,
                      onPressed: _openFilterSheet,
                    ),
                  ),
                  // Nhập SV từ CSV/Excel — chỉ Admin/Manager
                  if (canEdit)
                    AppButton(
                      label: 'Nhập SV',
                      icon: Icons.upload_file_outlined,
                      variant: AppButtonVariant.outlined,
                      onPressed: () =>
                          ImportPreviewDialog.showForStudents(context),
                    ),
                  // Xuất danh sách đang lọc — CSV / Excel (mọi role đều xem được)
                  PopupMenuButton<ExportFileFormat>(
                    tooltip: 'Xuất dữ liệu',
                    icon: const Icon(Icons.download_outlined, size: 20),
                    onSelected: _exportStudents,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: ExportFileFormat.csv,
                        child: Text('Xuất CSV (.csv)'),
                      ),
                      PopupMenuItem(
                        value: ExportFileFormat.xlsx,
                        child: Text('Xuất Excel (.xlsx)'),
                      ),
                    ],
                  ),
                  // Ẩn nút Thêm với role Employee
                  if (canEdit)
                    AppButton(
                      label: 'Thêm sinh viên',
                      icon: Icons.add,
                      onPressed: () => StudentFormDialog.show(context),
                    ),
                ],
              ),
            ],
          ),

          // Chips các bộ lọc đang áp dụng (click X để gỡ từng cái)
          if (chips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...chips,
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('Xóa tất cả'),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),

          // Đủ 4 trạng thái DoD: Loading Skeleton, Empty, Error + Retry, Happy Path
          Expanded(
            child: DoDStateBuilder<List<Student>>(
              asyncValue: studentsAsync,
              isEmpty: (items) => items.isEmpty,
              loadingSkeleton: const AppDataTableSkeleton(
                rowCount: 8,
                columnCount: 7,
              ),
              emptyIcon: Icons.school_outlined,
              emptyTitle: 'Chưa có hồ sơ sinh viên nào',
              emptySubtitle: canEdit
                  ? 'Hệ thống chưa ghi nhận sinh viên khớp bộ lọc. Hãy thêm sinh viên mới hoặc xóa bộ lọc.'
                  : 'Không có hồ sơ sinh viên nào phù hợp với từ khóa tìm kiếm hiện tại.',
              emptyCtaLabel: canEdit ? 'Thêm sinh viên mới' : 'Xóa bộ lọc',
              onEmptyCtaPressed: () {
                _resetFilters();
                if (canEdit) StudentFormDialog.show(context);
              },
              onRetry: () => ref.invalidate(studentListStreamProvider),
              dataBuilder: (students) => AppDataTable<Student>(
                items: students,
                idGetter: (s) => s.id,
                columns: columns,
                selectedIds: selectedIds,
                onRowTap: widget.onOpenDetail ??
                    (s) => context.push('/students/${s.id}'),
                onSelectionChanged: (updated) {
                  ref.read(selectedStudentIdsProvider.notifier).state = updated;
                },
                // Employee: tắt cả checkbox chọn để view-only hoàn toàn
                selectionEnabled: canEdit,
                // Chỉ hiện Bulk Delete cho Admin/Manager
                bulkActionsBuilder: canEdit
                    ? (ids) => [
                          AppButton(
                            label: 'Xóa đã chọn (${ids.length})',
                            icon: Icons.delete_outline,
                            variant: AppButtonVariant.destructive,
                            onPressed: () => _handleDelete(ids),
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
