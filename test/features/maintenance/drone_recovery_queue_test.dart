import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_recovery_queue.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('buildRecoveryEvidence (K17)', () {
    const uploaded = [
      {
        'publicId': 'lockr/recovery/a',
        'version': 1,
        'signature': 's1',
        'format': 'jpg',
        'caption': 'Bằng chứng thu hồi kiện',
        // Trường thừa từ attachment JSON không được lọt vào `media`.
        'capturedAt': '2026-10-12T08:00:00',
      },
      {
        'publicId': 'lockr/recovery/b',
        'version': 2,
        'signature': 's2',
      },
    ];

    test('capturedAt = giờ chụp từng ảnh; GPS ưu tiên toạ độ của ảnh', () {
      final shotA = DateTime.utc(2026, 10, 12, 1, 2, 3);
      final shotB = DateTime.utc(2026, 10, 12, 1, 5, 0);
      final photoA = PendingPhoto(XFile('a.jpg'), capturedAt: shotA)
        ..latitude = 10.5
        ..longitude = 106.7;
      final photoB = PendingPhoto(XFile('b.jpg'), capturedAt: shotB);

      final evidence = buildRecoveryEvidence(
        uploaded,
        [photoA, photoB],
        latitude: 10.0,
        longitude: 106.0,
        gpsAccuracyM: 12,
      );

      expect(evidence, hasLength(2));
      expect(evidence[0]['capturedAt'], shotA.toIso8601String());
      expect(evidence[0]['latitude'], 10.5);
      expect(evidence[0].containsKey('gpsAccuracyM'), isFalse);
      expect(evidence[0]['media'], {
        'publicId': 'lockr/recovery/a',
        'version': 1,
        'signature': 's1',
        'format': 'jpg',
      });
      expect(evidence[1]['capturedAt'], shotB.toIso8601String());
      expect(evidence[1]['latitude'], 10.0);
      expect(evidence[1]['gpsAccuracyM'], 12);
    });

    test('không có GPS ⇒ không gửi toạ độ giả', () {
      final evidence = buildRecoveryEvidence(
        uploaded.sublist(0, 1),
        [PendingPhoto(XFile('a.jpg'))],
      );

      expect(evidence.single.containsKey('latitude'), isFalse);
      expect(evidence.single.containsKey('longitude'), isFalse);
    });
  });

  testWidgets('lỗi tải ⇒ banner lỗi + Thử lại, không hiện "chưa có nhiệm vụ"',
      (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneRecoveryQueue(
            items: const [],
            service: LockerOpsService(dio: createMockDio().dio),
            onRefresh: () async => refreshed++,
            error: 'Lỗi kết nối máy chủ',
          ),
        ),
      ),
    );

    expect(find.textContaining('Không tải được nhiệm vụ thu hồi'), findsOneWidget);
    expect(find.text('Chưa có nhiệm vụ thu hồi kiện'), findsNothing);

    await tester.tap(find.text('Thử lại'));
    expect(refreshed, 1);
  });

  group('F1-G30 drone dừng bất thường — KTV được báo việc', () {
    Map<String, dynamic> incident(String status, {String offer = 'OFFERED'}) => {
      'id': 5,
      'incidentCode': 'DPI-5',
      'orderCode': 'ORD-5',
      'droneCode': 'DRN-1',
      'incidentKind': 'DRONE_STALLED',
      'recoveryStatus': status,
      'parcelStatus': 'DROP_REPORTED',
      'reason': 'Drone DRN-1 đứng yên một chỗ 11 phút giữa chuyến',
      'gpsSource': 'LAST_TELEMETRY',
      'dropLatitude': 10.8,
      'dropLongitude': 106.7,
      'recoveryOfferRadiusM': 5000,
      'recoveryOffers': [
        {'technicianId': 77, 'technicianType': 'LOCKER_TECHNICIAN', 'distanceM': 1500, 'status': offer},
        {'technicianId': 88, 'technicianType': 'DRONE_TECHNICIAN', 'distanceM': 2600, 'status': 'OFFERED'},
      ],
      'evidence': const [],
    };

    Future<({DioAdapter adapter})> pumpDetail(
      WidgetTester tester,
      Map<String, dynamic> first,
    ) async {
      mockSecureStorage({
        'access_token': makeFakeJwt(sub: '77', roles: ['LOCKER_TECHNICIAN']),
      });
      final mock = createMockDio();
      mock.adapter.onGet(
        '/api/locker-technician/drone-recoveries/5',
        (server) => server.reply(200, apiOk(first)),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DroneRecoveryDetail(
              incidentId: 5,
              service: LockerOpsService(dio: mock.dio),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (adapter: mock.adapter);
    }

    testWidgets('thấy khoảng cách của mình + nút Nhận việc; bấm ⇒ gọi claim, sang bước Bắt đầu tìm kiếm',
        (tester) async {
      final mock = await pumpDetail(tester, incident('OFFERED'));

      expect(find.text('Bạn cách drone khoảng 1.5 km'), findsOneWidget);
      expect(find.textContaining('bán kính 5 km'), findsOneWidget);
      expect(find.text('Mở chỉ đường tới chỗ drone dừng'), findsWidgets);
      await tester.scrollUntilVisible(
        find.textContaining('vị trí cuối cùng drone gửi'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('vị trí cuối cùng drone gửi'), findsOneWidget);
      expect(find.text('Bắt đầu tìm kiếm'), findsNothing);

      var claimed = 0;
      mock.adapter.onPost(
        '/api/locker-technician/drone-recoveries/5/claim',
        (server) {
          claimed++;
          return server.reply(200, apiOk(incident('ACCEPTED', offer: 'CLAIMED')));
        },
      );
      mock.adapter.onGet(
        '/api/locker-technician/drone-recoveries/5',
        (server) => server.reply(200, apiOk(incident('ACCEPTED', offer: 'CLAIMED'))),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('drone-recovery-claim')),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('drone-recovery-claim')));
      await tester.pumpAndSettle();

      expect(claimed, greaterThanOrEqualTo(1));
      expect(find.byKey(const ValueKey('drone-recovery-claim')), findsNothing);
      expect(find.text('Bắt đầu tìm kiếm'), findsOneWidget);
    });

    testWidgets('lời báo của mình đã bị rút (người khác nhận) ⇒ không có nút Nhận việc', (tester) async {
      await pumpDetail(tester, incident('OFFERED', offer: 'WITHDRAWN'));

      expect(find.byKey(const ValueKey('drone-recovery-claim')), findsNothing);
    });

    testWidgets('hiển thị bản đồ ngay trong modal khi nhận việc, bắt đầu tìm kiếm và ghi nhận kết quả', (tester) async {
      final offered = incident('OFFERED');
      offered['recoveryOffers'] = [
        {
          'technicianId': 77,
          'technicianType': 'LOCKER_TECHNICIAN',
          'distanceM': 1500,
          'status': 'OFFERED',
          'offeredLatitude': 10.805,
          'offeredLongitude': 106.705,
        },
      ];
      final mock = await pumpDetail(tester, offered);
      expect(find.byKey(const ValueKey('drone-recovery-inline-map-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-recovery-open-directions')), findsOneWidget);

      // Chuyển sang ACCEPTED ("Bắt đầu tìm kiếm") -> map vẫn hiển thị ngay trong modal
      mock.adapter.onPost(
        '/api/locker-technician/drone-recoveries/5/claim',
        (server) => server.reply(200, apiOk(incident('ACCEPTED', offer: 'CLAIMED'))),
      );
      mock.adapter.onGet(
        '/api/locker-technician/drone-recoveries/5',
        (server) => server.reply(200, apiOk(incident('ACCEPTED', offer: 'CLAIMED'))),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('drone-recovery-claim')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('drone-recovery-claim')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('drone-recovery-inline-map-card')), findsOneWidget);
      expect(find.text('Bắt đầu tìm kiếm'), findsOneWidget);

      // Nút phóng to mở bản đồ toàn màn hình
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('drone-recovery-expand')),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('drone-recovery-expand')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('drone-recovery-fullscreen-map-card')), findsOneWidget);
    });

    testWidgets('VERIFIED + FOUND hiện ô giữ hàng, mã PIN và nút mở ô tại trạm', (tester) async {
      final verified = incident('VERIFIED', offer: 'CLAIMED');
      verified['recoveryOutcome'] = 'FOUND';
      verified['parcelStatus'] = 'FOUND';
      verified['recoveryStationName'] = 'Căn 32';
      verified['recoveryBoxId'] = 905;
      verified['recoveryBoxNumber'] = 5;
      verified['recoveryBoxPin'] = '456789';

      final mock = await pumpDetail(tester, verified);
      var opened = 0;
      mock.adapter.onPost(
        '/api/locker-technician/drone-recoveries/5/open-box',
        (server) {
          opened++;
          return server.reply(200, apiOk({'accepted': true}));
        },
      );

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('drone-recovery-open-box')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('drone-recovery-open-box')));
      await tester.pumpAndSettle();
      expect(opened, 1);

      await tester.scrollUntilVisible(
        find.text('Ô giữ kiện: #5 · PIN mở tủ: 456789'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Ô giữ kiện: #5 · PIN mở tủ: 456789'), findsOneWidget);
    });
  });

  testWidgets('tiếng Anh: hàng đợi thu hồi trống và nút thử lại', (tester) async {
    L10n.load(L10n.en);
    addTearDown(() => L10n.load(L10n.vi));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DroneRecoveryQueue(
            items: const [],
            service: LockerOpsService(dio: createMockDio().dio),
            onRefresh: () async {},
          ),
        ),
      ),
    );

    expect(find.text('No parcel recovery tasks yet'), findsOneWidget);
    expect(find.text('Chưa có nhiệm vụ thu hồi kiện'), findsNothing);
  });
}

