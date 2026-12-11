// lib/features/data_transfer/domain/entities/import_models.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_models.freezed.dart';

enum ImportTargetType { students, certificates }

enum ExportFileFormat { csv, xlsx }

@freezed
abstract class ImportRowIssue with _$ImportRowIssue {
  const factory ImportRowIssue({
    required int rowNumber,
    required String rawIdentifier,
    required String reason,
  }) = _ImportRowIssue;
}

class ImportPreviewResult<T> {
  final String fileName;
  final int totalRows;
  final List<T> validItems;
  final List<ImportRowIssue> issues;

  const ImportPreviewResult({
    required this.fileName,
    required this.totalRows,
    required this.validItems,
    required this.issues,
  });

  bool get hasValidItems => validItems.isNotEmpty;
  bool get hasIssues => issues.isNotEmpty;
}

@freezed
abstract class ImportCommitResult with _$ImportCommitResult {
  const factory ImportCommitResult({
    required int insertedCount,
    required int skippedCount,
    @Default([]) List<ImportRowIssue> skippedIssues,
  }) = _ImportCommitResult;
}
