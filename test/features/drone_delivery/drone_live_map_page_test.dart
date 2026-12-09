import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_position_snapshot.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/models/drone_delivery_response.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/pages/drone_live_map_page.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/providers/drone_delivery_providers.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/providers/drone_live_map_providers.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_marker.dart';

/// F1-G22 — bản đồ trực tiếp luôn có icon drone: chưa có bản tin thì đặt theo toạ độ API, drone đã về
/// trạm thì đậu ở trạm (không báo "mất tín hiệu").
void main() {
  Map<String, dynamic> order(Map<String, dynamic> extra) => {
    'orderId': 21,
    'orderCode': 'ORD-21',
    'status': 'AWAITING_DISPATCH',
    'deliveryStage': 'EN_ROUTE',
    'fulfillmentMode': 'DEMO',
    'currentLatitude': 10.8452,
    'currentLongitude': 106.8131,
    'sourceLocker': {
      'lockerId': 1,
      'name': 'Tủ demo',
      'latitude': 10.8411,
      'longitude': 106.8097,
    },
    'destinationLocker': {
      'lockerId': 7,
      'name': 'TU01',
      'latitude': 10.8511,
      'longitude': 106.8197,
    },
    ...extra,
  };

  Future<void> pumpPage(WidgetTester tester, Map<String, dynamic> json) async {
    final DroneDeliveryStatus status = DroneDeliveryResponse.fromJson(json).toEntity();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          droneDeliveryStatusProvider.overrideWith((ref, orderId) => Stream.value(status)),
          dronePositionStreamProvider.overrideWith(
            (ref, orderId) => const Stream<DronePositionSnapshot>.empty(),
          ),
        ],
        child: const MaterialApp(home: DroneLiveMapPage(orderId: '21')),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  testWidgets('chưa có bản tin trực tiếp: drone hiện ngay theo toạ độ API, không che bằng màn kết nối', (
    tester,
  ) async {
    await pumpPage(tester, order({}));

    expect(find.byType(DroneMarker), findsOneWidget);
    expect(find.text('Đang kết nối tới drone...'), findsNothing);
  });

  testWidgets('drone đã về trạm: drone đậu ở trạm, thẻ đáy ghi đã về', (tester) async {
    await pumpPage(
      tester,
      order({
        'status': 'STORING',
        'deliveryStage': 'READY_FOR_PICKUP',
        'returnFlight': {
          'status': 'RETURNED',
          'confirmable': false,
          'stationName': 'Tủ demo',
          'stationLatitude': 10.8411,
          'stationLongitude': 106.8097,
        },
      }),
    );

    final marker = tester.widget<DroneMarker>(find.byType(DroneMarker));
    expect(marker.parked, isTrue);
    expect(find.byKey(const ValueKey('drone-map-returned')), findsOneWidget);
    expect(find.text('Drone đã về trạm'), findsOneWidget);
    expect(find.textContaining('Mất tín hiệu'), findsNothing);
  });
}
