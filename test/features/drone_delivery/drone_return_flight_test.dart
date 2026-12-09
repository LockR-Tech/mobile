import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_position_snapshot.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_viewer.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/models/drone_delivery_response.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/drone_live_map.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_route_map_card.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order_detail.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/receiver_order_detail_page.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/delivery_notification.dart';

/// F1-G21 — người gửi không bị mời ra nhận hàng; drone bay về trạm hiện trên bản đồ;
/// chi tiết đơn nhận tự cập nhật.
void main() {
  const a = LatLng(10.0, 106.0);
  const b = LatLng(11.0, 107.0);

  DroneDeliveryStatus parse(Map<String, dynamic> extra) =>
      DroneDeliveryResponse.fromJson({
        'orderId': 21,
        'status': 'STORING',
        'deliveryStage': 'READY_FOR_PICKUP',
        'fulfillmentMode': 'STANDARD',
        'userId': 10,
        'receiverUserId': 20,
        ...extra,
      }).toEntity();

  group('lời nhắc "Drone sắp đến" chỉ cho người ra tủ lấy hàng', () {
    const forOther = DroneDeliveryStatus(
      status: 'APPROACHING',
      userId: 10,
      receiverUserId: 20,
    );

    test('người nhận thấy, người gửi cho người khác không thấy', () {
      expect(droneViewerPicksUp(forOther, 20), isTrue);
      expect(droneViewerPicksUp(forOther, 10), isFalse);
      expect(droneViewerPicksUp(forOther, 99), isFalse);
    });

    test('người gửi tự nhận hàng thì vẫn là người ra tủ', () {
      const self = DroneDeliveryStatus(
        status: 'APPROACHING',
        userId: 10,
        customerPhone: '0912345678',
        receiverPhone: '+84 912 345 678',
      );
      expect(droneViewerPicksUp(self, 10), isTrue);
    });

    test('người nhận là khách vãng lai (số khác) ⇒ người gửi không thấy', () {
      const guest = DroneDeliveryStatus(
        status: 'APPROACHING',
        userId: 10,
        customerPhone: '0912345678',
        receiverPhone: '0987654321',
      );
      expect(droneViewerPicksUp(guest, 10), isFalse);
    });
  });

  group('thông báo giao hàng cho người gửi', () {
    test('audience SENDER thiếu nội dung ⇒ câu trung tính, không "ra nhận"', () {
      final d = DeliveryNotification.fromData({
        'orderId': '21',
        'status': 'approaching',
        'audience': 'SENDER',
        'message': '',
      })!;
      expect(d.forSender, isTrue);
      expect(d.displayBody.toLowerCase(), isNot(contains('ra nhận')));
    });

    test('người nhận giữ câu mời ra nhận mặc định', () {
      final d = DeliveryNotification.fromData({
        'orderId': '21',
        'status': 'approaching',
        'message': '',
      })!;
      expect(d.forSender, isFalse);
      expect(d.displayBody, contains('ra nhận'));
    });

    test('server đã gửi nội dung thì luôn dùng nội dung đó', () {
      final d = DeliveryNotification.fromData({
        'orderId': '21',
        'status': 'arrived',
        'audience': 'sender',
        'message': 'Drone đã tới tủ nhận và đang thả kiện vào ô',
      })!;
      expect(d.displayBody, 'Drone đã tới tủ nhận và đang thả kiện vào ô');
    });
  });

  group('chặng drone bay về trạm', () {
    test('đọc returnFlight từ read model', () {
      final status = parse({
        'returnFlight': {
          'status': 'RETURNING',
          'confirmable': false,
          'stationLockerId': 1,
          'stationName': 'Tủ gửi',
          'stationLatitude': 10.0,
          'stationLongitude': 106.0,
          'startedAt': '2026-12-09T10:00:00',
        },
      });
      expect(status.droneReturning, isTrue);
      expect(status.droneReturned, isFalse);
      expect(status.returnFlight!.stationName, 'Tủ gửi');
      expect(status.returnFlight!.hasStationCoordinates, isTrue);
    });

    test('đang bay về: drone ở toạ độ API trên đoạn B → trạm, hướng về trạm', () {
      final status = parse({
        'currentLatitude': 10.5,
        'currentLongitude': 106.5,
        'returnFlight': {
          'status': 'OVERDUE',
          'stationLatitude': 10.0,
          'stationLongitude': 106.0,
        },
      });
      final view = droneRouteView(status, null, a, b);
      expect(view.returning, isTrue);
      expect(view.hasReturnLeg, isTrue);
      expect(view.drone, const LatLng(10.5, 106.5));
      expect(view.position!.estimated, isTrue);
      expect(view.separateStation, isFalse);
      // B (11,107) → trạm (10,106) là hướng tây nam.
      expect(view.headingDeg, inInclusiveRange(180, 270));
    });

    test('bản tin "returning" qua STOMP được ưu tiên', () {
      final status = parse({
        'liveTracking': true,
        'returnFlight': {'status': 'RETURNING'},
      });
      final live = DronePositionSnapshot(
        orderId: '21',
        status: 'returning',
        lat: 10.8,
        lng: 106.8,
        headingDeg: 225,
        timestamp: DateTime(2026, 12, 9, 10, 0, 5),
      );
      final view = droneRouteView(status, live, a, b);
      expect(view.drone, const LatLng(10.8, 106.8));
      expect(view.position!.estimated, isFalse);
      // Không có toạ độ trạm ⇒ coi trạm là tủ gửi A.
      expect(view.station, a);
    });

    test('bản tin cũ của chặng đi không kéo drone ngược lại', () {
      final status = parse({
        'currentLatitude': 10.5,
        'currentLongitude': 106.5,
        'returnFlight': {'status': 'RETURNING'},
      });
      final outbound = DronePositionSnapshot(
        orderId: '21',
        status: 'arrived',
        lat: 11.0,
        lng: 107.0,
        headingDeg: 45,
        timestamp: DateTime(2026, 12, 9, 9, 59),
      );
      expect(droneRouteView(status, outbound, a, b).drone, const LatLng(10.5, 106.5));
    });

    test('đã về: drone đậu ở trạm', () {
      final status = parse({
        'currentLatitude': 10.0,
        'currentLongitude': 106.0,
        'returnFlight': {
          'status': 'RETURNED',
          'stationName': 'Tủ gửi',
          'stationLatitude': 10.0,
          'stationLongitude': 106.0,
        },
      });
      final view = droneRouteView(status, null, a, b);
      expect(view.returned, isTrue);
      expect(view.returning, isFalse);
      expect(view.drone, a);
      expect(view.position!.note, contains('Tủ gửi'));
    });

    test('đơn cũ chưa có chặng về: giữ hành vi cũ (không vẽ drone khi đã giao)', () {
      final view = droneRouteView(parse({}), null, a, b);
      expect(view.hasReturnLeg, isFalse);
      expect(view.drone, isNull);
      expect(view.flown, isTrue);
    });

    test('đang bay về thì thẻ hành trình nghe vị trí trực tiếp', () {
      final returning = parse({
        'liveTracking': true,
        'returnFlight': {'status': 'RETURNING'},
      });
      final back = parse({
        'liveTracking': true,
        'returnFlight': {'status': 'RETURNED'},
      });
      expect(droneListensLivePosition(returning), isTrue);
      expect(droneListensLivePosition(back), isFalse);
    });

    test('mốc DRONE_RETURN không phải chặng của kiện', () {
      final status = parse({
        'journeyEvents': [
          {
            'id': 1,
            'fromStage': 'READY_FOR_PICKUP',
            'toStage': 'DRONE_RETURN',
            'occurredAt': '2026-12-09T10:00:00',
          },
        ],
      });
      final event = status.journeyEvents.single;
      expect(event.isDroneReturn, isTrue);
      expect(event.isPickupCodeSent, isFalse);
      expect(status.depositedAt, isNull);
    });
  });

  group('chi tiết đơn nhận tự cập nhật', () {
    ReceiverOrder order(Map<String, dynamic> extra) =>
        ReceiverOrder.tryParse({'id': 21, 'type': 'DRONE_DELIVERY', ...extra})!;

    test('drone đang bay ⇒ tải lại nhanh; chờ lấy ⇒ thưa hơn; xong ⇒ dừng', () {
      expect(
        receiverDetailPollInterval(order({'status': 'IN_TRANSIT', 'deliveryStage': 'EN_ROUTE'})),
        const Duration(seconds: 5),
      );
      expect(
        receiverDetailPollInterval(order({'status': 'STORING', 'deliveryStage': 'READY_FOR_PICKUP'})),
        const Duration(seconds: 15),
      );
      expect(
        receiverDetailPollInterval(order({'status': 'COMPLETED', 'deliveryStage': 'READY_FOR_PICKUP'})),
        isNull,
      );
    });

    test('hành trình người nhận bỏ mốc drone bay về', () {
      final detail = ReceiverOrderDetail.tryParse({
        'id': 21,
        'type': 'DRONE_DELIVERY',
        'status': 'STORING',
        'journey': [
          {'toStage': 'READY_FOR_PICKUP', 'occurredAt': '2026-12-09T09:59:00'},
          {'toStage': 'DRONE_RETURN', 'occurredAt': '2026-12-09T10:00:00'},
        ],
      })!;
      expect(detail.journey.map((s) => s.toStage), ['READY_FOR_PICKUP']);
    });
  });
}
