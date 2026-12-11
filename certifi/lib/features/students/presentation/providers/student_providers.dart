// lib/features/students/presentation/providers/student_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/bulk_action_result.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_filter.dart';

/// Filter tổng hợp: search (debounce 300ms ở UI) + major/class/GPA/sort.
/// Mọi thay đổi filter -> stream provider rebuild -> Firestore query mới.
final studentFilterProvider =
    StateProvider<StudentFilter>((ref) => const StudentFilter());

final selectedStudentIdsProvider = StateProvider<Set<String>>((ref) => {});

/// Chỉ Admin và Manager được phép Thêm / Sửa / Xóa sinh viên.
/// Role Employee luôn trả về `false` -> ẩn toàn bộ nút CRUD trên UI.
final canEditStudentsProvider = Provider<bool>((ref) {
  final session = ref.watch(authSessionStreamProvider).valueOrNull;
  return session?.canManageStudents ?? false;
});

/// Stream realtime danh sách Sinh viên (chỉ gọi qua StudentRepository interface)
final studentListStreamProvider = StreamProvider<List<Student>>((ref) {
  final repo = ref.watch(studentRepositoryProvider);
  final filter = ref.watch(studentFilterProvider);
  return repo.watchStudents(filter);
});

/// Stream realtime 1 SV cho màn Student Detail (null = doc không tồn tại/đã xóa).
final studentDetailStreamProvider =
    StreamProvider.family<Student?, String>((ref, studentId) {
  return ref.watch(studentRepositoryProvider).watchStudentById(studentId);
});

final studentActionControllerProvider =
    AsyncNotifierProvider<StudentActionController, void>(
  StudentActionController.new,
);

class StudentActionController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<void> createStudent(Student student) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(studentRepositoryProvider).createStudent(student),
    );
    if (state.hasError) throw state.error!;
  }

  Future<void> updateStudent(Student student) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(studentRepositoryProvider).updateStudent(student),
    );
    if (state.hasError) throw state.error!;
  }

  Future<BulkActionResult> deleteBulk(Set<String> ids) async {
    final result =
        await ref.read(studentRepositoryProvider).deleteStudentsBulk(ids);
    ref.read(selectedStudentIdsProvider.notifier).state = {};
    return result;
  }
}
