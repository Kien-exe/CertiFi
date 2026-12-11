// lib/core/utils/avatar_image.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';

/// Giới hạn byte ảnh trước khi encode base64.
/// Firestore document tối đa 1 MiB và base64 phình ~4/3,
/// nên giữ ảnh ≤600KB để `avatarUrl` (data URL) + các field khác nằm gọn trong doc.
const int maxAvatarBytes = 600 * 1024;

/// Encode ảnh thành Data URL (`data:image/jpeg;base64,...`) để lưu trực tiếp
/// vào field `avatarUrl` trên Firestore — thay thế Firebase Storage (yêu cầu Blaze).
String avatarDataUrl({
  required Uint8List bytes,
  required String mimeType,
}) {
  return 'data:${mimeType.toLowerCase()};base64,${base64Encode(bytes)}';
}

/// Trả về [ImageProvider] phù hợp: `MemoryImage` cho data URL, `NetworkImage`
/// cho URL http(s) thông thường (tương thích avatar cũ nếu có).
ImageProvider? avatarImageProvider(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('data:')) {
    final comma = url.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(url.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  return NetworkImage(url);
}
