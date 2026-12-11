// test/qa_audit_test.dart
import 'package:certifi/core/router/app_routes.dart';
import 'package:certifi/core/widgets/app_skeleton.dart';
import 'package:certifi/core/widgets/dod_state_builder.dart';
import 'package:certifi/features/auth/domain/entities/auth_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('1. Kiểm thử Ma trận Phân quyền RBAC (3 Role)', () {
    test('Chỉ Admin mới được phép truy cập /users', () {
      expect(AppRoutes.canAccess(AppRoutes.users, UserRole.admin), isTrue);
      expect(AppRoutes.canAccess(AppRoutes.users, UserRole.manager), isFalse);
      expect(AppRoutes.canAccess(AppRoutes.users, UserRole.employee), isFalse);
    });

    test(
      'Cả 3 role đều truy cập được /students, /certificates và /profile',
      () {
        for (final role in UserRole.values) {
          expect(AppRoutes.canAccess(AppRoutes.students, role), isTrue);
          expect(AppRoutes.canAccess(AppRoutes.certificates, role), isTrue);
          expect(AppRoutes.canAccess(AppRoutes.profile, role), isTrue);
        }
      },
    );
  });

  group('2. Kiểm thử đủ 4 trạng thái DoD & Cấm Spinner trên Mobile 360px', () {
    Future<void> pumpState(
      WidgetTester tester,
      AsyncValue<List<String>> state, {
      VoidCallback? onRetry,
      VoidCallback? onEmptyCta,
    }) async {
      // Ép kích thước màn hình điện thoại Android nhỏ (360 x 740) để bắt mọi lỗi overflow
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DoDStateBuilder<List<String>>(
              asyncValue: state,
              isEmpty: (list) => list.isEmpty,
              emptyTitle: 'Danh sách trống',
              emptySubtitle: 'Chưa có dữ liệu',
              emptyCtaLabel: 'Thêm mới',
              onEmptyCtaPressed: onEmptyCta ?? () {},
              onRetry: onRetry ?? () {},
              dataBuilder: (items) => Text('Có ${items.length} mục'),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('State 1 — Loading dùng Skeleton, tuyệt đối KHÔNG có Spinner', (
      tester,
    ) async {
      await pumpState(tester, const AsyncLoading());
      expect(find.byType(AppDataTableSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('State 2 — Empty hiển thị icon + nút CTA hoạt động', (
      tester,
    ) async {
      var ctaTapped = false;
      await pumpState(
        tester,
        const AsyncData([]),
        onEmptyCta: () => ctaTapped = true,
      );
      expect(find.text('Danh sách trống'), findsOneWidget);
      await tester.tap(find.text('Thêm mới'));
      await tester.pump();
      expect(ctaTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'State 3 — Error hiển thị thông báo lỗi + nút Thử lại hoạt động',
      (tester) async {
        var retried = false;
        await pumpState(
          tester,
          AsyncError(Exception('Mất kết nối mạng'), StackTrace.empty),
          onRetry: () => retried = true,
        );
        expect(find.text('Thử lại'), findsOneWidget);
        await tester.tap(find.text('Thử lại'));
        await tester.pump();
        expect(retried, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('State 4 — Happy Path hiển thị đúng dữ liệu chuẩn', (
      tester,
    ) async {
      await pumpState(tester, const AsyncData(['A', 'B']));
      expect(find.text('Có 2 mục'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
