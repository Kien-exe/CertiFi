// lib/features/certificates/data/repositories/firebase_certificate_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/utils/search_text.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/repositories/certificate_repository.dart';

/// Repository chứng chỉ thật trên Firestore:
/// - CRUD trong sub-collection `students/{studentId}/certificates`.
/// - Danh sách tổng qua `collectionGroup('certificates')` (cần index
///   COLLECTION_GROUP trên `issuedAt` trong firestore.indexes.json).
/// - `certificateCount` trên doc SV được đồng bộ: `increment` khi tạo,
///   `count()` aggregate thật khi xóa.
class FirebaseCertificateRepository implements CertificateRepository {
  final FirebaseFirestore _firestore;

  FirebaseCertificateRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _certsOf(String studentId) =>
      _firestore.collection('students').doc(studentId).collection('certificates');

  DocumentReference<Map<String, dynamic>> _studentRef(String studentId) =>
      _firestore.collection('students').doc(studentId);

  Certificate _mapDocToCertificate(
    QueryDocumentSnapshot<Map<String, dynamic>> doc, {
    String fallbackStudentId = '',
  }) {
    final data = doc.data();
    return Certificate(
      id: doc.id,
      certificateCode: data['certificateCode'] as String? ?? '',
      studentCode: data['studentCode'] as String? ?? '',
      studentId:
          data['studentId'] as String? ??
          doc.reference.parent.parent?.id ??
          fallbackStudentId,
      studentName: data['studentName'] as String? ?? '',
      title: data['title'] as String? ?? '',
      issuer: data['issuer'] as String? ?? '',
      score: (data['score'] as num?)?.toDouble() ?? 0.0,
      status: CertificateStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => CertificateStatus.valid,
      ),
      issuedAt:
          (data['issuedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiredAt: (data['expiredAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> _certToMap(Certificate c) => {
        'certificateCode': c.certificateCode,
        'studentCode': c.studentCode,
        'studentId': c.studentId,
        'studentName': c.studentName,
        'title': c.title,
        'issuer': c.issuer,
        'score': c.score,
        'status': c.status.name,
        'issuedAt': Timestamp.fromDate(c.issuedAt),
        if (c.expiredAt != null) 'expiredAt': Timestamp.fromDate(c.expiredAt!),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  AppFailure _mapFirestoreError(FirebaseException e) {
    if (e.code == 'permission-denied') {
      return AppFailure.permissionDenied();
    }
    if (e.code == 'failed-precondition') {
      return const AppFailure.unknown(
        rawError: 'Firestore index chưa sẵn sàng — hãy chạy '
            '`firebase deploy --only firestore:indexes`.',
      );
    }
    return AppFailure.unknown(rawError: e);
  }

  @override
  Stream<List<Certificate>> watchCertificatesByStudent(
    String studentId, {
    String? searchQuery,
  }) {
    return _certsOf(studentId).orderBy('issuedAt', descending: true).snapshots().
        map((snapshot) {
      var list = snapshot.docs
          .map((d) => _mapDocToCertificate(d, fallbackStudentId: studentId))
          .toList();
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        list = list.where((c) {
          return matchesSearchText(c.certificateCode, searchQuery) ||
              matchesSearchText(c.title, searchQuery) ||
              matchesSearchText(c.issuer, searchQuery);
        }).toList();
      }
      return list;
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  @override
  Stream<List<Certificate>> watchAllCertificates({
    String? searchQuery,
    String? studentCode,
    CertificateStatus? statusFilter,
  }) {
    return _firestore
        .collectionGroup('certificates')
        .orderBy('issuedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      var list = snapshot.docs
          .map(_mapDocToCertificate)
          .toList();

      if (studentCode != null && studentCode.isNotEmpty) {
        final q = studentCode.toUpperCase();
        list = list.where((c) => c.studentCode == q).toList();
      }
      if (statusFilter != null) {
        list = list.where((c) => c.status == statusFilter).toList();
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        list = list.where((c) {
          return matchesSearchText(c.certificateCode, searchQuery) ||
              matchesSearchText(c.studentCode, searchQuery) ||
              matchesSearchText(c.studentName, searchQuery) ||
              matchesSearchText(c.title, searchQuery) ||
              matchesSearchText(c.issuer, searchQuery);
        }).toList();
      }
      return list;
    }).handleError((Object e) {
      if (e is FirebaseException) throw _mapFirestoreError(e);
      throw AppFailure.unknown(rawError: e);
    });
  }

  @override
  Future<Certificate> createCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    final certRef = _certsOf(studentId).doc();
    final now = DateTime.now();
    final certToSave = certificate.copyWith(
      id: certRef.id,
      studentId: studentId,
      issuedAt: certificate.issuedAt == DateTime.fromMillisecondsSinceEpoch(0)
          ? now
          : certificate.issuedAt,
    );

    try {
      await _firestore.runTransaction((tx) async {
        tx.set(certRef, _certToMap(certToSave));
        tx.update(_studentRef(studentId), {
          'certificateCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      return certToSave;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<Certificate> updateCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    try {
      await _certsOf(studentId).doc(certificate.id).update(_certToMap(certificate));
      return certificate;
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  @override
  Future<BulkActionResult> revokeCertificatesBulk(Set<String> certificateIds) async {
    // Màn danh sách tổng không biết studentId -> duyệt doc qua collectionGroup
    // và update trực tiếp theo DocumentReference (id doc là duy nhất toàn cục).
    if (certificateIds.isEmpty) {
      return const BulkActionResult(
        totalRequested: 0,
        succeededIds: [],
        failedReasons: {},
      );
    }

    final succeeded = <String>[];
    final failed = <String, String>{};

    try {
      for (final id in certificateIds) {
        // Tìm doc trong collectionGroup theo documentId
        final snap = await _firestore
            .collectionGroup('certificates')
            .where(FieldPath.documentId, isEqualTo: id)
            .limit(1)
            .get();
        if (snap.docs.isEmpty) {
          failed[id] = 'Không tìm thấy chứng chỉ';
          continue;
        }
        await snap.docs.first.reference.update({
          'status': CertificateStatus.revoked.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        succeeded.add(id);
      }
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }

    return BulkActionResult(
      totalRequested: certificateIds.length,
      succeededIds: succeeded,
      failedReasons: failed,
    );
  }

  @override
  Future<BulkActionResult> deleteCertificatesBulk(
    String studentId,
    Set<String> certificateIds,
  ) async {
    if (certificateIds.isEmpty) {
      return const BulkActionResult(
        totalRequested: 0,
        succeededIds: [],
        failedReasons: {},
      );
    }

    final succeeded = <String>[];
    final failed = <String, String>{};

    try {
      // 1. Xóa chứng chỉ theo batch (<= 450 thao tác/lô)
      final idsList = certificateIds.toList();
      for (var i = 0; i < idsList.length; i += 450) {
        final chunk = idsList.sublist(
          i,
          i + 450 > idsList.length ? idsList.length : i + 450,
        );
        final batch = _firestore.batch();
        for (final id in chunk) {
          batch.delete(_certsOf(studentId).doc(id));
        }
        await batch.commit();
        succeeded.addAll(chunk);
      }

      // 2. Đồng bộ certificateCount = count() aggregate THẬT sau khi xóa
      final countSnap = await _certsOf(studentId).count().get();
      await _studentRef(studentId).update({
        'certificateCount': countSnap.count ?? 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }

    return BulkActionResult(
      totalRequested: certificateIds.length,
      succeededIds: succeeded,
      failedReasons: failed,
    );
  }
}
