// Chi tiết đơn gửi hàng của người gửi: gửi lại mã mở tủ cho người nhận qua email, thêm email cho đơn cũ.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/my_locker_orders_page.dart';
import '../../helpers/test_helpers.dart';

/// Đơn gửi hàng đã vào tủ, có email người nhận: người gửi gửi lại mã qua email.
class _FakeSendEmailService extends LockerOpsService {
  _FakeSendEmailService({
    this.type = 'SEND',
    this.email = 'nhan@example.com',
    this.status = 'STORING',
    this.paymentStatus = 'PAID',
  }) : super(dio: createMockDio().dio);

  final String type;
  final String? email;
  final String status;
  final String paymentStatus;
  int emailCalls = 0;
  String? sentEmail;

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => [
    {
      'id': 61,
      'type': type,
      'status': status,
      'paymentStatus': paymentStatus,
      'userId': 99,
      'totalPrice': 2500,
      'lockerId': 6,
      'sendBoxId': 6001,
      'pinCode': '795296',
      'orderCode': 'ORD-61',
      'receiverPhone': '0901000002',
      'receiverEmail': email,
      'pickupDeadline': DateTime.now().toUtc().add(const Duration(days: 1)).toIso8601String().split('.').first,
      'createdAt': DateTime.now().toUtc().subtract(const Duration(hours: 1)).toIso8601String().split('.').first,
    },
  ];

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {'id': lockerId, 'name': 'Tủ gửi'};

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {
    'cells': [
      {'id': 6001, 'boxNumber': 2},
    ],
  };

  @override
  Future<List<Map<String, dynamic>>> myReports() async => const [];

  @override
  Future<Map<String, dynamic>> sendReceiverEmail(int orderId, {String? email}) async {
    emailCalls++;
    sentEmail = email;
    final stored = status == 'STORING';
    final unpaid = paymentStatus != 'PAID';
    return {
      'maskedEmail': 'nh***@example.com',
      'includesPickupCode': stored,
      'sentAt': unpaid && !stored ? null : '2026-10-31T21:30:00',
    };
  }
}

void main() {
  setUp(() {
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '99', roles: ['CUSTOMER']),
    });
    useBusinessConfig();
  });

  testWidgets('đơn gửi hàng đã vào tủ: "Gửi lại thông tin cho người nhận" giữ email cũ và báo đã gửi mã', (
    tester,
  ) async {
    final service = _FakeSendEmailService();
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

    final action = find.byKey(const ValueKey('send-receiver-email-action'));
    await tester.ensureVisible(action);
    expect(find.text('Gửi lại thông tin cho người nhận'), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AlertDialog, 'Gửi lại thông tin cho người nhận'), findsOneWidget);
    expect(find.textContaining('gửi lại mã mở tủ'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();

    expect(service.emailCalls, 1);
    expect(service.sentEmail, isNull); // email không đổi ⇒ không gửi email mới
    expect(find.text('Đã gửi mã mở tủ tới nh***@example.com.'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('đơn cũ chưa có email: phải nhập email hợp lệ rồi mới gửi', (tester) async {
    final service = _FakeSendEmailService(email: null);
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

    final action = find.byKey(const ValueKey('send-receiver-email-action'));
    await tester.ensureVisible(action);
    expect(find.text('Thêm email người nhận'), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Nhập email người nhận'), findsWidgets);
    expect(service.emailCalls, 0);

    await tester.enterText(find.byKey(const ValueKey('receiver-email-input')), ' moi@example.com ');
    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();
    expect(service.emailCalls, 1);
    expect(service.sentEmail, 'moi@example.com');
    await drainToasts(tester);
  });

  Future<void> openDetail(WidgetTester tester, _FakeSendEmailService service) async {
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
  }

  testWidgets('đã thanh toán, chưa bỏ hàng: gửi lại thư báo có đơn (không mã)', (tester) async {
    final service = _FakeSendEmailService(status: 'INITIALIZED');
    await openDetail(tester, service);

    final action = find.byKey(const ValueKey('send-receiver-email-action'));
    await tester.ensureVisible(action);
    expect(find.text('Gửi lại thông tin cho người nhận'), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.textContaining('chưa kèm mã'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();
    expect(service.emailCalls, 1);
    expect(find.text('Đã gửi lại thông tin đơn tới nh***@example.com.'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('chưa thanh toán: chỉ đổi email, người nhận được báo khi đơn được thanh toán', (tester) async {
    final service = _FakeSendEmailService(status: 'INITIALIZED', paymentStatus: 'UNPAID');
    await openDetail(tester, service);

    final action = find.byKey(const ValueKey('send-receiver-email-action'));
    await tester.ensureVisible(action);
    expect(find.text('Đổi email người nhận'), findsOneWidget);
    expect(find.text('Gửi lại thông tin cho người nhận'), findsNothing);
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();
    expect(
      find.text('Đã lưu email người nhận nh***@example.com. Lock.R báo người nhận khi đơn được thanh toán.'),
      findsOneWidget,
    );
    await drainToasts(tester);
  });

  testWidgets('người gửi đơn SEND đang lưu kho chỉ xem chi tiết, không thấy mã mở/nút lấy đồ', (
    tester,
  ) async {
    final service = _FakeSendEmailService();
    await openDetail(tester, service);

    expect(find.textContaining('đã được bàn giao cho người nhận'), findsOneWidget);
    expect(find.byKey(const ValueKey('send-receiver-email-action')), findsOneWidget);
    expect(find.textContaining('để lấy đồ'), findsNothing);
    expect(find.text('Tôi đã lấy đồ — hoàn tất'), findsNothing);
    expect(find.text('795296'), findsNothing);
    await drainToasts(tester);
  });

  testWidgets('đơn DRONE_DELIVERY cũng có nút gửi lại email và chặn người gửi mở tủ lấy đồ', (
    tester,
  ) async {
    final service = _FakeSendEmailService(type: 'DRONE_DELIVERY');
    await openDetail(tester, service);

    expect(find.textContaining('để lấy đồ'), findsNothing);
    expect(find.text('Tôi đã lấy đồ — hoàn tất'), findsNothing);

    final action = find.byKey(const ValueKey('send-receiver-email-action'));
    await tester.ensureVisible(action);
    expect(action, findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('receiver-email-submit')));
    await tester.pumpAndSettle();

    expect(service.emailCalls, 1);
    await drainToasts(tester);
  });
}
