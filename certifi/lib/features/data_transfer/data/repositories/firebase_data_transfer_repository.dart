// lib/features/data_transfer/data/repositories/firebase_data_transfer_repository.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/import_models.dart';
import '../../domain/repositories/data_transfer_repository.dart';
import '../services/tabular_parser.dart';

/// Repository Import/Export thật trên Firestore:
/// - Commit theo WriteBatch <= 450 thao tác/lô.
/// - Check trùng mã SV qua `whereIn` theo cụm 30 (giới hạn Firestore).
/// - Export CSV kèm UTF-8 BOM cho Excel tiếng Việt; Excel qua package `excel` v4.
class FirebaseDataTransferRepository implements DataTransferRepository {
  final FirebaseFirestore _firestore;

  const FirebaseDataTransferRepository(this._firestore);

  static const int _batchLimit = 450; // Dưới trần 500 ops/WriteBatch

  CollectionReference<Map<String, dynamic>> get _studentsCol =>
      _firestore.collection('students');

  String _fmtDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Future<ImportPreviewResult<Student>> parseStudentsFile({
    required Uint8List bytes,
    required String fileName,
  }) async {
    return TabularParser.parseStudents(bytes: bytes, fileName: fileName);
  }

  /// Ghi sinh viên hợp lệ theo lô 450 dòng/WriteBatch, tự bỏ qua mã SV đã tồn tại
  @override
  Future<ImportCommitResult> commitStudentsBatch(
    List<Student> validStudents,
  ) async {
    if (validStudents.isEmpty) {
      return const ImportCommitResult(insertedCount: 0, skippedCount: 0);
    }

    try {
      // 1. Truy vấn các mã SV đã tồn tại (chia nhóm 30 do giới hạn `whereIn`)
      final existingCodes = <String>{};
      final allCodes =
          validStudents.map((s) => s.studentCode.toUpperCase()).toList();

      for (var i = 0; i < allCodes.length; i += 30) {
        final slice = allCodes.sublist(
          i,
          i + 30 > allCodes.length ? allCodes.length : i + 30,
        );
        final snap = await _studentsCol
            .where('studentCodeNormalized', whereIn: slice)
            .get();
        for (final doc in snap.docs) {
          final c = (doc.data()['studentCodeNormalized'] as String?) ??
              (doc.data()['studentCode'] as String?) ??
              '';
          if (c.isNotEmpty) existingCodes.add(c.toUpperCase());
        }
      }

      final toInsert = <Student>[];
      final skippedIssues = <ImportRowIssue>[];

      for (var i = 0; i < validStudents.length; i++) {
        final s = validStudents[i];
        if (existingCodes.contains(s.studentCode.toUpperCase())) {
          skippedIssues.add(
            ImportRowIssue(
              rowNumber: i + 2,
              rawIdentifier: s.studentCode,
              reason: 'Mã sinh viên đã tồn tại trên Firestore (đã bỏ qua)',
            ),
          );
        } else {
          toInsert.add(s);
        }
      }

      // 2. Ghi hàng loạt theo từng WriteBatch <= 450 dòng
      for (var i = 0; i < toInsert.length; i += _batchLimit) {
        final chunk = toInsert.sublist(
          i,
          i + _batchLimit > toInsert.length
              ? toInsert.length
              : i + _batchLimit,
        );
        final batch = _firestore.batch();
        for (final s in chunk) {
          final ref = _studentsCol.doc();
          final norm = s.studentCode.toUpperCase();
          batch.set(ref, {
            'studentCode': norm,
            'studentCodeNormalized': norm,
            'fullName': s.fullName,
            'email': s.email,
            'major': s.major,
            'className': s.className,
            // Student.dateOfBirth là nullable -> ghi null khi file thiếu cột
            'dateOfBirth': s.dateOfBirth != null
                ? Timestamp.fromDate(s.dateOfBirth!)
                : null,
            'age': s.age,
            'gpa': s.gpa,
            'certificateCount': 0,
            'enrolledAt': Timestamp.fromDate(s.enrolledAt),
            'status': s.status.name,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }

      return ImportCommitResult(
        insertedCount: toInsert.length,
        skippedCount: skippedIssues.length,
        skippedIssues: skippedIssues,
      );
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<ImportPreviewResult<Certificate>> parseCertificatesFile({
    required Uint8List bytes,
    required String fileName,
    required Student targetStudent,
  }) async {
    return TabularParser.parseCertificates(
      bytes: bytes,
      fileName: fileName,
      targetStudent: targetStudent,
    );
  }

  /// Ghi chứng chỉ vào sub-collection `students/{studentId}/certificates`
  /// theo lô 450 & đồng bộ `certificateCount` bằng aggregate count() thật.
  @override
  Future<ImportCommitResult> commitCertificatesBatch({
    required String studentId,
    required List<Certificate> validCertificates,
  }) async {
    if (validCertificates.isEmpty) {
      return const ImportCommitResult(insertedCount: 0, skippedCount: 0);
    }

    try {
      final studentRef = _studentsCol.doc(studentId);
      final certsCol = studentRef.collection('certificates');

      // 1. Check trùng `certificateCode` đã tồn tại trong sub-collection
      //    (whereIn nhóm 30 do giới hạn Firestore) — tránh import lặp tạo duplicate.
      final existingCodes = <String>{};
      final allCodes = validCertificates
          .map((c) => c.certificateCode.toUpperCase())
          .toList();

      for (var i = 0; i < allCodes.length; i += 30) {
        final slice = allCodes.sublist(
          i,
          i + 30 > allCodes.length ? allCodes.length : i + 30,
        );
        final snap = await certsCol
            .where('certificateCode', whereIn: slice)
            .get();
        for (final doc in snap.docs) {
          final c = (doc.data()['certificateCode'] as String?) ?? '';
          if (c.isNotEmpty) existingCodes.add(c.toUpperCase());
        }
      }

      final toInsert = <Certificate>[];
      final skippedIssues = <ImportRowIssue>[];
      for (var i = 0; i < validCertificates.length; i++) {
        final c = validCertificates[i];
        if (existingCodes.contains(c.certificateCode.toUpperCase())) {
          skippedIssues.add(
            ImportRowIssue(
              rowNumber: i + 2,
              rawIdentifier: c.certificateCode,
              reason: 'Mã chứng chỉ đã tồn tại trên hệ thống (đã bỏ qua)',
            ),
          );
        } else {
          toInsert.add(c);
        }
      }

      // 2. Ghi theo từng WriteBatch <= 450 dòng
      for (var i = 0; i < toInsert.length; i += _batchLimit) {
        final chunk = toInsert.sublist(
          i,
          i + _batchLimit > toInsert.length
              ? toInsert.length
              : i + _batchLimit,
        );
        final batch = _firestore.batch();
        for (final c in chunk) {
          final ref = certsCol.doc();
          batch.set(ref, {
            'studentId': studentId,
            'certificateCode': c.certificateCode.toUpperCase(),
            'studentCode': c.studentCode,
            'studentName': c.studentName,
            'title': c.title,
            'issuer': c.issuer,
            'score': c.score,
            'status': c.status.name,
            'issuedAt': Timestamp.fromDate(c.issuedAt),
            'expiredAt':
                c.expiredAt != null ? Timestamp.fromDate(c.expiredAt!) : null,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }

      // Đồng bộ chính xác tổng số chứng chỉ
      final totalSnap = await certsCol.count().get();
      await studentRef.update({
        'certificateCount': totalSnap.count ?? validCertificates.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return ImportCommitResult(
        insertedCount: toInsert.length,
        skippedCount: skippedIssues.length,
        skippedIssues: skippedIssues,
      );
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<Uint8List> exportStudentsBytes(
    List<Student> students, {
    required ExportFileFormat format,
  }) async {
    final rows = <List<dynamic>>[
      [
        'studentCode',
        'fullName',
        'email',
        'major',
        'className',
        'dateOfBirth',
        'gpa',
        'enrolledAt',
        'certificateCount',
      ],
      ...students.map(
        (s) => [
          s.studentCode,
          s.fullName,
          s.email,
          s.major,
          s.className,
          _fmtDate(s.dateOfBirth),
          s.gpa.toStringAsFixed(2),
          _fmtDate(s.enrolledAt),
          s.certificateCount,
        ],
      ),
    ];

    return format == ExportFileFormat.csv
        ? _encodeCsvWithBom(rows)
        : _encodeExcel('Students', rows);
  }

  @override
  Future<Uint8List> exportCertificatesBytes(
    List<Certificate> certificates, {
    required ExportFileFormat format,
  }) async {
    final rows = <List<dynamic>>[
      [
        'certificateCode',
        'title',
        'issuer',
        'score',
        'status',
        'issuedAt',
        'expiredAt',
        'studentCode',
        'studentName',
      ],
      ...certificates.map(
        (c) => [
          c.certificateCode,
          c.title,
          c.issuer,
          c.score.toStringAsFixed(2),
          c.status.name,
          _fmtDate(c.issuedAt),
          _fmtDate(c.expiredAt),
          c.studentCode,
          c.studentName,
        ],
      ),
    ];

    return format == ExportFileFormat.csv
        ? _encodeCsvWithBom(rows)
        : _encodeExcel('Certificates', rows);
  }

  /// csv 8.x: `Csv(addBom: true)` tự chèn `\uFEFF` đầu chuỗi -> utf8.encode
  /// cho đúng 3 byte BOM `0xEF,0xBB,0xBF` để Excel mở tiếng Việt không lỗi font.
  Uint8List _encodeCsvWithBom(List<List<dynamic>> rows) {
    final csvStr = Csv(addBom: true).encode(rows);
    return Uint8List.fromList(utf8.encode(csvStr));
  }

  /// excel v4: `appendRow` nhận `List<CellValue?>`, text dùng `TextCellValue`.
  Uint8List _encodeExcel(String sheetName, List<List<dynamic>> rows) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];

    for (final row in rows) {
      sheet.appendRow(
        row.map((v) => TextCellValue(v.toString())).toList(),
      );
    }

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? const []);
  }

  AppFailure _mapError(FirebaseException e) {
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
      return const AppFailure.network();
    }
    if (e.code == 'permission-denied') {
      return const AppFailure.permissionDenied();
    }
    return AppFailure.unknown(
      message: 'Lỗi đồng bộ dữ liệu hàng loạt (${e.code}).',
      rawError: e,
    );
  }
}
