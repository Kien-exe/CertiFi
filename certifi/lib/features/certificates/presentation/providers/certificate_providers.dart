// lib/features/certificates/presentation/providers/certificate_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/entities/student_filter.dart';
import '../../domain/entities/certificate.dart';

/// ID các chứng chỉ đang được tick chọn (dùng chung list tổng + detail).
final selectedCertificateIdsProvider = StateProvider<Set<String>>((ref) => {});

/// Từ khóa search trong bảng chứng chỉ của Student Detail.
final studentCertificateSearchProvider = StateProvider<String>((ref) => '');

/// Stream realtime chứng chỉ của 1 SV (sub-collection Firestore).
final studentCertificatesStreamProvider =
    StreamProvider.family<List<Certificate>, String>((ref, studentId) {
  final repo = ref.watch(certificateRepositoryProvider);
  final query = ref.watch(studentCertificateSearchProvider);
  return repo.watchCertificatesByStudent(studentId, searchQuery: query);
});

/// Stream realtime TOÀN BỘ sinh viên (không áp filter của màn Students)
/// phục vụ picker "Chọn sinh viên" khi cấp chứng chỉ từ màn /certificates.
final certificateStudentPickerProvider = StreamProvider<List<Student>>((ref) {
  return ref
      .watch(studentRepositoryProvider)
      .watchStudents(const StudentFilter());
});

/// StateProvider cho bộ lọc màn danh sách chứng chỉ tổng.
final certificateSearchProvider = StateProvider<String>((ref) => '');
final certificateStudentCodeProvider = StateProvider<String?>((ref) => null);
final certificateStatusFilterProvider =
    StateProvider<CertificateStatus?>((ref) => null);

/// Stream realtime TOÀN BỘ chứng chỉ (collectionGroup) cho màn /certificates.
final certificateListStreamProvider =
    StreamProvider<List<Certificate>>((ref) {
  final repo = ref.watch(certificateRepositoryProvider);
  return repo.watchAllCertificates(
    searchQuery: ref.watch(certificateSearchProvider),
    studentCode: ref.watch(certificateStudentCodeProvider),
    statusFilter: ref.watch(certificateStatusFilterProvider),
  );
});

final certificateActionControllerProvider =
    AsyncNotifierProvider<CertificateActionController, void>(
  CertificateActionController.new,
);

class CertificateActionController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<Certificate> createCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(certificateRepositoryProvider)
          .createCertificate(studentId, certificate),
    );
    state = result;
    if (result.hasError) throw result.error!;
    return result.requireValue;
  }

  Future<Certificate> updateCertificate(
    String studentId,
    Certificate certificate,
  ) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(certificateRepositoryProvider)
          .updateCertificate(studentId, certificate),
    );
    state = result;
    if (result.hasError) throw result.error!;
    return result.requireValue;
  }

  /// Xóa chứng chỉ của 1 SV (detail screen) + đồng bộ certificateCount.
  Future<BulkActionResult> deleteBulk(
    String studentId,
    Set<String> ids,
  ) async {
    final result = await ref
        .read(certificateRepositoryProvider)
        .deleteCertificatesBulk(studentId, ids);
    ref.read(selectedCertificateIdsProvider.notifier).state = {};
    return result;
  }

  /// Thu hồi hàng loạt từ màn danh sách tổng (collectionGroup).
  Future<BulkActionResult> revokeBulk(Set<String> ids) async {
    final result = await ref
        .read(certificateRepositoryProvider)
        .revokeCertificatesBulk(ids);
    ref.read(selectedCertificateIdsProvider.notifier).state = {};
    return result;
  }
}
