// lib/features/profile/presentation/widgets/avatar_picker_sheet.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../../../../core/utils/avatar_image.dart';
import '../providers/profile_providers.dart';

class AvatarPickerSheet extends ConsumerStatefulWidget {
  final String currentAvatarUrl;
  final String displayName;

  const AvatarPickerSheet({
    super.key,
    required this.currentAvatarUrl,
    required this.displayName,
  });

  /// Mở Bottom Sheet mượt trong 200ms (đạt chuẩn 150ms–250ms)
  static Future<void> show(
    BuildContext context, {
    required String currentAvatarUrl,
    required String displayName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: null,
      builder: (_) => AvatarPickerSheet(
        currentAvatarUrl: currentAvatarUrl,
        displayName: displayName,
      ),
    );
  }

  @override
  ConsumerState<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends ConsumerState<AvatarPickerSheet> {
  final ImagePicker _picker = ImagePicker();
  final ShakeController _errorShake = ShakeController();

  Uint8List? _previewBytes;
  String _mimeType = 'image/jpeg';
  String? _validationError;
  bool _isUploading = false;
  double? _uploadProgress;

  String _formatKb(int bytes) {
    final kb = bytes / 1024;
    if (kb >= 1024) {
      return '${(kb / 1024).toStringAsFixed(2)} MB';
    }
    return '${kb.toStringAsFixed(1)} KB';
  }

  String _inferMime(String pathOrName) {
    final lower = pathOrName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isUploading) return;
    setState(() => _validationError = null);

    try {
      // Nén ảnh ngay tại nguồn: tối đa 512x512, chất lượng 75% giúp tải cực nhanh
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      // Người dùng bấm Hủy chọn ảnh -> không báo lỗi
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.lengthInBytes > maxAvatarBytes) {
        setState(() {
          _validationError =
              'Ảnh vượt quá 2.00 MB (${_formatKb(bytes.lengthInBytes)}). Vui lòng chọn ảnh nhỏ hơn.';
        });
        _errorShake.shake(); // Rung 150ms báo lỗi validation
        return;
      }

      setState(() {
        _previewBytes = bytes;
        _mimeType = picked.mimeType ?? _inferMime(picked.name);
        _validationError = null;
      });
    } on PlatformException catch (e) {
      final msg = e.code == 'camera_access_denied' ||
              e.code == 'photo_access_denied'
          ? 'Ứng dụng chưa được cấp quyền truy cập Camera/Thư viện ảnh trong Cài đặt.'
          : 'Không thể mở nguồn ảnh (${e.code}).';
      setState(() => _validationError = msg);
      _errorShake.shake();
    } catch (e) {
      // Hiện chi tiết lỗi thật để debug (web thường lỗi readAsBytes)
      debugPrint('AvatarPickerSheet pickImage error: $e');
      setState(() {
        _validationError =
            'Không thể đọc tệp ảnh đã chọn (${e.runtimeType}). Vui lòng thử lại.';
      });
      _errorShake.shake();
    }
  }

  Future<void> _confirmUpload() async {
    if (_previewBytes == null || _isUploading) return;
    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
      _validationError = null;
    });

    try {
      await ref.read(avatarUploadControllerProvider.notifier).uploadAvatar(
            bytes: _previewBytes!,
            mimeType: _mimeType,
            onProgress: (p) {
              if (mounted) setState(() => _uploadProgress = p);
            },
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        message: 'Đã cập nhật ảnh đại diện thành công.',
        type: ToastType.success,
      );
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() => _validationError = f.userMessage);
      _errorShake.shake();
      AppToast.show(context, message: f.userMessage, type: ToastType.error);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider? activeImage = _previewBytes != null
        ? MemoryImage(_previewBytes!)
        : (widget.currentAvatarUrl.isNotEmpty
            ? NetworkImage(widget.currentAvatarUrl)
            : null);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Đổi ảnh đại diện', style: AppTypography.heading),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed:
                      _isUploading ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Khu vực Preview ảnh tròn
            Center(
              child: AnimatedContainer(
                duration: AppDurations.fast, // 150ms
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _previewBytes != null
                        ? AppColors.primary
                        : AppColors.border,
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: AppColors.primaryContainer,
                  backgroundImage: activeImage,
                  child: activeImage == null
                      ? Text(
                          widget.displayName.isNotEmpty
                              ? widget.displayName[0].toUpperCase()
                              : '?',
                          style: AppTypography.headingLarge.copyWith(
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
              ),
            ),

            if (_previewBytes != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: Text(
                  'Dung lượng sau nén: ${_formatKb(_previewBytes!.lengthInBytes)}',
                  style: AppTypography.monoSmall, // JetBrains Mono tabular-nums
                ),
              ),
            ],

            if (_validationError != null) ...[
              const SizedBox(height: AppSpacing.sm),
              ShakeWidget(
                controller: _errorShake,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Text(
                    _validationError!,
                    style: AppTypography.smallMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Hai nút chọn nguồn ảnh: Gallery & Camera
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Thư viện ảnh',
                    icon: Icons.photo_library_outlined,
                    variant: AppButtonVariant.outlined,
                    fullWidth: true,
                    onPressed: _isUploading
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                  ),
                ),
                if (!kIsWeb) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Chụp ảnh',
                      icon: Icons.photo_camera_outlined,
                      variant: AppButtonVariant.outlined,
                      fullWidth: true,
                      onPressed: _isUploading
                          ? null
                          : () => _pickImage(ImageSource.camera),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Thanh tiến độ upload thật (snapshotEvents) + nút Lưu.
            // Custom determinate bar — không dùng LinearProgressIndicator
            // (Global Rule: cấm ProgressIndicator widget trong lib/).
            if (_isUploading && _uploadProgress != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 6,
                  color: AppColors.border,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (_uploadProgress ?? 0).clamp(0.0, 1.0),
                    child: Container(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Đang tải ảnh lên... ${(_uploadProgress! * 100).toStringAsFixed(0)}%',
                style: AppTypography.monoSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],

            // Nút Lưu (dùng Skeleton loading bar trong AppButton, Cấm Spinner)
            AppButton(
              label: 'Lưu ảnh đại diện',
              icon: Icons.cloud_upload_outlined,
              fullWidth: true,
              isLoading: _isUploading,
              onPressed: _previewBytes != null ? _confirmUpload : null,
            ),
          ],
        ),
      ),
    );
  }
}
