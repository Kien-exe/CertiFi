// lib/features/certificates/presentation/widgets/certificate_form_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/modal_sheet_wrapper.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../../domain/entities/certificate.dart';
import '../providers/certificate_providers.dart';

/// Dialog thêm/sửa chứng chỉ trong sub-collection `students/{studentId}/certificates`.
/// Tự gọi [certificateActionControllerProvider] và pop khi thành công.
class CertificateFormDialog extends ConsumerStatefulWidget {
  final String studentId;
  final String studentCode;
  final String studentName;
  final Certificate? initialCertificate;

  const CertificateFormDialog({
    super.key,
    required this.studentId,
    required this.studentCode,
    required this.studentName,
    this.initialCertificate,
  });

  static Future<void> show(
    BuildContext context, {
    required String studentId,
    required String studentCode,
    required String studentName,
    Certificate? initialCertificate,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'CertificateFormDialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: AppDurations.medium, // 200ms
      pageBuilder: (_, __, ___) => Center(
        child: CertificateFormDialog(
          studentId: studentId,
          studentCode: studentCode,
          studentName: studentName,
          initialCertificate: initialCertificate,
        ),
      ),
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
  ConsumerState<CertificateFormDialog> createState() =>
      _CertificateFormDialogState();
}

class _CertificateFormDialogState extends ConsumerState<CertificateFormDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _issuerCtrl;
  late final TextEditingController _scoreCtrl;

  final _codeShake = ShakeController();
  final _titleShake = ShakeController();
  final _issuerShake = ShakeController();
  final _scoreShake = ShakeController();

  late CertificateStatus _status;
  late DateTime _issuedAt;
  DateTime? _expiredAt;
  bool _noExpiry = true;
  bool _submitting = false;

  String? _codeErr;
  String? _titleErr;
  String? _issuerErr;
  String? _scoreErr;

  bool get _isEdit => widget.initialCertificate != null;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCertificate;
    _codeCtrl = TextEditingController(text: c?.certificateCode ?? '');
    _titleCtrl = TextEditingController(text: c?.title ?? '');
    _issuerCtrl = TextEditingController(text: c?.issuer ?? '');
    _scoreCtrl = TextEditingController(
      text: c != null ? c.score.toStringAsFixed(2) : '',
    );
    _status = c?.status ?? CertificateStatus.valid;
    _issuedAt = c?.issuedAt ?? DateTime.now();
    _expiredAt = c?.expiredAt;
    _noExpiry = c?.expiredAt == null;
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _issuerCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  bool _validate() {
    String? cErr, tErr, iErr, sErr;

    if (_codeCtrl.text.trim().length < 3) {
      cErr = 'Mã chứng chỉ tối thiểu 3 ký tự.';
    }
    if (_titleCtrl.text.trim().length < 3) {
      tErr = 'Tên chứng chỉ tối thiểu 3 ký tự.';
    }
    if (_issuerCtrl.text.trim().length < 2) {
      iErr = 'Đơn vị cấp tối thiểu 2 ký tự.';
    }
    final score = double.tryParse(_scoreCtrl.text.trim().replaceAll(',', '.'));
    if (score == null || score < 0.0 || score > 10.0) {
      sErr = 'Điểm hợp lệ từ 0.00 đến 10.00.';
    }
    if (!_noExpiry && _expiredAt != null && _expiredAt!.isBefore(_issuedAt)) {
      sErr ??= 'Ngày hết hạn phải sau ngày cấp.';
    }

    setState(() {
      _codeErr = cErr;
      _titleErr = tErr;
      _issuerErr = iErr;
      _scoreErr = sErr;
    });

    if (cErr != null) _codeShake.shake();
    if (tErr != null) _titleShake.shake();
    if (iErr != null) _issuerShake.shake();
    if (sErr != null) _scoreShake.shake();

    return cErr == null && tErr == null && iErr == null && sErr == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _submitting = true);

    try {
      final score = double.parse(_scoreCtrl.text.trim().replaceAll(',', '.'));
      final cert = Certificate(
        id: widget.initialCertificate?.id ?? '',
        certificateCode: _codeCtrl.text.trim().toUpperCase(),
        studentCode: widget.studentCode,
        studentId: widget.studentId,
        studentName: widget.studentName,
        title: _titleCtrl.text.trim(),
        issuer: _issuerCtrl.text.trim(),
        score: score,
        status: _status,
        issuedAt: _issuedAt,
        expiredAt: _noExpiry ? null : _expiredAt,
      );

      final ctrl = ref.read(certificateActionControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.updateCertificate(widget.studentId, cert);
      } else {
        await ctrl.createCertificate(widget.studentId, cert);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        message: _isEdit
            ? 'Đã cập nhật chứng chỉ thành công.'
            : 'Đã cấp chứng chỉ mới thành công.',
        type: ToastType.success,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveModalFrame(
      maxWidth: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEdit ? 'Chỉnh sửa chứng chỉ' : 'Cấp chứng chỉ mới',
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Sinh viên: ${widget.studentName} (${widget.studentCode})',
            style: AppTypography.small.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppTextField(
                  controller: _codeCtrl,
                  label: 'Mã chứng chỉ',
                  hintText: 'CC-2025-001',
                  errorText: _codeErr,
                  isNumeric: true,
                  enabled: !_submitting,
                  shakeController: _codeShake,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: _scoreCtrl,
                  label: 'Điểm số',
                  hintText: '8.50',
                  errorText: _scoreErr,
                  isNumeric: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  enabled: !_submitting,
                  shakeController: _scoreShake,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _titleCtrl,
            label: 'Tên chứng chỉ',
            hintText: 'IELTS 7.0, TOEIC 800...',
            errorText: _titleErr,
            enabled: !_submitting,
            shakeController: _titleShake,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _issuerCtrl,
            label: 'Đơn vị cấp',
            hintText: 'British Council, TOEIC...',
            errorText: _issuerErr,
            enabled: !_submitting,
            shakeController: _issuerShake,
          ),
          const SizedBox(height: AppSpacing.sm),

          // Trạng thái + ngày cấp/hết hạn
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<CertificateStatus>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Trạng thái'),
                  items: const [
                    DropdownMenuItem(
                      value: CertificateStatus.valid,
                      child: Text('Còn hiệu lực'),
                    ),
                    DropdownMenuItem(
                      value: CertificateStatus.expired,
                      child: Text('Hết hạn'),
                    ),
                    DropdownMenuItem(
                      value: CertificateStatus.revoked,
                      child: Text('Đã thu hồi'),
                    ),
                  ],
                  onChanged: _submitting
                      ? null
                      : (v) => setState(() => _status = v ?? _status),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _DatePickerTile(
                  label: 'Ngày cấp',
                  value: _formatDate(_issuedAt),
                  enabled: !_submitting,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _issuedAt,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => _issuedAt = picked);
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DatePickerTile(
                  label: 'Ngày hết hạn',
                  value: _noExpiry
                      ? 'Vô thời hạn'
                      : _formatDate(_expiredAt ?? _issuedAt),
                  enabled: !_submitting && !_noExpiry,
                  onTap: _noExpiry
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate:
                                _expiredAt ??
                                _issuedAt.add(const Duration(days: 365)),
                            firstDate: _issuedAt,
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() => _expiredAt = picked);
                          }
                        },
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Vô thời hạn', style: AppTypography.body),
            value: _noExpiry,
            onChanged: _submitting
                ? null
                : (v) => setState(() {
                    _noExpiry = v;
                    if (v) _expiredAt = null;
                  }),
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: 'Hủy',
                variant: AppButtonVariant.outlined,
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppButton(
                label: _isEdit ? 'Lưu thay đổi' : 'Cấp chứng chỉ',
                icon: _isEdit ? Icons.save_outlined : Icons.check,
                isLoading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final bool enabled;
  final VoidCallback? onTap;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.smallMedium),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.monoBody,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
