// lib/features/students/domain/entities/student_filter.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../repositories/student_repository.dart';

part 'student_filter.freezed.dart';

@freezed
abstract class StudentFilter with _$StudentFilter {
  const StudentFilter._();

  const factory StudentFilter({
    @Default('') String searchQuery,
    String? major,
    String? className,
    @Default(0.0) double minGpa,
    @Default(4.0) double maxGpa,
    @Default(StudentSortField.studentCode) StudentSortField sortBy,
    @Default(false) bool descending,
  }) = _StudentFilter;

  bool get hasGpaFilter => minGpa > 0.0 || maxGpa < 4.0;

  int get activeFilterCount {
    var count = 0;
    if (major != null && major!.isNotEmpty) count++;
    if (className != null && className!.isNotEmpty) count++;
    if (hasGpaFilter) count++;
    if (sortBy != StudentSortField.studentCode || descending) count++;
    return count;
  }
}
