// lib/features/profile/data/repositories/firebase_profile_repository.dart
import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/avatar_image.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  final FirebaseFirestore _firestore;
  final fb_auth.FirebaseAuth _auth;

  const FirebaseProfileRepository(
    this._firestore,
    this._auth,
  );

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection('users');

  @override
  Stream<UserProfile?> watchMyProfile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream<UserProfile?>.value(null);

    return _usersCol.doc(uid).snapshots().asyncMap((doc) async {
      if (!doc.exists || doc.data() == null) return null;
      final data = doc.data()!;

      // Đọc 20 phiên đăng nhập gần nhất của bản thân
      final historySnap = await _usersCol
          .doc(uid)
          .collection('login_history')
          .orderBy('signedInAt', descending: true)
          .limit(20)
          .get();

      final logins = historySnap.docs.map((h) {
        final hData = h.data();
        final ts = hData['signedInAt'];
        final signedInAt = ts is Timestamp
            ? ts.toDate()
            : (DateTime.tryParse(ts?.toString() ?? '') ?? DateTime.now());
        return LoginActivity(
          id: h.id,
          deviceName: (hData['deviceName'] as String?) ?? 'Mobile Device',
          ipAddress: (hData['platform'] as String?)?.toUpperCase() ?? 'MOBILE',
          location: (hData['isWeb'] == true) ? 'Web Browser' : 'Mobile App',
          signedInAt: signedInAt,
        );
      }).toList();

      final parsedRole = switch ((data['role'] as String?)?.toLowerCase()) {
        'admin' => UserRole.admin,
        'manager' => UserRole.manager,
        _ => UserRole.employee,
      };

      DateTime parseDate(dynamic raw) {
        if (raw is Timestamp) return raw.toDate();
        return DateTime.tryParse(raw?.toString() ?? '') ?? DateTime.now();
      }

      return UserProfile(
        uid: doc.id,
        employeeCode: (data['employeeCode'] as String?) ?? 'N/A',
        fullName: (data['fullName'] as String?) ?? '',
        email: (data['email'] as String?) ?? '',
        age: (data['age'] as num?)?.toInt() ?? 18,
        phoneNumber: (data['phoneNumber'] as String?) ?? '',
        department: (data['department'] as String?) ?? 'Phòng Đào tạo',
        role: parsedRole,
        avatarUrl: (data['avatarUrl'] as String?) ?? '',
        createdAt: parseDate(data['createdAt']),
        lastLoginAt: parseDate(data['lastLoginAt']),
        recentLogins: logins,
      );
    }).handleError((Object e) {
      if (e is FirebaseException) {
        if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
          throw const AppFailure.network();
        }
        throw AppFailure.unknown(
          message: 'Lỗi tải hồ sơ cá nhân (${e.code}).',
          rawError: e,
        );
      }
      throw AppFailure.unknown(rawError: e);
    });
  }

  /// Encode avatar thành Data URL base64 và cập nhật duy nhất trường `avatarUrl`
  /// trên `users/{uid}` — tương thích chặt với Firestore Security Rules của Employee.
  /// (Firebase Storage yêu cầu gói Blaze nên lưu trực tiếp trong Firestore.)
  @override
  Future<String> updateMyAvatar({
    required Uint8List imageBytes,
    required String mimeType,
    void Function(double progress)? onProgress,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const AppFailure.permissionDenied(
        message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }

    final normalizedMime = mimeType.toLowerCase();
    const allowedMimes = {'image/jpeg', 'image/jpg', 'image/png', 'image/webp'};
    if (!allowedMimes.contains(normalizedMime)) {
      throw const AppFailure.validation(
        field: 'Ảnh đại diện',
        message: 'Chỉ hỗ trợ định dạng ảnh JPG, PNG hoặc WEBP.',
      );
    }
    if (imageBytes.isEmpty || imageBytes.lengthInBytes > maxAvatarBytes) {
      throw const AppFailure.validation(
        field: 'Dung lượng ảnh',
        message: 'Ảnh vượt quá giới hạn cho phép. Vui lòng chọn ảnh nhỏ hơn.',
      );
    }

    final avatarUrl = avatarDataUrl(bytes: imageBytes, mimeType: normalizedMime);
    onProgress?.call(0.6);

    try {
      // Chỉ gửi `avatarUrl` và `updatedAt` — không chạm `role` hay `status`
      await _usersCol.doc(currentUser.uid).update({
        'avatarUrl': avatarUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      onProgress?.call(1.0);

      // Đồng bộ photoURL trên FirebaseAuth (không chặn luồng nếu lỗi phụ)
      try {
        await currentUser.updatePhotoURL(avatarUrl);
      } catch (_) {}

      return avatarUrl;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AppFailure.permissionDenied(
          message: 'Không có quyền cập nhật ảnh đại diện trên hồ sơ.',
        );
      }
      if (e.code == 'unavailable') {
        throw const AppFailure.network();
      }
      throw AppFailure.unknown(
        message: 'Đã tải ảnh lên nhưng lỗi cập nhật hồ sơ (${e.code}).',
        rawError: e,
      );
    }
  }

  @override
  Future<void> revokeLoginSessions(Set<String> sessionIds) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || sessionIds.isEmpty) return;

    final batch = _firestore.batch();
    for (final id in sessionIds) {
      batch.delete(_usersCol.doc(uid).collection('login_history').doc(id));
    }
    await batch.commit();
  }
}
