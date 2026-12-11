// lib/features/auth/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailShake = ShakeController();
  final _passwordShake = ShakeController();

  String? _emailError;
  String? _passwordError;

  static final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _validateForm() {
    String? emailErr;
    String? passErr;

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty) {
      emailErr = 'Vui lòng nhập email công vụ.';
    } else if (!_emailRegex.hasMatch(email)) {
      emailErr = 'Định dạng email không hợp lệ.';
    }

    if (password.isEmpty) {
      passErr = 'Vui lòng nhập mật khẩu.';
    } else if (password.length < 6) {
      passErr = 'Mật khẩu phải có tối thiểu 6 ký tự.';
    }

    setState(() {
      _emailError = emailErr;
      _passwordError = passErr;
    });

    if (emailErr != null) _emailShake.shake();
    if (passErr != null) _passwordShake.shake();

    return emailErr == null && passErr == null;
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    if (!_validateForm()) return;

    final success = await ref.read(authControllerProvider.notifier).signIn(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );

    if (!mounted) return;

    if (success) {
      AppToast.show(
        context,
        message: 'Đăng nhập thành công.',
        type: ToastType.success,
      );
      widget.onLoginSuccess();
    } else {
      final err = ref.read(authControllerProvider).error;
      final message = err is AppFailure
          ? err.userMessage
          : 'Email hoặc mật khẩu không chính xác. Vui lòng thử lại.';
      _passwordShake.shake();
      AppToast.show(context, message: message, type: ToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isSubmitting = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LoadingOverlay(
        isLoading: isSubmitting,
        message: 'Đang xác thực tài khoản...',
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppSpacing.xs),
                          ),
                          child: const Icon(
                            Icons.school,
                            color: AppColors.onPrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text('CertiFi', style: AppTypography.heading),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Đăng nhập hệ thống', style: AppTypography.headingLarge),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Sử dụng tài khoản nội bộ được cấp để quản lý hồ sơ sinh viên.',
                      style: AppTypography.small,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _emailCtrl,
                      label: 'Email',
                      hintText: 'admin@university.edu.vn',
                      errorText: _emailError,
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !isSubmitting,
                      shakeController: _emailShake,
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _passwordCtrl,
                      label: 'Mật khẩu',
                      hintText: 'Nhập mật khẩu',
                      errorText: _passwordError,
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      enabled: !isSubmitting,
                      shakeController: _passwordShake,
                      onSubmitted: (_) => _handleSubmit(),
                      onChanged: (_) {
                        if (_passwordError != null) {
                          setState(() => _passwordError = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Đăng nhập',
                      icon: Icons.login,
                      fullWidth: true,
                      isLoading: isSubmitting,
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
