// lib/core/constants/academic_options.dart
class AcademicOptions {
  AcademicOptions._();

  /// Ánh xạ Ngành học -> Danh sách Lớp trực thuộc (tránh chọn lệch Ngành - Lớp)
  static const Map<String, List<String>> classesByMajor = {
    'Khoa học Máy tính': ['22CS01', '22CS02', '23CS01', '23CS02'],
    'Kỹ thuật Phần mềm': ['22SE01', '22SE02', '23SE01', '23SE02'],
    'Hệ thống Thông tin': ['22IS01', '23IS01'],
    'An toàn Thông tin': ['22IA01', '23IA01'],
    'Khoa học Dữ liệu': ['22DS01', '23DS01'],
  };

  static List<String> get majors => classesByMajor.keys.toList();

  static List<String> classesFor(String major) =>
      classesByMajor[major] ?? const ['22GEN01'];
}
