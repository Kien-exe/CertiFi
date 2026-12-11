// lib/features/auth/data/repositories/firebase_auth_repository.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_dto.dart';

class FirebaseAuthRepository implements AuthRepository {
  final fb_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  const FirebaseAuthRepository(this._firebaseAuth, this._firestore);

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection('users');

  /// Lắng nghe phiên đăng nhập Realtime kết hợp tài liệu `users/{uid}` trên Firestore.
  /// Nếu Admin khóa tài khoản (`status = locked`) từ xa, phiên sẽ tự động bị đăng xuất.
  @override
  Stream<AuthSession?> watchAuthState() {
    return _firebaseAuth.authStateChanges().asyncExpand((fbUser) {
      if (fbUser == null) {
        return Stream<AuthSession?>.value(null);
      }
      return _usersCol.doc(fbUser.uid).snapshots().asyncMap((snapshot) async {
        if (!snapshot.exists) {
          await _firebaseAuth.signOut();
          return null;
        }
        final session = AuthUserDto.fromFirestore(snapshot).toDomain();
        if (session.isLocked) {
          await _firebaseAuth.signOut();
          throw const AppFailure.permissionDenied(
            message:
                'Tài khoản của bạn đã bị khóa bởi Quản trị viên. Vui lòng liên hệ phòng đào tạo.',
          );
        }
        return session;
      });
    });
  }

  @override
  Future<AuthSession?> getCurrentSession() async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser == null) return null;

      final doc = await _usersCol.doc(fbUser.uid).get();
      if (!doc.exists) {
        await _firebaseAuth.signOut();
        return null;
      }

      final session = AuthUserDto.fromFirestore(doc).toDomain();
      if (session.isLocked) {
        await _firebaseAuth.signOut();
        throw const AppFailure.permissionDenied(
          message: 'Tài khoản này đang bị khóa và không thể truy cập hệ thống.',
        );
      }
      return session;
    } on AppFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    } catch (e) {
      throw AppFailure.unknown(rawError: e);
    }
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AppFailure.unknown(
          message: 'Không nhận được định danh người dùng từ máy chủ xác thực.',
        );
      }

      final doc = await _usersCol.doc(uid).get();
      if (!doc.exists) {
        // Ngăn tình trạng có Auth nhưng chưa có hồ sơ phân quyền trên Firestore
        await _firebaseAuth.signOut();
        throw const AppFailure.permissionDenied(
          message:
              'Tài khoản chưa được cấp hồ sơ phân quyền trên hệ thống. Liên hệ Admin.',
        );
      }

      final session = AuthUserDto.fromFirestore(doc).toDomain();
      if (session.isLocked) {
        await _firebaseAuth.signOut();
        throw const AppFailure.permissionDenied(
          message: 'Tài khoản của bạn đã bị khóa. Không thể đăng nhập.',
        );
      }

      // Ghi nhận lịch sử đăng nhập phục vụ tính năng "View Login History of a User"
      await _recordLoginHistory(uid);

      return session.copyWith(signedInAt: DateTime.now());
    } on AppFailure {
      rethrow;
    } on fb_auth.FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    } catch (e) {
      throw AppFailure.unknown(rawError: e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AppFailure.unknown(
        message: 'Không thể đăng xuất lúc này. Vui lòng thử lại.',
        rawError: e,
      );
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw const AppFailure.permissionDenied(
          message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      }

      final cred = fb_auth.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
    } on fb_auth.FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } catch (e) {
      throw AppFailure.unknown(rawError: e);
    }
  }

  Future<void> _recordLoginHistory(String uid) async {
    final now = FieldValue.serverTimestamp();
    final batch = _firestore.batch();

    final userRef = _usersCol.doc(uid);
    final historyRef = userRef.collection('login_history').doc();

    batch.update(userRef, {'lastLoginAt': now});
    batch.set(historyRef, {
      'signedInAt': now,
      'platform': defaultTargetPlatform.name,
      'isWeb': kIsWeb,
      'deviceName': kIsWeb
          ? 'Web Browser'
          : 'Mobile (${defaultTargetPlatform.name.toUpperCase()})',
    });

    // Không làm gián đoạn luồng đăng nhập nếu ghi log phụ gặp lỗi mạng thoáng qua
    try {
      await batch.commit();
    } catch (_) {}
  }

  AppFailure _mapAuthError(fb_auth.FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' =>
        const AppFailure.validation(
          field: 'Xác thực',
          message: 'Email hoặc mật khẩu không chính xác.',
        ),
      'user-disabled' => const AppFailure.permissionDenied(
          message: 'Tài khoản đã bị vô hiệu hóa trên hệ thống xác thực.',
        ),
      'too-many-requests' => const AppFailure.conflict(
          message:
              'Đăng nhập thất bại quá nhiều lần. Vui lòng thử lại sau ít phút.',
        ),
      'network-request-failed' => const AppFailure.network(),
      _ => AppFailure.unknown(
          message: 'Lỗi đăng nhập (${e.code}). Vui lòng thử lại.',
          rawError: e,
        ),
    };
  }

  AppFailure _mapFirestoreError(FirebaseException e) {
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
      return const AppFailure.network();
    }
    if (e.code == 'permission-denied') {
      return const AppFailure.permissionDenied();
    }
    return AppFailure.unknown(
      message: 'Lỗi truy xuất hồ sơ người dùng từ Firestore (${e.code}).',
      rawError: e,
    );
  }
}
