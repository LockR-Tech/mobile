import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_laundry_locker/core/media/media_upload.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/pages/drone_pickup_checklist_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';

import '../../helpers/test_helpers.dart';

/// Server giả cho checklist lấy hàng tại nhà (F1-G15).
class _FakeService extends LockerOpsService {
  _FakeService() : super(dio: createMockDio().dio);

  final calls = <String>[];
  Map<String, dynamic>? signature;
  List<String>? anomalies;
  String? signerName;
  String? note;

  /// Đơn server trả sau lần cân kế tiếp.
  Map<String, dynamic> Function(int grams) weighResult = (grams) =>
      _order(weighedGrams: grams, weighCount: 1);

  /// Đơn server trả khi trang hỏi lại (chờ người gửi trả phụ phí).
  Map<String, dynamic> detail = _order();

  @override
  Future<Map<String, dynamic>> weighDronePickup(
    int orderId, {
    required int weightGrams,
    required Map<String, dynamic> scalePhoto,
  }) async {
    calls.add('weigh $orderId $weightGrams ${scalePhoto['publicId']}');
    return weighResult(weightGrams);
  }

  @override
  Future<Map<String, dynamic>> droneOrderDetail(int orderId) async {
    calls.add('detail $orderId');
    return detail;
  }

  @override
  Future<Map<String, dynamic>> confirmDronePickup(
    int orderId, {
    required String pickupCode,
    Map<String, dynamic>? pickupPhoto,
    String? note,
    required String signerName,
    required Map<String, dynamic> signature,
    List<String> anomalies = const [],
  }) async {
    calls.add('confirm $orderId code=$pickupCode');
    this.signature = signature;
    this.anomalies = anomalies;
    this.signerName = signerName;
    this.note = note;
    return {};
  }

  @override
  Future<Map<String, dynamic>> failDronePickup(
    int orderId, {
    required String reason,
    String? note,
  }) async {
    calls.add('pickup-fail $orderId $reason');
    return {};
  }
}

Map<String, dynamic> _order({
  int? weighedGrams,
  int weighCount = 0,
  num? surcharge,
  String paymentStatus = 'PAID',
  String pickupStatus = 'ACCEPTED',
}) => {
  'orderId': 21,
  'orderCode': 'ORD-21',
  'deliveryStage': 'PICKUP_ASSIGNED',
  'parcelWeightGrams': 500,
  'parcelCategory': 'DOCUMENT',
  'paymentStatus': paymentStatus,
  'pickup': {
    'status': pickupStatus,
    'address': '12 Nguyễn Huệ',
    'weighedGrams': ?weighedGrams,
    'weighCount': weighCount,
    'weightSurcharge': ?surcharge,
  },
};

PhotoPickerController _photos({bool withPhoto = true}) {
  final controller = PhotoPickerController(
    maxPhotos: 1,
    purpose: MediaPurpose.dronePickup,
    captureLocation: false,
  );
  if (withPhoto) {
    controller.addFiles([XFile.fromData(Uint8List(4), name: 'can.jpg', path: 'can.jpg')]);
  }
  return controller;
}

void main() {
  setUp(() => useBusinessConfig());

  late _FakeService service;
  late List<String> uploads;
  bool? popped;

  setUp(() {
    service = _FakeService();
    uploads = [];
    popped = null;
  });

  Future<Map<String, dynamic>> fakeUpload(
    XFile file, {
    bool compress = true,
  }) async {
    uploads.add(file.name);
    return {'publicId': 'lockr/drone-pickups/${file.name}', 'version': 1};
  }

  Future<void> open(
    WidgetTester tester, {
    required PhotoPickerController photos,
    Map<String, dynamic>? order,
  }) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                key: const ValueKey('open'),
                onPressed: () async {
                  popped = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => DronePickupChecklistPage(
                        order: order ?? _order(),
                        service: service,
                        refreshLocation: () async {},
                        upload: fakeUpload,
                        photoController: photos,
                        pollInterval: const Duration(seconds: 5),
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    // Vòng xoay "đang chờ người gửi trả" chạy mãi: không dùng pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> weigh(WidgetTester tester, String grams) async {
    await tester.enterText(find.byKey(const ValueKey('pc-weight-input')), grams);
    await tester.tap(find.byKey(const ValueKey('pc-weigh')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  ButtonStyleButton confirmButton(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('pc-confirm')));

  testWidgets(
    'đúng khai báo: cân + ảnh, rồi đủ kiểm hàng, chữ ký, mã mới nhận kiện',
    (tester) async {
      final photos = _photos(withPhoto: false);
      await open(tester, photos: photos);

      expect(find.text('Kiểm hàng tại nhà người gửi'), findsOneWidget);
      // Chưa cân thì chưa nhận kiện được.
      expect(confirmButton(tester).onPressed, isNull);

      // Thiếu ảnh kiện trên cân.
      await weigh(tester, '520');
      expect(find.text('Cần ảnh kiện trên cân'), findsOneWidget);
      expect(service.calls, isEmpty);

      photos.addFiles([XFile.fromData(Uint8List(4), name: 'can.jpg', path: 'can.jpg')]);
      await tester.pump();
      await weigh(tester, '520');
      expect(service.calls, ['weigh 21 520 lockr/drone-pickups/can.jpg']);
      expect(find.text('Đúng khai báo — không phụ phí.'), findsOneWidget);
      expect(confirmButton(tester).onPressed, isNotNull);
      await drainToasts(tester);

      // Bấm nhận kiện khi chưa điền gì: báo từng chỗ thiếu, chưa gọi server.
      await tester.tap(find.byKey(const ValueKey('pc-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Nhập họ tên người ký'), findsOneWidget);
      expect(find.text('Cần chữ ký của người giao kiện'), findsOneWidget);
      expect(find.text('Nhập đủ 6 chữ số'), findsOneWidget);
      expect(find.textContaining('Cần xác nhận kiện đúng khai báo'), findsOneWidget);

      // "Khác" bắt buộc ghi chú.
      await tester.tap(find.byKey(const ValueKey('pc-anomaly-BOX_DENTED')));
      await tester.tap(find.byKey(const ValueKey('pc-anomaly-OTHER')));
      await tester.tap(find.byKey(const ValueKey('pc-matched')));
      await tester.enterText(
        find.byKey(const ValueKey('pc-signer-name')),
        'Nguyễn Văn Gửi',
      );
      await tester.drag(
        find.byKey(const ValueKey('pc-signature-pad')),
        const Offset(160, 40),
      );
      await tester.enterText(find.byKey(const ValueKey('pc-code-input')), '123456');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('pc-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Ghi rõ điểm bất thường "Khác"'), findsOneWidget);
      expect(service.calls.where((c) => c.startsWith('confirm')), isEmpty);

      await tester.enterText(find.byKey(const ValueKey('pc-note')), 'Băng keo bong');
      await tester.pump();
      // Xuất PNG chữ ký là việc bất đồng bộ thật.
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('pc-confirm')));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();

      expect(service.calls.last, 'confirm 21 code=123456');
      expect(service.signerName, 'Nguyễn Văn Gửi');
      expect(service.anomalies, ['BOX_DENTED', 'OTHER']);
      expect(service.note, 'Băng keo bong');
      expect(uploads, ['can.jpg', 'signature.png']);
      expect(service.signature?['publicId'], 'lockr/drone-pickups/signature.png');
      expect(popped, isTrue);
      await drainToasts(tester);
    },
  );

  testWidgets(
    'nặng hơn khai báo: chờ người gửi trả bằng QR, trang tự cập nhật khi đã trả',
    (tester) async {
      service.weighResult = (grams) => _order(
        weighedGrams: grams,
        weighCount: 1,
        surcharge: 6000,
        paymentStatus: 'UNPAID',
      );
      service.detail = _order(
        weighedGrams: 1000,
        weighCount: 1,
        surcharge: 6000,
        paymentStatus: 'UNPAID',
      );
      await open(tester, photos: _photos());
      await weigh(tester, '1000');

      expect(find.byKey(const ValueKey('pc-surcharge-due')), findsOneWidget);
      expect(find.textContaining('phụ phí 6.000'), findsOneWidget);
      expect(find.text('Người gửi bớt hàng — cân lại'), findsOneWidget);
      expect(confirmButton(tester).onPressed, isNull);

      // Lượt hỏi lại: chưa trả.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(service.calls.last, 'detail 21');
      expect(confirmButton(tester).onPressed, isNull);

      // Người gửi đã trả trên app.
      service.detail = _order(
        weighedGrams: 1000,
        weighCount: 1,
        surcharge: 6000,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.byKey(const ValueKey('pc-surcharge-paid')), findsOneWidget);
      expect(confirmButton(tester).onPressed, isNotNull);

      // Trả xong thì thôi hỏi lại.
      final asked = service.calls.length;
      await tester.pump(const Duration(seconds: 15));
      expect(service.calls.length, asked);
      await drainToasts(tester);
    },
  );

  testWidgets('người gửi không đồng ý phụ phí: hỏi lại rồi đóng đơn', (
    tester,
  ) async {
    final order = _order(
      weighedGrams: 1000,
      weighCount: 1,
      surcharge: 6000,
      paymentStatus: 'UNPAID',
    );
    service.detail = order;
    await open(tester, photos: _photos(), order: order);

    await tester.tap(find.byKey(const ValueKey('pc-decline')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Người gửi không đồng ý phụ phí?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pc-decline-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(service.calls, contains('pickup-fail 21 PICKUP_SURCHARGE_DECLINED'));
    expect(popped, isTrue);
    await drainToasts(tester);
  });

  testWidgets('người gửi tự từ chối trên app: trang tự đóng khi hỏi lại', (
    tester,
  ) async {
    final order = _order(
      weighedGrams: 1000,
      weighCount: 1,
      surcharge: 6000,
      paymentStatus: 'UNPAID',
    );
    service.detail = _order(
      weighedGrams: 1000,
      weighCount: 1,
      surcharge: 6000,
      pickupStatus: 'FAILED',
    );
    await open(tester, photos: _photos(), order: order);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(popped, isTrue);
    await drainToasts(tester);
  });
}
