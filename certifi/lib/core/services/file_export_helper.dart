// lib/core/services/file_export_helper.dart
import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import '../../features/data_transfer/domain/entities/import_models.dart';

/// Chia sẻ file CSV/XLSX đã xuất đa nền tảng qua `share_plus`
/// (Web: tải về; Android/iOS: mở share sheet — không cần quyền lưu trữ).
class FileExportHelper {
  FileExportHelper._();

  static Future<void> shareExportedFile({
    required Uint8List bytes,
    required String baseName,
    required ExportFileFormat format,
  }) async {
    final ext = format == ExportFileFormat.csv ? 'csv' : 'xlsx';
    final mime = format == ExportFileFormat.csv
        ? 'text/csv'
        : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${baseName}_$timestamp.$ext';

    final xFile = XFile.fromData(bytes, mimeType: mime, name: fileName);
    await Share.shareXFiles(
      [xFile],
      subject: 'Xuất dữ liệu $baseName',
    );
  }
}
