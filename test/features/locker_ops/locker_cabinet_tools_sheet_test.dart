import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_cabinet_tools_sheet.dart';

import '../../helpers/test_helpers.dart';

DioException _apiError(String code, {int status = 409}) {
  final options = RequestOptions(path: '/api/locker-technician/cabinet');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'success': false, 'code': code, 'message': 'Thông báo tiếng Việt của server'},
    ),
  );
}

/// KTV đang giữ phiếu dùng lệnh an toàn + xem nhật ký tủ (F3-G19).
class _FakeCabinetService extends LockerOpsService {
  _FakeCabinetService({this.lidStatus = 'ACCEPTED', this.openError})
      : super(dio: createMockDio().dio);

  final String lidStatus;
  final Object? openError;
  final calls = <String>[];

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
        'cells': [
          {'id': 44, 'boxNumber': 1, 'status': 'FAULT'},
          {'id': 45, 'boxNumber': 2, 'status': 'OCCUPIED'},
          {'id': 46, 'boxNumber': 3, 'status': 'AVAILABLE'},
          {'id': 47, 'boxNumber': 4, 'status': 'FAULT', 'preFaultStatus': 'OCCUPIED'},
        ],
      };

  @override
  Future<List<Map<String, dynamic>>> cabinetControlLogs(int lockerId, {int limit = 50}) async => [
        {
          'id': 1,
          'source': 'WEB',
          'action': 'LID_HOME',
          'status': 'SUCCESS',
          'message': 'Tủ đã nhận lệnh nắp home',
          'occurredAt': '2026-12-02T03:00:00',
        },
        {
          'id': 2,
          'source': 'CABINET',
          'action': 'BOX_OPEN',
          'boxId': 44,
          'boxNumber': 1,
          'status': 'TIMEOUT',
          'occurredAt': '2026-12-02T02:00:00',
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> cabinetAccessLogs(int lockerId, {int limit = 100}) async => [
        {
          'id': 9,
          'boxId': 46,
          'credentialType': 'PIN',
          'result': 'FAILED',
          'message': 'Sai mã PIN',
          'createdAt': '2026-12-02T01:00:00',
        },
      ];

  @override
  Future<Map<String, dynamic>> cabinetLid(int lockerId, String action, {int axis = 1}) async {
    calls.add('lid:$action');
    return {'accepted': lidStatus != 'TIMEOUT', 'status': lidStatus, 'message': 'x'};
  }

  @override
  Future<Map<String, dynamic>> cabinetOpenBox(int lockerId, int boxId) async {
    calls.add('open:$boxId');
    if (openError != null) throw openError!;
    return {'accepted': true, 'status': 'ACCEPTED'};
  }
}

Future<void> _pump(WidgetTester tester, Widget sheet, {Size size = const Size(360, 800)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  L10n.load(L10n.vi);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: sheet)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dừng nắp gửi ngay, nắp về gốc phải xác nhận', (tester) async {
    final service = _FakeCabinetService();
    await _pump(tester, LockerCabinetToolsSheet(service: service, lockerId: 7, lockerName: 'Tủ TU01'));

    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-stop')));
    await tester.pumpAndSettle();
    expect(service.calls, ['lid:stop']);
    expect(find.text('Tủ đã nhận lệnh'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-home')));
    await tester.pumpAndSettle();
    expect(service.calls, ['lid:stop'], reason: 'chưa xác nhận thì chưa gửi');
    await tester.tap(find.widgetWithText(FilledButton, 'Nắp về gốc'));
    await tester.pumpAndSettle();
    expect(service.calls, ['lid:stop', 'lid:home']);
  });

  testWidgets('tủ không phản hồi ⇒ báo kiểm tra nguồn và mạng', (tester) async {
    await _pump(tester, LockerCabinetToolsSheet(service: _FakeCabinetService(lidStatus: 'TIMEOUT'), lockerId: 7));
    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-stop')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tủ không phản hồi'), findsOneWidget);
  });

  testWidgets('phiếu cấp ô: mở thử đúng ô của phiếu sau khi xác nhận', (tester) async {
    final service = _FakeCabinetService();
    await _pump(tester, LockerCabinetToolsSheet(service: service, lockerId: 7, boxId: 44, boxNumber: 1));
    expect(find.text('Mở thử ô 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mở thử ô'));
    await tester.pumpAndSettle();
    expect(service.calls, ['open:44']);
  });

  testWidgets('phiếu cả tủ: chỉ cho chọn ô không giữ hàng', (tester) async {
    final service = _FakeCabinetService();
    await _pump(tester, LockerCabinetToolsSheet(service: service, lockerId: 7));
    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cabinet-pick-box-44')), findsOneWidget);
    expect(find.byKey(const ValueKey('cabinet-pick-box-45')), findsNothing);
    expect(find.byKey(const ValueKey('cabinet-pick-box-47')), findsNothing, reason: 'ô báo lỗi nhưng còn hàng');
    await tester.tap(find.byKey(const ValueKey('cabinet-pick-box-46')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mở thử ô'));
    await tester.pumpAndSettle();
    expect(service.calls, ['open:46']);
  });

  testWidgets('server từ chối ô đang giữ hàng ⇒ câu hướng dẫn dùng Mở khẩn cấp', (tester) async {
    final service = _FakeCabinetService(openError: _apiError('BOX_IN_USE'));
    await _pump(tester, LockerCabinetToolsSheet(service: service, lockerId: 7, boxId: 45, boxNumber: 2));
    await tester.tap(find.byKey(const ValueKey('cabinet-cmd-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mở thử ô'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mở khẩn cấp'), findsOneWidget);
  });

  testWidgets('hai tab nhật ký điều khiển và IoT', (tester) async {
    await _pump(tester, LockerCabinetToolsSheet(service: _FakeCabinetService(), lockerId: 7));
    expect(find.text('Nắp về gốc'), findsWidgets);
    expect(find.text('Mở ô 1'), findsOneWidget);
    expect(find.text('Tại tủ'), findsNothing, reason: 'nguồn nằm trong dòng phụ cùng giờ');
    expect(find.textContaining('Tại tủ'), findsOneWidget);
    expect(find.text('Không phản hồi'), findsOneWidget);

    await tester.tap(find.text('Nhật ký IoT'));
    await tester.pumpAndSettle();
    expect(find.text('Ô 3 · PIN'), findsOneWidget);
    expect(find.text('Sai mã PIN'), findsOneWidget);
    expect(find.text('Lỗi'), findsOneWidget);
  });

  testWidgets('màn hẹp 320 px không tràn', (tester) async {
    await _pump(
      tester,
      LockerCabinetToolsSheet(service: _FakeCabinetService(), lockerId: 7, boxId: 44, boxNumber: 1),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
  });
}
