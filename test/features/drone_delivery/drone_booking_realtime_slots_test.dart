import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_booking.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/services/locker_availability_socket_service.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/pages/drone_booking_page.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_order_payment.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_payment_sheet.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

import '../../helpers/test_helpers.dart';

const _lockers = [
  {
    'id': 5,
    'name': 'Locker B',
    'landingPad': true,
    'status': 'ACTIVE',
    'latitude': 10.8,
    'longitude': 106.7,
  },
  {
    'id': 6,
    'name': 'Locker C',
    'landingPad': true,
    'status': 'ACTIVE',
    'latitude': 10.8,
    'longitude': 106.7,
  },
];

Map<String, dynamic> _box(int id, int number) => {
  'id': id,
  'boxNumber': number,
  'cellType': 'DRONE',
  'status': 'AVAILABLE',
};

void main() {
  late Map<int, List<Map<String, dynamic>>> free;
  late StreamController<int> changes;
  late List<String> messages;
  late List<int> loads;

  setUp(() {
    free = {
      5: [_box(9001, 1), _box(9002, 2)],
      6: [],
    };
    changes = StreamController<int>.broadcast();
    messages = [];
    loads = [];
  });

  tearDown(() => changes.close());

  Future<void> pump(
    WidgetTester tester, {
    Duration refresh = const Duration(minutes: 5),
    bool realtime = true,
    DroneOrderCreator? createOrder,
    DroneOrderPayer? payOrder,
  }) async {
    tester.view.physicalSize = const Size(1200, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: DroneBookingPage(
          initialDestinationLockerId: 5,
          preferredBoxId: 9001,
          initialSender: const DroneContact(
            name: 'Nguyễn Văn Gửi',
            phone: '0901000111',
            email: 'gui@gmail.com',
          ),
          destinationLockers: _lockers,
          loadDroneSlots: (lockerId) async {
            loads.add(lockerId);
            return List.of(free[lockerId] ?? const []);
          },
          pickLocation: (context, current) async => const PickupLocation(
            latitude: 10.7,
            longitude: 106.7,
            address: '12 Nguyễn Huệ, Quận 1',
          ),
          loadQuote:
              ({
                required destinationLockerId,
                required pickupLatitude,
                required pickupLongitude,
                required parcelWeightGrams,
              }) async => const DroneQuote(
                sourceLockerId: 3,
                sourceLockerName: 'Locker A',
                sourceLockerAddress: '1 Lê Lợi',
                pickupDistanceMeters: 110,
                routeDistanceMeters: 2400,
                fee: 24000,
                weatherSafe: true,
                weatherStatus: 'SAFE',
                weatherMessage: 'Dự báo tuyến bay an toàn trong 30 phút tới.',
                weatherProvider: 'MET_NORWAY',
                weatherTemperatureC: 27.6,
                weatherCondition: 'Có mây',
              ),
          createOrder: createOrder,
          payOrder: payOrder,
          showMessage: messages.add,
          availabilityChanges: realtime ? changes.stream : null,
          slotRefreshInterval: refresh,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Dòng ô trống dùng OptionalText (tô "(tuỳ chọn)") từ 3906aef; đọc chữ từ cả hai kiểu.
  String availability(WidgetTester tester) {
    final widget = tester.widget(
      find.byKey(const ValueKey('drone-destination-availability')),
    );
    return widget is OptionalText ? widget.text : (widget as Text).data!;
  }

  Future<void> openLockers(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('drone-destination-locker')));
    await tester.pumpAndSettle();
  }

  bool optionShows(int lockerId, String text) => find
      .descendant(
        of: find.byKey(ValueKey('drone-locker-option-$lockerId')),
        matching: find.textContaining(text),
      )
      .evaluate()
      .isNotEmpty;

  /// Mục tủ chỉ được dựng khi mở danh sách tủ nhận: mở, đọc, rồi đóng lại.
  Future<bool> lockerOptionShows(
    WidgetTester tester,
    int lockerId,
    String text,
  ) async {
    await openLockers(tester);
    final shown = optionShows(lockerId, text);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('drone-locker-option-$lockerId')), findsNothing);
    return shown;
  }

  testWidgets(
    'ô đang chọn vừa bị người khác giữ: cập nhật ngay, bỏ chọn và báo',
    (tester) async {
      await pump(tester);
      expect(availability(tester), 'Ô nhận drone còn trống: 2');
      expect(find.text('Ô số 1'), findsWidgets);

      // Đơn khác vừa giữ ô số 1 của tủ đang chọn.
      free[5] = [_box(9002, 2)];
      changes.add(5);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(availability(tester), 'Ô nhận drone còn trống: 1');
      expect(messages, [
        'Ô số 1 vừa được người khác giữ. Hãy chọn ô drone khác.',
      ]);
      expect(find.text('Ô số 1'), findsNothing);
      // Chỉ tải lại đúng tủ vừa đổi.
      expect(loads.where((id) => id == 6), hasLength(1));
    },
  );

  Future<void> fillAndSubmit(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('drone-pickup-location')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('drone-receiver-name')),
      'Trần Thị Nhận',
    );
    await tester.enterText(
      find.byKey(const ValueKey('drone-receiver-phone')),
      '0902000222',
    );
    await tester.enterText(
      find.byKey(const ValueKey('drone-receiver-email')),
      'nhan@gmail.com',
    );
    await tester.tap(find.byKey(const ValueKey('drone-category-DOCUMENT')));
    await tester.tap(find.byKey(const ValueKey('drone-prohibited-declaration')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drone-submit')));
  }

  testWidgets(
    'chính khách vừa đặt ô số 1: báo realtime lúc đang thanh toán không bị coi là người khác giữ',
    (tester) async {
      useBusinessConfig();
      final payment = Completer<OrderPaymentOutcome>();
      var created = 0;
      await pump(
        tester,
        createOrder: (request, key) async {
          created++;
          expect(request.preferredBoxId, 9001);
          // Server giữ ô và báo realtime ngay khi tạo đơn, trước cả lúc trả lời.
          free[5] = [_box(9002, 2)];
          changes.add(5);
          return {'orderId': 77, 'totalPrice': 24000};
        },
        payOrder: (context, {required orderId, required total}) =>
            payment.future,
      );

      await fillAndSubmit(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(created, 1);
      expect(
        messages.where((m) => m.contains('vừa được người khác giữ')),
        isEmpty,
      );

      // Vẫn đang ở bảng thanh toán: chu kỳ / báo khác của tủ cũng không làm bỏ chọn.
      changes.add(5);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      payment.complete(OrderPaymentOutcome.paid);
      await tester.pumpAndSettle();
      expect(
        messages.where((m) => m.contains('vừa được người khác giữ')),
        isEmpty,
      );
      expect(messages.last, 'Đã thanh toán. Đội bay sẽ tiếp nhận đơn của bạn.');
    },
  );

  testWidgets(
    'tạo đơn hỏng thì ô không còn là của mình: người khác giữ vẫn báo như thường',
    (tester) async {
      useBusinessConfig();
      await pump(
        tester,
        createOrder: (request, key) async => throw StateError('mất mạng'),
      );
      await fillAndSubmit(tester);
      await tester.pumpAndSettle();

      free[5] = [_box(9002, 2)];
      changes.add(5);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(
        messages.where((m) => m.contains('Ô số 1 vừa được người khác giữ')),
        hasLength(1),
      );
    },
  );

  testWidgets('tủ hết ô vừa có đơn lấy xong: hiện lại ô trống ngay', (
    tester,
  ) async {
    await pump(tester);
    expect(
      await lockerOptionShows(tester, 6, 'Hết ô drone trống'),
      isTrue,
    );

    free[6] = [_box(9101, 4)];
    // Một đơn đổi nhiều ô gửi nhiều báo liền nhau: chỉ tải lại một lần.
    changes
      ..add(6)
      ..add(6)
      ..add(6);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(
      await lockerOptionShows(tester, 6, '1 ô drone trống'),
      isTrue,
    );
    expect(loads.where((id) => id == 6), hasLength(2));
    expect(messages, isEmpty);
  });

  testWidgets('số ô trống đổi khi bảng chọn tủ đang mở: bảng tự cập nhật', (
    tester,
  ) async {
    await pump(tester);
    await openLockers(tester);
    expect(optionShows(6, 'Hết ô drone trống'), isTrue);

    free[6] = [_box(9101, 4)];
    changes.add(6);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(optionShows(6, '1 ô drone trống'), isTrue);

    await tester.tap(find.byKey(const ValueKey('drone-locker-option-6')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('drone-box-9101')), findsOneWidget);
  });

  testWidgets('socket rớt: vẫn tự tải lại ô trống theo chu kỳ', (tester) async {
    await pump(tester, refresh: const Duration(seconds: 20), realtime: false);

    free[5] = [_box(9002, 2)];
    await tester.pump(const Duration(seconds: 21));
    await tester.pumpAndSettle();

    expect(availability(tester), 'Ô nhận drone còn trống: 1');
    expect(messages.single, contains('Ô số 1 vừa được người khác giữ'));
  });

  test('đọc mã tủ từ khung STOMP', () {
    expect(
      LockerAvailabilitySocketService.parseLockerId(
        '{"lockerId":7,"timestamp":"2026-10-24T15:00:00"}',
      ),
      7,
    );
    expect(LockerAvailabilitySocketService.parseLockerId('{"x":1}'), isNull);
    expect(
      LockerAvailabilitySocketService.parseLockerId('không phải json'),
      isNull,
    );
  });
}
