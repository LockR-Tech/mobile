import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/domain/box_test_open_qr.dart';
import 'package:smart_laundry_locker/features/locker_ops/domain/locker_box_qr.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/box_sticker_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/qr_login/domain/kiosk_qr_payload.dart';

import '../../helpers/test_helpers.dart';

/// Nội dung thật của tem ô 4 tủ CAB-TU01 (web admin › Mã QR & Tem dán ô tủ).
const _sticker =
    '{"app":"Lock.R","type":"LOCKER_BOX","lockerId":7,"lockerCode":"CAB-TU01","boxId":41,"boxNumber":4,"cellType":"STANDARD","size":"MEDIUM"}';

const _qr = LockerBoxQr(
  lockerId: 7,
  boxId: 41,
  lockerCode: 'CAB-TU01',
  boxNumber: 4,
);

Map<String, dynamic> _own({
  int id = 9,
  String type = 'RENTAL',
  String status = 'STORING',
  int lockerId = 7,
  int? sendBoxId = 41,
  int? receiveBoxId,
  String? pin = '135790',
  Map<String, dynamic> extra = const {},
}) => {
  'id': id,
  'orderCode': 'ORD-$id',
  'userId': 1,
  'type': type,
  'status': status,
  'lockerId': lockerId,
  'sendBoxId': sendBoxId,
  'receiveBoxId': receiveBoxId,
  'pinCode': pin,
  ...extra,
};

Map<String, dynamic> _incoming({int id = 20, int boxId = 41, bool ready = true}) => {
  'id': id,
  'orderCode': 'ORD-$id',
  'type': 'SEND',
  'status': 'STORING',
  'lockerId': 7,
  'boxId': boxId,
  'boxNumber': 4,
  'readyForPickup': ready,
  'pickupPin': '246810',
};

BoxStickerMatch _match({
  List<Map<String, dynamic>> my = const [],
  List<Map<String, dynamic>> incoming = const [],
}) => matchBoxSticker(_qr, myOrders: my, incoming: ReceiverOrder.listFrom(incoming));

class _FakeOps extends LockerOpsService {
  _FakeOps({
    this.my = const [],
    this.incomingRows = const [],
    this.unlockResult = const {'accepted': true},
    this.loadError,
    this.incomingError,
  }) : super(dio: createMockDio().dio);

  final List<Map<String, dynamic>> my;
  final List<Map<String, dynamic>> incomingRows;
  final Map<String, dynamic> unlockResult;
  final Object? loadError;
  final Object? incomingError;
  final List<String> calls = [];

  @override
  Future<List<Map<String, dynamic>>> myOrders() async {
    if (loadError != null) throw loadError!;
    return my;
  }

  @override
  Future<List<Map<String, dynamic>>> incomingOrders({
    bool activeOnly = false,
    int? limit,
  }) async {
    if (incomingError != null) throw incomingError!;
    return incomingRows;
  }

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {'name': 'Tủ TU01'};

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 43, 'boxNumber': 6},
    ],
  };

  @override
  Future<Map<String, dynamic>> unlock(int lockerId, int boxId, String pinCode) async {
    calls.add('unlock $lockerId/$boxId/$pinCode');
    return unlockResult;
  }

  @override
  Future<Map<String, dynamic>> unlockWithCode(int lockerId, String code) async {
    calls.add('code $lockerId/$code');
    return unlockResult;
  }
}

bool? _result;

Future<void> _scan(WidgetTester tester, _FakeOps ops) async {
  _result = null;
  await tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [FlutterSmartDialog.observer],
      builder: FlutterSmartDialog.init(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                _result = await openBoxFromSticker(context, _qr, service: ops),
            child: const Text('quét'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('quét'));
  await tester.pumpAndSettle();
}

void main() {
  group('LockerBoxQr.tryParse', () {
    test('đọc đúng tem thật của web admin', () {
      final qr = LockerBoxQr.tryParse('  $_sticker\n');
      expect(qr?.lockerId, 7);
      expect(qr?.boxId, 41);
      expect(qr?.boxNumber, 4);
      expect(qr?.lockerCode, 'CAB-TU01');
    });

    test('tem ô không bị nhầm với QR kiosk hay QR thử tủ', () {
      expect(KioskQrPayload.tryParse(_sticker), isNull);
      expect(BoxTestOpenQr.tryParse(_sticker), isNull);
    });

    test('từ chối nội dung khác', () {
      for (final raw in [
        '',
        'CAB-TU01',
        '{',
        '[]',
        '{"type":"OTHER","lockerId":7,"boxId":41}',
        '{"type":"LOCKER_BOX","lockerId":7}',
        '{"type":"LOCKER_BOX","lockerId":0,"boxId":41}',
        'lockr://kiosk-login?sid=x&code=y',
        'https://admin.locker-drone.tech/admin/lockers/7/open/41',
      ]) {
        expect(LockerBoxQr.tryParse(raw), isNull, reason: raw);
      }
    });
  });

  group('matchBoxSticker', () {
    test('đơn thuê đang dùng đúng ô', () {
      final order = _match(my: [_own()]).order;
      expect(order?.orderId, 9);
      expect(order?.purpose, BoxStickerPurpose.rentalAccess);
      expect(order?.isReceiver, isFalse);
    });

    test('đơn vừa tạo ⇒ bỏ đồ', () {
      expect(
        _match(my: [_own(type: 'SEND', status: 'INITIALIZED')]).order?.purpose,
        BoxStickerPurpose.drop,
      );
    });

    test('ưu tiên ô nhận như server', () {
      expect(
        _match(my: [_own(sendBoxId: 99, receiveBoxId: 41)]).order,
        isNotNull,
      );
      expect(
        _match(my: [_own(sendBoxId: 41, receiveBoxId: 99)]).order,
        isNull,
      );
    });

    test('người gửi không mở lại sau khi đã bàn giao, tự gửi cho mình thì được', () {
      expect(_match(my: [_own(type: 'SEND')]).order, isNull);
      expect(
        _match(my: [_own(type: 'SEND', extra: {'receiverId': 1})]).order?.purpose,
        BoxStickerPurpose.pickup,
      );
    });

    test('đơn drone: chưa bỏ qua tủ, chưa có hàng thì không mở', () {
      expect(
        _match(my: [_own(type: 'DRONE_DELIVERY', status: 'INITIALIZED')]).order,
        isNull,
      );
      Map<String, dynamic> drone(String stage) => _own(
        type: 'DRONE_DELIVERY',
        extra: {'receiverId': 1, 'deliveryStage': stage},
      );
      expect(_match(my: [drone('IN_FLIGHT')]).order, isNull);
      expect(_match(my: [drone('READY_FOR_PICKUP')]).order, isNotNull);
    });

    test('người nhận mở bằng mã lấy hàng; chưa sẵn sàng thì không', () {
      expect(_match(incoming: [_incoming()]).order?.isReceiver, isTrue);
      expect(_match(incoming: [_incoming(ready: false)]).order, isNull);
    });

    test('đơn đã xong hoặc ở tủ khác không tính', () {
      final m = _match(
        my: [_own(status: 'COMPLETED'), _own(id: 10, lockerId: 8)],
      );
      expect(m.order, isNull);
      expect(m.sameLocker, isNull);
    });

    test('đơn ở ô khác cùng tủ', () {
      final m = _match(my: [_own(sendBoxId: 43)]);
      expect(m.order, isNull);
      expect(m.sameLocker?.boxId, 43);
    });
  });

  group('openBoxFromSticker', () {
    Future<void> confirm(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('box-sticker-confirm')));
      await tester.pumpAndSettle();
      // OrderBleOpen.refreshAfterOpen làm mới thêm một lần sau vài giây.
      await tester.pump(OrderBleOpen.lateRefreshDelay);
    }

    testWidgets('hỏi lại rồi mới mở đúng ô bằng PIN của đơn', (tester) async {
      final ops = _FakeOps(my: [_own()]);
      await _scan(tester, ops);
      expect(find.text('Mở ô số 4?'), findsOneWidget);
      expect(find.textContaining('#ORD-9 · Tủ TU01'), findsOneWidget);
      expect(ops.calls, isEmpty);
      await confirm(tester);
      expect(ops.calls, ['unlock 7/41/135790']);
      expect(find.text('Đã mở ô số 4'), findsOneWidget);
      await tester.tap(find.text('Đã hiểu'));
      await tester.pumpAndSettle();
      expect(_result, isTrue);
    });

    testWidgets('bấm Huỷ ⇒ không gửi lệnh mở', (tester) async {
      final ops = _FakeOps(my: [_own()]);
      await _scan(tester, ops);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(ops.calls, isEmpty);
      expect(_result, isFalse);
    });

    testWidgets('người nhận ⇒ mở bằng mã lấy hàng', (tester) async {
      final ops = _FakeOps(incomingRows: [_incoming()]);
      await _scan(tester, ops);
      await confirm(tester);
      expect(ops.calls, ['code 7/246810']);
    });

    testWidgets('server từ chối ⇒ hiện đúng lý do', (tester) async {
      final ops = _FakeOps(
        my: [_own()],
        unlockResult: {'accepted': false, 'message': 'Đã hết thời gian thuê.'},
      );
      await _scan(tester, ops);
      await confirm(tester);
      expect(find.text('Chưa mở được ô'), findsOneWidget);
      expect(find.text('Đã hết thời gian thuê.'), findsOneWidget);
    });

    testWidgets('quét nhầm ô ⇒ chỉ ô đúng, không mở', (tester) async {
      final ops = _FakeOps(my: [_own(sendBoxId: 43)]);
      await _scan(tester, ops);
      expect(find.textContaining('ô số 6, không phải ô số 4'), findsOneWidget);
      expect(ops.calls, isEmpty);
    });

    testWidgets('không có đơn ⇒ nói rõ, không mở', (tester) async {
      final ops = _FakeOps();
      await _scan(tester, ops);
      expect(
        find.text('Bạn không có đơn nào đang mở được ô số 4 ở Tủ TU01.'),
        findsOneWidget,
      );
      expect(ops.calls, isEmpty);
    });

    testWidgets('không tải được đơn ⇒ báo lỗi, không mở', (tester) async {
      final ops = _FakeOps(loadError: const LockerOpsException('Mất mạng'));
      await _scan(tester, ops);
      expect(find.text('Mất mạng'), findsOneWidget);
      expect(ops.calls, isEmpty);
    });
  });

  testWidgets('lỗi tải hàng chờ nhận: đơn của mình khớp ô vẫn mở được', (tester) async {
    final ops = _FakeOps(
      my: [_own()],
      incomingError: const LockerOpsException('Mất mạng'),
    );
    await _scan(tester, ops);
    expect(find.text('Mở ô số 4?'), findsOneWidget);
  });

  testWidgets('lỗi tải hàng chờ nhận, không khớp đơn của mình ⇒ báo lỗi thay vì "không có đơn"', (tester) async {
    await _scan(tester, _FakeOps(incomingError: const LockerOpsException('Mất mạng')));
    expect(find.text('Mất mạng'), findsOneWidget);
  });

  test('máy chủ lỗi 5xx khi xin mã Bluetooth ⇒ vẫn cho quét QR', () {
    DioException err(int status, String code) {
      final options = RequestOptions(path: '/x');
      return DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: status,
          data: {'code': code},
        ),
      );
    }

    expect(OrderBleOpen.isBlockingTokenError(err(503, 'LOCKER_LOOKUP_FAILED')), isFalse);
    expect(OrderBleOpen.isBlockingTokenError(err(500, 'INTERNAL_ERROR')), isFalse);
    expect(OrderBleOpen.isBlockingTokenError(err(409, 'ORDER_UNPAID')), isTrue);
  });
}
