// lib/features/students/data/repositories/firebase_student_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/utils/search_text.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_filter.dart';
import '../../domain/repositories/student_repository.dart';

class FirebaseStudentRepository implements StudentRepository {
  final FirebaseFirestore _firestore;

  const FirebaseStudentRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('students');

  String _normalizeCode(String code) => code.trim().toUpperCase();

  @override
  Stream<Student?> watchStudentById(String studentId) {
    return _collection.doc(studentId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      final data = doc.data()!;
      if (data['archivedAt'] != null) return null;
      return _mapDocToStudent(doc);
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  /// Hybrid Search + Multi-criteria Filter + Sort:
  /// Lọc `major` trên server (dùng Composite Index), lọc tiếp `className`,
  /// khoảng `GPA`, tìm kiếm tiếng Việt không dấu (`matchesSearchText`)
  /// và sắp xếp đa tiêu chí ổn định.
  @override
  Stream<List<Student>> watchStudents(StudentFilter filter) {
    Query<Map<String, dynamic>> query = _collection;
    if (filter.major != null && filter.major!.isNotEmpty) {
      query = query.where('major', isEqualTo: filter.major);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .where((doc) => doc.data()['archivedAt'] == null)
          .map(_mapDocToStudent)
          .where((s) {
        if (filter.className != null &&
            filter.className!.isNotEmpty &&
            s.className != filter.className) {
          return false;
        }
        if (s.gpa < filter.minGpa - 0.0001 || s.gpa > filter.maxGpa + 0.0001) {
          return false;
        }
        if (filter.searchQuery.trim().isNotEmpty) {
          final q = filter.searchQuery;
          final matched = matchesSearchText(s.studentCode, q) ||
              matchesSearchText(s.fullName, q) ||
              matchesSearchText(s.email, q) ||
              matchesSearchText(s.className, q) ||
              matchesSearchText(s.major, q);
          if (!matched) return false;
        }
        return true;
      }).toList();

      list.sort((a, b) {
        final cmp = switch (filter.sortBy) {
          StudentSortField.studentCode =>
            a.studentCode.compareTo(b.studentCode),
          StudentSortField.fullName => a.fullName.compareTo(b.fullName),
          StudentSortField.gpa => a.gpa.compareTo(b.gpa),
          StudentSortField.age => a.age.compareTo(b.age),
          StudentSortField.enrolledAt =>
            a.enrolledAt.compareTo(b.enrolledAt),
        };
        if (cmp != 0) return filter.descending ? -cmp : cmp;
        // Tie-breaker ổn định theo mã SV để danh sách không bị nhảy dòng
        return a.studentCode.compareTo(b.studentCode);
      });

      return list;
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  @override
  Future<Student> getStudentById(String studentId) async {
    try {
      final doc = await _collection.doc(studentId).get();
      if (!doc.exists || doc.data() == null) {
        throw AppFailure.notFound(
          entityName: 'sinh viên',
          entityId: studentId,
        );
      }
      return _mapDocToStudent(doc);
    } on AppFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<bool> isStudentCodeExists(
    String studentCode, {
    String? excludeStudentId,
  }) async {
    final normalized = _normalizeCode(studentCode);
    try {
      final snap = await _collection
          .where('studentCodeNormalized', isEqualTo: normalized)
          .limit(2)
          .get();

      for (final doc in snap.docs) {
        if (excludeStudentId == null || doc.id != excludeStudentId) {
          return true;
        }
      }

      // Tương thích ngược với các doc cũ chưa có trường `studentCodeNormalized`
      final legacySnap = await _collection
          .where('studentCode', isEqualTo: normalized)
          .limit(2)
          .get();

      for (final doc in legacySnap.docs) {
        if (excludeStudentId == null || doc.id != excludeStudentId) {
          return true;
        }
      }

      return false;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<Student> createStudent(Student student) async {
    final normalizedCode = _normalizeCode(student.studentCode);
    final exists = await isStudentCodeExists(normalizedCode);
    if (exists) {
      throw AppFailure.conflict(
        message: 'Mã sinh viên "$normalizedCode" đã tồn tại trên hệ thống.',
      );
    }

    try {
      final docRef = _collection.doc();
      final created = student.copyWith(
        id: docRef.id,
        studentCode: normalizedCode,
      );

      await docRef.set({
        'studentCode': created.studentCode,
        'studentCodeNormalized': normalizedCode,
        'fullName': created.fullName.trim(),
        'email': created.email.trim(),
        'major': created.major,
        'className': created.className,
        'dateOfBirth': created.dateOfBirth != null
            ? Timestamp.fromDate(created.dateOfBirth!)
            : null,
        'age': created.age,
        'gpa': double.parse(created.gpa.toStringAsFixed(2)),
        'certificateCount': created.certificateCount,
        'enrolledAt': Timestamp.fromDate(created.enrolledAt),
        'status': created.status.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return created;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<Student> updateStudent(Student student) async {
    final normalizedCode = _normalizeCode(student.studentCode);
    final exists = await isStudentCodeExists(
      normalizedCode,
      excludeStudentId: student.id,
    );
    if (exists) {
      throw AppFailure.conflict(
        message: 'Mã sinh viên "$normalizedCode" đã được dùng cho hồ sơ khác.',
      );
    }

    try {
      final updated = student.copyWith(studentCode: normalizedCode);
      await _collection.doc(updated.id).update({
        'studentCode': updated.studentCode,
        'studentCodeNormalized': normalizedCode,
        'fullName': updated.fullName.trim(),
        'email': updated.email.trim(),
        'major': updated.major,
        'className': updated.className,
        'dateOfBirth': updated.dateOfBirth != null
            ? Timestamp.fromDate(updated.dateOfBirth!)
            : null,
        'age': updated.age,
        'gpa': double.parse(updated.gpa.toStringAsFixed(2)),
        'enrolledAt': Timestamp.fromDate(updated.enrolledAt),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return updated;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  /// CASCADE DELETE: Firestore không tự xóa sub-collection khi xóa doc cha.
  /// Thu gom toàn bộ `students/{id}/certificates/*` và xóa cùng doc cha
  /// theo từng lô <= 450 thao tác (trần WriteBatch = 500).
  @override
  Future<BulkActionResult> deleteStudentsBulk(Set<String> studentIds) async {
    if (studentIds.isEmpty) {
      return const BulkActionResult(
        totalRequested: 0,
        succeededIds: [],
        failedReasons: {},
      );
    }

    final refsToDelete = <DocumentReference<Map<String, dynamic>>>[];
    final succeeded = <String>[];

    try {
      for (final studentId in studentIds) {
        final studentRef = _collection.doc(studentId);
        // 1. Lấy toàn bộ document con trong sub-collection `certificates`
        final certsSnap = await studentRef.collection('certificates').get();
        for (final certDoc in certsSnap.docs) {
          refsToDelete.add(certDoc.reference);
        }
        // 2. Đưa doc cha vào hàng đợi xóa sau cùng
        refsToDelete.add(studentRef);
        succeeded.add(studentId);
      }

      // 3. Xóa theo từng lô tối đa 450 thao tác
      const chunkLimit = 450;
      for (var i = 0; i < refsToDelete.length; i += chunkLimit) {
        final chunk = refsToDelete.sublist(
          i,
          i + chunkLimit > refsToDelete.length
              ? refsToDelete.length
              : i + chunkLimit,
        );
        final batch = _firestore.batch();
        for (final ref in chunk) {
          batch.delete(ref);
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }

    return BulkActionResult(
      totalRequested: studentIds.length,
      succeededIds: succeeded,
      failedReasons: const {},
    );
  }

  Student _mapDocToStudent(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    String? parseIsoOrNull(dynamic raw) {
      if (raw is Timestamp) return raw.toDate().toIso8601String();
      if (raw is String && DateTime.tryParse(raw) != null) return raw;
      return null;
    }

    String parseIso(dynamic raw, DateTime fallback) {
      return parseIsoOrNull(raw) ?? fallback.toIso8601String();
    }

    // Fallback an toàn cho doc cũ thiếu field mới (className, dateOfBirth, certificateCount)
    final defaultDob = DateTime(2004, 1, 1);
    final status = switch ((data['status'] as String?)?.toLowerCase()) {
      'inactive' => StudentStatus.inactive,
      _ => StudentStatus.active,
    };

    return Student.fromJson({
      'id': doc.id,
      'studentCode': (data['studentCode'] as String?) ?? 'N/A',
      'fullName': (data['fullName'] as String?) ?? '',
      'email': (data['email'] as String?) ?? '',
      'major': (data['major'] as String?) ?? 'Khoa học Máy tính',
      'className': (data['className'] as String?) ?? '',
      'dateOfBirth': parseIsoOrNull(data['dateOfBirth']) ??
          defaultDob.toIso8601String(),
      'age': (data['age'] as num?)?.toInt() ?? 20,
      'gpa': (data['gpa'] as num?)?.toDouble() ?? 0.0,
      'certificateCount': (data['certificateCount'] as num?)?.toInt() ?? 0,
      'enrolledAt': parseIso(data['enrolledAt'], DateTime.now()),
      'status': status.name,
      'updatedAt': parseIsoOrNull(data['updatedAt']),
      'archivedAt': parseIsoOrNull(data['archivedAt']),
    });
  }

  AppFailure _mapFirestoreError(FirebaseException e) {
    if (e.code == 'failed-precondition') {
      return const AppFailure.conflict(
        message:
            'Truy vấn cần Composite Index trên Firestore. Hãy chạy "firebase deploy --only firestore:indexes".',
      );
    }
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
