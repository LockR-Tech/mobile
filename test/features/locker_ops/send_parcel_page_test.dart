import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/config/business_config.dart';
import 'package:smart_laundry_locker/core/network/dio_client.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/services/locker_ble_open_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/send_parcel_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/pickup_code_share_actions.dart';

import '../../helpers/test_helpers.dart';

class _FakeSendLockerOpsService extends LockerOpsService {
  _FakeSendLockerOpsService() : super(dio: createMockDio().dio);

  int checkoutCalls = 0;
  int unlockCalls = 0;
  int confirmDropCalls = 0;
  int cancelCalls = 0;
  String? lastCheckoutMethod;

  /// `pointsToUse` app gửi khi tạo đơn.
  int? sentPointsToUse;

  /// Kết quả redeem-preview; null ⇒ máy chủ chưa hỗ trợ (lỗi).
  Map<String, dynamic>? redeemPreview;
  final List<int> previewTotals = [];

  /// Ghi đè đơn server trả khi tạo (vd. đơn được giảm hết, PAID ngay).
  Map<String, dynamic>? createdOverride;

  /// Email người nhận app gửi khi tạo đơn.
  String? sentReceiverEmail;

  /// Số giờ giữ hàng app gửi khi tạo đơn.
  int? sentStorageHours;

  /// Cỡ ô app gửi khi tạo đơn (`XL` = ô vali).
  String? sentSize;

  /// Ô trên sơ đồ tủ: ô thường S/M/L, ô vali XL (F2-G18: cũng nhận gửi hàng).
  List<Map<String, dynamic>> cells = [
    {'id': 901, 'boxNumber': 4, 'size': 'SMALL', 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
    {'id': 902, 'boxNumber': 5, 'size': 'MEDIUM', 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
    {'id': 903, 'boxNumber': 6, 'size': 'MEDIUM', 'cellType': 'STANDARD', 'status': 'OCCUPIED'},
    {'id': 904, 'boxNumber': 7, 'size': 'LARGE', 'cellType': 'STANDARD', 'status': 'OCCUPIED'},
    {'id': 905, 'boxNumber': 8, 'size': 'LARGE', 'cellType': 'XL', 'status': 'AVAILABLE'},
  ];

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {'cells': cells};

  @override
  Future<Map<String, dynamic>> loyaltyRedeemPreview(int orderTotal) async {
    previewTotals.add(orderTotal);
    final preview = redeemPreview;
    if (preview == null) throw StateError('no loyalty');
    return preview;
  }

  final Map<String, dynamic> _order = {
    'id': 91,
    'type': 'SEND',
    'status': 'INITIALIZED',
    'paymentStatus': 'UNPAID',
    'totalPrice': 15000,
    'lockerId': 5,
    'sendBoxId': 5002,
    'pinCode': '111111',
    'qrToken': 'QR-111111',
    'orderCode': 'ORD-91',
    'receiverPhone': '0909000000',
  };

  @override
  Future<Map<String, dynamic>> createSend({
    required int lockerId,
    required String receiverPhone,
    String? receiverName,
    String? receiverEmail,
    String? note,
    String? promotionCode,
    String? size,
    int? boxId,
    int? pointsToUse,
    int? storageHours,
  }) async {
    sentPointsToUse = pointsToUse;
    sentStorageHours = storageHours;
    sentSize = size;
    sentReceiverEmail = receiverEmail;
    final created = createdOverride;
    if (created != null) {
      _order.addAll(created);
      paid = created['paymentStatus'] == 'PAID';
    }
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
    lastCheckoutMethod = method;
    // Backend cũ chưa có `bankTransfer`: app đọc số tiền/nội dung từ URL ảnh QR.
    return {
      'id': 1,
      'orderId': orderId,
      'method': method,
      'status': 'PENDING',
      'qrCodeUrl':
          'https://img.vietqr.io/image/970422-0123456789-compact2.jpg?amount=15000&addInfo=LKR91&accountName=LOCKR',
    };
  }

  /// Server đã ghi nhận đơn PAID hay chưa (test bật khi "tiền về").
  bool paid = false;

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
  Future<Map<String, dynamic>> order(int orderId) async =>
      {..._order, 'paymentStatus': paid ? 'PAID' : 'UNPAID'};

  int bleTokenCalls = 0;

  /// Mã mở ô theo đơn qua Bluetooth (F3-G11); BLE thật được thay bằng [OrderBleOpen.debugOpener].
  @override
  Future<Map<String, dynamic>> bleOrderToken(int orderId) async {
    bleTokenCalls++;
    _order['dropOpenedAt'] = '2026-09-21T10:00:00';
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

  @override
  Future<Map<String, dynamic>> confirmDrop(int orderId) async {
    confirmDropCalls++;
    // Server ghi lại đơn: các lượt tải lại sau thấy đúng trạng thái mới.
    _order.addAll({
      'status': 'STORING',
      'pinCode': '222222',
      'pickupDeadline': '2026-09-23T10:00:00',
    });
    paid = true;
    return {..._order, 'paymentStatus': 'PAID'};
  }

  /// Đơn đổi ở nơi khác (kiosk, người nhận, hệ thống): server ghi lại đơn.
  void serverUpdate(Map<String, dynamic> changes) => _order.addAll(changes);

  @override
  Future<List<Map<String, dynamic>>> paymentsByOrder(int orderId) async => const [];

  @override
  Future<Map<String, dynamic>> cancelOrder(int orderId, {int? reason}) async {
    cancelCalls++;
    return {'id': orderId, 'status': 'CANCELED'};
  }

  /// Bản ghi tủ — màn kết quả tra địa chỉ để ghi vào tin nhắn chia sẻ mã.
  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {
    'id': lockerId,
    'name': 'Tủ demo',
    'address': 'Toà Thử Nghiệm',
  };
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
  });

  testWidgets('phí gửi và hạn lấy hàng lấy theo cấu hình admin', (tester) async {
    final service = useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.send-base-fee': 18000,
          'app.order.send-pickup-hours-limit': 36,
          'app.order.pickup-overtime-fee-per-hour': 0,
        },
      ),
    );
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(initialLockerId: 5, initialLockerName: 'Tủ demo'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('18.000đ'), findsOneWidget);
    expect(
      find.text(
        'Người nhận có 36 giờ để lấy hàng kể từ lúc bạn bỏ hàng vào ô. '
        'Không tính phí quá giờ.',
      ),
      findsOneWidget,
    );
    expect(service.current.sendBaseFee, 18000);
  });

  testWidgets('đã chọn ô: thẻ loại ô khoá như Thuê tủ; SĐT đủ 10 số; '
      'email người nhận bắt buộc', (tester) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          initialBoxId: 901,
          initialBoxNumber: 4,
          initialBoxSize: 'SMALL',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loại ô'), findsOneWidget);
    expect(find.text('Ô số 4 · Ô nhỏ (S)'), findsOneWidget);
    expect(find.text('Còn 1 ô trống'), findsOneWidget);
    expect(find.text('Tạm tính'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '090900000');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pumpAndSettle();
    expect(find.text('Số điện thoại gồm 10 số, bắt đầu bằng 0'), findsOneWidget);
    expect(find.text('Nhập email người nhận để Lock.R gửi mã mở tủ'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pumpAndSettle();
    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(service.sentReceiverEmail, isNull);
    expect(
      find.textContaining('Lock.R báo người nhận qua email sau khi thanh toán và tự động gửi kèm mã OTP mở ô ngay khi bạn xác nhận đã bỏ hàng vào tủ'),
      findsOneWidget,
    );
  });

  testWidgets('chưa chọn ô: thẻ cỡ ô có số ô trống, cỡ hết ô bị khoá và tự '
      'chuyển sang cỡ còn ô; ô đã chọn bị đặt mất thì không tạo đơn được',
      (tester) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService()
      ..cells = [
        {'id': 901, 'size': 'SMALL', 'cellType': 'STANDARD', 'status': 'AVAILABLE'},
        {'id': 902, 'size': 'MEDIUM', 'cellType': 'STANDARD', 'status': 'OCCUPIED'},
        {'id': 905, 'size': 'LARGE', 'cellType': 'XL', 'status': 'AVAILABLE'},
      ];

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Ô vali XL có thẻ riêng (F2-G18): ô nhỏ và ô vali còn 1; cỡ vừa (mặc định) hết ⇒ chuyển sang nhỏ.
    expect(find.text('Còn 1 ô trống'), findsNWidgets(2));
    expect(find.text('Hết ô'), findsNWidgets(2));
    expect(find.text('Ô vali (XL)'), findsOneWidget);
    expect(find.text('Gửi hàng · Ô nhỏ (S) · 48 giờ'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    service.cells = [
      {'id': 901, 'size': 'SMALL', 'cellType': 'STANDARD', 'status': 'OCCUPIED'},
    ];
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          initialBoxId: 901,
          initialBoxNumber: 4,
          initialBoxSize: 'SMALL',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ô vừa được đặt — chọn ô khác'), findsOneWidget);
    final button = tester.widget<OpsPrimaryButton>(
      find.widgetWithText(OpsPrimaryButton, 'Tạo đơn gửi hàng'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('thanh toán thật rồi mở ô 1 lần bỏ hàng, xác nhận xong mới bàn giao & ẩn OTP/Chia sẻ', (tester) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    // Mã VietQR có vòng chờ chạy liên tục ⇒ chỉ pump theo khung.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Tạo đơn xong hiện ngay mã VietQR SePay (một checkout); chưa trả tiền thì
    // không mở được ô; không có bảng chọn / ví.
    expect(service.sentReceiverEmail, 'nhan@example.com');
    expect(service.checkoutCalls, 1);
    expect(service.lastCheckoutMethod, 'SEPAY');
    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    expect(find.text('LKR91'), findsOneWidget);
    expect(find.text('Ví của tôi'), findsNothing);
    expect(find.textContaining('Mock'), findsNothing);
    expect(find.text('Mở ô để bỏ hàng'), findsNothing);
    expect(service.unlockCalls, 0);

    // Tiền về: lần hỏi nền kế tiếp (~3 s) thấy PAID ⇒ hiện Bước 1 bỏ hàng (1 lần).
    service.paid = true;
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(service.checkoutCalls, 1);
    expect(find.text('Quét mã VietQR để thanh toán'), findsNothing);
    expect(find.text('Bước 1 — Bỏ hàng vào ô'), findsOneWidget);
    expect(find.text('Mở ô để bỏ hàng'), findsOneWidget);
    expect(service.confirmDropCalls, 0);
    expect(find.text('Chia sẻ mã cho người nhận'), findsNothing);

    // Mở ô 1 lần qua Bluetooth để bỏ hàng; bấm lần thứ 2 bị khoá (không gọi thêm BLE).
    await tester.tap(find.text('Mở ô để bỏ hàng'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(service.bleTokenCalls, 1);
    expect(service.unlockCalls, 0);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở ô để bỏ hàng'));
    await tester.pumpAndSettle();
    expect(service.bleTokenCalls, 1);

    // Xác nhận đã bỏ hàng: bàn giao sang STORING, ẩn OTP & không còn nút Chia sẻ mã hay Mở ô.
    await tester.tap(find.text('Tôi đã bỏ hàng vào ô'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(service.confirmDropCalls, 1);
    expect(find.text('Bước 2 — Đã bỏ hàng & bàn giao'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('222222'), findsNothing);
    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.text('Chia sẻ mã cho người nhận'), findsNothing);
    expect(find.byType(PickupCodeShareActions), findsNothing);
    expect(find.text('Mở ô để bỏ hàng'), findsNothing);
    expect(find.text('Tôi đã bỏ hàng vào ô'), findsNothing);
    expect(find.text('Hoàn tất'), findsOneWidget);
    await drainToasts(tester);
  });

  Future<_FakeSendLockerOpsService> openPaidSendOrder(WidgetTester tester) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService()
      ..createdOverride = {'paymentStatus': 'PAID'};
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pump();
    await tester.pumpAndSettle();
    return service;
  }

  OpsPrimaryButton primaryButton(WidgetTester tester, String label) => tester.widget<OpsPrimaryButton>(
        find.ancestor(of: find.text(label), matching: find.byType(OpsPrimaryButton)),
      );

  testWidgets('chưa mở ô: "Tôi đã bỏ hàng vào ô" mờ như "Mở ô" sau khi mở, kèm lời giải thích', (tester) async {
    final service = await openPaidSendOrder(tester);

    expect(find.text('Bước 1 — Bỏ hàng vào ô'), findsOneWidget);
    expect(primaryButton(tester, 'Mở ô để bỏ hàng').onPressed, isNotNull);
    expect(primaryButton(tester, 'Tôi đã bỏ hàng vào ô').onPressed, isNull);
    expect(find.textContaining('Nút xác nhận sáng lên khi ô đã được mở'), findsOneWidget);
    await tester.tap(find.text('Tôi đã bỏ hàng vào ô'), warnIfMissed: false);
    await tester.pump();
    expect(service.confirmDropCalls, 0);

    // Mở ô bằng mã ở kiosk (không có thông báo): lượt tải ngầm thấy `dropOpenedAt` ⇒ nút sáng, "Mở ô" mờ.
    service.serverUpdate({'dropOpenedAt': '2026-09-21T10:00:00'});
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(primaryButton(tester, 'Mở ô để bỏ hàng').onPressed, isNull);
    expect(primaryButton(tester, 'Tôi đã bỏ hàng vào ô').onPressed, isNotNull);
    expect(find.textContaining('Nút xác nhận sáng lên khi ô đã được mở'), findsNothing);
    await drainToasts(tester);
  });

  testWidgets('kiosk xác nhận bỏ hàng ⇒ màn tự sang Bước 2 không cần thoát ra vào lại', (tester) async {
    final service = await openPaidSendOrder(tester);
    expect(find.text('Bước 1 — Bỏ hàng vào ô'), findsOneWidget);

    service.serverUpdate({
      'status': 'STORING',
      'dropOpenedAt': '2026-09-21T10:00:00',
      'pinCode': '333333',
      'pickupDeadline': '2026-09-23T10:00:00',
    });
    AppEventBus.instance.emit(const OrderChangedEvent(orderId: '91'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Bước 2 — Đã bỏ hàng & bàn giao'), findsOneWidget);
    expect(find.text('Mở ô để bỏ hàng'), findsNothing);
    expect(find.text('Tôi đã bỏ hàng vào ô'), findsNothing);
    expect(find.text('333333'), findsNothing);
    await drainToasts(tester);
  });

  testWidgets('người nhận đã lấy hàng ⇒ đơn Hoàn tất không quay về Bước 1, không còn nút bỏ hàng', (tester) async {
    final service = await openPaidSendOrder(tester);

    service.serverUpdate({
      'status': 'COMPLETED',
      'dropOpenedAt': '2026-09-21T10:00:00',
      'pinCode': '333333',
    });
    AppEventBus.instance.emit(const OrderChangedEvent(orderId: '91'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Người nhận đã lấy hàng'), findsOneWidget);
    expect(find.text('Bước 1 — Bỏ hàng vào ô'), findsNothing);
    expect(find.text('Mở ô để bỏ hàng'), findsNothing);
    expect(find.text('Tôi đã bỏ hàng vào ô'), findsNothing);
    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.text('Hoàn tất'), findsWidgets);

    // Tin của đơn khác không làm tải lại; đơn đã kết thúc thì thôi tải ngầm.
    final calls = service.confirmDropCalls;
    AppEventBus.instance.emit(const OrderChangedEvent(orderId: '12345'));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(service.confirmDropCalls, calls);
    expect(find.text('Người nhận đã lấy hàng'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('đơn bị huỷ ⇒ báo đã huỷ, không hiện mã, không thanh toán lại', (tester) async {
    final service = await openPaidSendOrder(tester);
    service
      ..paid = false
      ..serverUpdate({'status': 'CANCELED'});
    AppEventBus.instance.emit(const OrderChangedEvent(orderId: '91'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Đơn gửi đã huỷ'), findsOneWidget);
    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.text('Quét mã VietQR để thanh toán'), findsNothing);
    expect(service.checkoutCalls, 0);
    await drainToasts(tester);
  });

  testWidgets(
    'bật dùng điểm: hoá đơn tạm trừ điểm, gửi pointsToUse; server trả 0đ ⇒ '
    'bỏ qua SePay, đi thẳng bước bỏ hàng',
    (tester) async {
      useBusinessConfig();
      await tester.binding.setSurfaceSize(const Size(800, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final service = _FakeSendLockerOpsService()
        // Phí 15.000đ, tối đa 50% ⇒ 75 điểm × 100đ = 7.500đ.
        ..redeemPreview = {
          'enabled': true,
          'balance': 500,
          'vndPerPoint': 100,
          'maxPercent': 50,
          'minPoints': 10,
          'maxPoints': 75,
          'maxDiscount': 7500,
        }
        ..createdOverride = {
          'originalPrice': 15000,
          'discount': 7500,
          'promotionCode': 'GIAM50',
          'pointsUsed': 75,
          'pointsDiscount': 7500,
          'totalPrice': 0,
          'amountDue': 0,
          'status': 'INITIALIZED',
          'paymentStatus': 'PAID',
        };

      await tester.pumpWidget(
        MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
          home: SendParcelPage(
            initialLockerId: 5,
            initialLockerName: 'Tủ demo',
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Hỏi số điểm theo số tiền sau voucher (chưa áp mã ⇒ đủ phí).
      expect(service.previewTotals, [15000]);
      expect(find.text('Dùng 75 điểm · giảm 7.500đ'), findsOneWidget);
      expect(find.text('Điểm thưởng'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('loyalty-redeem-switch')));
      await tester.pumpAndSettle();
      expect(find.text('-7.500đ (75 điểm)'), findsOneWidget);
      expect(find.text('7.500đ'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '0909000000');
      await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
      await tester.tap(find.text('Tạo đơn gửi hàng'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(service.sentPointsToUse, 75);
      // Server ghi PAID (0đ) ⇒ không tạo checkout SePay, vào ngay bước 1 mở ô bỏ hàng.
      expect(service.checkoutCalls, 0);
      expect(find.text('Quét mã VietQR để thanh toán'), findsNothing);
      expect(find.text('Mở ô để bỏ hàng'), findsOneWidget);
      expect(find.text('Tôi đã bỏ hàng vào ô'), findsOneWidget);
      // Bảng giá theo số liệu server.
      expect(find.text('-7.500đ (GIAM50)'), findsOneWidget);
      expect(find.text('-7.500đ (75 điểm)'), findsOneWidget);
      expect(find.text('0đ'), findsOneWidget);
      expect(find.text('Đã thanh toán'), findsOneWidget);
    },
  );

  testWidgets('chọn thời gian giữ hàng: giá đổi theo giờ vượt, gửi storageHours', (
    tester,
  ) async {
    final config = useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.send-base-fee': 15000,
          'app.order.send-pickup-hours-limit': 48,
          'app.order.send-storage-max-hours': 168,
          'app.order.send-storage-quick-hours': '48,72,168',
        },
      ),
    ).current;
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thời gian giữ hàng'), findsOneWidget);
    expect(find.byKey(const ValueKey('send-storage-48')), findsOneWidget);
    expect(find.byKey(const ValueKey('send-storage-72')), findsOneWidget);
    expect(find.byKey(const ValueKey('send-storage-168')), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('send-storage-72')));
    await tester.pumpAndSettle();
    final price72 = config.sendStoragePriceFor(72);
    expect(price72, greaterThan(15000));
    expect(find.text(fmtPrice(price72)), findsWidgets);
    expect(
      find.textContaining('Người nhận có 72 giờ để lấy hàng'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(service.sentStorageHours, 72);
  });

  testWidgets('F2-G18: chọn ô vali ⇒ giờ vượt tính theo giá ô vali, gửi size XL', (
    tester,
  ) async {
    final config = useBusinessConfig(
      BusinessConfig.fromPublicMaps(
        order: {
          'app.order.send-base-fee': 15000,
          'app.order.send-base-fee-xl': 30000,
          'app.order.send-pickup-hours-limit': 48,
          'app.order.send-storage-max-hours': 168,
          'app.order.send-storage-quick-hours': '48,72,168',
          'app.order.rental-rate-standard': 5000,
          'app.order.rental-daily-rate-standard': 40000,
          'app.order.rental-rate-xl': 10000,
          'app.order.rental-daily-rate-xl': 80000,
        },
      ),
    ).current;
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phí gửi ${fmtPrice(30000)} · giờ thêm ${fmtPrice(10000)}/giờ'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('send-size-XL')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('send-storage-72')));
    await tester.pumpAndSettle();

    // Ô vali: phí gửi riêng 30.000 + 24 giờ vượt ở giá ô vali (trần ngày 80.000) = 110.000;
    // ô thường: 15.000 + 40.000 = 55.000.
    expect(config.sendStoragePriceFor(72, 'XL'), 110000);
    expect(config.sendStoragePriceFor(72), 55000);
    expect(find.text(fmtPrice(110000)), findsWidgets);

    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(service.sentSize, 'XL');
    expect(service.sentStorageHours, 72);
  });

  testWidgets('máy chủ chưa hỗ trợ dùng điểm ⇒ không gửi pointsToUse', (
    tester,
  ) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();

    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: SendParcelPage(
          initialLockerId: 5,
          initialLockerName: 'Tủ demo',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('loyalty-redeem-switch')), findsNothing);
    expect(
      find.text('Chưa tải được điểm thưởng — đơn được tính đủ giá.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).first, '0909000000');
    await tester.enterText(find.byKey(const ValueKey('send-receiver-email')), 'nhan@example.com');
    await tester.tap(find.text('Tạo đơn gửi hàng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(service.sentPointsToUse, isNull);
    expect(service.checkoutCalls, 1);
  });

  testWidgets('bấm quay lại ở màn thanh toán QR trở về màn điền thông tin đã nhập', (
    tester,
  ) async {
    useBusinessConfig();
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _FakeSendLockerOpsService();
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
                      builder: (_) => SendParcelPage(
                        initialLockerId: 5,
                        initialLockerName: 'Tủ demo',
                        service: service,
                      ),
                    ),
                  );
                  exited = true;
                },
                child: const Text('Mở gửi hàng'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở gửi hàng'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '0909123456');
    await tester.enterText(
      find.byKey(const ValueKey('send-receiver-email')),
      'giu@example.com',
    );
    await tester.tap(find.text('Tạo đơn gửi hàng'));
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
    expect(find.text('0909123456'), findsOneWidget);
    expect(find.text('giu@example.com'), findsOneWidget);
    await drainToasts(tester);
  });
}
