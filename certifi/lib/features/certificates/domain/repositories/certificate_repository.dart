// lib/features/certificates/domain/repositories/certificate_repository.dart
import '../../../../core/models/bulk_action_result.dart';
import '../entities/certificate.dart';

abstract class CertificateRepository {
  /// Stream realtime chứng chỉ của 1 SV: sub-collection `students/{id}/certificates`.
  /// Truyền [searchQuery] để lọc không dấu phía client (Firestore không hỗ trợ).
  Stream<List<Certificate>> watchCertificatesByStudent(
    String studentId, {
    String? searchQuery,
  });

  /// Stream realtime TOÀN BỘ chứng chỉ qua `collectionGroup('certificates')`
  /// — dùng cho màn danh sách chứng chỉ tổng.
  Stream<List<Certificate>> watchAllCertificates({
    String? searchQuery,
    String? studentCode,
    CertificateStatus? statusFilter,
  });

  /// Tạo chứng chỉ trong sub-collection của SV; tự đồng bộ `certificateCount`
  /// trên doc `students/{id}` bằng FieldValue.increment.
  Future<Certificate> createCertificate(
    String studentId,
    Certificate certificate,
  );

  /// Cập nhật chứng chỉ; đồng bộ `studentCode`/`studentName` denormalized.
  Future<Certificate> updateCertificate(
    String studentId,
    Certificate certificate,
  );

  /// Thu hồi hàng loạt trên collectionGroup (màn danh sách tổng).
  Future<BulkActionResult> revokeCertificatesBulk(Set<String> certificateIds);

  /// Xóa cứng chứng chỉ của 1 SV; đồng bộ lại `certificateCount` bằng
  /// aggregate count() thật sau khi xóa.
  Future<BulkActionResult> deleteCertificatesBulk(
    String studentId,
    Set<String> certificateIds,
  );
}
