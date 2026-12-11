// lib/features/users/data/repositories/firebase_user_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/utils/search_text.dart';
import '../../../auth/domain/entities/auth_session.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_login_record.dart';
import '../../domain/repositories/user_repository.dart';

class FirebaseUserRepository implements UserRepository {
  final FirebaseFirestore _firestore;
  final fb_auth.FirebaseAuth _primaryAuth;

  const FirebaseUserRepository(this._firestore, this._primaryAuth);

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection('users');

  String? get _currentAdminUid => _primaryAuth.currentUser?.uid;

  @override
  Stream<List<AppUser>> watchUsers({
    String? searchQuery,
    UserRole? roleFilter,
    UserAccountStatus? statusFilter,
  }) {
    // Lọc `isDeleted` ở client thay vì server-side `.where()` để doc cũ
    // chưa có field `isDeleted` vẫn hiển thị (tránh mất data hiện có).
    return _usersCol.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map(_mapDocToUser)
          .where((user) {
            if (user.isDeleted) return false;
            if (roleFilter != null && user.role != roleFilter) return false;
            if (statusFilter != null && user.status != statusFilter) {
              return false;
            }
            if (searchQuery != null && searchQuery.trim().isNotEmpty) {
              return matchesSearchText(user.fullName, searchQuery) ||
                  matchesSearchText(user.email, searchQuery) ||
                  matchesSearchText(user.employeeCode, searchQuery) ||
                  matchesSearchText(user.phoneNumber, searchQuery);
            }
            return true;
          })
          .toList()
        ..sort((a, b) => a.employeeCode.compareTo(b.employeeCode));

      return list;
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  @override
  Stream<List<UserLoginRecord>> watchLoginHistory(
    String userId, {
    int limit = 50,
  }) {
    return _usersCol
        .doc(userId)
        .collection('login_history')
        .orderBy('signedInAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final rawTs = data['signedInAt'];
        final iso = rawTs is Timestamp
            ? rawTs.toDate().toIso8601String()
            : (rawTs?.toString() ?? DateTime.now().toIso8601String());

        return UserLoginRecord.fromJson({
          'id': doc.id,
          'deviceName': data['deviceName'] ?? 'Unknown Device',
          'platform': data['platform'] ?? 'unknown',
          'isWeb': data['isWeb'] ?? false,
          'signedInAt': iso,
        });
      }).toList();
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  /// Tạo tài khoản mới bằng Secondary Firebase App để KHÔNG làm Admin bị đăng xuất.
  @override
  Future<AppUser> createUser(
    AppUser user, {
    required String initialPassword,
  }) async {
    final appName = 'user_creator_${DateTime.now().microsecondsSinceEpoch}';
    FirebaseApp? secondaryApp;
    fb_auth.User? createdAuthUser;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: Firebase.app().options,
      );
      final secondaryAuth = fb_auth.FirebaseAuth.instanceFor(app: secondaryApp);

      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: user.email.trim(),
        password: initialPassword,
      );
      createdAuthUser = cred.user;

      if (createdAuthUser == null) {
        throw const AppFailure.unknown(
          message: 'Không tạo được tài khoản xác thực trên Firebase Auth.',
        );
      }

      final newUid = createdAuthUser.uid;
      final now = DateTime.now();
      final createdUser = user.copyWith(
        id: newUid,
        isDeleted: false,
        lastLoginAt: now,
      );

      await _usersCol.doc(newUid).set({
        'employeeCode': createdUser.employeeCode.trim(),
        'fullName': createdUser.fullName.trim(),
        'email': createdUser.email.trim(),
        'age': createdUser.age,
        'phoneNumber': createdUser.phoneNumber.trim(),
        'role': createdUser.role.name,
        'status': createdUser.status.name,
        'avatarUrl': createdUser.avatarUrl,
        'isDeleted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });

      await secondaryAuth.signOut();
      return createdUser;
    } on fb_auth.FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } on FirebaseException catch (e) {
      // Rollback: nếu ghi Firestore thất bại, xóa ngay user Auth vừa tạo tránh tài khoản mồ côi
      try {
        await createdAuthUser?.delete();
      } catch (_) {}
      throw _mapFirestoreError(e);
    } catch (e) {
      if (e is AppFailure) rethrow;
      throw AppFailure.unknown(rawError: e);
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    // Chặn Admin tự khóa chính mình
    if (user.id == _currentAdminUid && user.isLocked) {
      throw const AppFailure.conflict(
        message: 'Không thể tự khóa tài khoản Quản trị viên đang đăng nhập.',
      );
    }

    try {
      await _usersCol.doc(user.id).update({
        'employeeCode': user.employeeCode.trim(),
        'fullName': user.fullName.trim(),
        'age': user.age,
        'phoneNumber': user.phoneNumber.trim(),
        'role': user.role.name,
        'status': user.status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return user;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<BulkActionResult> updateStatusBulk({
    required Set<String> userIds,
    required UserAccountStatus status,
  }) async {
    final succeeded = <String>[];
    final failed = <String, String>{};
    final validIds = <String>[];

    for (final id in userIds) {
      if (id == _currentAdminUid && status == UserAccountStatus.locked) {
        failed[id] = 'Không thể tự khóa tài khoản Admin hiện tại';
      } else {
        validIds.add(id);
      }
    }

    const chunkLimit = 450;
    for (var i = 0; i < validIds.length; i += chunkLimit) {
      final chunk = validIds.sublist(
        i,
        i + chunkLimit > validIds.length ? validIds.length : i + chunkLimit,
      );
      final batch = _firestore.batch();
      for (final id in chunk) {
        batch.update(_usersCol.doc(id), {
          'status': status.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      succeeded.addAll(chunk);
    }

    return BulkActionResult(
      totalRequested: userIds.length,
      succeededIds: succeeded,
      failedReasons: failed,
    );
  }

  /// Soft-delete + Locked workaround (vì Client SDK không xóa được Auth user của người khác)
  @override
  Future<BulkActionResult> deleteUsersBulk(Set<String> userIds) async {
    final succeeded = <String>[];
    final failed = <String, String>{};
    final validIds = <String>[];

    for (final id in userIds) {
      if (id == _currentAdminUid) {
        failed[id] = 'Không thể tự xóa tài khoản Admin hiện tại';
      } else {
        validIds.add(id);
      }
    }

    const chunkLimit = 450;
    for (var i = 0; i < validIds.length; i += chunkLimit) {
      final chunk = validIds.sublist(
        i,
        i + chunkLimit > validIds.length ? validIds.length : i + chunkLimit,
      );
      final batch = _firestore.batch();
      for (final id in chunk) {
        batch.update(_usersCol.doc(id), {
          'status': UserAccountStatus.locked.name,
          'isDeleted': true,
          'deletedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      succeeded.addAll(chunk);
    }

    return BulkActionResult(
      totalRequested: userIds.length,
      succeededIds: succeeded,
      failedReasons: failed,
    );
  }

  AppUser _mapDocToUser(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final rawLastLogin = data['lastLoginAt'];
    final isoLastLogin = rawLastLogin is Timestamp
        ? rawLastLogin.toDate().toIso8601String()
        : (rawLastLogin?.toString() ?? DateTime.now().toIso8601String());

    return AppUser.fromJson({
      'id': doc.id,
      'employeeCode': data['employeeCode'] ?? 'USR-${doc.id.substring(0, 4)}',
      'fullName': data['fullName'] ?? '',
      'email': data['email'] ?? '',
      'age': (data['age'] as num?)?.toInt() ?? 18,
      'phoneNumber': data['phoneNumber'] ?? '',
      // Normalize status: chỉ 'locked' -> locked, 'active'/'normal'/null -> normal
      // để doc cũ (status: "active") không crash enum decode.
      'role': switch (data['role']?.toString().toLowerCase()) {
        'admin' => 'admin',
        'manager' => 'manager',
        _ => 'employee',
      },
      'status': data['status']?.toString().toLowerCase() == 'locked'
          ? 'locked'
          : 'normal',
      'avatarUrl': data['avatarUrl'] ?? '',
      'isDeleted': data['isDeleted'] ?? false,
      'lastLoginAt': isoLastLogin,
    });
  }

  AppFailure _mapAuthError(fb_auth.FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => const AppFailure.conflict(
          message: 'Email này đã được đăng ký cho một tài khoản khác.',
        ),
      'weak-password' => const AppFailure.validation(
          field: 'Mật khẩu',
          message: 'Mật khẩu khởi tạo quá yếu (tối thiểu 6 ký tự).',
        ),
      'invalid-email' => const AppFailure.validation(
          field: 'Email',
          message: 'Định dạng email không hợp lệ.',
        ),
      'network-request-failed' => const AppFailure.network(),
      _ => AppFailure.unknown(
          message: 'Lỗi tạo tài khoản (${e.code}).',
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
      message: 'Lỗi Firestore (${e.code}). Vui lòng thử lại.',
      rawError: e,
    );
  }
}
