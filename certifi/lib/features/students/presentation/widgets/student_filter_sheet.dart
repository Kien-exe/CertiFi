// lib/features/students/presentation/widgets/student_filter_sheet.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/academic_options.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/student_filter.dart';
import '../../domain/repositories/student_repository.dart';

/// Bottom sheet bộ lọc nâng cao: Ngành, Lớp (phụ thuộc Ngành),
/// khoảng GPA và sắp xếp. Trả về StudentFilter mới hoặc null nếu hủy.
Future<StudentFilter?> showStudentFilterSheet(
  BuildContext context,
  StudentFilter current,
) {
  return showModalBottomSheet<StudentFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => StudentFilterSheet(current: current),
  );
}

class StudentFilterSheet extends StatefulWidget {
  final StudentFilter current;

  const StudentFilterSheet({super.key, required this.current});

  @override
  State<StudentFilterSheet> createState() => _StudentFilterSheetState();
}

class _StudentFilterSheetState extends State<StudentFilterSheet> {
  late String? _major;
  late String? _className;
  late RangeValues _gpaRange;
  late StudentSortField _sortBy;
  late bool _descending;

  @override
  void initState() {
    super.initState();
    _major = widget.current.major;
    _className = widget.current.className;
    _gpaRange = RangeValues(widget.current.minGpa, widget.current.maxGpa);
    _sortBy = widget.current.sortBy;
    _descending = widget.current.descending;
  }

  List<String> get _availableClasses {
    if (_major == null) return const [];
    final classes = AcademicOptions.classesFor(_major!);
    // Giữ lớp cũ nếu vẫn thuộc ngành hiện tại
    return classes;
  }

  void _apply() {
    Navigator.of(context).pop(
      StudentFilter(
        searchQuery: widget.current.searchQuery,
        major: _major,
        className: _className,
        minGpa: _gpaRange.start,
        maxGpa: _gpaRange.end,
        sortBy: _sortBy,
        descending: _descending,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = _availableClasses;
    final canPickClass = _major != null;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.sm,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Bộ lọc nâng cao', style: AppTypography.heading),
            const SizedBox(height: AppSpacing.md),

            // Ngành học
            DropdownButtonFormField<String?>(
              initialValue: _major,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Ngành học'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Tất cả ngành'),
                ),
                ...AcademicOptions.majors.map(
                  (m) => DropdownMenuItem<String?>(value: m, child: Text(m)),
                ),
              ],
              onChanged: (v) => setState(() {
                _major = v;
                // Reset lớp khi đổi ngành
                _className = null;
              }),
            ),
            const SizedBox(height: AppSpacing.md),

            // Lớp (phụ thuộc Ngành)
            DropdownButtonFormField<String?>(
              key: ValueKey('filter-class-$_major'),
              initialValue:
                  canPickClass && classes.contains(_className) ? _className : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Lớp'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Tất cả lớp'),
                ),
                ...classes.map(
                  (c) => DropdownMenuItem<String?>(value: c, child: Text(c)),
                ),
              ],
              onChanged: canPickClass ? (v) => setState(() => _className = v) : null,
            ),
            const SizedBox(height: AppSpacing.md),

            // Khoảng GPA
            Text(
              'Khoảng điểm GPA: ${_gpaRange.start.toStringAsFixed(1)} – '
              '${_gpaRange.end.toStringAsFixed(1)}',
              style: AppTypography.smallMedium,
            ),
            RangeSlider(
              values: _gpaRange,
              min: 0,
              max: 4,
              divisions: 40,
              labels: RangeLabels(
                _gpaRange.start.toStringAsFixed(1),
                _gpaRange.end.toStringAsFixed(1),
              ),
              onChanged: (v) => setState(() => _gpaRange = v),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Sắp xếp
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<StudentSortField>(
                    initialValue: _sortBy,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Sắp xếp theo'),
                    items: const [
                      DropdownMenuItem(
                        value: StudentSortField.studentCode,
                        child: Text('Mã sinh viên'),
                      ),
                      DropdownMenuItem(
                        value: StudentSortField.fullName,
                        child: Text('Họ tên'),
                      ),
                      DropdownMenuItem(
                        value: StudentSortField.gpa,
                        child: Text('GPA'),
                      ),
                      DropdownMenuItem(
                        value: StudentSortField.age,
                        child: Text('Tuổi'),
                      ),
                      DropdownMenuItem(
                        value: StudentSortField.enrolledAt,
                        child: Text('Ngày nhập học'),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _sortBy = v ?? StudentSortField.studentCode),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  tooltip: _descending ? 'Giảm dần' : 'Tăng dần',
                  onPressed: () => setState(() => _descending = !_descending),
                  icon: Icon(
                    _descending
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Đặt lại',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(const StudentFilter()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Áp dụng',
                    icon: Icons.check,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
