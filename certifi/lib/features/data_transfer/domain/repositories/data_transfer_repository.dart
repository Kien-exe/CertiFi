// lib/features/data_transfer/domain/repositories/data_transfer_repository.dart
import 'dart:typed_data';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../students/domain/entities/student.dart';
import '../entities/import_models.dart';

/// Hợp đồng tầng Domain cho đủ 4 luồng Import / Export Student & Certificate
abstract class DataTransferRepository {
  // 1. Import Student
  Future<ImportPreviewResult<Student>> parseStudentsFile({
    required Uint8List bytes,
    required String fileName,
  });
  Future<ImportCommitResult> commitStudentsBatch(List<Student> validStudents);

  // 2. Export Student
  Future<Uint8List> exportStudentsBytes(
    List<Student> students, {
    required ExportFileFormat format,
  });

  // 3. Import Certificate (cho 1 sinh viên cụ thể)
  Future<ImportPreviewResult<Certificate>> parseCertificatesFile({
    required Uint8List bytes,
    required String fileName,
    required Student targetStudent,
  });
  Future<ImportCommitResult> commitCertificatesBatch({
    required String studentId,
    required List<Certificate> validCertificates,
  });

  // 4. Export Certificate
  Future<Uint8List> exportCertificatesBytes(
    List<Certificate> certificates, {
    required ExportFileFormat format,
  });
}
