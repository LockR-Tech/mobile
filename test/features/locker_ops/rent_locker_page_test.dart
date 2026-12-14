import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/config/business_config.dart';
import 'package:smart_laundry_locker/core/network/dio_client.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/core/services/locker_ble_open_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/rent_locker_page.dart';

import '../../helpers/test_helpers.dart';

class _FakeRentLockerOpsService extends LockerOpsService {
  _FakeRentLockerOpsService() : super(dio: createMockDio().dio);

  int? createRentalBoxId;
  int checkoutCalls = 0;
  int confirmDropCalls = 0;
  int unlockCalls = 0;
  int cancelCalls = 0;
  int? lastCheckoutOrderId;
  String? lastCheckoutMethod;
  int? lastConfirmOrderId;

  /// Server đã ghi nhận đơn PAID hay chưa (test bật khi "tiền về").
  bool paid = false;

  /// Bật trả lời redeem-preview (theo đúng công thức server, số dư [balance]).
  bool loyaltyEnabled = false;
  int balance = 1000;
  final List<int> previewTotals = [];
  int? sentPointsToUse;

  @override
  Future<Map<String, dynamic>> loyaltyRedeemPreview(int orderTotal) async {
    previewTotals.add(orderTotal);
    if (!loyaltyEnabled) throw StateError('no loyalty');
    final cap = (orderTotal * 50) ~/ (100 * 100);
    var points = cap < balance ? cap : balance;
    if (points < 10) points = 0;
    return {
      'enabled': true,
      'balance': balance,
      'vndPerPoint': 100,
      'maxPercent': 50,
      'minPoints': 10,
      'maxPoints': points,
      'maxDiscount': points * 100,
    };
  }

  @override
  Future<bool> orderStatus(int orderId) async => paid;


  @override
  Future<bool> awaitOrderPaid(
    int orderId, {
    Duration timeout = const Duration(seconds: 20),
    Duration interval = const Duration(milliseconds: 1500),
  }) async =>
      paid;

  @override
  Future<Map<String, dynamic>> order(int orderId) async => {
        ..._createdOrder,
        'id': orderId,
        'paymentStatus': paid ? 'PAID' : 'UNPAID',
      };

  int bleTokenCalls = 0;

  /// Mã mở ô theo đơn qua Bluetooth (F3-G11); BLE thật được thay bằng [OrderBleOpen.debugOpener].
  @override
  Future<Map<String, dynamic>> bleOrderToken(int orderId) async {
    bleTokenCalls++;
    return {
      'token': base64Url.encode(List<int>.filled(91, 1)),
      'nonce': '0123456789abcdef',
      'lockerId': 1,
      'lockerCode': 'LK1',
      'boxNumber': 4,
      'deviceName': 'LOCKR_LK1',
      'orderId': orderId,
      'action': 'DROP',
    };
  }

  @override
  Future<Map<String, dynamic>> unlock(int lockerId, int boxId, String pinCode) async {
    unlockCalls++;
    return {'accepted': true, 'nextStep': 'CONFIRM_DROP'};
  }

  final Map<String, dynamic> _createdOrder = {
    'id': 81,
    'type': 'RENTAL',
    'status': 'INITIALIZED',
    'paymentStatus': 'UNPAID',
    'totalPrice': 20000,
    'lockerId': 5,
    'sendBoxId': 5004,
    'pinCode': '490912',
    'qrToken': 'QR-490912',
    'orderCode': 'ORD-81',
    'createdAt': '2026-07-24T09:00:00',
    'pickupDeadline': null,
  };

  @override
  Future<Map<String, dynamic>> createRental({
    required int lockerId,
    required String cellType,
    required int hours,
    String? note,
    String? promotionCode,
    int? boxId,
    int? pointsToUse,
  }) async {
    createRentalBoxId = boxId;
    sentPointsToUse = pointsToUse;
    return Map.of(_createdOrder);
  }

  @override
  Future<Map<String, dynamic>> checkout(
    int orderId,
    String method, {
    String? bankCode,
    String? returnUrl,
    String? description,
    String? orderCode,
  }) async {
    checkoutCalls++;
    lastCheckoutOrderId = orderId;
    lastCheckoutMethod = method;
    return {
      'id': 991,
      'orderId': orderId,
      'method': method,
      'status': 'PENDING',
      'qrCodeUrl':
          'https://img.vietqr.io/image/970422-0123456789-compact2.jpg?amount=20000&addInfo=LKR81&accountName=LOCKR',
      'bankTransfer': {
        'bankBin': '970422',
        'accountNo': '0123456789',
        'accountName': 'LOCKR',
        'amount': 20000,
        'transferContent': 'LKR81',
      },
    };
  }

  @override
  Future<Map<String, dynamic>> confirmDrop(int orderId) async {
    confirmDropCalls++;
    lastConfirmOrderId = orderId;
    // Server ghi lại đơn: các lượt tải lại sau thấy đúng trạng thái mới.
    _createdOrder.addAll({
      'status': 'STORING',
      'pickupDeadline': '2026-07-24T13:00:00',
    });
    return {
      ..._createdOrder,
      'id': orderId,
      'paymentStatus': 'UNPAID',
    };
  }

  /// Đơn đổi ở nơi khác (kiosk, hệ thống): server ghi lại đơn.
  void serverUpdate(Map<String, dynamic> changes) => _createdOrder.addAll(changes);

  @override
  Future<Map<String, dynamic>> cancelOrder(int orderId, {int? reason}) async {
    cancelCalls++;
    return {'id': orderId, 'status': 'CANCELED'};
  }

  @override
  Future<List<Map<String, dynamic>>> paymentsByOrder(int orderId) async {
    if (paid) {
      return [
        {
          'id': 991,
          'orderId': orderId,
          'status': 'COMPLETED',
          'amount': 20000,
        }
      ];
    }
    return const [];
  }
}

void main() {
  setUp(() {
    OrderBleOpen.debugOpener = (ticket, onStep) async {
      onStep(BleOpenStep.scanning);
      return BleOpenOutcome.ok(ticket.boxNumber);
    };
    addTearDown(() => OrderBleOpen.debugOpener = null);
    DioClient.instance.init(baseUrl: kTestBaseUrl);
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '99', roles: ['CUSTOMER']),
    });
    useBusinessConfig();
  });

  testWidgets('hiển thị giá, kích thước ô và giờ thuê theo cấu hình admin', (
    tester,
  ) async {
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.rental-rate-standard': 6000,
          'app.order.rental-rate-xl': 12000,
          'app.order.rental-min-hours': 2,
          'app.order.rental-max-hours': 12,
          'app.order.rental-default-hours': 3,
          'app.order.rental-quick-hours': [3, 6, 48],
          'app.order.pickup-overtime-fee-per-hour': 1000,
          'app.order.pickup-max-overtime-fee': 30000,
          'app.order.pickup-max-overtime-percent': 40,
        },
        locker: {
          'app.locker.cell-dimensions-standard': '40 × 40 × 40 cm',
          'app.locker.cell-dimensions-xl': '60 × 90 × 50 cm',
        },
      ),
    );
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: RentLockerPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: _FakeRentLockerOpsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Giá ngày mặc định của catalog (40.000đ / 80.000đ).
    expect(find.text('6.000đ/giờ · 40.000đ/ngày'), findsOneWidget);
    expect(find.text('12.000đ/giờ · 80.000đ/ngày'), findsOneWidget);
    // Tối đa 12 giờ ⇒ không có chế độ theo ngày.
    expect(find.text('Theo ngày'), findsNothing);
    expect(find.text('40 × 40 × 40 cm'), findsOneWidget);
    expect(find.text('60 × 90 × 50 cm'), findsOneWidget);
    // Nút nhanh ngoài [min, max] bị bỏ.
    expect(find.text('3h'), findsOneWidget);
    expect(find.text('6h'), findsOneWidget);
    expect(find.text('48h'), findsNothing);
    expect(find.text('3 giờ'), findsOneWidget);
    expect(find.text('18.000đ'), findsOneWidget);

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 2);
    expect(slider.max, 12);
    expect(
      find.textContaining(
        'Thuê từ 2 giờ đến 12 giờ. Thuê từ 7 giờ trong một ngày chỉ tính giá '
        'ngày 40.000đ. Quá giờ thuê tính 6.000đ/giờ cho tới khi lấy đồ hoặc '
        'gia hạn.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('6h'));
    await tester.pumpAndSettle();
    expect(find.text('36.000đ'), findsOneWidget);
  });

  testWidgets('thuê theo ngày: mỗi ngày tính giá ngày, giờ lẻ không vượt giá ngày', (
    tester,
  ) async {
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.rental-rate-standard': 5000,
          'app.order.rental-daily-rate-standard': 40000,
          'app.order.rental-min-hours': 1,
          'app.order.rental-max-hours': 72,
          'app.order.rental-default-hours': 4,
          'app.order.rental-quick-hours': [2, 4, 8, 12, 24],
        },
      ),
    );
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: RentLockerPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: _FakeRentLockerOpsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Theo giờ: nút 24h chuyển sang tab ngày, thanh kéo dừng ở 23 giờ.
    expect(find.text('24h'), findsNothing);
    expect(tester.widget<Slider>(find.byType(Slider)).max, 23);
    await tester.tap(find.text('12h'));
    await tester.pumpAndSettle();
    expect(find.text('40.000đ'), findsOneWidget);

    await tester.tap(find.text('Theo ngày'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    expect(find.text('1 ngày · 24 giờ'), findsOneWidget);
    // Tối đa 72 giờ ⇒ chỉ tới 3 ngày.
    expect(find.text('7 ngày'), findsNothing);

    await tester.tap(find.text('3 ngày'));
    await tester.pumpAndSettle();
    expect(find.text('3 ngày · 72 giờ'), findsOneWidget);
    expect(find.text('120.000đ'), findsOneWidget);
    expect(find.textContaining('Thuê tủ · 3 ngày'), findsOneWidget);

    await tester.tap(find.byTooltip('Bớt 1 ngày'));
    await tester.pumpAndSettle();
    expect(find.text('2 ngày · 48 giờ'), findsOneWidget);
    expect(find.text('80.000đ'), findsOneWidget);
  });

  testWidgets('pays for real, opens the box, then confirms — never auto-confirms', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeRentLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: RentLockerPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          locationName: 'Cửa hàng A',
          initialCellType: 'STANDARD',
          initialBoxId: 5004,
          initialBoxNumber: 4,
          service: service,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Thuê ngay'));
    // Mã VietQR có vòng chờ chạy liên tục ⇒ chỉ pump theo khung.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(service.createRentalBoxId, 5004);
    // Vừa tạo đơn là hiện ngay mã VietQR SePay (một checkout), chưa lộ mã mở ô,
    // chưa cho mở; không bảng chọn phương thức, không ví, không nút giả lập.
    expect(service.checkoutCalls, 1);
    expect(service.lastCheckoutOrderId, 81);
    expect(service.lastCheckoutMethod, 'SEPAY');
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    expect(find.text('Số tiền cần chuyển:'), findsOneWidget);
    expect(find.text('20.000đ'), findsWidgets);
    expect(find.text('LKR81'), findsOneWidget);
    expect(find.text('Thanh toán bằng app ngân hàng'), findsOneWidget);
    expect(find.text('Chọn phương thức thanh toán'), findsNothing);
    expect(find.text('Ví của tôi'), findsNothing);
    expect(find.textContaining('Giả lập'), findsNothing);
    expect(find.textContaining('mở ô số 4'), findsNothing);
    expect(find.text('Mở ô để bỏ đồ'), findsNothing);
    expect(service.unlockCalls, 0);

    // Dựng lại màn / hỏi trạng thái nhiều lần không tạo thêm giao dịch.
    await tester.pump(const Duration(seconds: 7));
    expect(service.checkoutCalls, 1);

    // Tiền về ⇒ hỏi định kỳ thấy PAID, màn chuyển sang bước PIN / mở ô.
    service.paid = true;
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(service.checkoutCalls, 1);
    expect(find.text('Quét mã VietQR để thanh toán'), findsNothing);
    expect(find.textContaining('mở ô số 4'), findsOneWidget);
    expect(service.confirmDropCalls, 0);

    final openButton = find.text('Mở ô để bỏ đồ');
    await tester.dragUntilVisible(
      openButton,
      find.byType(Scrollable).first,
      const Offset(0, -300),
    );
    // SnackBar "Thanh toán thành công" có thể che nút ⇒ gọi thẳng onTap.
    tester
        .widget<InkWell>(find.ancestor(of: openButton, matching: find.byType(InkWell)).first)
        .onTap
        ?.call();
    // Một nút "Mở ô": thử Bluetooth ngay; mở được thì xác nhận bắt đầu kỳ thuê.
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(service.bleTokenCalls, 1);
    expect(service.unlockCalls, 0);
    expect(service.confirmDropCalls, 1);
    expect(service.lastConfirmOrderId, 81);
    expect(find.text('Tôi đã bỏ đồ — bắt đầu kỳ thuê'), findsNothing);
    await drainToasts(tester);
  });

  testWidgets('kết thúc thuê ở kiosk ⇒ màn tự báo đã kết thúc, không còn mã / nút mở ô', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeRentLockerOpsService()..paid = true;

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: RentLockerPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          initialCellType: 'STANDARD',
          initialBoxId: 5004,
          initialBoxNumber: 4,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thuê ngay'));
    await tester.pump();
    // Lượt hỏi thanh toán / tải ngầm thấy PAID ⇒ hiện mã mở ô.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byType(AccessCredentials), findsOneWidget);

    // Cất đồ + kết thúc thuê ngay tại kiosk.
    service.serverUpdate({'status': 'COMPLETED'});
    AppEventBus.instance.emit(const OrderChangedEvent(orderId: '81'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Lượt thuê đã kết thúc'), findsOneWidget);
    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.text('Mở ô để bỏ đồ'), findsNothing);
    expect(find.text('Xong — xem trong Đơn của tôi'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets(
    'điểm thưởng: đổi giờ thuê thì tạm tính đổi ngay và hỏi lại server, '
    'tạo đơn gửi pointsToUse',
    (tester) async {
      useBusinessConfig(
        BusinessConfig.fromPublicMaps(
          order: {
            'app.order.rental-rate-standard': 5000,
            'app.order.rental-default-hours': 4,
            'app.order.rental-quick-hours': [4, 8],
          },
        ),
      );
      await tester.binding.setSurfaceSize(const Size(800, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final service = _FakeRentLockerOpsService()
        ..loyaltyEnabled = true
        ..balance = 150;

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: RentLockerPage(
            initialLockerId: 5,
            initialLockerName: 'Tủ demo',
            initialCellType: 'STANDARD',
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 4 giờ × 5.000đ = 20.000đ ⇒ tối đa 50% = 100 điểm.
      expect(service.previewTotals, [20000]);
      await tester.tap(find.byKey(const ValueKey('loyalty-redeem-switch')));
      await tester.pumpAndSettle();
      expect(find.text('Điểm thưởng: -10.000đ (100 điểm)'), findsOneWidget);
      expect(find.text('10.000đ'), findsOneWidget);

      // 8 giờ = 40.000đ ⇒ 50% = 200 điểm nhưng chỉ có 150 điểm.
      await tester.tap(find.text('8h'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Điểm thưởng: -15.000đ (150 điểm)'), findsOneWidget);
      expect(find.text('25.000đ'), findsOneWidget);
      // Hỏi lại server sau khi ngừng đổi (debounce).
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(service.previewTotals, [20000, 40000]);

      await tester.tap(find.text('Thuê ngay'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(service.sentPointsToUse, 150);
    },
  );

  testWidgets('bấm quay lại ở màn thanh toán QR trở về màn chọn thông tin thuê', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeRentLockerOpsService();
    var exited = false;

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await Navigator.of(ctx).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => RentLockerPage(
                        initialLockerId: 5,
                        initialLockerName: 'Tủ demo',
                        initialCellType: 'STANDARD',
                        service: service,
                      ),
                    ),
                  );
                  exited = true;
                },
                child: const Text('Mở thuê tủ'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở thuê tủ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('12h'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Cất ba lô');
    await tester.tap(find.text('Thuê ngay'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Quay lại sửa thông tin?'), findsOneWidget);

    await tester.tap(find.text('Quay lại sửa'));
    await tester.pumpAndSettle();

    expect(exited, isFalse);
    expect(service.cancelCalls, 1);
    expect(find.text('Quét mã VietQR để thanh toán'), findsNothing);
    expect(find.text('12 giờ'), findsOneWidget);
    expect(find.text('Cất ba lô'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('cuộn lên rồi cuộn xuống không làm mất trạng thái bật dùng điểm thưởng', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeRentLockerOpsService()
      ..loyaltyEnabled = true
      ..balance = 500;

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: RentLockerPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          initialCellType: 'STANDARD',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    final toggleFinder = find.byKey(const ValueKey('loyalty-redeem-switch'));
    await tester.dragUntilVisible(toggleFinder, scrollable, const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(toggleFinder).value, isFalse);
    expect(service.previewTotals, hasLength(1));

    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggleFinder).value, isTrue);

    // Cuộn lên đỉnh màn hình để khuất hoàn toàn khối điểm thưởng, rồi cuộn xuống lại.
    await tester.drag(scrollable, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(toggleFinder, scrollable, const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(toggleFinder).value, isTrue);
    expect(
      service.previewTotals,
      hasLength(1),
      reason: 'Không được tháo widget và gọi lại redeem-preview khi cuộn',
    );
    await drainToasts(tester);
  });
}
