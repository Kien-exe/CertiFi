// lib/features/students/domain/repositories/student_repository.dart
import '../../../../core/models/bulk_action_result.dart';
import '../entities/student.dart';
import '../entities/student_filter.dart';

enum StudentSortField { studentCode, fullName, gpa, age, enrolledAt }

abstract class StudentRepository {
  /// Stream realtime danh sách SV: server-side lọc `major`, client-side lọc
  /// `className`/khoảng GPA/search không dấu, sort đa tiêu chí ổn định.
  Stream<List<Student>> watchStudents(StudentFilter filter);

  /// Stream realtime 1 SV (null khi doc bị xóa -> UI chuyển Empty State êm).
  Stream<Student?> watchStudentById(String studentId);

  Future<Student> getStudentById(String studentId);

  /// Kiểm tra trùng mã sinh viên (không phân biệt hoa/thường), bỏ qua `excludeStudentId` khi sửa
  Future<bool> isStudentCodeExists(
    String studentCode, {
    String? excludeStudentId,
  });

  Future<Student> createStudent(Student student);
  Future<Student> updateStudent(Student student);

  /// Xóa cứng kèm CASCADE: dọn sạch sub-collection `students/{id}/certificates`
  /// trước khi xóa doc cha (Firestore không tự xóa sub-collection).
  Future<BulkActionResult> deleteStudentsBulk(Set<String> studentIds);
}
