// lib/features/users/presentation/widgets/user_form_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/modal_sheet_wrapper.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../domain/entities/app_user.dart';
import '../providers/user_providers.dart';

class UserFormDialog extends ConsumerStatefulWidget {
  final AppUser? initialUser;

  const UserFormDialog({super.key, this.initialUser});

  static Future<void> show(BuildContext context, {AppUser? initialUser}) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'UserFormDialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: AppDurations.medium, // 200ms
      pageBuilder: (_, __, ___) =>
          Center(child: UserFormDialog(initialUser: initialUser)),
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
  ConsumerState<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<UserFormDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _phoneCtrl;

  final _nameShake = ShakeController();
  final _emailShake = ShakeController();
  final _passShake = ShakeController();
  final _ageShake = ShakeController();
  final _phoneShake = ShakeController();

  late UserRole _role;
  late UserAccountStatus _status;
  bool _codeEdited =
      false; // User đã tự sửa mã NV -> không auto-ghi đè theo role

  String? _nameErr;
  String? _emailErr;
  String? _passErr;
  String? _ageErr;
  String? _phoneErr;
  bool _submitting = false;

  bool get _isEdit => widget.initialUser != null;

  String _rolePrefix(UserRole role) => switch (role) {
    UserRole.admin => 'ADM-',
    UserRole.manager => 'MGR-',
    UserRole.employee => 'EMP-',
  };

  /// Sinh mã NV tự động theo role + số thứ tự tiếp theo trong danh sách hiện có
  String _autoEmployeeCode(UserRole role) {
    final prefix = _rolePrefix(role);
    final users =
        ref.read(userListStreamProvider).valueOrNull ?? const <AppUser>[];
    var max = 0;
    for (final u in users) {
      if (u.employeeCode.startsWith(prefix)) {
        final n = int.tryParse(u.employeeCode.substring(prefix.length)) ?? 0;
        if (n > max) max = n;
      }
    }
    return '$prefix${(max + 1).toString().padLeft(4, '0')}';
  }

  @override
  void initState() {
    super.initState();
    final u = widget.initialUser;
    _role = u?.role ?? UserRole.employee;
    _codeCtrl = TextEditingController(
      text: u?.employeeCode ?? _autoEmployeeCode(_role),
    );
    _nameCtrl = TextEditingController(text: u?.fullName ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _passwordCtrl = TextEditingController();
    _ageCtrl = TextEditingController(text: u != null ? u.age.toString() : '');
    _phoneCtrl = TextEditingController(text: u?.phoneNumber ?? '');
    _status = u?.status ?? UserAccountStatus.normal;
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    String? nErr, eErr, pErr, aErr, phErr;

    if (_nameCtrl.text.trim().length < 2) {
      nErr = 'Họ tên tối thiểu 2 ký tự.';
    }
    if (!_isEdit) {
      final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(_emailCtrl.text.trim())) {
        eErr = 'Email không đúng định dạng.';
      }
      if (_passwordCtrl.text.length < 6) {
        pErr = 'Mật khẩu tối thiểu 6 ký tự.';
      }
    }
    final age = int.tryParse(_ageCtrl.text.trim());
    if (age == null || age < 18 || age > 80) {
      aErr = 'Tuổi hợp lệ từ 18 đến 80.';
    }
    if (!RegExp(r'^[0-9]{9,11}$').hasMatch(_phoneCtrl.text.trim())) {
      phErr = 'Số điện thoại gồm 9–11 chữ số.';
    }

    setState(() {
      _nameErr = nErr;
      _emailErr = eErr;
      _passErr = pErr;
      _ageErr = aErr;
      _phoneErr = phErr;
    });

    if (nErr != null) _nameShake.shake();
    if (eErr != null) _emailShake.shake();
    if (pErr != null) _passShake.shake();
    if (aErr != null) _ageShake.shake();
    if (phErr != null) _phoneShake.shake();

    return nErr == null &&
        eErr == null &&
        pErr == null &&
        aErr == null &&
        phErr == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _submitting = true);

    try {
      final user = AppUser(
        id: widget.initialUser?.id ?? '',
        employeeCode: _codeCtrl.text.trim(),
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        age: int.parse(_ageCtrl.text.trim()),
        phoneNumber: _phoneCtrl.text.trim(),
        role: _role,
        status: _status,
        avatarUrl: widget.initialUser?.avatarUrl ?? '',
        lastLoginAt: widget.initialUser?.lastLoginAt ?? DateTime.now(),
      );

      final ctrl = ref.read(userActionControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.updateUser(user);
      } else {
        await ctrl.createUser(user, password: _passwordCtrl.text);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        message: _isEdit
            ? 'Đã cập nhật thông tin người dùng.'
            : 'Đã tạo tài khoản mới thành công (phiên Admin giữ nguyên).',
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
      maxWidth: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEdit ? 'Chỉnh sửa người dùng' : 'Thêm người dùng mới',
            style: AppTypography.heading,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _codeCtrl,
            label: 'Mã nhân viên',
            isNumeric: true,
            enabled: !_submitting,
            onChanged: (_) => _codeEdited = true,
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
            label: 'Email đăng nhập',
            errorText: _emailErr,
            enabled: !_isEdit && !_submitting,
            keyboardType: TextInputType.emailAddress,
            shakeController: _emailShake,
          ),
          if (!_isEdit) ...[
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: _passwordCtrl,
              label: 'Mật khẩu khởi tạo',
              errorText: _passErr,
              obscureText: true,
              enabled: !_submitting,
              shakeController: _passShake,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _ageCtrl,
                  label: 'Tuổi',
                  errorText: _ageErr,
                  isNumeric: true, // JetBrains Mono tabular-nums
                  keyboardType: TextInputType.number,
                  enabled: !_submitting,
                  shakeController: _ageShake,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: AppTextField(
                  controller: _phoneCtrl,
                  label: 'Số điện thoại',
                  errorText: _phoneErr,
                  isNumeric: true, // JetBrains Mono tabular-nums
                  keyboardType: TextInputType.phone,
                  enabled: !_submitting,
                  shakeController: _phoneShake,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<UserRole>(
                  value: _role,
                  decoration: const InputDecoration(labelText: 'Vai trò'),
                  items: UserRole.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: _submitting
                      ? null
                      : (v) {
                          if (v == null) return;
                          setState(() {
                            _role = v;
                            // Đổi role -> tự sinh lại mã NV theo prefix role
                            // (chỉ khi tạo mới và user chưa tự sửa mã)
                            if (!_isEdit && !_codeEdited) {
                              _codeCtrl.text = _autoEmployeeCode(v);
                            }
                          });
                        },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DropdownButtonFormField<UserAccountStatus>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Trạng thái'),
                  items: const [
                    DropdownMenuItem(
                      value: UserAccountStatus.normal,
                      child: Text('Normal'),
                    ),
                    DropdownMenuItem(
                      value: UserAccountStatus.locked,
                      child: Text('Locked'),
                    ),
                  ],
                  onChanged: _submitting
                      ? null
                      : (v) {
                          if (v != null) setState(() => _status = v);
                        },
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
                label: _isEdit ? 'Lưu thay đổi' : 'Tạo tài khoản',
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
