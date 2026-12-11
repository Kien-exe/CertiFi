// lib/features/data_transfer/presentation/widgets/import_preview_dialog.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/import_models.dart';
import '../../../../core/providers/repository_providers.dart';

/// Modal Import 200ms: chọn file .csv/.xlsx -> Preview dòng hợp lệ + báo lỗi
/// từng dòng -> commit WriteBatch 450 dòng/lô. Đủ 4 trạng thái DoD,
/// Skeleton loading (cấm spinner).
class ImportPreviewDialog extends ConsumerStatefulWidget {
  final ImportTargetType targetType;
  final Student? targetStudent; // Bắt buộc khi targetType == certificates

  const ImportPreviewDialog({
    super.key,
    required this.targetType,
    this.targetStudent,
  });

  static Future<void> showForStudents(BuildContext context) {
    return _show(context, const ImportPreviewDialog(
      targetType: ImportTargetType.students,
    ));
  }

  static Future<void> showForCertificates(
    BuildContext context, {
    required Student student,
  }) {
    return _show(
      context,
      ImportPreviewDialog(
        targetType: ImportTargetType.certificates,
        targetStudent: student,
      ),
    );
  }

  static Future<void> _show(BuildContext context, Widget dialog) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'ImportPreviewDialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: AppDurations.medium, // 200ms
      pageBuilder: (_, __, ___) => Center(child: dialog),
      transitionBuilder: (_, anim, __, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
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
  ConsumerState<ImportPreviewDialog> createState() =>
      _ImportPreviewDialogState();
}

class _ImportPreviewDialogState extends ConsumerState<ImportPreviewDialog> {
  AsyncValue<ImportPreviewResult<dynamic>?> _previewState =
      const AsyncData(null);
  bool _committing = false;
  int _activeTab = 0; // 0 = Hợp lệ, 1 = Dòng lỗi

  Future<void> _pickAndParseFile() async {
    try {
      // file_picker 13.x: pickFiles trả List<PlatformFile> (rỗng = hủy),
      // đọc nội dung bất đồng bộ qua readAsBytes() (hỗ trợ cả Web blob).
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'xlsx'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        setState(() {
          _previewState = AsyncError(
            const AppFailure.validation(
              field: 'Tệp tin',
              message: 'Không thể đọc nội dung tệp đã chọn.',
            ),
            StackTrace.current,
          );
        });
        return;
      }

      // 1. LOADING STATE (Skeleton — Cấm Spinner)
      setState(() => _previewState = const AsyncLoading());

      final repo = ref.read(dataTransferRepositoryProvider);
      final parsed = widget.targetType == ImportTargetType.students
          ? await repo.parseStudentsFile(bytes: bytes, fileName: file.name)
          : await repo.parseCertificatesFile(
              bytes: bytes,
              fileName: file.name,
              targetStudent: widget.targetStudent!,
            );

      if (!mounted) return;
      setState(() {
        _previewState = AsyncData(parsed);
        _activeTab = parsed.hasValidItems ? 0 : 1;
      });
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _previewState = AsyncError(e, st));
    }
  }

  Future<void> _commitImport(ImportPreviewResult<dynamic> preview) async {
    if (!preview.hasValidItems || _committing) return;
    setState(() => _committing = true);

    try {
      final repo = ref.read(dataTransferRepositoryProvider);
      final ImportCommitResult res;

      if (widget.targetType == ImportTargetType.students) {
        res = await repo.commitStudentsBatch(
          preview.validItems.cast<Student>(),
        );
      } else {
        res = await repo.commitCertificatesBatch(
          studentId: widget.targetStudent!.id,
          validCertificates: preview.validItems.cast<Certificate>(),
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        message: res.skippedCount == 0
            ? 'Đã nhập thành công ${res.insertedCount} bản ghi lên Firestore.'
            : 'Đã nhập ${res.insertedCount} bản ghi (bỏ qua ${res.skippedCount} mã trùng).',
        type: ToastType.success,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    } finally {
      if (mounted) setState(() => _committing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.targetType == ImportTargetType.students;

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 680),
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isStudent
                            ? 'Nhập danh sách Sinh viên (CSV / Excel)'
                            : 'Nhập Chứng chỉ cho ${widget.targetStudent?.fullName ?? ''}',
                        style: AppTypography.heading,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Xem trước dữ liệu hợp lệ và báo cáo dòng lỗi trước khi ghi WriteBatch (450 dòng/lô)',
                        style: AppTypography.small,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed:
                      _committing ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Xử lý đủ 4 trạng thái DoD cho hộp thoại Import
            Expanded(
              child: _previewState.when(
                // 1. LOADING STATE: Skeleton Table (Cấm Spinner)
                loading: () => const AppDataTableSkeleton(
                  rowCount: 6,
                  columnCount: 4,
                ),
                // 3. ERROR STATE: Thông báo lỗi + Nút Thử lại
                error: (err, _) => EmptyState(
                  icon: Icons.error_outline,
                  title: 'Không thể đọc tệp dữ liệu',
                  subtitle: err is AppFailure ? err.userMessage : err.toString(),
                  ctaLabel: 'Thử lại chọn tệp',
                  ctaIcon: Icons.refresh,
                  onCtaPressed: _pickAndParseFile,
                ),
                // 2. EMPTY STATE & 4. HAPPY PATH
                data: (preview) {
                  if (preview == null || preview.totalRows == 0) {
                    return EmptyState(
                      icon: Icons.upload_file_outlined,
                      title: preview == null
                          ? 'Chưa chọn tệp CSV hoặc Excel'
                          : 'Tệp không có dòng dữ liệu nào',
                      subtitle: isStudent
                          ? 'Cột chuẩn: studentCode, fullName, email, major, className, dateOfBirth, gpa, enrolledAt'
                          : 'Cột chuẩn: certificateCode, title, issuer, score, status, issuedAt, expiredAt',
                      ctaLabel: 'Chọn tệp (.csv / .xlsx)',
                      ctaIcon: Icons.folder_open_outlined,
                      onCtaPressed: _pickAndParseFile,
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Thanh thống kê số lượng (JetBrains Mono tabular-nums)
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          _StatPill(
                            label: 'Tổng dòng',
                            count: preview.totalRows,
                            color: AppColors.textPrimary,
                            bg: AppColors.surfaceVariant,
                          ),
                          _StatPill(
                            label: 'Hợp lệ',
                            count: preview.validItems.length,
                            color: AppColors.success,
                            bg: AppColors.successBg,
                          ),
                          _StatPill(
                            label: 'Dòng lỗi',
                            count: preview.issues.length,
                            color: AppColors.error,
                            bg: AppColors.errorBg,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Nút chuyển giữa tab Dữ liệu hợp lệ và tab Dòng lỗi
                      Row(
                        children: [
                          ChoiceChip(
                            label: Text('Hợp lệ (${preview.validItems.length})'),
                            selected: _activeTab == 0,
                            onSelected: (_) => setState(() => _activeTab = 0),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          ChoiceChip(
                            label: Text('Dòng lỗi (${preview.issues.length})'),
                            selected: _activeTab == 1,
                            onSelected: (_) => setState(() => _activeTab = 1),
                          ),
                          const Spacer(),
                          AppButton(
                            label: 'Đổi tệp',
                            icon: Icons.swap_horiz,
                            variant: AppButtonVariant.outlined,
                            onPressed: _committing ? null : _pickAndParseFile,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Bảng Preview hoặc Bảng Lỗi từng dòng
                      Expanded(
                        child: _activeTab == 1
                            ? _buildIssuesTable(preview.issues)
                            : _buildValidPreviewTable(preview),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Hủy',
                  variant: AppButtonVariant.outlined,
                  onPressed:
                      _committing ? null : () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.xs),
                if (_previewState.valueOrNull != null &&
                    _previewState.valueOrNull!.hasValidItems)
                  AppButton(
                    label:
                        'Lưu ${_previewState.valueOrNull!.validItems.length} dòng hợp lệ',
                    icon: Icons.cloud_upload_outlined,
                    isLoading: _committing, // Skeleton bar, cấm Spinner
                    onPressed: () => _commitImport(_previewState.valueOrNull!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIssuesTable(List<ImportRowIssue> issues) {
    if (issues.isEmpty) {
      return const EmptyState(
        icon: Icons.check_circle_outline,
        title: 'Không có dòng nào bị lỗi',
        subtitle: 'Toàn bộ các dòng trong tệp đều đạt chuẩn định dạng.',
      );
    }

    return AppDataTable<ImportRowIssue>(
      items: issues,
      idGetter: (e) => '${e.rowNumber}_${e.rawIdentifier}',
      selectedIds: const {},
      onSelectionChanged: (_) {},
      columns: [
        AppTableColumn<ImportRowIssue>(
          title: 'DÒNG',
          width: 75,
          isNumeric: true, // JetBrains Mono tabular-nums
          valueGetter: (e) => '#${e.rowNumber}',
        ),
        AppTableColumn<ImportRowIssue>(
          title: 'MÃ / ĐỊNH DANH',
          width: 140,
          isNumeric: true,
          valueGetter: (e) => e.rawIdentifier.isEmpty ? '(Trống)' : e.rawIdentifier,
        ),
        AppTableColumn<ImportRowIssue>(
          title: 'CHI TIẾT LỖI',
          width: 380,
          valueGetter: (e) => e.reason,
        ),
      ],
    );
  }

  Widget _buildValidPreviewTable(ImportPreviewResult<dynamic> preview) {
    if (widget.targetType == ImportTargetType.students) {
      final list = preview.validItems.cast<Student>();
      return AppDataTable<Student>(
        items: list,
        idGetter: (s) => s.studentCode,
        selectedIds: const {},
        onSelectionChanged: (_) {},
        columns: [
          AppTableColumn<Student>(
            title: 'MÃ SV',
            width: 110,
            isNumeric: true,
            valueGetter: (s) => s.studentCode,
          ),
          AppTableColumn<Student>(
            title: 'HỌ VÀ TÊN',
            width: 170,
            valueGetter: (s) => s.fullName,
          ),
          AppTableColumn<Student>(
            title: 'NGÀNH',
            width: 150,
            valueGetter: (s) => s.major,
          ),
          AppTableColumn<Student>(
            title: 'GPA',
            width: 75,
            isNumeric: true,
            valueGetter: (s) => s.gpa.toStringAsFixed(2),
          ),
        ],
      );
    }

    final certs = preview.validItems.cast<Certificate>();
    return AppDataTable<Certificate>(
      items: certs,
      idGetter: (c) => c.certificateCode,
      selectedIds: const {},
      onSelectionChanged: (_) {},
      columns: [
        AppTableColumn<Certificate>(
          title: 'MÃ CHỨNG CHỈ',
          width: 135,
          isNumeric: true,
          valueGetter: (c) => c.certificateCode,
        ),
        AppTableColumn<Certificate>(
          title: 'TÊN CHỨNG CHỈ',
          width: 210,
          valueGetter: (c) => c.title,
        ),
        AppTableColumn<Certificate>(
          title: 'ĐƠN VỊ CẤP',
          width: 150,
          valueGetter: (c) => c.issuer,
        ),
        AppTableColumn<Certificate>(
          title: 'ĐIỂM',
          width: 80,
          isNumeric: true,
          valueGetter: (c) => c.score.toStringAsFixed(2),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;

  const _StatPill({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.xxs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: AppTypography.smallMedium.copyWith(color: color)),
          Text(
            count.toString(),
            style: AppTypography.monoSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
