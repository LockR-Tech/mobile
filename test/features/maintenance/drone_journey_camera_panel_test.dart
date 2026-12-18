import 'dart:async';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_journey_camera_panel.dart';

class _UnavailableCameraService extends LockerOpsService {
  _UnavailableCameraService() : super(dio: Dio());

  @override
  Future<Map<String, dynamic>> droneOrderCamera(int orderId) async => {
    'status': 'UNAVAILABLE',
    'integrationAvailable': false,
    'droneCode': 'DRONE-09',
    'journeyStatus': 'EN_ROUTE',
    'telemetryLive': false,
    'locationSource': 'SIMULATION_FPT_HCM',
    'latitude': 10.841100,
    'longitude': 106.809700,
    'observedAt': '2026-10-14T03:22:43Z',
    'batteryPercent': 72,
    'flightMode': 'AUTO',
  };

  @override
  Future<Map<String, dynamic>> reportDroppedParcel(
    int orderId, {
    required String idempotencyKey,
    required String reason,
    double? latitude,
    double? longitude,
    double? gpsAccuracyM,
    String? cameraStatus,
    Map<String, dynamic>? cameraSnapshot,
    String? snapshotCapturedAt,
  }) async => {'incidentCode': 'INC-21', 'orderId': orderId};
}

void main() {
  _arucoHeightTests();

  testWidgets(
    'camera unavailable is explicit and manual report remains available',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DroneJourneyCameraPanel(
              orderId: 21,
              service: _UnavailableCameraService(),
              onIncidentReported: () async {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('UNAVAILABLE'), findsOneWidget);
      expect(find.text('Báo rơi kiện'), findsOneWidget);
      expect(find.text('Trực tuyến'), findsNothing);
    },
  );

  testWidgets('submitting a parcel-drop report closes the dialog safely', (
    tester,
  ) async {
    var incidentReported = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneJourneyCameraPanel(
            orderId: 21,
            service: _UnavailableCameraService(),
            onIncidentReported: () async => incidentReported = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Báo rơi kiện'));
    await tester.pumpAndSettle();
    expect(find.text('Dữ liệu tự ghi vào phiếu'), findsOneWidget);
    expect(find.text('10.84110, 106.80970 · Mô phỏng FPT HCM'), findsOneWidget);
    expect(find.text('Cũ / chưa kết nối'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Phát hiện kiện rơi tại khu vực hạ cánh',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Xác nhận'));
    await tester.pumpAndSettle();

    expect(incidentReported, isTrue);
    expect(find.text('Xác nhận báo rơi kiện'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // ------------------------------------------------------------------ F1-G16 MJPEG qua Cloudflare Tunnel

  /// Luồng MJPEG giả: một ảnh rồi giữ kết nối mở (như Pi) — đóng khi test kết thúc.
  http.Client mjpegClient(List<String> opened, List<StreamController<List<int>>> streams) =>
      MockClient.streaming((request, _) async {
        opened.add(request.url.toString());
        final controller = StreamController<List<int>>();
        streams.add(controller);
        controller.add([0xFF, 0xD8, 1, 2, 0xFF, 0xD9]);
        return http.StreamedResponse(controller.stream, 200,
            headers: {'content-type': 'multipart/x-mixed-replace; boundary=frame'});
      });

  testWidgets('camera qua tunnel: phát MJPEG, xin link mới trước khi hết hạn, khách không có nút báo rơi', (
    tester,
  ) async {
    final opened = <String>[];
    final streams = <StreamController<List<int>>>[];
    var fetches = 0;
    Future<Map<String, dynamic>> load() async {
      fetches++;
      return {
        'status': 'CONNECTING',
        'integrationAvailable': true,
        'droneCode': 'DRONE-09',
        'journeyStatus': 'EN_ROUTE',
        'streamType': 'MJPEG',
        'streamUrl': 'https://drone-cam.example/stream.mjpg?drone=DRONE-09&exp=$fetches&sig=s$fetches',
        'streamSigned': true,
        // Hết hạn sau 2 phút: panel xin link mới trước 60 giây.
        'streamExpiresAt': DateTime.now().toUtc().add(const Duration(minutes: 2)).toIso8601String(),
      };
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneJourneyCameraPanel(
            orderId: 21,
            service: _UnavailableCameraService(),
            onIncidentReported: () async {},
            loadCamera: load,
            allowReport: false,
            mjpegClientFactory: () => mjpegClient(opened, streams),
            // Test này đếm lần xin link: tắt nhịp làm mới số đo 2 giây.
            metricsInterval: const Duration(hours: 1),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const ValueKey('drone-camera-mjpeg')), findsOneWidget);
    expect(opened.single, contains('sig=s1'));
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Báo rơi kiện'), findsNothing);

    // ~60 giây trước hạn: ký lại, nối luồng mới.
    await tester.pump(const Duration(seconds: 61));
    await tester.pump(const Duration(milliseconds: 50));
    expect(fetches, 2);
    expect(opened.last, contains('sig=s2'));

    // Tháo panel trước (huỷ luồng), rồi đóng luồng giả — không chờ: đang ở vùng thời gian giả.
    await tester.pumpWidget(const SizedBox.shrink());
    for (final s in streams) {
      unawaited(s.close());
    }
  });

  testWidgets('khách: chưa có camera thì ẩn hẳn thẻ', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneJourneyCameraPanel(
            orderId: 21,
            service: _UnavailableCameraService(),
            onIncidentReported: () async {},
            allowReport: false,
            hideWhenUnavailable: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('đứt luồng MJPEG sẽ nối lại ngay cả khi link không đổi và vẫn hỗ trợ thiếu streamType', (
    tester,
  ) async {
    final opened = <String>[];
    final streams = <StreamController<List<int>>>[];
    Future<Map<String, dynamic>> load() async => {
      'status': 'CONNECTING',
      'integrationAvailable': true,
      'droneCode': 'DRONE-S550-07',
      'journeyStatus': 'EN_ROUTE',
      // Cố tình bỏ trống streamType: link MJPEG vẫn phải mở bằng MjpegView.
      'streamUrl': 'https://drone-cam.example/stream.mjpg?drone=DRONE-S550-07&exp=999&sig=same',
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneJourneyCameraPanel(
            orderId: 21,
            service: _UnavailableCameraService(),
            onIncidentReported: () async {},
            loadCamera: load,
            allowReport: false,
            mjpegClientFactory: () => mjpegClient(opened, streams),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const ValueKey('drone-camera-mjpeg')), findsOneWidget);
    expect(opened.length, 1);
    expect(find.text('LIVE'), findsOneWidget);

    // Giả lập luồng bị ngắt kết nối đột ngột ⇒ sau 3s phải nối lại dù URL y hệt.
    await streams.first.close();
    await tester.pump();
    expect(find.text('RECONNECTING'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 50));
    expect(opened.length, 2);
    expect(find.text('LIVE'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    for (final s in streams) {
      if (!s.isClosed) unawaited(s.close());
    }
  });
}

/// Camera trả độ cao tới mã ArUco; mỗi lần hỏi lấy số kế tiếp (drone đang hạ dần).
class _DescendingCameraService extends LockerOpsService {
  _DescendingCameraService(this.heights) : super(dio: Dio());
  final List<double> heights;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> droneOrderCamera(int orderId) async {
    final h = heights[calls < heights.length ? calls : heights.length - 1];
    calls++;
    return {
      'status': 'UNAVAILABLE',
      'integrationAvailable': false,
      'droneCode': 'DRONE-09',
      'journeyStatus': 'ARRIVED',
      'telemetryLive': true,
      'arucoAvailable': true,
      'arucoVisible': true,
      'arucoMarkerId': 23,
      'arucoTargetMarkerId': 23,
      'arucoIsTarget': true,
      'arucoHeightM': h,
      'arucoHeightOk': h <= 0.5,
      'releaseMaxHeightM': 0.5,
    };
  }
}


void _arucoHeightTests() {
  testWidgets('hiện độ cao tới mã ArUco và tự cập nhật khi drone hạ xuống dưới ngưỡng', (tester) async {
    final service = _DescendingCameraService([1.2, 0.43]);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DroneJourneyCameraPanel(
              orderId: 21,
              service: service,
              onIncidentReported: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Độ cao tới mã ArUco: 1,20 m'), findsOneWidget);
    expect(find.textContaining('nhả hàng khi ≤ 0,50 m'), findsOneWidget);
    expect(find.textContaining('Còn cao — hạ thêm 0,70 m'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.textContaining('Độ cao tới mã ArUco: 0,43 m'), findsOneWidget);
    expect(find.text('Đủ thấp — drone được nhả hàng'), findsOneWidget);
  });

  testWidgets('Pi chưa gửi độ cao thì nói rõ, không hiện số giả', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DroneJourneyCameraPanel(
              orderId: 21,
              service: _UnavailableCameraService(),
              onIncidentReported: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Độ cao tới mã ArUco: —'), findsOneWidget);
    expect(find.text('Pi drone chưa gửi độ cao tới mã ArUco'), findsOneWidget);
  });
}
