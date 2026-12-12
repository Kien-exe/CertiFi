// lib/features/students/presentation/screens/student_detail_screen.dart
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
import '../../../../core/widgets/scale_button.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../certificates/presentation/providers/certificate_providers.dart';
import '../../../certificates/presentation/widgets/certificate_form_dialog.dart';
import '../../../data_transfer/domain/entities/import_models.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../data_transfer/presentation/widgets/import_preview_dialog.dart';
import '../../../../core/services/file_export_helper.dart';
import '../../domain/entities/student.dart';
import '../providers/student_providers.dart';
import '../widgets/student_form_dialog.dart';

/// Màn chi tiết SV realtime: thông tin cá nhân + CRUD chứng chỉ
/// trong sub-collection `students/{id}/certificates`.
/// RBAC: Employee = chỉ xem (tái sử dụng canEditStudentsProvider).
class StudentDetailScreen extends ConsumerStatefulWidget {
  final String studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentDetailScreen> createState() =>
      _StudentDetailScreenState();
}

class _StudentDetailScreenState extends ConsumerState<StudentDetailScreen> {
  final TextEditingController _certSearchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _certSearchCtrl.text = ref.read(studentCertificateSearchProvider);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _certSearchCtrl.dispose();
    super.dispose();
  }

  /// Debounce 300ms cho ô search chứng chỉ.
  void _onCertSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (ref.read(studentCertificateSearchProvider) != value) {
        ref.read(studentCertificateSearchProvider.notifier).state = value;
      }
    });
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Widget _infoTile(String label, String value, {bool mono = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.small),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          value,
          style: mono ? AppTypography.monoBody : AppTypography.bodyMedium,
        ),
      ],
    );
  }

  Future<void> _deleteCertificates(Set<String> ids, String studentId) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Xóa chứng chỉ',
      message:
          'Bạn có chắc muốn xóa ${ids.length} chứng chỉ đã chọn? Thao tác này không thể hoàn tác.',
      confirmLabel: 'Xóa ngay',
      isDestructive: true,
    );
    if (!ok) return;

    try {
      final res = await ref
          .read(certificateActionControllerProvider.notifier)
          .deleteBulk(studentId, ids);
      if (!mounted) return;
      AppToast.show(
        context,
        message: res.isFullSuccess
            ? 'Đã xóa ${res.succeededIds.length} chứng chỉ.'
            : 'Xóa thành công ${res.succeededIds.length}/${res.totalRequested} mục.',
        type: res.isFullSuccess ? ToastType.success : ToastType.error,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  /// Export toàn bộ chứng chỉ của SV đang xem (theo stream realtime hiện tại).
  Future<void> _exportCertificates(
    ExportFileFormat format,
    Student student,
  ) async {
    final certs = ref
            .read(studentCertificatesStreamProvider(student.id))
            .valueOrNull ??
        const <Certificate>[];
    if (certs.isEmpty) {
      AppToast.show(
        context,
        message: 'Sinh viên này chưa có chứng chỉ để xuất.',
        type: ToastType.error,
      );
      return;
    }
    try {
      final bytes = await ref
          .read(dataTransferRepositoryProvider)
          .exportCertificatesBytes(certs, format: format);
      if (!mounted) return;
      await FileExportHelper.shareExportedFile(
        bytes: bytes,
        baseName: 'certificates_${student.studentCode}',
        format: format,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentAsync = ref.watch(studentDetailStreamProvider(widget.studentId));
    final canEdit = ref.watch(canEditStudentsProvider);
    final certsAsync =
        ref.watch(studentCertificatesStreamProvider(widget.studentId));
    final selectedCertIds = ref.watch(selectedCertificateIdsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header cố định phía trên
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  AppScaleButton(
                    label: 'Quay lại',
                    icon: Icons.arrow_back,
                    isOutlined: true,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Chi tiết Sinh viên',
                      style: AppTypography.headingLarge,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Nội dung chính: đủ 4 trạng thái DoD
            Expanded(
              child: DoDStateBuilder<Student?>(
                asyncValue: studentAsync,
                isEmpty: (s) => s == null,
                emptyIcon: Icons.person_off_outlined,
                emptyTitle: 'Không tìm thấy sinh viên',
                emptySubtitle:
                    'Hồ sơ sinh viên này không tồn tại hoặc đã bị xóa.',
                emptyCtaLabel: 'Quay lại danh sách',
                onEmptyCtaPressed: () => context.pop(),
                onRetry: () =>
                    ref.invalidate(studentDetailStreamProvider(widget.studentId)),
                loadingSkeleton: const _DetailSkeleton(),
                dataBuilder: (student) {
                  if (student == null) {
                    return const SizedBox.shrink();
                  }
                  return _buildDetail(context, student, canEdit, certsAsync, selectedCertIds);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    Student student,
    bool canEdit,
    AsyncValue<List<Certificate>> certsAsync,
    Set<String> selectedCertIds,
  ) {
    final certColumns = <AppTableColumn<Certificate>>[
      AppTableColumn<Certificate>(
        title: 'MÃ CHỨNG CHỈ',
        width: 150,
        isNumeric: true,
        valueGetter: (c) => c.certificateCode,
      ),
      AppTableColumn<Certificate>(
        title: 'TÊN CHỨNG CHỈ',
        width: 220,
        valueGetter: (c) => c.title,
      ),
      AppTableColumn<Certificate>(
        title: 'ĐƠN VỊ CẤP',
        width: 170,
        valueGetter: (c) => c.issuer,
      ),
      AppTableColumn<Certificate>(
        title: 'ĐIỂM',
        width: 80,
        isNumeric: true,
        valueGetter: (c) => c.score.toStringAsFixed(2),
      ),
      AppTableColumn<Certificate>(
        title: 'TRẠNG THÁI',
        width: 120,
        valueGetter: (c) => c.status.name,
      ),
      AppTableColumn<Certificate>(
        title: 'NGÀY CẤP',
        width: 110,
        isNumeric: true,
        valueGetter: (c) => _formatDate(c.issuedAt),
      ),
      if (canEdit)
        AppTableColumn<Certificate>(
          title: 'THAO TÁC',
          width: 108,
          valueGetter: (_) => 'Sửa / Xóa',
          customCellBuilder: (c) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconAction(
                tooltip: 'Chỉnh sửa chứng chỉ',
                icon: Icons.edit_outlined,
                color: AppColors.textSecondary,
                onTap: () => CertificateFormDialog.show(
                  context,
                  studentId: student.id,
                  studentCode: student.studentCode,
                  studentName: student.fullName,
                  initialCertificate: c,
                ),
              ),
              AppIconAction(
                tooltip: 'Xóa chứng chỉ',
                icon: Icons.delete_outline,
                color: AppColors.error,
                onTap: () => _deleteCertificates({c.id}, student.id),
              ),
            ],
          ),
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Khối thông tin cá nhân — số liệu dùng JetBrains Mono
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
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
                  Expanded(
                    child: Text('THÔNG TIN CÁ NHÂN',
                        style: AppTypography.smallMedium),
                  ),
                  if (canEdit)
                    AppScaleButton(
                      label: 'Sửa hồ sơ',
                      icon: Icons.edit_outlined,
                      isOutlined: true,
                      onPressed: () =>
                          StudentFormDialog.show(context, initialStudent: student),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.md,
                children: [
                  _infoTile('Mã SV', student.studentCode, mono: true),
                  _infoTile('Họ và tên', student.fullName),
                  _infoTile('Email', student.email),
                  _infoTile('Lớp', student.className, mono: true),
                  _infoTile('Chuyên ngành', student.major),
                  _infoTile('Tuổi', '${student.age}', mono: true),
                  _infoTile('GPA tích lũy',
                      student.gpa.toStringAsFixed(2),
                      mono: true),
                  _infoTile('Ngày nhập học',
                      _formatDate(student.enrolledAt),
                      mono: true),
                  _infoTile('Số chứng chỉ',
                      '${student.certificateCount}',
                      mono: true),
                  _infoTile('Trạng thái',
                      student.status == StudentStatus.active
                          ? 'Đang học'
                          : 'Bảo lưu',
                      mono: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Danh sách Chứng chỉ — realtime stream + CRUD đầy đủ.
        // Wrap thay Row: trên màn hẹp (Manager có tới 5 controls) các nút
        // tự xuống hàng thay vì ép title "CHỨNG CHỈ" còn 1 ký tự/dòng.
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('CHỨNG CHỈ', style: AppTypography.smallMedium),
            SizedBox(
              width: 220,
              child: TextField(
                controller: _certSearchCtrl,
                onChanged: _onCertSearchChanged,
                style: AppTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm chứng chỉ...',
                  prefixIcon: Icon(Icons.search, size: 18),
                  isDense: true,
                ),
              ),
            ),
            // Xuất chứng chỉ của SV này — CSV / Excel (mọi role)
            PopupMenuButton<ExportFileFormat>(
              tooltip: 'Xuất chứng chỉ',
              icon: const Icon(Icons.download_outlined, size: 20),
              onSelected: (f) => _exportCertificates(f, student),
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
            if (canEdit) ...[
              // Nhập chứng chỉ từ CSV/Excel — chỉ Admin/Manager
              AppScaleButton(
                label: 'Nhập CC',
                icon: Icons.upload_file_outlined,
                isOutlined: true,
                onPressed: () => ImportPreviewDialog.showForCertificates(
                  context,
                  student: student,
                ),
              ),
              AppScaleButton(
                label: 'Cấp chứng chỉ',
                icon: Icons.add,
                onPressed: () => CertificateFormDialog.show(
                  context,
                  studentId: student.id,
                  studentCode: student.studentCode,
                  studentName: student.fullName,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 380,
          child: DoDStateBuilder<List<Certificate>>(
            asyncValue: certsAsync,
            isEmpty: (list) => list.isEmpty,
            emptyIcon: Icons.workspace_premium_outlined,
            emptyTitle: 'Chưa có chứng chỉ nào',
            emptySubtitle: canEdit
                ? 'Sinh viên này chưa được cấp chứng chỉ nào. Bấm "Cấp chứng chỉ" để thêm.'
                : 'Sinh viên này chưa được cấp chứng chỉ nào trong hệ thống.',
            emptyCtaLabel: canEdit ? 'Cấp chứng chỉ mới' : 'Tải lại',
            onEmptyCtaPressed: canEdit
                ? () => CertificateFormDialog.show(
                      context,
                      studentId: student.id,
                      studentCode: student.studentCode,
                      studentName: student.fullName,
                    )
                : () => ref.invalidate(
                    studentCertificatesStreamProvider(student.id)),
            onRetry: () =>
                ref.invalidate(studentCertificatesStreamProvider(student.id)),
            loadingSkeleton: const AppDataTableSkeleton(rowCount: 5),
            dataBuilder: (certs) => AppDataTable<Certificate>(
              items: certs,
              idGetter: (c) => c.id,
              columns: certColumns,
              selectedIds: selectedCertIds,
              onSelectionChanged: (updated) {
                ref.read(selectedCertificateIdsProvider.notifier).state = updated;
              },
              selectionEnabled: canEdit,
              bulkActionsBuilder: canEdit
                  ? (ids) => [
                        AppButton(
                          label: 'Xóa đã chọn (${ids.length})',
                          icon: Icons.delete_outline,
                          variant: AppButtonVariant.destructive,
                          onPressed: () =>
                              _deleteCertificates(ids, student.id),
                        ),
                      ]
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Skeleton chi tiết: card thông tin + bảng chứng chỉ.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        AppSkeletonBox(height: 220, borderRadius: AppSpacing.xs),
        const SizedBox(height: AppSpacing.lg),
        AppSkeletonBox(height: 380, borderRadius: AppSpacing.xs),
      ],
    );
  }
}
