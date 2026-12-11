// lib/features/data_transfer/data/services/tabular_parser.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../certificates/domain/entities/certificate.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/import_models.dart';

/// Parse `.csv` (UTF-8 BOM, tự nhận `,`/`;`) và `.xlsx` (excel v4 `CellValue`)
/// thành bảng chuỗi, rồi validate từng dòng Student / Certificate.
class TabularParser {
  TabularParser._();

  static final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');
  static final _codeRegex = RegExp(r'^[A-Za-z0-9\-]{3,24}$');

  /// Chuyển file `.csv` hoặc `.xlsx` thành danh sách dòng chuẩn hóa dạng chuỗi
  static List<List<String>> decodeTable({
    required Uint8List bytes,
    required String fileName,
  }) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.xlsx')) {
      return _decodeExcel(bytes);
    }
    if (lower.endsWith('.csv')) {
      return _decodeCsv(bytes);
    }
    throw const AppFailure.validation(
      field: 'Định dạng tệp',
      message: 'Chỉ hỗ trợ nhập dữ liệu từ tệp .csv hoặc .xlsx.',
    );
  }

  static List<List<String>> _decodeCsv(Uint8List bytes) {
    // Gỡ UTF-8 BOM (\uFEFF) nếu file được xuất từ Microsoft Excel
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) {
      text = text.substring(1);
    }
    final normalizedText = text.replaceAll('\r\n', '\n').trim();
    if (normalizedText.isEmpty) return const [];

    // csv 8.x: autoDetect tự nhận dấu phân cách `,` hoặc `;`
    // (Excel locale VN hay dùng `;`), dynamicTyping=false giữ mọi ô là String.
    final rows = Csv(autoDetect: true, dynamicTyping: false)
        .decode(normalizedText);

    return rows
        .map((row) => row.map((cell) => cell.toString().trim()).toList())
        .where((row) => row.any((cell) => cell.isNotEmpty))
        .toList();
  }

  /// excel 4.x: `Sheet.rows` trả `List<List<Data?>>`, `Data.value` là `CellValue?`
  /// (sealed class) — phải pattern-match từng loại để lấy text sạch.
  static String _cellToString(CellValue? v) {
    if (v == null) return '';
    return switch (v) {
      TextCellValue() => v.value.text ?? '',
      IntCellValue() => v.value.toString(),
      DoubleCellValue() => _trimDouble(v.value),
      BoolCellValue() => v.value ? 'TRUE' : 'FALSE',
      DateCellValue() => _fmtDMY(v.asDateTimeLocal()),
      DateTimeCellValue() => _fmtDMY(v.asDateTimeLocal()),
      TimeCellValue() => v.toString(),
      FormulaCellValue() => v.formula,
    };
  }

  /// DoubleCellValue.toString() có thể ra "8.0" -> cắt ".0" thừa cho gọn.
  static String _trimDouble(double d) {
    if (d == d.truncateToDouble()) return d.toInt().toString();
    return d.toString();
  }

  static String _fmtDMY(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  static List<List<String>> _decodeExcel(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) return const [];
    final sheet = excel.tables.values.first;
    final result = <List<String>>[];

    for (final row in sheet.rows) {
      final cells = row.map((cell) => _cellToString(cell?.value).trim()).toList();
      if (cells.any((c) => c.isNotEmpty)) {
        result.add(cells);
      }
    }
    return result;
  }

  static DateTime? _parseFlexibleDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    // Hỗ trợ dd/MM/yyyy hoặc dd-MM-yyyy phổ biến tại Việt Nam
    final parts = s.split(RegExp(r'[/\-]'));
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null && y >= 1950 && y <= 2100) {
        return DateTime(y, m, d);
      }
    }
    return null;
  }

  static int _calcAge(DateTime dob) {
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age.clamp(16, 80);
  }

  /// Validate từng dòng Student
  /// (cột: studentCode, fullName, email, major, className, dateOfBirth, gpa, enrolledAt)
  static ImportPreviewResult<Student> parseStudents({
    required Uint8List bytes,
    required String fileName,
  }) {
    final rows = decodeTable(bytes: bytes, fileName: fileName);
    if (rows.length <= 1) {
      return ImportPreviewResult<Student>(
        fileName: fileName,
        totalRows: 0,
        validItems: const [],
        issues: const [],
      );
    }

    final valid = <Student>[];
    final issues = <ImportRowIssue>[];
    final seenCodes = <String>{};

    for (var i = 1; i < rows.length; i++) {
      final rowNum = i + 1; // Đánh số dòng giống Excel (Header = dòng 1)
      final r = rows[i];
      String col(int idx) => idx < r.length ? r[idx].trim() : '';

      final code = col(0).toUpperCase();
      final name = col(1);
      final email = col(2);
      final major = col(3);
      final className = col(4);
      final dobRaw = col(5);
      final gpaRaw = col(6).replaceAll(',', '.');
      final enrolledRaw = col(7);

      final errors = <String>[];
      if (!_codeRegex.hasMatch(code)) errors.add('Mã SV không hợp lệ');
      if (seenCodes.contains(code)) errors.add('Trùng mã SV ngay trong file');
      if (name.length < 2) errors.add('Họ tên quá ngắn');
      if (!_emailRegex.hasMatch(email)) errors.add('Email sai định dạng');
      if (major.isEmpty) errors.add('Thiếu ngành học');

      final gpa = double.tryParse(gpaRaw);
      if (gpa == null || gpa < 0.0 || gpa > 4.0) {
        errors.add('GPA phải từ 0.00–4.00');
      }

      final dob = _parseFlexibleDate(dobRaw);
      if (dobRaw.isNotEmpty && dob == null) {
        errors.add('Ngày sinh sai định dạng');
      }
      final enrolled = _parseFlexibleDate(enrolledRaw);
      if (enrolledRaw.isNotEmpty && enrolled == null) {
        errors.add('Ngày nhập học sai định dạng');
      }

      if (errors.isNotEmpty) {
        issues.add(
          ImportRowIssue(
            rowNumber: rowNum,
            rawIdentifier: code.isNotEmpty ? code : name,
            reason: errors.join('; '),
          ),
        );
        continue;
      }

      seenCodes.add(code);
      valid.add(
        Student(
          id: '',
          studentCode: code,
          fullName: name,
          email: email,
          major: major,
          className: className,
          dateOfBirth: dob,
          age: dob != null ? _calcAge(dob) : 20,
          gpa: double.parse(gpa!.toStringAsFixed(2)),
          certificateCount: 0,
          enrolledAt: enrolled ?? DateTime.now(),
        ),
      );
    }

    return ImportPreviewResult<Student>(
      fileName: fileName,
      totalRows: rows.length - 1,
      validItems: valid,
      issues: issues,
    );
  }

  /// Validate từng dòng Certificate
  /// (cột: certificateCode, title, issuer, score, status, issuedAt, expiredAt)
  static ImportPreviewResult<Certificate> parseCertificates({
    required Uint8List bytes,
    required String fileName,
    required Student targetStudent,
  }) {
    final rows = decodeTable(bytes: bytes, fileName: fileName);
    if (rows.length <= 1) {
      return ImportPreviewResult<Certificate>(
        fileName: fileName,
        totalRows: 0,
        validItems: const [],
        issues: const [],
      );
    }

    final valid = <Certificate>[];
    final issues = <ImportRowIssue>[];
    final seenCodes = <String>{};

    for (var i = 1; i < rows.length; i++) {
      final rowNum = i + 1;
      final r = rows[i];
      String col(int idx) => idx < r.length ? r[idx].trim() : '';

      final code = col(0).toUpperCase();
      final title = col(1);
      final issuer = col(2);
      final scoreRaw = col(3).replaceAll(',', '.');
      final statusRaw = col(4).toLowerCase();
      final issuedRaw = col(5);
      final expiredRaw = col(6);

      final errors = <String>[];
      if (!_codeRegex.hasMatch(code)) errors.add('Mã chứng chỉ không hợp lệ');
      if (seenCodes.contains(code)) errors.add('Trùng mã chứng chỉ trong file');
      if (title.length < 3) errors.add('Tên chứng chỉ quá ngắn');
      if (issuer.length < 2) errors.add('Thiếu đơn vị cấp');

      final score = double.tryParse(scoreRaw);
      if (score == null || score < 0 || score > 10) {
        errors.add('Điểm số không hợp lệ (0–10)');
      }

      final issuedAt = _parseFlexibleDate(issuedRaw);
      if (issuedAt == null) errors.add('Ngày cấp sai định dạng');

      final expiredAt =
          expiredRaw.isEmpty ? null : _parseFlexibleDate(expiredRaw);
      if (expiredRaw.isNotEmpty && expiredAt == null) {
        errors.add('Ngày hết hạn sai định dạng');
      }
      if (issuedAt != null &&
          expiredAt != null &&
          expiredAt.isBefore(issuedAt)) {
        errors.add('Ngày hết hạn nhỏ hơn ngày cấp');
      }

      if (errors.isNotEmpty) {
        issues.add(
          ImportRowIssue(
            rowNumber: rowNum,
            rawIdentifier: code.isNotEmpty ? code : title,
            reason: errors.join('; '),
          ),
        );
        continue;
      }

      final status = switch (statusRaw) {
        'expired' => CertificateStatus.expired,
        'revoked' => CertificateStatus.revoked,
        _ => CertificateStatus.valid,
      };

      seenCodes.add(code);
      valid.add(
        Certificate(
          id: '',
          studentId: targetStudent.id,
          certificateCode: code,
          studentCode: targetStudent.studentCode,
          studentName: targetStudent.fullName,
          title: title,
          issuer: issuer,
          score: double.parse(score!.toStringAsFixed(2)),
          status: status,
          issuedAt: issuedAt!,
          expiredAt: expiredAt,
        ),
      );
    }

    return ImportPreviewResult<Certificate>(
      fileName: fileName,
      totalRows: rows.length - 1,
      validItems: valid,
      issues: issues,
    );
  }
}
