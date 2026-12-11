// lib/features/students/presentation/widgets/student_form_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/academic_options.dart';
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
import '../../domain/entities/student.dart';
import '../providers/student_providers.dart';

class StudentFormDialog extends ConsumerStatefulWidget {
  final Student? initialStudent;

  const StudentFormDialog({super.key, this.initialStudent});

  static Future<void> show(BuildContext context, {Student? initialStudent}) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'StudentFormDialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: AppDurations.medium, // 200ms
      pageBuilder: (_, __, ___) =>
          Center(child: StudentFormDialog(initialStudent: initialStudent)),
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
  ConsumerState<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends ConsumerState<StudentFormDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _gpaCtrl;

  final _codeShake = ShakeController();
  final _nameShake = ShakeController();
  final _emailShake = ShakeController();
  final _gpaShake = ShakeController();

  late String _major;
  late String _className;
  late DateTime _dob;
  late DateTime _enrolledAt;

  String? _codeErr;
  String? _nameErr;
  String? _emailErr;
  String? _gpaErr;
  bool _submitting = false;

  bool get _isEdit => widget.initialStudent != null;

  @override
  void initState() {
    super.initState();
    final s = widget.initialStudent;
    _codeCtrl = TextEditingController(text: s?.studentCode ?? '');
    _nameCtrl = TextEditingController(text: s?.fullName ?? '');
    _emailCtrl = TextEditingController(text: s?.email ?? '');
    _gpaCtrl = TextEditingController(
      text: s != null ? s.gpa.toStringAsFixed(2) : '',
    );

    final validMajors = AcademicOptions.majors;
    _major = (s != null && validMajors.contains(s.major))
        ? s.major
        : validMajors.first;

    final validClasses = AcademicOptions.classesFor(_major);
    _className = (s != null && validClasses.contains(s.className))
        ? s.className
        : validClasses.first;

    _dob = s?.dateOfBirth ?? DateTime(2004, 5, 15);
    _enrolledAt = s?.enrolledAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _gpaCtrl.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age.clamp(16, 80);
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _pickDate({
    required DateTime current,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) {
      setState(() => onSelected(picked));
    }
  }

  bool _validate() {
    String? cErr, nErr, eErr, gErr;

    final code = _codeCtrl.text.trim();
    if (!RegExp(r'^[A-Za-z0-9\-]{4,16}$').hasMatch(code)) {
      cErr = 'Mã SV gồm 4–16 ký tự chữ/số (VD: 52200101).';
    }
    if (_nameCtrl.text.trim().length < 2) {
      nErr = 'Họ tên tối thiểu 2 ký tự.';
    }
    if (!RegExp(
      r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
    ).hasMatch(_emailCtrl.text.trim())) {
      eErr = 'Định dạng email không hợp lệ.';
    }
    final gpa = double.tryParse(_gpaCtrl.text.trim().replaceAll(',', '.'));
    if (gpa == null || gpa < 0.0 || gpa > 4.0) {
      gErr = 'GPA hợp lệ từ 0.00 đến 4.00.';
    }

    setState(() {
      _codeErr = cErr;
      _nameErr = nErr;
      _emailErr = eErr;
      _gpaErr = gErr;
    });

    if (cErr != null) _codeShake.shake();
    if (nErr != null) _nameShake.shake();
    if (eErr != null) _emailShake.shake();
    if (gErr != null) _gpaShake.shake();

    return cErr == null && nErr == null && eErr == null && gErr == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _submitting = true);

    try {
      final gpaVal = double.parse(_gpaCtrl.text.trim().replaceAll(',', '.'));
      final student = Student(
        id: widget.initialStudent?.id ?? '',
        studentCode: _codeCtrl.text.trim().toUpperCase(),
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        major: _major,
        className: _className,
        dateOfBirth: _dob,
        age: _calculateAge(_dob),
        gpa: gpaVal,
        certificateCount: widget.initialStudent?.certificateCount ?? 0,
        enrolledAt: _enrolledAt,
      );

      final ctrl = ref.read(studentActionControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.updateStudent(student);
      } else {
        await ctrl.createStudent(student);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        message: _isEdit
            ? 'Đã cập nhật hồ sơ sinh viên thành công.'
            : 'Đã thêm sinh viên mới thành công.',
        type: ToastType.success,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      // Nếu lỗi trùng mã SV -> đánh dấu đỏ ô Mã SV và rung Shake 150ms
      if (f is ConflictFailure) {
        setState(() => _codeErr = f.userMessage);
        _codeShake.shake();
      }
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final classOptions = AcademicOptions.classesFor(_major);

    return ResponsiveModalFrame(
      maxWidth: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEdit ? 'Chỉnh sửa hồ sơ sinh viên' : 'Thêm sinh viên mới',
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _codeCtrl,
                  label: 'Mã sinh viên',
                  hintText: '52200101',
                  errorText: _codeErr,
                  isNumeric: true, // JetBrains Mono tabular-nums
                  enabled: !_submitting,
                  shakeController: _codeShake,
                  onChanged: (_) {
                    if (_codeErr != null) setState(() => _codeErr = null);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: _gpaCtrl,
                  label: 'GPA (Thang 4.00)',
                  hintText: '3.65',
                  errorText: _gpaErr,
                  isNumeric: true, // JetBrains Mono tabular-nums
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  enabled: !_submitting,
                  shakeController: _gpaShake,
                  onChanged: (_) {
                    if (_gpaErr != null) setState(() => _gpaErr = null);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _nameCtrl,
            label: 'Họ và tên',
            errorText: _nameErr,
            enabled: !_submitting,
            shakeController: _nameShake,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _emailCtrl,
            label: 'Email sinh viên',
            errorText: _emailErr,
            keyboardType: TextInputType.emailAddress,
            enabled: !_submitting,
            shakeController: _emailShake,
          ),
          const SizedBox(height: AppSpacing.sm),

          // Dropdown Ngành & Lớp phụ thuộc nhau (đổi Ngành tự reset Lớp hợp lệ)
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: _major,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Ngành học'),
                  items: AcademicOptions.majors
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _submitting
                      ? null
                      : (val) {
                          if (val == null) return;
                          setState(() {
                            _major = val;
                            _className = AcademicOptions.classesFor(val).first;
                          });
                        },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  // Key theo Ngành: đổi Ngành -> widget rebuild, Lớp tự
                  // hiển thị giá trị initialValue mới (tránh kẹt giá trị cũ)
                  key: ValueKey('class-$_major'),
                  initialValue: _className,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Lớp'),
                  items: classOptions
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: AppTypography.monoBody),
                        ),
                      )
                      .toList(),
                  onChanged: _submitting
                      ? null
                      : (val) {
                          if (val != null) setState(() => _className = val);
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Date Pickers (Ngày sinh & Ngày nhập học) hiển thị bằng JetBrains Mono tabular-nums
          Row(
            children: [
              Expanded(
                child: _DatePickerTile(
                  label: 'Ngày sinh (${_calculateAge(_dob)} tuổi)',
                  value: _formatDate(_dob),
                  enabled: !_submitting,
                  onTap: () => _pickDate(
                    current: _dob,
                    firstDate: DateTime(1960),
                    lastDate: DateTime(DateTime.now().year - 16, 12, 31),
                    onSelected: (d) => _dob = d,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DatePickerTile(
                  label: 'Ngày nhập học',
                  value: _formatDate(_enrolledAt),
                  enabled: !_submitting,
                  onTap: () => _pickDate(
                    current: _enrolledAt,
                    firstDate: DateTime(2015),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    onSelected: (d) => _enrolledAt = d,
                  ),
                ),
              ),
            ],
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
                label: _isEdit ? 'Lưu thay đổi' : 'Thêm sinh viên',
                icon: _isEdit ? Icons.save_outlined : Icons.check,
                isLoading: _submitting, // Skeleton bar, cấm Spinner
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
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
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
                Text(value, style: AppTypography.monoBody),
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
