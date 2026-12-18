import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/my_locker_orders_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/my_reports_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/receiver_order_detail_page.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_incident_customer_view.dart';

import '../../helpers/test_helpers.dart';

/// Phiếu sự cố drone mẫu: đơn 21 (ORD-21) rơi kiện; [extra] đè các trạng thái.
Map<String, dynamic> _incident([Map<String, dynamic> extra = const {}]) => {
      'id': 7,
      'incidentCode': 'INC-7',
      'incidentKind': 'PARCEL_DROP',
      'orderId': 21,
      'orderCode': 'ORD-21',
      'customerUserId': 1,
      'status': 'OPEN',
      'recoveryStatus': 'AWAITING_ASSIGNMENT',
      'parcelStatus': 'REPORTED_DROPPED',
      'createdAt': '2026-12-17T08:00:00',
      'proposals': const [],
      'timeline': const [],
      'evidence': const [],
      ...extra,
    };

/// Kiện tìm thấy, đã xác minh, đơn giao lại 33 (ORD-33) đang giao.
Map<String, dynamic> _redelivering([Map<String, dynamic> extra = const {}]) => _incident({
      'status': 'RESOLUTION_IN_PROGRESS',
      'recoveryStatus': 'VERIFIED',
      'recoveryOutcome': 'FOUND',
      'parcelStatus': 'FOUND',
      'redeliveryStatus': 'PREPARING',
      'redeliveryOrderId': 33,
      'redeliveryOrderCode': 'ORD-33',
      'redeliveryOrderStatus': 'ACCEPTED',
      ...extra,
    });

class _FakeService extends LockerOpsService {
  _FakeService({
    List<Map<String, dynamic>> orders = const [],
    List<Map<String, dynamic>> reports = const [],
    List<Map<String, dynamic>> incidents = const [],
    List<Map<String, dynamic>> timeline = const [],
  })  : _orders = orders,
        _reports = reports,
        _incidents = incidents,
        _timeline = timeline,
        super(dio: createMockDio().dio);

  final List<Map<String, dynamic>> _orders;
  final List<Map<String, dynamic>> _reports;
  final List<Map<String, dynamic>> _incidents;
  final List<Map<String, dynamic>> _timeline;

  /// "Hàng chờ nhận" (người nhận).
  List<Map<String, dynamic>> incoming = const [];

  @override
  Future<List<Map<String, dynamic>>> incomingOrders({bool activeOnly = false, int? limit}) async =>
      incoming;

  @override
  Future<Map<String, dynamic>> receiverOrderDetail(int orderId) async =>
      {...incoming.firstWhere((o) => o['id'] == orderId), 'viewerRole': 'RECEIVER'};

  @override
  Future<List<Map<String, dynamic>>> myOrders() async => _orders;

  @override
  Future<List<Map<String, dynamic>>> myReports() async => _reports;

  @override
  Future<List<Map<String, dynamic>>> myReportsForOrder(int orderId) async => const [];

  @override
  Future<List<Map<String, dynamic>>> myDroneIncidents() async => _incidents;

  @override
  Future<List<Map<String, dynamic>>> orderTimeline(int orderId) async => _timeline;

  @override
  Future<Map<String, dynamic>> locker(int lockerId) async => {'id': lockerId, 'name': 'Tủ demo'};

  @override
  Future<Map<String, dynamic>> layout(int lockerId) async => {'cells': const []};
}

Map<String, dynamic> _droneOrder(int id, String code, {String status = 'CANCELED'}) => {
      'id': id,
      'type': 'DRONE_DELIVERY',
      'status': status,
      'deliveryStage': status == 'CANCELED' ? 'DROP_REPORTED' : 'ACCEPTED',
      'paymentStatus': 'PAID',
      'lockerId': 5,
      'destinationLockerId': 6,
      'orderCode': code,
      'createdAt': '2026-12-17T07:00:00',
    };

void main() {
  group('droneIncidentCustomerSummary', () {
    test('vừa báo rơi, chưa có KTV ⇒ chờ tiếp nhận', () {
      final s = droneIncidentCustomerSummary(_incident());
      expect(s.title, 'Kiện của bạn bị rơi khi giao bằng drone');
      expect(s.bucket, DroneIncidentBucket.open);
    });

    test('drone dừng bất thường không gọi là rơi kiện', () {
      final s = droneIncidentCustomerSummary(_incident({'incidentKind': 'DRONE_STALLED'}));
      expect(s.title, 'Drone giao đơn của bạn dừng bất thường');
    });

    test('KTV đã nhận việc ⇒ đang tìm kiện kèm tên KTV', () {
      final s = droneIncidentCustomerSummary(
        _incident({'recoveryStatus': 'SEARCHING', 'recoveryTechnicianName': 'Minh'}),
      );
      expect(s.title, 'Kỹ thuật viên đang đi tìm kiện');
      expect(s.subtitle, contains('Minh'));
      expect(s.bucket, DroneIncidentBucket.inProgress);
    });

    test('KTV tìm thấy kiện (đã xác minh) ⇒ đã tìm thấy', () {
      final s = droneIncidentCustomerSummary(
        _incident({
          'recoveryStatus': 'VERIFIED',
          'recoveryOutcome': 'FOUND',
          'parcelStatus': 'FOUND',
          'recoveryStationName': 'Trạm Q7',
        }),
      );
      expect(s.title, 'Đã tìm thấy kiện của bạn');
      expect(s.subtitle, contains('Trạm Q7'));
    });

    test('mất kiện ⇒ chưa tìm thấy, Lock.R gửi phương án bồi thường', () {
      final s = droneIncidentCustomerSummary(
        _incident({
          'recoveryStatus': 'VERIFIED',
          'recoveryOutcome': 'NOT_FOUND',
          'parcelStatus': 'NOT_FOUND',
        }),
      );
      expect(s.title, 'Chưa tìm thấy kiện của bạn');
    });

    test('có đơn giao lại ⇒ "Đơn của bạn đang được giao lại <mã đơn>"', () {
      final s = droneIncidentCustomerSummary(_redelivering());
      expect(s.title, 'Đơn của bạn đang được giao lại ORD-33');
      expect(s.bucket, DroneIncidentBucket.inProgress);
    });

    test('đơn giao lại tới tủ ⇒ mời lấy hàng', () {
      final s = droneIncidentCustomerSummary(_redelivering({'redeliveryOrderStatus': 'STORING'}));
      expect(s.title, 'Đơn giao lại ORD-33 đã tới tủ');
    });

    test('giao lại xong ⇒ đổi nội dung và trạng thái', () {
      final s = droneIncidentCustomerSummary(
        _redelivering({
          'status': 'RESOLVED',
          'redeliveryStatus': 'COMPLETED',
          'redeliveryOrderStatus': 'COMPLETED',
          'parcelStatus': 'REDELIVERED',
        }),
      );
      expect(s.title, 'Đơn của bạn đã được giao lại xong ORD-33');
      expect(s.bucket, DroneIncidentBucket.resolved);
    });

    test('giao lại xong mà bồi thường còn đang chuyển ⇒ chưa nói "đã khép lại"', () {
      final s = droneIncidentCustomerSummary(
        _redelivering({
          'redeliveryStatus': 'COMPLETED',
          'redeliveryOrderStatus': 'COMPLETED',
          'parcelStatus': 'REDELIVERED',
          'compensationStatus': 'PROCESSING',
          'proposals': [
            {
              'version': 1,
              'status': 'ACCEPTED',
              'resolutionType': 'REDELIVERY_PARTIAL_COMPENSATION',
              'compensationAmount': 50000,
            },
          ],
        }),
      );
      expect(s.title, 'Đơn của bạn đã được giao lại xong ORD-33');
      expect(s.subtitle, contains('đang chuyển 50.000'));
      expect(s.subtitle, isNot(contains('khép lại')));
      expect(s.bucket, DroneIncidentBucket.inProgress);
    });

    test('giao lại xong, phiếu khép kèm bồi thường đã trả ⇒ ghi số tiền đã trả', () {
      final s = droneIncidentCustomerSummary(
        _redelivering({
          'status': 'RESOLVED',
          'redeliveryStatus': 'COMPLETED',
          'redeliveryOrderStatus': 'COMPLETED',
          'parcelStatus': 'REDELIVERED',
          'compensationStatus': 'PAID',
          'proposals': [
            {'version': 1, 'status': 'ACCEPTED', 'compensationAmount': 50000},
          ],
        }),
      );
      expect(s.subtitle, contains('kèm bồi thường 50.000'));
    });

    test('đã bồi thường ⇒ ghi số tiền', () {
      final s = droneIncidentCustomerSummary(
        _incident({
          'status': 'RESOLVED',
          'recoveryOutcome': 'NOT_FOUND',
          'parcelStatus': 'NOT_FOUND',
          'compensationStatus': 'PAID',
          'proposals': [
            {'version': 1, 'status': 'ACCEPTED', 'resolutionType': 'COMPENSATION_ONLY', 'compensationAmount': 150000},
          ],
        }),
      );
      expect(s.title, startsWith('Đã bồi thường 150.000'));
    });

    test('phương án chờ người gửi ⇒ "Chờ bạn phản hồi"; người nhận chỉ chờ', () {
      final incident = _incident({
        'recoveryStatus': 'VERIFIED',
        'recoveryOutcome': 'NOT_FOUND',
        'parcelStatus': 'NOT_FOUND',
        'proposals': [
          {'version': 1, 'status': 'AWAITING_CUSTOMER_ACCEPTANCE', 'resolutionType': 'COMPENSATION_ONLY'},
        ],
      });
      expect(droneIncidentCustomerSummary(incident).bucket, DroneIncidentBucket.awaitingYou);
      final receiver = droneIncidentCustomerSummary(incident, isSender: false);
      expect(receiver.bucket, DroneIncidentBucket.inProgress);
      expect(receiver.subtitle, 'Đang chờ người gửi đơn đồng ý phương án.');
    });

    test('xem từ đơn giao lại ⇒ "Đơn giao lại cho sự cố INC-…" thay đơn cũ', () {
      final s = droneIncidentCustomerSummary(_redelivering(), forOrderId: 33);
      expect(s.title, 'Đơn giao lại cho sự cố INC-7');
      expect(s.subtitle, contains('ORD-21'));
    });

    test('droneIncidentsByOrderId ghép cả đơn gốc lẫn đơn giao lại', () {
      final map = droneIncidentsByOrderId([_redelivering()]);
      expect(map.keys, containsAll([21, 33]));
    });
  });

  group('DroneIncidentDetailSheet', () {
    testWidgets('liên kết đơn gốc / đơn giao lại, ẩn "Xem đơn" của đơn đang mở', (tester) async {
      final opened = <int>[];
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DroneIncidentDetailSheet(
              incident: _redelivering(),
              currentOrderId: 21,
              service: _FakeService(incidents: [_redelivering()]),
              onOpenOrder: opened.add,
              onTrackOrder: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INC-7 · Sự cố rơi kiện'), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-incident-original-order')), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-incident-redelivery-order')), findsOneWidget);
      expect(find.text('Đơn này'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('drone-incident-sheet-summary')),
          matching: find.text('Đơn của bạn đang được giao lại ORD-33'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('drone-incident-progress')), findsOneWidget);
      // Không lộ hồ sơ điều chuyển ô của sự cố tủ.
      expect(find.textContaining('điều chuyển ô'), findsNothing);

      // Chỉ đơn giao lại có nút "Xem đơn" (đơn gốc đang mở phía sau).
      expect(find.text('Xem đơn'), findsOneWidget);
      await tester.tap(find.text('Xem đơn'));
      expect(opened, [33]);
    });
  });

  group('Báo cáo sự cố', () {
    Future<void> pumpReports(WidgetTester tester, LockerOpsService service) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home: MyReportsPage(service: service)));
      await tester.pumpAndSettle();
    }

    testWidgets('phiếu INC chung danh sách với phiếu tủ, có bộ lọc Drone', (tester) async {
      final service = _FakeService(
        reports: [
          {
            'id': 29,
            'status': 'OPEN',
            'title': 'tu hu o 6',
            'lockerName': 'Tủ A',
            'createdAt': '2026-12-16T08:00:00',
            'attachments': const [],
          },
        ],
        incidents: [_redelivering()],
      );
      await pumpReports(tester, service);

      expect(find.text('Phiếu sự cố #29'), findsOneWidget);
      expect(find.byKey(const ValueKey('my-reports-drone-incident-7')), findsOneWidget);
      expect(find.text('INC-7'), findsOneWidget);
      expect(find.text('Đơn của bạn đang được giao lại ORD-33'), findsOneWidget);
      expect(find.byKey(const ValueKey('my-reports-drone-redelivery-row')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('my-reports-filter-drone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('my-reports-filter-drone')));
      await tester.pumpAndSettle();
      expect(find.text('Phiếu sự cố #29'), findsNothing);
      expect(find.text('INC-7'), findsOneWidget);

      // Chạm thẻ ⇒ mở hồ sơ phiếu.
      await tester.tap(find.byKey(const ValueKey('my-reports-drone-incident-7')));
      await tester.pumpAndSettle();
      expect(find.text('INC-7 · Sự cố rơi kiện'), findsOneWidget);
    });

    testWidgets('phiếu INC đã xong nằm ở bộ lọc "Đã xong"', (tester) async {
      final service = _FakeService(
        incidents: [
          _redelivering({
            'status': 'RESOLVED',
            'redeliveryStatus': 'COMPLETED',
            'redeliveryOrderStatus': 'COMPLETED',
          }),
        ],
      );
      await pumpReports(tester, service);

      expect(find.text('Đơn của bạn đã được giao lại xong ORD-33'), findsOneWidget);
      await tester.tap(find.text('Chờ tiếp nhận').first);
      await tester.pumpAndSettle();
      expect(find.text('INC-7'), findsNothing);
    });
  });

  group('Đơn hàng của tôi', () {
    Future<void> pumpOrders(WidgetTester tester, LockerOpsService service, {int? initialOrderId}) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: smartDialogBuilder(),
          navigatorObservers: smartDialogObservers,
          home: MyLockerOrdersPage(service: service, initialOrderId: initialOrderId),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('đơn gốc và đơn giao lại cùng hiện dải phiếu INC', (tester) async {
      final service = _FakeService(
        orders: [
          _droneOrder(33, 'ORD-33', status: 'ACCEPTED'),
          _droneOrder(21, 'ORD-21'),
        ],
        incidents: [_redelivering()],
      );
      await pumpOrders(tester, service);

      // Cùng một phiếu ⇒ hai dải (đơn gốc + đơn giao lại) chung key phiếu.
      expect(find.byKey(const ValueKey('drone-incident-banner-7')), findsNWidgets(2));
      expect(find.text('Đơn của bạn đang được giao lại ORD-33'), findsOneWidget);
      expect(find.text('Đơn giao lại cho sự cố INC-7'), findsOneWidget);
    });

    testWidgets('người chỉ nhận đơn drone vẫn thấy dải phiếu INC ở "Hàng chờ nhận"', (tester) async {
      // Không có đơn gửi drone nào ⇒ trước đây không tải phiếu INC.
      final service = _FakeService(
        incidents: [_redelivering({'customerUserId': 99})],
      )..incoming = [
          {
            'id': 33,
            'orderCode': 'ORD-33',
            'type': 'DRONE_DELIVERY',
            'status': 'ACCEPTED',
            'deliveryStage': 'AWAITING_DISPATCH',
            'senderName': 'Nguyễn An',
            'lockerId': 6,
            'lockerName': 'Tủ nhận',
            'createdAt': '2026-12-17T09:00:00',
          },
        ];
      await pumpOrders(tester, service);
      await tester.tap(find.text('Hàng chờ nhận'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('drone-incident-banner-7')), findsOneWidget);
      expect(find.text('Đơn giao lại cho sự cố INC-7'), findsOneWidget);

      // Chạm dải ⇒ mở hồ sơ phiếu, đơn đang xem gắn nhãn "Đơn này".
      await tester.tap(find.byKey(const ValueKey('drone-incident-banner-7')));
      await tester.pumpAndSettle();
      expect(find.text('INC-7 · Sự cố rơi kiện'), findsOneWidget);
      expect(find.text('Đơn này'), findsOneWidget);
    });

    testWidgets('chi tiết đơn nhận (đơn gặp sự cố) hiện thẻ phiếu INC và mở được phiếu', (tester) async {
      final order = {
        'id': 21,
        'orderCode': 'ORD-21',
        'type': 'DRONE_DELIVERY',
        'status': 'CANCELED',
        'deliveryStage': 'DROP_REPORTED',
        'senderName': 'Nguyễn An',
        'lockerId': 6,
        'lockerName': 'Tủ nhận',
        'createdAt': '2026-12-17T07:00:00',
      };
      final service = _FakeService(incidents: [_redelivering({'customerUserId': 99})])
        ..incoming = [order];
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: smartDialogBuilder(),
          navigatorObservers: smartDialogObservers,
          home: ReceiverOrderDetailPage(
            order: ReceiverOrder.listFrom([order]).first,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('recv-drone-incident-21')), findsOneWidget);
      expect(find.text('Đơn của bạn đang được giao lại ORD-33'), findsWidgets);
      await tester.ensureVisible(find.byKey(const ValueKey('drone-incident-open-full')));
      await tester.tap(find.byKey(const ValueKey('drone-incident-open-full')));
      await tester.pumpAndSettle();
      expect(find.text('INC-7 · Sự cố rơi kiện'), findsOneWidget);
    });

    testWidgets('đơn drone có ghi chú "niêm phong NP-…" không hiện phiếu giả RPT-0', (tester) async {      final service = _FakeService(
        orders: [_droneOrder(21, 'ORD-21')],
        incidents: [_incident()],
        timeline: [
          {
            'note': 'Đã nạp kiện 1000 g, niêm phong NP-261217-ABCDEF',
            'changedAt': '2026-12-17T07:30:00',
          },
        ],
      );
      await pumpOrders(tester, service, initialOrderId: 21);

      expect(find.byKey(const ValueKey('drone-incident-banner-7')), findsOneWidget);
      expect(find.text('RPT-0'), findsNothing);
      expect(find.textContaining('NIÊM PHONG VỀ HUB'), findsNothing);
    });
  });
}
