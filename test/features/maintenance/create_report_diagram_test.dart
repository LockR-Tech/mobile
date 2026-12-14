import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/services/realtime_notification_service.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/pages/create_report_page.dart';

import '../../helpers/test_helpers.dart';

class _FakeReportLockerService extends LockerOpsService {
  _FakeReportLockerService(this.cells) : super(dio: createMockDio().dio);

  final List<Map<String, dynamic>> cells;
  int layoutCalls = 0;

  @override
  Future<List<Map<String, dynamic>>> lockers({bool all = false}) async => [
    {'id': 1, 'name': 'Tủ A', 'code': 'CAB-01', 'status': 'ACTIVE'},
  ];

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async {
    layoutCalls += 1;
    return {
      'id': lockerId,
      'status': 'ACTIVE',
      'cells': cells,
    };
  }
}

Widget _wrapPage(LockerOpsService service) => MaterialApp(
  builder: smartDialogBuilder(),
  navigatorObservers: smartDialogObservers,
  home: CreateReportPage(
    lockerId: '1',
    cabinetId: '1',
    lockerName: 'Tủ A',
    service: service,
  ),
);

void main() {
  setUp(() {
    createMockApiClient();
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '99', roles: ['CUSTOMER']),
    });
  });

  testWidgets(
    'sơ đồ tủ 1-based với ô XL ở (2,1) xếp đúng 3 cột, màn hình trên ô XL',
    (tester) async {
      final cells = [
        {
          'id': 101,
          'boxNumber': 1,
          'rowIndex': 2,
          'colIndex': 1,
          'cellType': 'XL',
          'size': 'XL',
          'status': 'AVAILABLE',
        },
        {
          'id': 102,
          'boxNumber': 2,
          'rowIndex': 1,
          'colIndex': 2,
          'cellType': 'DRONE',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
        {
          'id': 103,
          'boxNumber': 3,
          'rowIndex': 1,
          'colIndex': 3,
          'cellType': 'DRONE',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
        {
          'id': 104,
          'boxNumber': 4,
          'rowIndex': 2,
          'colIndex': 2,
          'cellType': 'STANDARD',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
        {
          'id': 105,
          'boxNumber': 5,
          'rowIndex': 2,
          'colIndex': 3,
          'cellType': 'STANDARD',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
        {
          'id': 106,
          'boxNumber': 6,
          'rowIndex': 3,
          'colIndex': 2,
          'cellType': 'STANDARD',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
        {
          'id': 107,
          'boxNumber': 7,
          'rowIndex': 3,
          'colIndex': 3,
          'cellType': 'STANDARD',
          'size': 'MEDIUM',
          'status': 'AVAILABLE',
        },
      ];

      await tester.pumpWidget(_wrapPage(_FakeReportLockerService(cells)));
      await tester.pumpAndSettle();

      Rect tileRect(Finder label) => tester.getRect(
        find.ancestor(of: label, matching: find.byType(GestureDetector)).first,
      );

      final screenRect = tileRect(find.text(L10n.current.crKioskScreen));
      final box1Rect = tileRect(find.text('#1'));
      final box2Rect = tileRect(find.text('#2'));
      final box3Rect = tileRect(find.text('#3'));
      final box4Rect = tileRect(find.text('#4'));
      final box6Rect = tileRect(find.text('#6'));

      // Màn hình Kiosk nằm cùng cột 1 với #1, và ngay phía trên #1.
      expect((screenRect.center.dx - box1Rect.center.dx).abs(), lessThan(1));
      expect((screenRect.width - box1Rect.width).abs(), lessThan(1));
      expect(screenRect.bottom, lessThan(box1Rect.top));

      // Chỉ có đúng 3 cột: #2/#4/#6 thẳng cột 2, #3 nằm cột 3, không bị đẩy sang cột 4.
      expect((box2Rect.center.dx - box4Rect.center.dx).abs(), lessThan(1));
      expect((box4Rect.center.dx - box6Rect.center.dx).abs(), lessThan(1));
      expect(box2Rect.left, greaterThan(box1Rect.right));
      expect(box3Rect.left, greaterThan(box2Rect.right));

      // Chiều rộng 3 cột bằng nhau (không chèn thêm cột trống ở giữa).
      expect((box1Rect.width - box2Rect.width).abs(), lessThan(1));
      expect((box2Rect.width - box3Rect.width).abs(), lessThan(1));
      expect((box2Rect.left - box1Rect.right), lessThan(20));
      expect((box3Rect.left - box2Rect.right), lessThan(20));

      // Ô XL (#1) cao bằng 2 hàng (#4 + #6 + khoảng cách).
      expect((box1Rect.height - (box4Rect.height * 2 + 6)).abs(), lessThan(1));

      // Hàng ngang khớp nhau: Screen cùng hàng #2/#3; #1 bắt đầu cùng hàng #4.
      expect((screenRect.top - box2Rect.top).abs(), lessThan(1));
      expect((box1Rect.top - box4Rect.top).abs(), lessThan(1));
    },
  );

  testWidgets('tủ không có ô XL vẫn hiện màn hình Kiosk ở (1,1)', (
    tester,
  ) async {
    final cells = [
      {
        'id': 201,
        'boxNumber': 1,
        'rowIndex': 2,
        'colIndex': 1,
        'cellType': 'STANDARD',
        'status': 'AVAILABLE',
      },
      {
        'id': 202,
        'boxNumber': 2,
        'rowIndex': 1,
        'colIndex': 2,
        'cellType': 'STANDARD',
        'status': 'AVAILABLE',
      },
      {
        'id': 203,
        'boxNumber': 3,
        'rowIndex': 2,
        'colIndex': 2,
        'cellType': 'STANDARD',
        'status': 'AVAILABLE',
      },
    ];

    await tester.pumpWidget(_wrapPage(_FakeReportLockerService(cells)));
    await tester.pumpAndSettle();

    Rect tileRect(Finder label) => tester.getRect(
      find.ancestor(of: label, matching: find.byType(GestureDetector)).first,
    );

    final screenRect = tileRect(find.text(L10n.current.crKioskScreen));
    final box1Rect = tileRect(find.text('#1'));
    final box2Rect = tileRect(find.text('#2'));

    expect((screenRect.center.dx - box1Rect.center.dx).abs(), lessThan(1));
    expect(screenRect.bottom, lessThan(box1Rect.top));
    expect(box2Rect.left, greaterThan(screenRect.right));
    expect((screenRect.top - box2Rect.top).abs(), lessThan(1));
  });

  testWidgets('thiếu toạ độ vẫn hiển thị đủ các ô theo số ô tăng dần', (
    tester,
  ) async {
    final cells = [
      {'id': 303, 'boxNumber': 3, 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
      {'id': 301, 'boxNumber': 1, 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
      {'id': 302, 'boxNumber': 2, 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
    ];

    await tester.pumpWidget(_wrapPage(_FakeReportLockerService(cells)));
    await tester.pumpAndSettle();

    expect(find.text(L10n.current.crKioskScreen), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);

    final box1Rect = tester.getRect(find.text('#1'));
    final box2Rect = tester.getRect(find.text('#2'));
    final box3Rect = tester.getRect(find.text('#3'));

    expect(box1Rect.left, lessThan(box2Rect.left));
    expect(box3Rect.top, greaterThan(box1Rect.bottom));
  });

  testWidgets('màn báo sự cố tải lại sơ đồ khi có sự kiện lockerAvailability hoặc RealtimeResync', (
    tester,
  ) async {
    final service = _FakeReportLockerService([
      {'id': 401, 'boxNumber': 1, 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
    ]);

    await tester.pumpWidget(_wrapPage(service));
    await tester.pumpAndSettle();
    expect(service.layoutCalls, 1);

    RealtimeNotificationService.instance.debugEmitLockerAvailability(1);
    await tester.pumpAndSettle();
    expect(service.layoutCalls, 2);

    AppEventBus.instance.emit(RealtimeResyncEvent());
    await tester.pumpAndSettle();
    expect(service.layoutCalls, 3);
  });
}
