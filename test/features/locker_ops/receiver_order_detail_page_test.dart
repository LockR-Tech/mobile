import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/receiver_order_detail_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

import '../../helpers/test_helpers.dart';

/// Bản ghi của danh sách "Hàng chờ nhận" — dữ liệu ban đầu của màn chi tiết.
const _listItem = <String, dynamic>{
  'id': 90,
  'orderCode': 'ORD-90',
  'type': 'SEND',
  'status': 'STORING',
  'senderName': 'Nguyễn An',
  'lockerId': 7,
  'lockerCode': 'CAB-TU01',
  'lockerName': 'Tủ thư viện',
  'boxNumber': 2,
  'readyForPickup': true,
  'pickupPin': '246810',
  'qrToken': 'LLQR.abc',
};

Map<String, dynamic> _fullDetail({Map<String, dynamic> overrides = const {}}) =>
    {
      ..._listItem,
      'viewerRole': 'RECEIVER',
      'senderPhone': '0900000010',
      'receiverName': 'Lê Bình',
      'receiverPhone': '0912000111',
      'receiverEmail': 'binh@example.com',
      'lockerAddress': 'Khu A, Thư viện',
      'boxSize': 'MEDIUM',
      'boxType': 'STANDARD',
      'customerNote': 'Nhẹ tay giúp mình',
      'parcel': {
        'description': 'Sách giáo trình',
        'actualWeight': 1.5,
        'weightUnit': 'kg',
      },
      'paymentStatus': 'PAID',
      'pickupDeadline': '2099-01-01T00:00:00',
      'createdAt': '2026-10-12T01:00:00',
      'timeline': [
        {
          'code': 'CREATED',
          'label': 'Đơn được tạo',
          'occurredAt': '2026-10-12T01:00:00',
        },
        {
          'code': 'STORED',
          'label': 'Hàng đã vào ô, chờ lấy',
          'occurredAt': '2026-10-12T01:20:00',
        },
      ],
      'journey': <Map<String, dynamic>>[],
      ...overrides,
    };

class _FakeService extends LockerOpsService {
  _FakeService(this.responses) : super(dio: createMockDio().dio);

  /// Lần gọi thứ i trả phần tử i (Map ⇒ dữ liệu, Object khác ⇒ ném lỗi).
  final List<Object> responses;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> receiverOrderDetail(int orderId) async {
    final next =
        responses[calls < responses.length ? calls : responses.length - 1];
    calls++;
    if (next is Map<String, dynamic>) return next;
    throw next;
  }

  int resetPinCalls = 0;

  /// F2-G19 — người nhận chốt phí quá hạn.
  int assessCalls = 0;
  Map<String, dynamic>? assessed;

  @override
  Future<Map<String, dynamic>> receiverAssessOvertime(int orderId) async {
    assessCalls++;
    return assessed ?? {};
  }

  @override
  Future<Map<String, dynamic>> resetPin(int orderId) async {
    resetPinCalls++;
    return {'id': orderId, 'pinCode': '999000'};
  }
}

DioException _http(int status, {String? code}) {
  final options = RequestOptions(path: '/api/orders/incoming/90');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {
        'status': status,
        if (code != null) 'code': code,
        'message': 'Order not found: 90',
      },
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  LockerOpsService service, {
  Map<String, dynamic> listItem = _listItem,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 3200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
        builder: smartDialogBuilder(),
        navigatorObservers: smartDialogObservers,
      home: ReceiverOrderDetailPage(
        order: ReceiverOrder.tryParse(listItem)!,
        service: service,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '55', roles: ['CUSTOMER']),
    });
    useBusinessConfig();
  });

  testWidgets('hiện đủ các mục có dữ liệu và ẩn mục rỗng', (tester) async {
    final service = _FakeService([_fullDetail()]);
    await _pump(tester, service);

    expect(service.calls, 1);
    expect(find.text('Chi tiết đơn nhận'), findsOneWidget);
    expect(find.text('#ORD-90'), findsOneWidget);
    expect(find.text('Bạn là người nhận của đơn này.'), findsOneWidget);

    // Mã lấy hàng + QR + thao tác của thẻ.
    final creds = tester.widget<AccessCredentials>(
      find.byType(AccessCredentials),
    );
    expect(creds.pin, '246810');
    expect(creds.showQr, isTrue);
    expect(find.text('Mở ô số 2 lấy hàng'), findsOneWidget);

    // Người gửi, người nhận.
    expect(find.text('Nguyễn An'), findsOneWidget);
    expect(find.text('0900000010'), findsOneWidget);
    expect(find.text('binh@example.com'), findsOneWidget);
    expect(find.text('Email người gửi'), findsNothing);

    // Tủ & ô.
    expect(find.text('CAB-TU01'), findsOneWidget);
    expect(find.text('Khu A, Thư viện'), findsOneWidget);
    expect(find.text('Vừa (M)'), findsOneWidget);
    expect(find.text('Ô thường'), findsOneWidget);

    // Kiện hàng.
    expect(find.text('Sách giáo trình'), findsOneWidget);
    expect(find.text('1,5 kg'), findsOneWidget);
    expect(find.text('Nhẹ tay giúp mình'), findsOneWidget);
    expect(find.text('Kích thước'), findsNothing);
    expect(find.text('Giá trị khai báo'), findsNothing);

    // Thời gian + dòng thời gian.
    expect(find.text('Hạn lấy'), findsOneWidget);
    expect(find.text('Còn lại'), findsOneWidget);
    expect(find.text('Người gửi đã thanh toán'), findsOneWidget);
    expect(find.text('Đơn được tạo'), findsOneWidget);
    expect(find.text('Hàng đã vào ô, chờ lấy'), findsOneWidget);

    // Không phải đơn drone, không có sự cố ⇒ không có hai mục này.
    expect(find.text('Hành trình drone'), findsNothing);
    expect(find.text('Sự cố'), findsNothing);
  });

  testWidgets('chưa sẵn sàng ⇒ không có mã, giải thích khi nào có', (
    tester,
  ) async {
    final notReady = <String, dynamic>{
      ..._listItem,
      'status': 'INITIALIZED',
      'readyForPickup': false,
      'pickupPin': null,
      'qrToken': null,
    };
    final service = _FakeService([_fullDetail(overrides: notReady)]);
    await _pump(tester, service, listItem: notReady);

    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.textContaining('Người gửi chưa bỏ hàng vào ô'), findsOneWidget);
    expect(find.textContaining('lấy hàng'), findsWidgets);
    expect(find.text('Mở ô số 2 lấy hàng'), findsNothing);
  });

  testWidgets('đơn đã ủy quyền cho người khác ⇒ người nhận không thấy mã', (
    tester,
  ) async {
    final detail = _fullDetail(
      overrides: {
        'pickupPin': null,
        'qrToken': null,
        'delegated': true,
        'delegatedAt': '2026-10-12T02:00:00',
      },
    );
    await _pump(tester, _FakeService([detail]));

    expect(find.byType(AccessCredentials), findsNothing);
    expect(find.textContaining('mã lấy hàng không còn'), findsOneWidget);
    expect(find.text('Chủ đơn đã ủy quyền người khác lấy hộ'), findsOneWidget);
    expect(find.text('Ủy quyền lúc'), findsOneWidget);
  });

  testWidgets('tải lỗi ⇒ vẫn hiện dữ liệu danh sách, bấm Thử lại tải lại', (
    tester,
  ) async {
    final failure = _http(500, code: 'INTERNAL_ERROR');
    final service = _FakeService([failure, _fullDetail()]);
    await _pump(tester, service);

    // Dữ liệu ban đầu của danh sách vẫn hiện.
    expect(find.text('#ORD-90'), findsOneWidget);
    expect(find.text('Nguyễn An'), findsOneWidget);
    expect(find.text(LockerOpsService.errorMessage(failure)), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Sách giáo trình'), findsNothing);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(service.calls, 2);
    expect(find.text('Thử lại'), findsNothing);
    expect(find.text('Sách giáo trình'), findsOneWidget);
  });

  testWidgets('đơn không còn thuộc mình (404) ⇒ báo rõ bằng tiếng Việt', (
    tester,
  ) async {
    await _pump(tester, _FakeService([_http(404, code: 'NOT_FOUND')]));

    expect(
      find.textContaining('Đơn không còn trong danh sách của bạn'),
      findsOneWidget,
    );
    expect(find.text('Order not found: 90'), findsNothing);
  });

  testWidgets('đơn drone: đúng chặng, hành trình, sự cố', (
    tester,
  ) async {
    const droneItem = {
      'id': 91,
      'orderCode': 'ORD-91',
      'type': 'DRONE_DELIVERY',
      'status': 'STORING',
      'deliveryStage': 'EN_ROUTE',
      'senderName': 'Chị Gửi',
      'lockerId': 7,
      'lockerName': 'Tủ thư viện',
      'readyForPickup': false,
    };
    final service = _FakeService([
      {
        ...droneItem,
        'viewerRole': 'RECEIVER',
        'sourceLockerName': 'Tủ nguồn',
        'sourceLockerCode': 'CAB-NGUON',
        'routeDistanceMeters': 1200,
        'etaMinutes': 6,
        'parcel': {
          'weightGrams': 800,
          'lengthCm': 30,
          'widthCm': 20,
          'heightCm': 10,
          'category': 'DOCUMENT',
          'declaredValue': 250000,
          'fragile': true,
        },
        'deliveryBlockReasonLabel': 'Drone gặp sự cố',
        'deliveryBlockedAt': '2026-10-12T01:35:00',
        'journey': [
          {
            'fromStage': 'AWAITING_DISPATCH',
            'toStage': 'EN_ROUTE',
            'occurredAt': '2026-10-12T01:30:00',
          },
          {
            'fromStage': null,
            'toStage': 'AWAITING_DISPATCH',
            'occurredAt': '2026-10-12T01:00:00',
          },
        ],
      },
    ]);
    await _pump(tester, service, listItem: droneItem);

    expect(find.text('Chi tiết đơn nhận'), findsOneWidget);
    expect(find.text('Tủ nguồn (CAB-NGUON)'), findsOneWidget);
    expect(find.text('1,2 km'), findsOneWidget);
    expect(find.text('800 g'), findsOneWidget);
    expect(find.text('30 × 20 × 10 cm'), findsOneWidget);
    expect(find.text('Tài liệu'), findsOneWidget);
    expect(find.text('250.000đ'), findsOneWidget);
    expect(
      find.text('Giao bằng drone'),
      findsOneWidget,
    ); // loại đơn ở đầu trang
    expect(find.text('Hành trình drone'), findsOneWidget);
    expect(find.text('Khoảng 6 phút'), findsOneWidget);
    expect(find.text('Chờ kỹ thuật viên nhận lấy hàng'), findsOneWidget);
    expect(find.text('Drone gặp sự cố'), findsOneWidget);
    expect(find.byType(AccessCredentials), findsNothing);
    expect(
      find.textContaining('Mã lấy hàng sẽ hiện khi drone'),
      findsOneWidget,
    );
  });

  testWidgets('đơn drone đã lấy xong vẫn có nút xem lại hành trình drone', (
    tester,
  ) async {
    const droneItem = {
      'id': 92,
      'orderCode': 'ORD-92',
      'type': 'DRONE_DELIVERY',
      'status': 'COMPLETED',
      'deliveryStage': 'READY_FOR_PICKUP',
      'senderName': 'Chị Gửi',
      'lockerId': 7,
      'lockerName': 'Tủ thư viện',
      'readyForPickup': false,
    };
    final service = _FakeService([
      {...droneItem, 'viewerRole': 'RECEIVER', 'droneTrackingAvailable': true},
    ]);
    await _pump(tester, service, listItem: droneItem);

    expect(find.text('Xem lại hành trình drone'), findsOneWidget);
    expect(find.text('Theo dõi drone'), findsNothing);
  });

  group('F2-G20 hàng quá hạn đã chuyển về quầy', () {
    Map<String, dynamic> stored({
      String stage = 'IN_STORAGE',
      String payment = 'UNPAID',
      num due = 5000,
    }) =>
        _fullDetail(
          overrides: {
            'status': 'EXPIRED',
            'storageStage': stage,
            'readyForPickup': false,
            'pickupPin': null,
            'qrToken': null,
            'overdue': true,
            'paymentStatus': payment,
            'amountDue': due,
            'storagePlace': {
              'name': 'Quầy Thư viện',
              'address': 'Tầng 1, Thư viện',
              'contactPhone': '0281234567',
            },
          },
        );

    ReceiverOrder storedItem(Map<String, dynamic> detail) =>
        ReceiverOrder.tryParse(detail)!;

    testWidgets('không còn báo "liên hệ người gửi": hiện quầy, phí và nút trả phí', (
      tester,
    ) async {
      final detail = stored();
      await tester.binding.setSurfaceSize(const Size(390, 3200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          builder: smartDialogBuilder(),
          navigatorObservers: smartDialogObservers,
          home: ReceiverOrderDetailPage(
            order: storedItem(detail),
            service: _FakeService([detail]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('liên hệ người gửi'), findsNothing);
      expect(find.text('Nhận đồ tại quầy'), findsOneWidget);
      expect(find.text('Chờ nhận tại quầy'), findsOneWidget);
      expect(find.textContaining('Quầy Thư viện'), findsOneWidget);
      expect(find.textContaining('Trả phí lưu kho'), findsOneWidget);
      expect(find.text('Xem quầy & chỉ đường'), findsOneWidget);
      // 4 số cuối SĐT người nhận trên đơn (0912000111).
      expect(find.textContaining('trên đơn (0111)'), findsOneWidget);
      // Hàng không còn trong ô: không có nút mở ô hay chỉ đường tới tủ.
      expect(find.textContaining('lấy hàng'), findsNothing);
    });

    testWidgets('bấm trả phí lưu kho ⇒ hỏi lại số tiền trước khi trả', (
      tester,
    ) async {
      final detail = stored(stage: 'IN_TRANSIT');
      await _pump(tester, _FakeService([detail]), listItem: detail);

      expect(find.text('Đang mang về quầy'), findsOneWidget);
      await tester.ensureVisible(find.textContaining('Trả phí lưu kho'));
      await tester.tap(find.textContaining('Trả phí lưu kho'));
      await tester.pumpAndSettle();

      expect(find.text('Trả phí lưu kho?'), findsOneWidget);
      await tester.tap(find.text('Hủy').last);
      await tester.pumpAndSettle();
      expect(find.text('Trả phí lưu kho?'), findsNothing);
    });

    testWidgets('phí đã trả (người gửi trả thay) ⇒ không còn nút trả phí', (
      tester,
    ) async {
      final detail = stored(payment: 'PAID', due: 0);
      await _pump(tester, _FakeService([detail]), listItem: detail);

      expect(find.textContaining('Trả phí lưu kho'), findsNothing);
      expect(find.textContaining('đã thanh toán đủ'), findsOneWidget);
      expect(find.text('Xem quầy & chỉ đường'), findsOneWidget);
    });
  });

  group('F2-G19 phí quá hạn', () {
    const overdue = {
      'overdue': true,
      'overtimeFee': 2500,
      'amountDue': 0,
      'accessBlockReason': 'OVERTIME_FEE_UNPAID',
    };

    testWidgets('mã bị chặn vì phí quá hạn ⇒ nút trả phí thay nút mở ô', (
      tester,
    ) async {
      await _pump(tester, _FakeService([_fullDetail(overrides: overdue)]));

      expect(find.textContaining('Trả phí quá hạn ('), findsOneWidget);
      expect(find.text('Mở ô số 2 lấy hàng'), findsNothing);
      expect(find.textContaining('trả phí quá hạn'), findsOneWidget);
      // Đổi mã PIN vẫn còn.
      expect(find.text('Đổi mã PIN'), findsOneWidget);
    });

    testWidgets('bấm trả phí ⇒ chốt phí rồi hỏi lại số tiền trước khi trả', (
      tester,
    ) async {
      final service = _FakeService([_fullDetail(overrides: overdue)])
        ..assessed = _fullDetail(
          overrides: {...overdue, 'amountDue': 2500},
        );
      await _pump(tester, service);

      await tester.ensureVisible(find.textContaining('Trả phí quá hạn ('));
      await tester.tap(find.textContaining('Trả phí quá hạn ('));
      await tester.pumpAndSettle();

      expect(service.assessCalls, 1);
      expect(find.text('Trả phí quá hạn'), findsOneWidget);
      expect(find.textContaining('15 phút'), findsOneWidget);

      await tester.tap(find.text('Hủy').last);
      await tester.pumpAndSettle();
      expect(find.text('Trả phí quá hạn'), findsNothing);
    });

    testWidgets('quá hạn nhưng phí đã trả ⇒ vẫn là nút mở ô', (tester) async {
      await _pump(
        tester,
        _FakeService([
          _fullDetail(
            overrides: {'overdue': true, 'overtimeFee': 2500, 'amountDue': 0},
          ),
        ]),
      );

      expect(find.textContaining('Trả phí quá hạn ('), findsNothing);
      expect(find.text('Mở ô số 2 lấy hàng'), findsOneWidget);
    });
  });

  testWidgets('đơn nhận không hiện nút gửi lại thông tin qua email', (tester) async {
    final service = _FakeService([_fullDetail()]);
    await _pump(tester, service);

    expect(find.byKey(const ValueKey('receiver-resend-email')), findsNothing);
    expect(find.text('Gửi lại thông tin qua email'), findsNothing);
  });

  testWidgets(
    'đơn nhận đã gia hạn hiển thị Thời gian ban đầu, Thời gian gia hạn thêm và Tổng thời gian giữ hàng',
    (tester) async {
      final detail = _fullDetail(
        overrides: {
          'rentalDurationHours': 50,
          'extendedHours': 2,
          'initialDurationHours': 48,
        },
      );
      await _pump(tester, _FakeService([detail]));

      expect(find.text('Thời gian ban đầu'), findsOneWidget);
      expect(find.text('48 giờ'), findsOneWidget);
      expect(find.text('Thời gian gia hạn thêm'), findsOneWidget);
      expect(find.text('+2 giờ'), findsOneWidget);
      expect(find.text('Tổng thời gian giữ hàng'), findsOneWidget);
      expect(find.text('50 giờ'), findsOneWidget);
    },
  );

  testWidgets('người nhận đơn SEND thấy nút Đổi mã PIN và cập nhật được PIN mới', (
    tester,
  ) async {
    final service = _FakeService([
      _fullDetail(),
      _fullDetail(overrides: {'pickupPin': '999000', 'qrToken': 'LLQR.new'}),
    ]);
    await _pump(tester, service);

    await tester.ensureVisible(find.text('Đổi mã PIN'));
    expect(find.text('Đổi mã PIN'), findsOneWidget);

    await tester.tap(find.text('Đổi mã PIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đổi mã'));
    await tester.pumpAndSettle();

    expect(service.resetPinCalls, 1);
    expect(
      tester.widget<AccessCredentials>(find.byType(AccessCredentials)).pin,
      '999000',
    );
    await drainToasts(tester);
  });

  testWidgets('người nhận đơn DRONE_DELIVERY khi hàng đã vào ô thấy nút Đổi mã PIN và cập nhật được PIN mới', (
    tester,
  ) async {
    final droneReady = _fullDetail(
      overrides: {
        'id': 91,
        'orderCode': 'ORD-91',
        'type': 'DRONE_DELIVERY',
        'status': 'STORING',
        'deliveryStage': 'READY_FOR_PICKUP',
        'readyForPickup': true,
        'pickupPin': '246810',
        'qrToken': 'LLQR.drone',
      },
    );
    final service = _FakeService([
      droneReady,
      {...droneReady, 'pickupPin': '999000', 'qrToken': 'LLQR.drone.new'},
    ]);
    await _pump(
      tester,
      service,
      listItem: {
        ..._listItem,
        'id': 91,
        'orderCode': 'ORD-91',
        'type': 'DRONE_DELIVERY',
        'deliveryStage': 'READY_FOR_PICKUP',
      },
    );

    await tester.ensureVisible(find.text('Đổi mã PIN'));
    expect(find.text('Đổi mã PIN'), findsOneWidget);

    await tester.tap(find.text('Đổi mã PIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đổi mã'));
    await tester.pumpAndSettle();

    expect(service.resetPinCalls, 1);
    expect(
      tester.widget<AccessCredentials>(find.byType(AccessCredentials)).pin,
      '999000',
    );
    await drainToasts(tester);
  });
}
