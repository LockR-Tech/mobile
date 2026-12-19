import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/models/drone_delivery_response.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_delivery_detail.dart';

import '../../helpers/test_helpers.dart';

/// Read model đúng dạng order-service trả cho một đơn lấy hàng tận nhà.
Map<String, dynamic> _raw(Map<String, dynamic> extra) => {
  'orderId': 21,
  'orderCode': 'ORD-21',
  'userId': 44,
  'receiverUserId': 55,
  'status': 'AWAITING_DISPATCH',
  'deliveryStage': 'PICKUP_ASSIGNED',
  'paymentStatus': 'PAID',
  'totalPrice': 24000,
  'parcelWeightGrams': 1200,
  'parcelReturnPending': false,
  'sender': {
    'name': 'Nguyễn Văn Gửi',
    'phone': '0901000111',
    'email': 'gui@gmail.com',
  },
  'receiverName': 'Trần Thị Nhận',
  'receiverPhone': '0902000222',
  'receiverEmail': 'nhan@gmail.com',
  'pickup': {
    'status': 'ACCEPTED',
    'address': '12 Nguyễn Huệ, Quận 1',
    'latitude': 10.7,
    'longitude': 106.7,
    'note': 'Gọi trước khi tới',
    'distanceToSourceLockerMeters': 110,
    'technicianId': 99,
    'technicianName': 'Kỹ Thuật Viên A',
    'technicianPhone': '0909999999',
    'technicianDistanceMeters': 850,
    'pickupCode': '482913',
  },
  ...extra,
};

DroneDeliveryStatus _status([Map<String, dynamic> extra = const {}]) =>
    DroneDeliveryResponse.fromJson(_raw(extra)).toEntity();

void main() {
  setUp(() => useBusinessConfig());

  Future<void> pump(
    WidgetTester tester,
    DroneDeliveryStatus status, {
    bool isSender = true,
    bool forOperator = false,
    bool viewerPicksUp = true,
    void Function(int ticketId)? onOpenTicket,
  }) async {
    tester.view.physicalSize = const Size(1000, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DroneDeliveryDetail(
              status: status,
              isSender: isSender,
              forOperator: forOperator,
              viewerPicksUp: viewerPicksUp,
              onOpenTicket: onOpenTicket,
              onPay: () {},
              onCancel: () {},
              onConfirmDrop: () {},
              onDeclineSurcharge: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  test('đọc đủ lấy hàng tận nhà, liên hệ hai đầu, sự cố và người đặt đơn', () {
    final status = _status({
      'block': {
        'reason': 'DRONE_FAULT',
        'reasonLabel': 'Drone gặp sự cố',
        'ticketId': 77,
        'note': 'Drone DRONE-A1 đang lỗi',
        'at': '2026-10-12T03:00:00',
        'autoCloseAt': '2026-10-12T03:30:00',
      },
    });

    expect(status.stage, DroneDeliveryStage.pickupAssigned);
    expect(status.pickup!.isAccepted, isTrue);
    expect(status.pickup!.pickupCode, '482913');
    expect(status.pickup!.technicianName, 'Kỹ Thuật Viên A');
    expect(status.senderEmail, 'gui@gmail.com');
    expect(status.receiverEmail, 'nhan@gmail.com');
    expect(status.block!.reason, 'DRONE_FAULT');
    expect(status.block!.ticketId, 77);
    expect(status.block!.autoCloseAt, isNotNull);
    // Người gửi (44) được thao tác; người nhận (55) chỉ theo dõi.
    expect(status.isSender(44), isTrue);
    expect(status.isSender(55), isFalse);
    // Lấy hàng tận nhà: huỷ được tới khi kỹ thuật viên cầm kiện; không còn bước tự bỏ kiện.
    expect(status.canCustomerCancel, isTrue);
    expect(status.needsParcelDrop, isFalse);
    expect(_status({'deliveryStage': 'PICKED_UP'}).canCustomerCancel, isFalse);
  });

  testWidgets(
    'người gửi thấy mã lấy hàng, kỹ thuật viên đang tới và được huỷ đơn',
    (tester) async {
      await pump(tester, _status());

      expect(find.text('Kỹ Thuật Viên A đang tới lấy hàng'), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-pickup-code')), findsOneWidget);
      expect(find.text('482913'), findsOneWidget);
      expect(find.text('0909999999'), findsOneWidget);
      expect(find.text('12 Nguyễn Huệ, Quận 1'), findsOneWidget);
      expect(find.text('Huỷ đơn'), findsWidgets);
      // Timeline có hai chặng lấy hàng tận nhà.
      expect(find.text('Kỹ thuật viên đang tới lấy hàng'), findsWidgets);
      expect(find.text('Đã lấy hàng, đang mang tới drone'), findsOneWidget);
      expect(find.text('gui@gmail.com'), findsOneWidget);
      expect(find.text('nhan@gmail.com'), findsOneWidget);
      // Mã lấy hàng tận nhà là để đọc cho kỹ thuật viên, không chia sẻ cho người nhận.
      expect(find.text('Chia sẻ mã cho người nhận'), findsNothing);
    },
  );

  testWidgets('chi tiết đơn hiển thị rõ tên tủ nhận và số ô đã chọn', (
    tester,
  ) async {
    await pump(
      tester,
      _status({
        'destinationLockerId': 8,
        'destinationLocker': {
          'lockerId': 8,
          'name': 'Locker Vinhomes',
          'code': 'CAB-VGP-01',
          'address': 'Sảnh S5.02',
        },
        'reservedBoxNumber': 2,
        'reservedBoxId': 99,
      }),
    );

    expect(find.text('Locker Vinhomes (CAB-VGP-01)'), findsWidgets);
    expect(find.text('Ô số 2'), findsWidgets);
    expect(
      find.text('Tủ nhận bạn đã chọn (người nhận lấy hàng)'),
      findsOneWidget,
    );
  });

  testWidgets(
    'người nhận chỉ theo dõi: không thấy mã lấy hàng, không huỷ, không thanh toán',
    (tester) async {
      // Server không trả mã lấy hàng cho người nhận; kể cả có thì app cũng không hiện.
      await pump(
        tester,
        _status({
          'paymentStatus': 'UNPAID',
          'deliveryStage': 'AWAITING_DISPATCH',
        }),
        isSender: false,
      );

      expect(find.byKey(const ValueKey('drone-pickup-code')), findsNothing);
      expect(find.text('Thanh toán ngay'), findsNothing);
      expect(find.text('Huỷ đơn'), findsNothing);
      expect(
        find.textContaining('sau khi người gửi thanh toán'),
        findsOneWidget,
      );
    },
  );

  testWidgets('kỹ thuật viên không được thấy mã lấy hàng của người gửi', (
    tester,
  ) async {
    await pump(tester, _status(), forOperator: true);

    expect(find.byKey(const ValueKey('drone-pickup-code')), findsNothing);
    expect(find.text('Bạn đang tới lấy hàng'), findsOneWidget);
    expect(find.text('Gọi trước khi tới'), findsOneWidget);
  });

  testWidgets('đơn đang gặp sự cố: lý do, phiếu sự cố và hạn tự hoàn tiền', (
    tester,
  ) async {
    await pump(
      tester,
      _status({
        'deliveryStage': 'ACCEPTED',
        'block': {
          'reason': 'DRONE_FAULT',
          'reasonLabel': 'Drone gặp sự cố',
          'ticketId': 77,
          'autoCloseAt': '2026-10-12T03:30:00',
        },
      }),
    );

    final banner = find.byKey(const ValueKey('drone-block-banner'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining('Drone gặp sự cố'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining('Phiếu sự cố: #77'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining('bạn được hoàn tiền'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'giao không hoàn tất: lý do, phiếu, hoàn tiền và kiện được mang trả',
    (tester) async {
      await pump(
        tester,
        _status({
          'status': 'CANCELED',
          'deliveryStage': 'FAILED',
          'paymentStatus': 'REFUND_PENDING',
          'parcelReturnPending': true,
          'parcelHeldAt': 'FLIGHT_TEAM',
          'pickup': {'status': 'PICKED_UP', 'address': '12 Nguyễn Huệ, Quận 1'},
          'failure': {
            'reason': 'DRONE_FAULT',
            'reasonLabel': 'Drone gặp sự cố',
            'ticketId': 77,
            'at': '2026-10-12T03:31:00',
          },
        }),
      );

      expect(find.text('Giao không hoàn tất'), findsWidgets);
      expect(find.textContaining('Lý do: Drone gặp sự cố'), findsOneWidget);
      expect(find.textContaining('Phiếu sự cố: #77'), findsOneWidget);
      expect(
        find.textContaining('Yêu cầu hoàn tiền đã được ghi nhận'),
        findsOneWidget,
      );
      expect(
        find.textContaining('mang trả lại tại 12 Nguyễn Huệ, Quận 1'),
        findsOneWidget,
      );
      // Đơn đã đóng: không còn thẻ lấy hàng, mã lấy hàng hay nút huỷ.
      expect(find.byKey(const ValueKey('drone-pickup-headline')), findsNothing);
      expect(find.text('Huỷ đơn'), findsNothing);
    },
  );

  testWidgets(
    'đơn cũ khách tự mang kiện ra tủ không có chặng lấy hàng tận nhà',
    (tester) async {
      final legacy = DroneDeliveryResponse.fromJson({
        'orderId': 9,
        'status': 'AWAITING_DISPATCH',
        'deliveryStage': 'ACCEPTED',
        'paymentStatus': 'PAID',
        'parcelReturnPending': false,
      }).toEntity();
      await pump(tester, legacy);

      expect(legacy.pickup, isNull);
      expect(find.text('Lấy hàng tận nhà'), findsNothing);
      expect(find.text('Đã lấy hàng, đang mang tới drone'), findsNothing);
      expect(find.text('Đang nạp hàng lên drone'), findsWidgets);
    },
  );

  // Test tay 2026-10-29: thẻ đầu trang ghi sai ở 3 trường hợp.
  testWidgets('đơn đóng sau khi drone đã bay không ghi "dừng trước khi cất cánh"', (
    tester,
  ) async {
    await pump(
      tester,
      _status({
        'status': 'CANCELED',
        'deliveryStage': 'CANCELED',
        'launchingAt': '2026-10-29T03:40:00',
      }),
    );

    expect(find.text('Đơn drone đã đóng'), findsOneWidget);
    expect(find.text('Đơn đã dừng trước khi drone cất cánh'), findsNothing);
  });

  testWidgets('đơn chưa thanh toán không ghi "đang tìm kỹ thuật viên"', (
    tester,
  ) async {
    await pump(
      tester,
      _status({
        'deliveryStage': 'AWAITING_DISPATCH',
        'paymentStatus': 'UNPAID',
        'pickup': null,
      }),
    );

    expect(find.text('Chờ thanh toán'), findsOneWidget);
    expect(
      find.textContaining('Hệ thống đang tìm kỹ thuật viên'),
      findsNothing,
    );
  });

  testWidgets('đã nạp xong (READY_TO_LAUNCH) thì đầu trang là "Sẵn sàng phóng"', (
    tester,
  ) async {
    await pump(
      tester,
      _status({'deliveryStage': 'ACCEPTED', 'missionStatus': 'READY_TO_LAUNCH'}),
    );

    expect(find.text('Sẵn sàng phóng'), findsWidgets);
  });

  group('F1-G22 — người gửi cho người khác không bị nhắc ra tủ lấy hàng', () {
    DroneDeliveryStatus ready() {
      final deadline = DateTime.now().add(const Duration(hours: 20)).toUtc();
      return _status({
        'status': 'STORING',
        'deliveryStage': 'READY_FOR_PICKUP',
        'pickupDeadline': deadline.toIso8601String(),
      });
    }

    testWidgets('hàng đã vào tủ: người gửi thấy câu trung tính, không có lời mời dùng mã', (tester) async {
      await pump(tester, ready(), viewerPicksUp: false);

      expect(find.text('Kiện đã vào tủ nhận'), findsWidgets);
      expect(find.textContaining('Mã lấy hàng đã gửi cho người nhận'), findsWidgets);
      expect(find.text('Sẵn sàng nhận hàng'), findsNothing);
      expect(find.textContaining('dùng mã PIN/QR'), findsNothing);
    });

    testWidgets('hàng đã vào tủ: người nhận vẫn thấy lời mời lấy hàng như cũ', (tester) async {
      await pump(tester, ready());

      expect(find.text('Sẵn sàng nhận hàng'), findsWidgets);
      expect(find.textContaining('dùng mã PIN/QR'), findsWidgets);
      expect(find.text('Kiện đã vào tủ nhận'), findsNothing);
    });

    testWidgets('drone sắp tới: người gửi không thấy "tủ nhận của bạn"', (tester) async {
      final approaching = _status({'deliveryStage': 'APPROACHING'});
      await pump(tester, approaching, viewerPicksUp: false);

      expect(find.text('Drone đang tiếp cận tủ nhận'), findsWidgets);
      expect(find.textContaining('tủ nhận của bạn'), findsNothing);
    });
  });

  testWidgets('khách không có nút chỉ đường tới tủ bay; KTV thì có', (
    tester,
  ) async {
    await pump(tester, _status());
    expect(find.text('Chỉ đường tới drone tại tủ bay'), findsNothing);
    expect(find.text('Chỉ đường tới tủ nhận'), findsOneWidget);

    await pump(tester, _status(), forOperator: true);
    expect(find.text('Chỉ đường tới drone tại tủ bay'), findsOneWidget);
    expect(find.text('Tủ nhận khách đã chọn (người nhận lấy hàng)'), findsOneWidget);
  });

  testWidgets('mỗi mốc hành trình có toạ độ kiện lúc đó — khách và KTV thấy như nhau', (tester) async {
    final status = _status({
      'deliveryStage': 'PICKED_UP',
      'journeyEvents': [
        {
          'id': 1,
          'toStage': 'AWAITING_DISPATCH',
          'occurredAt': '2026-10-31T02:00:00',
          'latitude': 10.7,
          'longitude': 106.7,
          'locationSource': 'PICKUP_ADDRESS',
        },
        {
          'id': 2,
          'fromStage': 'PICKUP_ASSIGNED',
          'toStage': 'PICKED_UP',
          'occurredAt': '2026-10-31T02:20:00',
          'latitude': 10.700123,
          'longitude': 106.700456,
          'locationSource': 'TECHNICIAN',
        },
        // Mốc cũ: không có toạ độ thì không hiện dòng vị trí.
        {'id': 3, 'fromStage': 'AWAITING_DISPATCH', 'toStage': 'PICKUP_ASSIGNED', 'occurredAt': '2026-10-31T02:05:00'},
      ],
    });
    expect(status.journeyEvents.first.locationSource, 'TECHNICIAN');
    expect(status.journeyEvents.first.hasLocation, isTrue);

    for (final operator in [false, true]) {
      await pump(tester, status, forOperator: operator);
      // Nhật ký (2 mốc có toạ độ) + timeline chặng (Chờ KTV nhận, Đã lấy hàng).
      expect(find.byKey(const ValueKey('journey-location')), findsNWidgets(4));
      expect(find.textContaining('10.700123, 106.700456'), findsNWidgets(2));
      expect(find.textContaining('Vị trí kỹ thuật viên lúc đó'), findsNWidgets(2));
      expect(find.textContaining('Điểm lấy hàng người gửi ghim'), findsNWidgets(2));
    }
  });

  testWidgets('KTV bấm được vào phiếu RPT trên banner chặn đơn', (tester) async {
    int? openedTicketId;
    await pump(
      tester,
      _status({
        'deliveryStage': 'ACCEPTED',
        'block': {
          'reason': 'DRONE_FAULT',
          'reasonLabel': 'Drone gặp sự cố',
          'ticketId': 77,
        },
      }),
      forOperator: true,
      onOpenTicket: (id) => openedTicketId = id,
    );

    final btn = find.byKey(const ValueKey('drone-detail-ticket-77'));
    expect(btn, findsOneWidget);
    await tester.tap(btn);
    expect(openedTicketId, 77);
  });
}
