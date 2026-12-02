import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/home/presentation/utils/home_active_order.dart';

void main() {
  test('pickHomeActiveOrder returns incoming order when user has no outgoing orders', () {
    final entry = pickHomeActiveOrder(
      myOrders: const [],
      incomingOrders: [
        {
          'id': 240,
          'orderCode': 'ORD-20261202-WMWC',
          'type': 'DRONE_DELIVERY',
          'status': 'AWAITING_DISPATCH',
          'deliveryStage': 'AWAITING_DISPATCH',
          'senderName': 'Minh Anh Trần',
          'lockerName': 'Tủ thật TU01 (7 ô)',
          'boxNumber': 3,
          'readyForPickup': false,
          'createdAt': '2026-12-02T07:10:00Z',
        },
      ],
    );

    expect(entry, isNotNull);
    expect(entry!.isIncoming, isTrue);
    expect(entry.orderId, 240);
    expect(entry.receiverOrder?.senderName, 'Minh Anh Trần');
  });

  test('pickHomeActiveOrder selects the newest active order across myOrders and incomingOrders', () {
    final entry = pickHomeActiveOrder(
      myOrders: [
        {
          'id': 10,
          'status': 'STORING',
          'type': 'RENTAL',
          'createdAt': '2026-12-01T08:00:00Z',
        },
      ],
      incomingOrders: [
        {
          'id': 20,
          'status': 'STORING',
          'type': 'SEND',
          'readyForPickup': true,
          'createdAt': '2026-12-02T08:00:00Z',
        },
      ],
    );

    expect(entry, isNotNull);
    expect(entry!.isIncoming, isTrue);
    expect(entry.orderId, 20);
  });

  test('pickHomeActiveOrder ignores finished, expired, and delegated incoming orders', () {
    final entry = pickHomeActiveOrder(
      myOrders: const [],
      incomingOrders: [
        {'id': 1, 'status': 'COMPLETED', 'type': 'SEND'},
        {'id': 2, 'status': 'CANCELED', 'type': 'DRONE_DELIVERY'},
        {'id': 3, 'status': 'EXPIRED', 'type': 'SEND'},
        {'id': 4, 'status': 'STORING', 'type': 'SEND', 'delegated': true},
      ],
    );

    expect(entry, isNull);
  });

  test('computeHomeActiveStepCount advances incoming ready SEND order to pickup step', () {
    expect(
      computeHomeActiveStepCount(
        {'type': 'SEND', 'status': 'STORING', 'readyForPickup': true},
        isIncoming: true,
      ),
      4,
    );
    expect(
      computeHomeActiveStepCount(
        {'type': 'SEND', 'status': 'STORING', 'readyForPickup': false},
        isIncoming: false,
      ),
      2,
    );
  });
}
