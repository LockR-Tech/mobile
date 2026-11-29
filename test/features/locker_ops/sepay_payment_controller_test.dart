import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/sepay_payment.dart';
import 'package:smart_laundry_locker/features/payment/domain/sepay_transfer.dart';
import 'package:smart_laundry_locker/features/payment/presentation/widgets/bank_app_picker_sheet.dart';
import 'package:smart_laundry_locker/l10n/app_localizations.dart';

import '../../helpers/test_helpers.dart';

class _FakeService extends LockerOpsService {
  _FakeService({this.response = const {}}) : super(dio: createMockDio().dio);

  Map<String, dynamic> response;
  final checkoutMethods = <String>[];
  String? lastDescription;
  int statusCalls = 0;
  bool paid = false;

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
    lastDescription = description;
    return {'orderId': orderId, 'method': method, ...response};
  }

  @override
  Future<bool> orderStatus(int orderId) async {
    statusCalls++;
    return paid;
  }

  num? paidAmount;
  num? amountDue;
  final simulated = <num>[];

  @override
  Future<({bool paid, num? paidAmount, num? amountDue})> orderPaymentProgress(
    int orderId,
  ) async => (paid: paid, paidAmount: paidAmount, amountDue: amountDue);

  @override
  Future<Map<String, dynamic>> simulatePayment({
    int? paymentId,
    String? referenceId,
    num? amount,
  }) async {
    simulated.add(amount ?? 0);
    return const {};
  }
}

const _qrResponse = {
  'status': 'PENDING',
  'qrCodeUrl':
      'https://img.vietqr.io/image/970422-0123456789-compact2.jpg?amount=15000&addInfo=LKR7&accountName=LOCKR',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'chỉ gửi SEPAY và chỉ tạo checkout một lần dù start() gọi nhiều lần',
    () async {
      final service = _FakeService(response: _qrResponse);
      final controller = SepayPaymentController(
        service: service,
        orderId: 7,
        amount: 15000,
        description: 'Phí quá hạn',
      );
      addTearDown(controller.dispose);

      await Future.wait([controller.start(), controller.start()]);
      await controller.start();
      await controller.retry(); // đã có mã ⇒ không tạo lại

      expect(service.checkoutMethods, ['SEPAY']);
      expect(service.lastDescription, 'Phí quá hạn');
      expect(controller.transfer?.transferContent, 'LKR7');
      expect(controller.transfer?.amount, 15000);
      expect(controller.error, isNull);
    },
  );

  test(
    'server không trả mã ⇒ báo lỗi; chỉ "Thử lại" mới tạo giao dịch mới',
    () async {
      final service = _FakeService(response: {'status': 'PENDING'});
      final controller = SepayPaymentController(
        service: service,
        orderId: 7,
        amount: 15000,
      );
      addTearDown(controller.dispose);

      await controller.start();
      expect(controller.transfer, isNull);
      expect(controller.error, contains('chưa trả mã VietQR'));

      service.response = _qrResponse;
      await controller.retry();
      expect(service.checkoutMethods, ['SEPAY', 'SEPAY']);
      expect(controller.transfer, isA<SepayTransfer>());
      expect(controller.error, isNull);
    },
  );

  test('cổng báo FAILED ⇒ gatewayFailed', () async {
    final service = _FakeService(response: {'status': 'FAILED'});
    final controller = SepayPaymentController(
      service: service,
      orderId: 7,
      amount: 15000,
    );
    addTearDown(controller.dispose);

    await controller.start();
    expect(controller.gatewayFailed, isTrue);
    expect(controller.transfer, isNull);
  });

  testWidgets(
    'hỏi trạng thái ~3 s/lần và khi app quay lại; PAID thì dừng hỏi',
    (tester) async {
      final service = _FakeService(response: _qrResponse);
      final controller = SepayPaymentController(
        service: service,
        orderId: 7,
        amount: 15000,
      );
      addTearDown(controller.dispose);

      await controller.start();
      expect(service.statusCalls, 0);

      await tester.pump(const Duration(seconds: 3));
      expect(service.statusCalls, 1);
      expect(controller.paid, isFalse);

      // Khách chuyển khoản trong app ngân hàng rồi quay lại app.
      service.paid = true;
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump();
      expect(controller.paid, isTrue);
      final calls = service.statusCalls;

      await tester.pump(const Duration(seconds: 9));
      expect(service.statusCalls, calls);
      expect(service.checkoutMethods, ['SEPAY']);
    },
  );

  testWidgets('dựng lại khung QR nhiều lần không tạo thêm checkout', (
    tester,
  ) async {
    final service = _FakeService(response: _qrResponse);
    final controller = SepayPaymentController(
      service: service,
      orderId: 7,
      amount: 15000,
    );
    await controller.start();

    for (var i = 0; i < 3; i++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              key: ValueKey(i),
              child: Column(
                children: [
                  SepayQrSection(controller: controller),
                  SepayPaymentActions(controller: controller),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    expect(find.text('Quét mã VietQR để thanh toán'), findsOneWidget);
    expect(find.text('LKR7'), findsOneWidget);
    expect(service.checkoutMethods, ['SEPAY']);
    await tester.pumpWidget(const SizedBox());
    // Huỷ trong thân test: bộ hỏi trạng thái định kỳ phải dừng trước khi test kết thúc.
    controller.dispose();
  });

  test(
    'chuyển thiếu ⇒ báo số đã nhận, số còn thiếu và tạo lại mã QR cho phần còn thiếu',
    () async {
      final service = _FakeService(response: {..._qrResponse, 'id': 55});
      final controller = SepayPaymentController(
        service: service,
        orderId: 7,
        amount: 15000,
      );
      addTearDown(controller.dispose);
      await controller.start();

      service
        ..paidAmount = 10000
        ..amountDue = 5000;
      await controller.simulate(10000);

      expect(service.simulated, [10000]);
      expect(controller.paid, isFalse);
      expect(controller.receivedAmount, 10000);
      expect(controller.remainingAmount, 5000);
      expect(
        service.checkoutMethods,
        hasLength(2),
        reason: 'phải tạo mã mới cho số còn thiếu',
      );
    },
  );

  testWidgets(
    'SepayPaymentActions hiện thẻ mở lại & lưu QR sau khi đã mở app ngân hàng',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => null,
      );
      try {
        final service = _FakeService(response: _qrResponse);
        final controller = SepayPaymentController(
          service: service,
          orderId: 7,
          amount: 15000,
        );
        await controller.start();

        final launched = <Uri>[];
        String? savedUrl;

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SepayPaymentActions(
                controller: controller,
                warmUpVietQr: false,
                launchExternal: (url) async {
                  launched.add(url);
                  return true;
                },
                saveQr: (url, _) async {
                  savedUrl = url;
                  return true;
                },
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Chưa tự điền ở MB Bank?'), findsNothing);

        controller.recordBankLaunch(
          const BankLaunchAttempt(
            appName: 'MB Bank',
            url: 'https://dl.vietqr.io/pay?app=mb&addInfo=LKR7',
            autofill: true,
          ),
        );
        await tester.pump();

        expect(find.text('Chưa tự điền ở MB Bank?'), findsOneWidget);
        await tester.tap(find.text('Mở lại MB Bank'));
        await tester.pumpAndSettle();
        expect(
          launched.single.toString(),
          'https://dl.vietqr.io/pay?app=mb&addInfo=LKR7',
        );

        await tester.tap(find.text('Lưu QR & hướng dẫn quét'));
        await tester.pumpAndSettle();
        expect(savedUrl, _qrResponse['qrCodeUrl']);
        expect(find.text('Mở MB Bank'), findsNWidgets(2));

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
