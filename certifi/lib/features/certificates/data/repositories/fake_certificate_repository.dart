// lib/features/certificates/data/repositories/fake_certificate_repository.dart
import '../../../../core/models/bulk_action_result.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/repositories/certificate_repository.dart';
import '../../../../core/utils/search_text.dart';

/// Repository giả lập in-memory — giữ để test/contract mà không cần Firebase.
/// Lưu trữ chứng chỉ theo `studentId` -> list (mô phỏng sub-collection).
class FakeCertificateRepository implements CertificateRepository {
  final Map<String, List<Certificate>> _store = {};

  FakeCertificateRepository() {
    _store['demo-student-1'] = [
      Certificate(
        id: 'cert-1',
        certificateCode: 'CC-2024-001',
        studentCode: 'SV001',
        studentId: 'demo-student-1',
        studentName: 'Nguyễn Văn An',
        title: 'IELTS 7.0',
        issuer: 'British Council',
        score: 7.0,
        status: CertificateStatus.valid,
        issuedAt: DateTime(2024, 3, 15),
      ),
    ];
  }

  @override
  Stream<List<Certificate>> watchCertificatesByStudent(
    String studentId, {
    String? searchQuery,
  }) async* {
    yield _filter(_store[studentId] ?? [], searchQuery);
  }

  @override
  Stream<List<Certificate>> watchAllCertificates({
    String? searchQuery,
    String? studentCode,
    CertificateStatus? statusFilter,
  }) async* {
    var all = _store.values.expand((l) => l).toList();
    if (studentCode != null && studentCode.isNotEmpty) {
      all = all.where((c) => c.studentCode == studentCode.toUpperCase()).toList();
    }
    if (statusFilter != null) {
      all = all.where((c) => c.status == statusFilter).toList();
    }
    yield _filter(all, searchQuery);
  }

  List<Certificate> _filter(List<Certificate> list, String? query) {
    if (query == null || query.trim().isEmpty) return list;
    return list.where((c) {
      return matchesSearchText(c.certificateCode, query) ||
          matchesSearchText(c.studentCode, query) ||
          matchesSearchText(c.studentName, query) ||
          matchesSearchText(c.title, query) ||
          matchesSearchText(c.issuer, query);
    }).toList();
  }

  @override
  Future<Certificate> createCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    final cert = certificate.copyWith(id: 'cert-${DateTime.now().millisecondsSinceEpoch}');
    _store.putIfAbsent(studentId, () => []).add(cert);
    return cert;
  }

  @override
  Future<Certificate> updateCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    final list = _store[studentId] ?? [];
    final idx = list.indexWhere((c) => c.id == certificate.id);
    if (idx >= 0) list[idx] = certificate;
    return certificate;
  }

  @override
  Future<BulkActionResult> revokeCertificatesBulk(Set<String> certificateIds) async {
    final succeeded = <String>[];
    for (final list in _store.values) {
      for (var i = 0; i < list.length; i++) {
        if (certificateIds.contains(list[i].id)) {
          list[i] = list[i].copyWith(status: CertificateStatus.revoked);
          succeeded.add(list[i].id);
        }
      }
    }
    return BulkActionResult(
      totalRequested: certificateIds.length,
      succeededIds: succeeded,
      failedReasons: const {},
    );
  }

  @override
  Future<BulkActionResult> deleteCertificatesBulk(
    String studentId,
    Set<String> certificateIds,
  ) async {
    final list = _store[studentId] ?? [];
    final before = list.length;
    list.removeWhere((c) => certificateIds.contains(c.id));
    final deleted = before - list.length;
    return BulkActionResult(
      totalRequested: certificateIds.length,
      succeededIds: certificateIds.take(deleted).toList(),
      failedReasons: const {},
    );
  }
}
