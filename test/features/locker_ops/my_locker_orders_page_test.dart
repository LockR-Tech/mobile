import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_laundry_locker/core/config/business_config.dart';
import 'package:smart_laundry_locker/core/presentation/pages/directions_map_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/my_locker_orders_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

import '../../helpers/test_helpers.dart';

class _FakeLockerOpsService extends LockerOpsService {
  _FakeLockerOpsService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 21,
      'type': 'DRONE_DELIVERY',
      'status': 'ACCEPTED',
      'deliveryStage': 'ACCEPTED',
      'paymentStatus': 'UNPAID',
      'pinCode': '123456',
      'qrToken': 'QR-123',
      'lockerId': 5,
      'orderCode': 'ORD-21',
      'createdAt': '2026-07-15T09:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ demo',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 5001, 'boxNumber': 1},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakeRentalExtendLockerOpsService extends LockerOpsService {
  _FakeRentalExtendLockerOpsService() : super(dio: createMockDio().dio);

  /// Mốc thời gian dạng backend trả về: UTC, không hậu tố Z.
  ///
  /// Trước đây đơn mẫu ghi cứng hạn `2026-07-15`, tới lúc chạy thì đã quá hạn nên
  /// màn hiện thêm nút "Thanh toán phí quá giờ" — đúng hành vi sau khi có tính năng
  /// trả phí quá hạn để mở ô, nhưng phá tiền đề của test là đơn đã trả đủ, chưa có
  /// nút thanh toán nào. Dùng mốc tương đối để test không hỏng lại theo thời gian.
  static String _iso(Duration offset) =>
      DateTime.now().toUtc().add(offset).toIso8601String().split('.').first;

  final Map<String, dynamic> _order = {
    'id': 31,
    'type': 'RENTAL',
    'status': 'STORING',
    'paymentStatus': 'PAID',
    'totalPrice': 10000,
    'pickupDeadline': _iso(const Duration(hours: 5)),
    'lockerId': 5,
    'sendBoxId': 5001,
    'pinCode': '654321',
    'orderCode': 'ORD-31',
    'createdAt': _iso(const Duration(hours: -3)),
  };

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [Map.of(_order)];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ thuê',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 5001, 'boxNumber': 8},
    ],
  };

  int? lastExtendHours;
  int checkoutCalls = 0;

  @override
  Future<Map<String, dynamic>> extendRental(int orderId, int hours) async {
    lastExtendHours = hours;
    _order['paidAmount'] ??= _order['totalPrice'];
    _order['paymentStatus'] = 'UNPAID';
    _order['pendingExtensionHours'] = hours;
    _order['pendingExtensionFee'] = 5000 * hours;
    _order['totalPrice'] = (_order['totalPrice'] as int) + 5000 * hours;
    return Map.of(_order);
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
    return {
      'id': 51,
      'orderId': orderId,
      'method': method,
      'status': 'PENDING',
      'qrCodeUrl':
          'https://img.vietqr.io/image/970422-0123456789-compact2.jpg?amount=15000&addInfo=LKR31&accountName=LOCKR',
    };
  }

  @override
  Future<bool> orderStatus(int orderId) async => false;

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

/// Đơn gửi hàng của người gửi: chưa bỏ hàng, chưa trả, đang giữ 48 giờ.
class _FakeSendExtendLockerOpsService extends LockerOpsService {
  _FakeSendExtendLockerOpsService([Map<String, dynamic>? extra])
    : super(dio: createMockDio().dio) {
    if (extra != null) _order.addAll(extra);
  }

  final Map<String, dynamic> _order = {
    'id': 61,
    'type': 'SEND',
    'status': 'INITIALIZED',
    'paymentStatus': 'UNPAID',
    'totalPrice': 15000,
    'rentalDurationHours': 48,
    'lockerId': 5,
    'sendBoxId': 5001,
    'pinCode': '112233',
    'orderCode': 'ORD-61',
    'receiverPhone': '0909000000',
    'receiverEmail': 'nhan@example.com',
    'createdAt': '2026-07-15T09:00:00',
  };

  int? lastExtendHours;
  int assessCalls = 0;

  @override
  Future<Map<String, dynamic>> assessOvertime(int orderId) async {
    assessCalls++;
    _order['extraFee'] = 2500;
    _order['totalPrice'] = 17500;
    _order['paymentStatus'] = 'UNPAID';
    return Map.of(_order);
  }

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [Map.of(_order)];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ gửi',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 5001, 'boxNumber': 3},
    ],
  };

  @override
  Future<Map<String, dynamic>> extendSend(int orderId, int hours) async {
    lastExtendHours = hours;
    _order['rentalDurationHours'] = (_order['rentalDurationHours'] as int) + hours;
    return Map.of(_order);
  }

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

/// Đơn thuê đã trả, được giảm bằng mã và điểm thưởng.
class _FakeDiscountedOrderService extends LockerOpsService {
  _FakeDiscountedOrderService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 51,
      'type': 'RENTAL',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'originalPrice': 20000,
      'discount': 5000,
      'promotionCode': 'GIAM5K',
      'pointsUsed': 75,
      'pointsDiscount': 7500,
      'totalPrice': 7500,
      'paidAmount': 7500,
      'pickupDeadline': DateTime.now()
          .toUtc()
          .add(const Duration(hours: 5))
          .toIso8601String()
          .split('.')
          .first,
      'lockerId': 6,
      'sendBoxId': 6001,
      'pinCode': '111222',
      'orderCode': 'ORD-51',
      'createdAt': DateTime.now()
          .toUtc()
          .subtract(const Duration(hours: 1))
          .toIso8601String()
          .split('.')
          .first,
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ điểm',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 6001, 'boxNumber': 2},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakeFaultyOrderLockerOpsService extends LockerOpsService {
  _FakeFaultyOrderLockerOpsService() : super(dio: createMockDio().dio);

  int reportOrderFaultCalls = 0;
  int reportFaultCalls = 0;
  final checkoutMethods = <String>[];

  @override
  Future<Map<String, dynamic>> checkout(
    int orderId,
    String method, {
    String? bankCode,
    String? returnUrl,
    String? description,
    String? orderCode,
  }) async {
    checkoutMethods.add(method);
    return {
      'id': 5,
      'orderId': orderId,
      'method': method,
      'status': 'PENDING',
      'qrCodeUrl':
          'https://img.vietqr.io/image/970422-0123456789-compact2.jpg?amount=15000&addInfo=LKR41&accountName=LOCKR',
    };
  }

  @override
  Future<bool> orderStatus(int orderId) async => false;

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 41,
      'type': 'SEND',
      'status': 'INITIALIZED',
      'paymentStatus': 'UNPAID',
      'totalPrice': 15000,
      'lockerId': 7,
      'sendBoxId': 7003,
      'pinCode': '888999',
      'orderCode': 'ORD-41',
      'createdAt': '2026-07-15T09:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ lỗi',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 7003, 'boxNumber': 3},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => [
    {
      'id': 901,
      'boxId': 7003,
      'boxNumber': 3,
      'lockerId': 7,
      'status': 'OPEN',
      'description': 'Kẹt cửa',
    },
  ];

  @override
  Future<Map<String, dynamic>> reportOrderFault(
    int orderId,
    String reason, {
    List<Map<String, dynamic>>? attachments,
  }) async {
    reportOrderFaultCalls++;
    return {'id': orderId, 'reason': reason};
  }

  @override
  Future<Map<String, dynamic>> reportFault(
    int boxId,
    String reason, {
    List<Map<String, dynamic>>? attachments,
  }) async {
    reportFaultCalls++;
    return {'boxId': boxId, 'reason': reason};
  }
}

/// F3-G33: phiếu của ô (không gắn đơn) có thời điểm báo `reportedAt`.
class _FakeBoxTicketAtLockerOpsService extends _FakeFaultyOrderLockerOpsService {
  _FakeBoxTicketAtLockerOpsService(this.reportedAt);

  final String reportedAt;

  @override
  Future<List<Map<String, dynamic>>> myReports() async => [
    {
      'id': 902,
      'boxId': 7003,
      'boxNumber': 3,
      'lockerId': 7,
      'status': 'OPEN',
      'description': 'Ô đóng không ăn khoá',
      'createdAt': reportedAt,
    },
  ];
}

/// Đơn thuê đã có đồ trong ô, quá giờ, nhưng ô đang chờ KTV xử lý sự cố.
class _FakeStuckRentalLockerOpsService extends _FakeFaultyOrderLockerOpsService {
  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 96,
      'type': 'RENTAL',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'totalPrice': 4000,
      'amountDue': 0,
      'lockerId': 7,
      'sendBoxId': 7003,
      'pinCode': '888999',
      'orderCode': 'ORD-20261016-5TCEI6',
      'pickupDeadline': '2026-10-16T19:45:01',
      'boxIncidentOpenedAt': '2026-10-16T15:46:18',
      'accessBlockReason': 'BOX_INCIDENT_OPEN',
      'nextAction': 'WAIT_FOR_BOX_INCIDENT',
      'createdAt': '2026-10-16T09:00:00',
    },
  ];
}

/// Khách vừa báo ô của đơn: ô chờ KTV kiểm tra — phí dừng nhưng chưa khoá mở ô.
class _FakePendingCheckRentalLockerOpsService
    extends _FakeStuckRentalLockerOpsService {
  @override
  Future<List<Map<String, dynamic>>> myOrders() async {
    final orders = await super.myOrders();
    return [
      for (final o in orders)
        {...o}
          ..remove('accessBlockReason')
          ..['nextAction'] = 'PICKUP',
    ];
  }
}

/// KTV đã chuyển đồ của đơn thuê từ ô 3 sang ô 4; phiếu ô 3 còn mở để sửa ô.
class _FakeRelocatedRentalLockerOpsService
    extends _FakeFaultyOrderLockerOpsService {
  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 96,
      'type': 'RENTAL',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'totalPrice': 4000,
      'amountDue': 0,
      'lockerId': 7,
      'sendBoxId': 7004,
      'pinCode': '097007',
      'orderCode': 'ORD-20261023-NK531H',
      'pickupDeadline': '2026-10-24T01:09:46',
      'createdAt': '2026-10-23T13:49:35',
    },
  ];

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 7003, 'boxNumber': 3},
      {'id': 7004, 'boxNumber': 4},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => [
    {
      'id': 34,
      'boxId': 7003,
      'boxNumber': 3,
      'lockerId': 7,
      'orderId': 96,
      'orderCode': 'ORD-20261023-NK531H',
      'status': 'OPEN',
      'description': 'Ô 3 kẹt cửa',
    },
  ];
}

class _FakeRentalCompletionLockerOpsService extends LockerOpsService {
  _FakeRentalCompletionLockerOpsService() : super(dio: createMockDio().dio);

  int endRentalCalls = 0;

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 51,
      'type': 'RENTAL',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'totalPrice': 25000,
      'pickupDeadline': '2026-07-15T12:00:00',
      'lockerId': 9,
      'sendBoxId': 9002,
      'pinCode': '112233',
      'qrToken': 'QR-RENTAL-51',
      'orderCode': 'ORD-51',
      'createdAt': '2026-07-15T09:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ thuê kiosk',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 9002, 'boxNumber': 12},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];

  @override
  Future<Map<String, dynamic>> endRental(int orderId) async {
    endRentalCalls++;
    return {'id': orderId};
  }
}

class _FakeLocatedOrderService extends _FakeRentalExtendLockerOpsService {
  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ thuê',
    'address': 'Sảnh block S5.02',
    'latitude': 10.8432,
    'longitude': 106.8415,
  };
}

void main() {
  setUp(() {
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '99', roles: ['CUSTOMER']),
    });
    useBusinessConfig();
  });

  testWidgets('nút Thanh toán vào thẳng mã VietQR SePay — không bảng chọn, không ví', (tester) async {
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        // Admin còn bật VNPAY/MOMO/WALLET/CASH (cấu hình cũ) cũng không có bảng chọn.
        payment: {'app.payment.enabled-methods': 'VNPAY,MOMO,CASH,WALLET,SEPAY'},
      ),
    );
    final service = _FakeFaultyOrderLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ lỗi'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Thanh toán 15.000đ'));
    await tester.tap(find.text('Thanh toán 15.000đ'));
    // Mã VietQR có vòng chờ chạy liên tục ⇒ không pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(service.checkoutMethods, ['SEPAY']);
    expect(find.text('Chọn phương thức thanh toán'), findsNothing);
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    expect(find.text('LKR41'), findsOneWidget);
    expect(find.text('Ví của tôi'), findsNothing);
    expect(find.text('Tiền mặt'), findsNothing);
    expect(find.text('VNPay'), findsNothing);
    expect(find.text('MoMo'), findsNothing);

    // Đóng bảng (chưa trả) để luồng thanh toán kết thúc gọn.
    Navigator.of(
      tester.element(find.text('Quét mã VietQR để thanh toán')),
    ).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 5));
    expect(service.checkoutMethods, ['SEPAY']);
  });

  testWidgets('gia hạn dùng số giờ mặc định và tối đa theo cấu hình admin', (
    tester,
  ) async {
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.extend-default-hours': 3,
          'app.order.extend-max-hours': 6,
        },
      ),
    );
    final service = _FakeRentalExtendLockerOpsService();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ thuê'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Gia hạn thuê'));
    await tester.tap(find.text('Gia hạn thuê'));
    await tester.pumpAndSettle();

    expect(find.text('Thêm 3 giờ'), findsOneWidget);
    expect(find.text('Tối đa 6 giờ mỗi lần gia hạn'), findsOneWidget);
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 1);
    expect(slider.max, 6);

    await tester.tap(find.text('Gia hạn'));
    // Màn VietQR có vòng chờ polling chạy liên tục ⇒ không pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(service.lastExtendHours, 3);
    expect(service.checkoutCalls, 1);
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    Navigator.of(tester.element(find.text('Quét mã VietQR để thanh toán'))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await drainToasts(tester);
  });

  testWidgets('đơn gửi: chi tiết có nút gia hạn giữ hàng, tự chọn số giờ và xem phí thêm', (
    tester,
  ) async {
    final config = useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.send-base-fee': 15000,
          'app.order.send-pickup-hours-limit': 48,
          'app.order.send-storage-max-hours': 72,
          'app.order.extend-default-hours': 12,
          'app.order.extend-max-hours': 48,
        },
      ),
    ).current;
    final service = _FakeSendExtendLockerOpsService();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Thời gian giữ hàng'), findsOneWidget);
    final action = find.byKey(const ValueKey('send-extend-action'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('send-extend-dialog')), findsOneWidget);
    expect(find.text('Thêm 12 giờ'), findsOneWidget);
    // Còn 72 − 48 = 24 giờ được giữ thêm (nhỏ hơn tối đa mỗi lần gia hạn).
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 1);
    expect(slider.max, 24);
    final fee = config.sendStoragePriceFor(60) - config.sendStoragePriceFor(48);
    expect(find.text('Phí thêm: ${fmtPrice(fee)}'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('send-extend-confirm')));
    await tester.pumpAndSettle();
    expect(service.lastExtendHours, 12);
    await drainToasts(tester);
  });

  testWidgets('F2-G19: đơn gửi đã bàn giao quá hạn ⇒ người gửi trả phí thay người nhận, không mở ô', (
    tester,
  ) async {
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.pickup-overtime-fee-per-hour': 500,
          'app.order.pickup-max-overtime-fee': 50000,
          'app.order.pickup-max-overtime-percent': 50,
          'app.order.overtime-grace-period-minutes': 15,
        },
      ),
    );
    final service = _FakeSendExtendLockerOpsService({
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'paidAmount': 15000,
      'receiverUserId': 55,
      'pickupDeadline': _FakeRentalExtendLockerOpsService._iso(
        const Duration(hours: -5, minutes: -5),
      ),
    });

    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 1400)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tủ gửi'));
    await tester.pumpAndSettle();

    final pay = find.textContaining('Trả phí quá hạn thay người nhận (');
    expect(pay, findsOneWidget);
    // Người gửi không mở ô của hàng đã bàn giao.
    expect(find.textContaining('& Mở ô'), findsNothing);

    await tester.ensureVisible(pay);
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(service.assessCalls, 1);
    expect(find.textContaining('Bạn không mở ô'), findsOneWidget);
    await tester.tap(find.text('Hủy').last);
    await tester.pumpAndSettle();
    await drainToasts(tester);
  });

  testWidgets('đơn gửi có gia hạn chờ trả: nút thanh toán gia hạn, ẩn nút gia hạn', (
    tester,
  ) async {
    final service = _FakeSendExtendLockerOpsService({
      'status': 'STORING',
      'paymentStatus': 'UNPAID',
      'paidAmount': 15000,
      'totalPrice': 20000,
      'amountDue': 5000,
      'pendingExtensionHours': 24,
      'pendingExtensionFee': 5000,
      'pickupDeadline': DateTime.now()
          .toUtc()
          .add(const Duration(hours: 20))
          .toIso8601String()
          .split('.')
          .first,
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ gửi'));
    await tester.pumpAndSettle();

    expect(find.text('48 giờ (+24 giờ chờ thanh toán)'), findsOneWidget);
    expect(find.text('Thanh toán gia hạn 24 giờ · 5.000đ'), findsOneWidget);
    expect(find.byKey(const ValueKey('send-extend-action')), findsNothing);
  });

  testWidgets('drone order header fits a narrow screen and hides unpaid credentials', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 640)),
          child: MyLockerOrdersPage(service: _FakeLockerOpsService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Header thẻ đơn: mã đơn co lại bằng ellipsis, nhãn trạng thái luôn hiện đủ —
    // ở 320px không được tràn (RenderFlex overflow sẽ thành exception).
    expect(find.text('Đã tiếp nhận'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tủ demo'));
    await tester.pumpAndSettle();

    expect(find.byType(AccessCredentials), findsNothing);
    // Chưa trả tiền, chưa vào ô ⇒ không có mã nào để chia sẻ.
    expect(find.text('Chia sẻ mã cho người nhận'), findsNothing);
  });

  testWidgets('shows pay action after extending a previously paid rental', (
    tester,
  ) async {
    final service = _FakeRentalExtendLockerOpsService();
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ thuê'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Gia hạn thuê'));
    expect(find.text('Gia hạn thuê'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OpsPrimaryButton),
        matching: find.textContaining('Thanh toán'),
      ),
      findsNothing,
    );

    await tester.ensureVisible(find.text('Gia hạn thuê'));
    await tester.tap(find.text('Gia hạn thuê'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Gia hạn'));
    await tester.tap(find.text('Gia hạn'));
    // Màn VietQR có vòng chờ polling chạy liên tục ⇒ không pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Màn thanh toán SePay bật lên ngay sau khi bấm gia hạn; đóng lại để kiểm tra
    // trạng thái chờ thanh toán trên chi tiết đơn.
    expect(service.checkoutCalls, 1);
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    Navigator.of(tester.element(find.text('Quét mã VietQR để thanh toán'))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('Tủ thuê'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(OpsPrimaryButton),
        matching: find.textContaining('Thanh toán'),
      ),
      findsOneWidget,
    );
    await drainToasts(tester);
  });

  testWidgets(
    'shows a fault warning for an order whose box was reported faulty',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakeFaultyOrderLockerOpsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ô số 3 đã được báo sự cố'), findsOneWidget);
      expect(
        find.text('Hãy hủy đơn này và đặt ô khác (hoặc liên hệ KTV).'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'F3-G33: phiếu của ô báo TRƯỚC khi đơn được tạo không gắn vào đơn mới trong ô',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakeBoxTicketAtLockerOpsService('2026-07-14T08:00:00'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ô số 3 đã được báo sự cố'), findsNothing);
    },
  );

  testWidgets(
    'F3-G33: phiếu của ô báo SAU khi đơn được tạo vẫn cảnh báo đơn trong ô',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakeBoxTicketAtLockerOpsService('2026-07-15T10:00:00'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ô số 3 đã được báo sự cố'), findsOneWidget);
    },
  );

  testWidgets(
    'ô chờ KTV kiểm tra: phí tạm dừng nhưng không chặn khách lấy đồ',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakePendingCheckRentalLockerOpsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chờ KTV xử lý'), findsNothing);
      expect(find.textContaining('Phí quá giờ tạm dừng từ'), findsOneWidget);
      expect(
        find.textContaining('Bạn vẫn mở ô bằng mã PIN để lấy đồ được'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'phiếu của ô cũ sau khi KTV chuyển đồ sang ô khác không báo sự cố cho ô mới',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakeRelocatedRentalLockerOpsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ô số 4 đã được báo sự cố'), findsNothing);
      expect(find.text('Đã điều chuyển sang Ô số 4 an toàn'), findsOneWidget);
    },
  );

  testWidgets(
    'ô đang chờ KTV: không mời thanh toán, báo phí tạm dừng, không khuyên huỷ đơn có đồ',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(
              service: _FakeStuckRentalLockerOpsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chờ KTV xử lý'), findsOneWidget);
      expect(find.text('Thanh toán & lấy đồ'), findsNothing);
      expect(find.textContaining('Phí quá giờ tạm dừng từ'), findsOneWidget);
      expect(find.text('Đơn đã quá hạn — có thể phát sinh phí'), findsNothing);
      expect(
        find.text('Hãy hủy đơn này và đặt ô khác (hoặc liên hệ KTV).'),
        findsNothing,
      );
      expect(find.textContaining('Đồ của bạn vẫn được giữ an toàn trong ô'), findsOneWidget);
    },
  );

  testWidgets('chi tiết đơn hiện voucher, điểm đã dùng và điểm sẽ được cộng', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: _FakeDiscountedOrderService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ điểm'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Điểm sẽ được cộng'));
    expect(find.text('Giá gốc'), findsOneWidget);
    expect(find.text('Voucher'), findsOneWidget);
    expect(find.text('-5.000đ (GIAM5K)'), findsOneWidget);
    expect(find.text('Điểm đã dùng'), findsOneWidget);
    expect(find.text('-7.500đ (75 điểm)'), findsOneWidget);
    // Đã trả 7.500đ, tích 10% (1 điểm = 1đ) ⇒ 750 điểm = 750đ.
    expect(find.text('+750đ (10%)'), findsOneWidget);
  });

  testWidgets('"Chỉ đường tới tủ" mở bản đồ trong app, không gọi app bản đồ ngoài', (
    tester,
  ) async {
    final launched = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        launched.add(call.method);
        return true;
      },
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: _FakeLocatedOrderService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ thuê'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Chỉ đường tới tủ'));
    await tester.tap(find.text('Chỉ đường tới tủ'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final page = tester.widget<DirectionsMapPage>(
      find.byType(DirectionsMapPage),
    );
    expect(page.destination, const LatLng(10.8432, 106.8415));
    expect(page.title, 'Tủ thuê');
    expect(page.subtitle, 'Sảnh block S5.02');
    expect(launched, isEmpty);
  });

  testWidgets('reports fault through the order endpoint from order detail', (
    tester,
  ) async {
    final service = _FakeFaultyOrderLockerOpsService();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        locker: {'app.maintenance.report-photos-per-request-reporter': 3},
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ lỗi'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Báo ô lỗi'));
    await tester.tap(find.text('Báo ô lỗi'));
    await tester.pumpAndSettle();

    // Giao diện giống trang báo cáo sự cố với thông tin tủ và ô được khoá cố định theo đơn
    expect(find.text('Báo cáo sự cố'), findsOneWidget);
    expect(find.text('Cố định theo đơn'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).last, 'Ô không mở được');
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(service.reportOrderFaultCalls, 1);
    expect(service.reportFaultCalls, 0);
    await drainToasts(tester);
  });

  testWidgets('hides direct open action and stages rental completion', (
    tester,
  ) async {
    final service = _FakeRentalCompletionLockerOpsService();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ thuê kiosk'));
    await tester.pumpAndSettle();

    expect(find.text('Mở tủ'), findsNothing);
    expect(find.text('Kết thúc thuê & lấy đồ'), findsOneWidget);

    await tester.ensureVisible(find.text('Kết thúc thuê & lấy đồ'));
    await tester.tap(find.text('Kết thúc thuê & lấy đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Lấy đồ tại kiosk'), findsOneWidget);
    expect(
      find.textContaining('Dùng mã này tại kiosk để mở ô'),
      findsOneWidget,
    );
    expect(service.endRentalCalls, 0);

    await tester.ensureVisible(find.text('Đã lấy đồ và đóng tủ'));
    await tester.tap(find.text('Đã lấy đồ và đóng tủ'));
    await tester.pumpAndSettle();

    expect(service.endRentalCalls, 1);
    await drainToasts(tester);
  });

  testWidgets(
    'shows direct open locker button for paid drop-off and storing orders',
    (tester) async {
      final service = _FakePaidDropOrderLockerOpsService();

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Đơn mới hơn (ORD-62, SEND đang lưu kho gửi cho người nhận khác) chỉ xem
      // chi tiết và không có nút mở tủ lấy đồ.
      await tester.tap(find.text('Tủ kiểm thử').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('để lấy đồ'), findsNothing);
      expect(find.textContaining('đã được bàn giao cho người nhận'), findsOneWidget);

      // Đóng sheet
      Navigator.of(
        tester.element(find.textContaining('đã được bàn giao cho người nhận')),
      ).pop();
      await tester.pumpAndSettle();

      // Đơn cũ hơn (ORD-61, INITIALIZED) vẫn mở ô để bỏ đồ
      await tester.tap(find.text('Tủ kiểm thử').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.textContaining('để bỏ đồ'));
      expect(find.textContaining('để bỏ đồ'), findsOneWidget);
    },
  );

  testWidgets('shows direct mobile open option in rental completion sheet', (
    tester,
  ) async {
    final service = _FakeRentalCompletionLockerOpsService();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tủ thuê kiosk'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Kết thúc thuê & lấy đồ'));
    await tester.tap(find.text('Kết thúc thuê & lấy đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Lấy đồ tại kiosk'), findsOneWidget);
    expect(find.textContaining('trên điện thoại'), findsOneWidget);
  });

  testWidgets(
    'prioritizes receiveBox and destinationLocker for multi-locker storing pickup',
    (tester) async {
      final service = _FakeMultiLockerTransferOpsService();

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tủ đích'));
      await tester.pumpAndSettle();

      // Phải chọn đúng ô nhận (ô số 8 tại tủ đích), không lấy nhầm ô gửi (ô số 1 tại tủ gửi)
      expect(find.text('Mở Ô số 8 để lấy đồ'), findsOneWidget);
    },
  );

  testWidgets(
    'allows free order with 0 vnd to open box for drop-off even when unpaid',
    (tester) async {
      final service = _FakeFreeOrderLockerOpsService();

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tủ miễn phí'));
      await tester.pumpAndSettle();

      expect(find.text('Mở Ô số 5 để bỏ đồ'), findsOneWidget);
    },
  );

  testWidgets(
    'filters orders by status and service type when tapping filter badges',
    (tester) async {
      final service = _FakeMultipleOrdersLockerOpsService();

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final filterBar = find.byType(SingleChildScrollView).first;

      // All filters exist with counts
      expect(find.descendant(of: filterBar, matching: find.text('Tất cả')), findsOneWidget);
      expect(find.descendant(of: filterBar, matching: find.text('Gần đây')), findsOneWidget);
      expect(find.descendant(of: filterBar, matching: find.text('Đang dùng')), findsOneWidget);
      expect(find.descendant(of: filterBar, matching: find.text('Hoàn thành')), findsOneWidget);
      expect(find.descendant(of: filterBar, matching: find.text('Thuê tủ')), findsOneWidget);
      expect(find.descendant(of: filterBar, matching: find.text('Gửi hàng')), findsOneWidget);

      // Both orders initially visible
      expect(find.text('#ORD-RENTAL-1'), findsOneWidget);
      expect(find.text('#ORD-SEND-1'), findsOneWidget);

      // Tap 'Hoàn thành' -> only completed order is shown
      await tester.tap(find.text('Hoàn thành'));
      await tester.pumpAndSettle();

      expect(find.text('#ORD-SEND-1'), findsOneWidget);
      expect(find.text('#ORD-RENTAL-1'), findsNothing);

      // Tap 'Đang dùng' -> only active order is shown
      await tester.tap(find.text('Đang dùng'));
      await tester.pumpAndSettle();

      expect(find.text('#ORD-RENTAL-1'), findsOneWidget);
      expect(find.text('#ORD-SEND-1'), findsNothing);

      // Tap 'Tất cả' -> both are shown again
      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();

      expect(find.text('#ORD-RENTAL-1'), findsOneWidget);
      expect(find.text('#ORD-SEND-1'), findsOneWidget);
    },
  );

  testWidgets(
    'hiển thị Thanh toán gia hạn thời gian nếu là thanh toán khi gia hạn thuê tủ',
    (tester) async {
      final service = _FakePaymentsOrderLockerOpsService(
        targetOrder: {
          'id': 73,
          'type': 'RENTAL',
          'status': 'STORING',
          'paymentStatus': 'PAID',
          'totalPrice': 7000,
          'paidAmount': 7000,
          'orderCode': 'ORD-20261007-X3YAAA',
          'createdAt': '2026-10-07T14:56:41',
          'lockerId': 10,
          'sendBoxId': 5001,
        },
        payments: [
          {
            'id': 1,
            'status': 'COMPLETED',
            'amount': 4000,
            'method': 'SEPAY',
            'description': 'Thanh toán đơn #73',
            'createdAt': '2026-10-07T14:56:41',
          },
          {
            'id': 2,
            'status': 'COMPLETED',
            'amount': 3000,
            'method': 'WALLET',
            'description': 'Thanh toán bổ sung đơn #73',
            'createdAt': '2026-10-09T22:55:29',
          },
        ],
        timeline: [
          {
            'oldStatus': 'INITIALIZED',
            'newStatus': 'STORING',
            'note': 'Order created',
            'createdAt': '2026-10-07T14:56:41',
          },
          {
            'oldStatus': 'STORING',
            'newStatus': 'STORING',
            'note': 'Rental extended by 3h until 2026-10-09T22:00:00',
            'createdAt': '2026-10-09T22:50:00',
          },
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở detail sheet của đơn
      await tester.tap(find.text('Tủ Test'));
      await tester.pumpAndSettle();

      // Lần 1 giữ nguyên
      expect(find.text('Lần 1 · Thanh toán đơn #73'), findsOneWidget);
      // Lần 2 đã được sửa thành Thanh toán gia hạn thời gian
      expect(find.text('Lần 2 · Thanh toán gia hạn thời gian đơn #73'), findsOneWidget);
      expect(find.text('Lần 2 · Thanh toán bổ sung đơn #73'), findsNothing);
    },
  );

  testWidgets(
    'giữ nguyên Thanh toán bổ sung nếu không phải thanh toán do gia hạn (đơn SEND)',
    (tester) async {
      final service = _FakePaymentsOrderLockerOpsService(
        targetOrder: {
          'id': 73,
          'type': 'SEND',
          'status': 'STORING',
          'paymentStatus': 'PAID',
          'totalPrice': 7000,
          'paidAmount': 7000,
          'orderCode': 'ORD-20261007-X3YAAA',
          'createdAt': '2026-10-07T14:56:41',
          'lockerId': 10,
          'sendBoxId': 5001,
        },
        payments: [
          {
            'id': 1,
            'status': 'COMPLETED',
            'amount': 4000,
            'method': 'SEPAY',
            'description': 'Thanh toán đơn #73',
            'createdAt': '2026-10-07T14:56:41',
          },
          {
            'id': 2,
            'status': 'COMPLETED',
            'amount': 3000,
            'method': 'WALLET',
            'description': 'Thanh toán bổ sung đơn #73',
            'createdAt': '2026-10-09T22:55:29',
          },
        ],
        timeline: [
          // Không có sự kiện Rental extended
          {
            'oldStatus': 'INITIALIZED',
            'newStatus': 'STORING',
            'note': 'Order created',
            'createdAt': '2026-10-07T14:56:41',
          },
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: MyLockerOrdersPage(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở detail sheet của đơn
      await tester.tap(find.text('Tủ Test'));
      await tester.pumpAndSettle();

      // Lần 1 giữ nguyên
      expect(find.text('Lần 1 · Thanh toán đơn #73'), findsOneWidget);
      // Lần 2 không do gia hạn nên giữ nguyên Thanh toán bổ sung
      expect(find.text('Lần 2 · Thanh toán bổ sung đơn #73'), findsOneWidget);
      expect(find.text('Lần 2 · Thanh toán gia hạn thời gian đơn #73'), findsNothing);
    },
  );

  testWidgets('initialOrderId opens order detail directly', (tester) async {
    final service = _FakeFaultyOrderLockerOpsService();
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 41,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '#ORD-41'), findsOneWidget);
  });

  testWidgets('didUpdateWidget opens order detail directly when new initialOrderId arrives', (tester) async {
    final service = _FakeFaultyOrderLockerOpsService();
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '#ORD-41'), findsNothing);

    // Now update widget with initialOrderId: 41 and openToken
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 41,
            openToken: 'token_1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '#ORD-41'), findsOneWidget);
  });

  testWidgets('order detail shows relocated new box number in banner, card, and PIN row', (tester) async {
    final service = _FakeRelocatedOrderLockerOpsService();
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 91,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, '#ORD-20261214-6YQAOI'), findsOneWidget);
    expect(find.textContaining('Ô số 3'), findsWidgets);
    expect(find.textContaining('#3'), findsWidgets);
    expect(find.textContaining('#—'), findsNothing);
    expect(find.textContaining('(#—)'), findsNothing);
  });

  testWidgets('order detail resolves new box number from locker layout after live refresh even without milestone/log box number', (tester) async {
    final service = _FakeRelocatedOrderLockerOpsService(
      withMilestone: false,
      staleInitialBoxId: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 91,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tải lại từ nút reload để kích hoạt cập nhật sendBoxId 906 -> 903.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(IconButton),
      ).last,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ô số 3'), findsWidgets);
    expect(find.textContaining('#3'), findsWidgets);
    expect(find.textContaining('#—'), findsNothing);
    expect(find.textContaining('(#—)'), findsNothing);
  });

  testWidgets('relocated storing rental shows new box on return/open button and completion guide uses new box & PIN', (tester) async {
    final service = _FakeRelocatedOrderLockerOpsService(
      status: 'STORING',
      withMilestone: true,
      staleInitialBoxId: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 91,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Kể cả khi sendBoxId ban đầu chưa kịp cập nhật, milestone điều chuyển đã phải đổi nhãn nút sang Ô số 3.
    expect(find.text('Mở Ô số 3 để trả tủ & lấy đồ'), findsOneWidget);
    expect(find.text('Mở Ô số 6 để trả tủ & lấy đồ'), findsNothing);

    // Làm mới để cập nhật sendBoxId 906 -> 903 & PIN -> 591406, rồi bấm "Kết thúc thuê & lấy đồ".
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(IconButton),
      ).last,
    );
    await tester.pumpAndSettle();

    expect(find.text('Mở Ô số 3 để trả tủ & lấy đồ'), findsOneWidget);
    await tester.ensureVisible(find.text('Kết thúc thuê & lấy đồ'));
    await tester.tap(find.text('Kết thúc thuê & lấy đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Mở ô số 3 trên điện thoại (GPS/QR)'), findsOneWidget);
    expect(find.text('Mở ô số 6 trên điện thoại (GPS/QR)'), findsNothing);
    expect(
      tester.widget<AccessCredentials>(find.byType(AccessCredentials)).pin,
      '591406',
    );
  });

  testWidgets('sender SEND order hides change PIN after drop-off in STORING but allows it in INITIALIZED', (tester) async {
    final storingService = _FakePaidDropOrderLockerOpsService();
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(service: storingService),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // ORD-62 là đơn SEND đang STORING (đã bỏ hàng cho người nhận) ⇒ ẩn nút Đổi mã PIN.
    await tester.tap(find.text('Tủ kiểm thử').first);
    await tester.pumpAndSettle();
    expect(find.text('Đổi mã PIN'), findsNothing);

    Navigator.of(
      tester.element(find.textContaining('đã được bàn giao cho người nhận')),
    ).pop();
    await tester.pumpAndSettle();

    // ORD-61 là đơn SEND còn INITIALIZED (chưa bỏ hàng) ⇒ vẫn có nút Đổi mã PIN cho người gửi.
    await tester.tap(find.text('Tủ kiểm thử').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Đổi mã PIN'));
    expect(find.text('Đổi mã PIN'), findsOneWidget);
  });

  testWidgets('relocated rental order keeps new box on button after customer resets PIN', (tester) async {
    final service = _FakeRelocatedOrderLockerOpsService(
      status: 'STORING',
      withMilestone: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MyLockerOrdersPage(
            service: service,
            initialOrderId: 91,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Đổi mã PIN'));
    await tester.tap(find.text('Đổi mã PIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đổi mã'));
    await tester.pumpAndSettle();

    expect(find.text('Mở Ô số 3 để trả tủ & lấy đồ'), findsOneWidget);
    expect(find.text('Mở Ô số 6 để trả tủ & lấy đồ'), findsNothing);
    expect(
      tester.widget<AccessCredentials>(find.byType(AccessCredentials)).pin,
      '777888',
    );
    await drainToasts(tester);
  });
}

class _FakePaymentsOrderLockerOpsService extends LockerOpsService {
  _FakePaymentsOrderLockerOpsService({
    required this.targetOrder,
    required this.payments,
    this.timeline = const [],
  }) : super(dio: createMockDio().dio);

  final Map<String, dynamic> targetOrder;
  final List<Map<String, dynamic>> payments;
  final List<Map<String, dynamic>> timeline;

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [targetOrder];

  @override
  Future<Map<String, dynamic>> order(int orderId) async => targetOrder;

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ Test',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 5001, 'boxNumber': 1},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> paymentsByOrder(int orderId) async => payments;

  @override
  Future<List<Map<String, dynamic>>> orderTimeline(int orderId) async => timeline;

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakeMultipleOrdersLockerOpsService extends LockerOpsService {
  _FakeMultipleOrdersLockerOpsService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 101,
      'type': 'RENTAL',
      'status': 'INITIALIZED',
      'orderCode': 'ORD-RENTAL-1',
      'createdAt': DateTime.now().toIso8601String(),
      'lockerId': 10,
      'sendBoxId': 1001,
    },
    {
      'id': 102,
      'type': 'SEND',
      'status': 'COMPLETED',
      'orderCode': 'ORD-SEND-1',
      'createdAt': DateTime.now().toIso8601String(),
      'lockerId': 10,
      'sendBoxId': 1002,
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ kiểm thử',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 1001, 'boxNumber': 1},
      {'id': 1002, 'boxNumber': 2},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakePaidDropOrderLockerOpsService extends LockerOpsService {
  _FakePaidDropOrderLockerOpsService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 61,
      'type': 'SEND',
      'status': 'INITIALIZED',
      'paymentStatus': 'PAID',
      'totalPrice': 15000,
      'lockerId': 7,
      'sendBoxId': 7003,
      'pinCode': '123456',
      'orderCode': 'ORD-61',
      'createdAt': '2026-07-15T09:00:00',
    },
    {
      'id': 62,
      'type': 'SEND',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'totalPrice': 15000,
      'lockerId': 7,
      'receiveBoxId': 7003,
      'pinCode': '654321',
      'orderCode': 'ORD-62',
      'createdAt': '2026-07-15T10:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ kiểm thử',
    'code': 'LOC-07',
    'latitude': 10.8231,
    'longitude': 106.6297,
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 7003, 'boxNumber': 3},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];

  @override
  Future<Map<String, dynamic>> unlock(
    int lockerId,
    int boxId,
    String pinCode,
  ) async => {'accepted': true, 'message': 'Unlocked successfully'};
}

class _FakeMultiLockerTransferOpsService extends LockerOpsService {
  _FakeMultiLockerTransferOpsService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 71,
      // F2-G14: người gửi không còn lấy hàng đơn SEND; đơn drone giao cho chính mình vẫn
      // lấy ở tủ đích — dùng nó để giữ ca kiểm tra ô nhận / tủ đích.
      'type': 'DRONE_DELIVERY',
      'status': 'STORING',
      'paymentStatus': 'PAID',
      'userId': 99,
      'receiverId': 99,
      'totalPrice': 20000,
      'lockerId': 1,
      'destinationLockerId': 2,
      'sendBoxId': 101,
      'receiveBoxId': 202,
      'pinCode': '998877',
      'orderCode': 'ORD-71',
      'createdAt': '2026-07-15T09:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': lockerId == 1 ? 'Tủ gửi' : 'Tủ đích',
    'code': lockerId == 1 ? 'LOC-01' : 'LOC-02',
    'latitude': 10.8000,
    'longitude': 106.6000,
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': lockerId == 1
        ? [{'id': 101, 'boxNumber': 1}]
        : [{'id': 202, 'boxNumber': 8}],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakeFreeOrderLockerOpsService extends LockerOpsService {
  _FakeFreeOrderLockerOpsService() : super(dio: createMockDio().dio);

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 81,
      'type': 'SEND',
      'status': 'INITIALIZED',
      'paymentStatus': 'UNPAID',
      'totalPrice': 0,
      'paymentRequired': false,
      'lockerId': 3,
      'sendBoxId': 305,
      'pinCode': '111222',
      'orderCode': 'ORD-81',
      'createdAt': '2026-07-15T09:00:00',
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ miễn phí',
    'code': 'LOC-03',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 305, 'boxNumber': 5},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];
}

class _FakeRelocatedOrderLockerOpsService extends LockerOpsService {
  _FakeRelocatedOrderLockerOpsService({
    this.status = 'INITIALIZED',
    this.withMilestone = true,
    this.staleInitialBoxId = false,
  }) : super(dio: createMockDio().dio);

  final String status;
  final bool withMilestone;
  final bool staleInitialBoxId;
  int _ordersCalls = 0;
  String _currentPin = '591406';

  Map<String, dynamic> _buildOrder({
    required int sendBoxId,
    required String pinCode,
  }) => {
    'id': 91,
    'type': 'RENTAL',
    'status': status,
    'paymentStatus': 'PAID',
    'totalPrice': 10000,
    'pickupDeadline': DateTime.now()
        .toUtc()
        .add(const Duration(hours: 4))
        .toIso8601String()
        .split('.')
        .first,
    'lockerId': 9,
    'sendBoxId': sendBoxId,
    'pinCode': pinCode,
    'orderCode': 'ORD-20261214-6YQAOI',
    'createdAt': '2026-12-14T02:00:00',
    if (withMilestone)
      'milestones': [
        {
          'code': 'BOX_RELOCATED',
          'label': 'KTV chuyển đồ sang ô 3',
          'occurredAt': '2026-12-14T03:05:26',
        },
      ],
  };

  @override
  Future<List<Map<String, dynamic>>> myOrders() async {
    _ordersCalls++;
    final stale = staleInitialBoxId && _ordersCalls == 1;
    return [
      _buildOrder(
        sendBoxId: stale ? 906 : 903,
        pinCode: stale ? '111111' : _currentPin,
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> order(int orderId) async =>
      _buildOrder(sendBoxId: 903, pinCode: _currentPin);

  @override
  Future<Map<String, dynamic>> resetPin(int orderId) async {
    _currentPin = '777888';
    return _buildOrder(sendBoxId: 903, pinCode: _currentPin);
  }

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ TU01',
    'code': 'TU01',
  };

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 906, 'boxNumber': 6},
      {'id': 903, 'boxNumber': 3},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => [
    {
      'id': 125,
      'lockerId': 9,
      'boxId': 906,
      'boxNumber': 6,
      'orderId': 91,
      'status': 'RESOLVED',
      'assignedToUserId': 17,
      'description': 'Báo sự cố ô số 6',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> userReportLogs(int reportId) async => [
    {
      'id': 1,
      'note': '[ĐIỀU CHUYỂN Ô] KTV đã chuyển đơn sang ô mới',
      'createdAt': '2026-12-14T03:05:26',
      'actorUserId': 17,
    },
  ];
}

