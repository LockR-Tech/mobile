import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_weather_panel.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/drone_station_pause_dialog.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/drone_tech_history.dart';

Future<void> _pump(WidgetTester tester, Widget child, {Size size = const Size(360, 800)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  L10n.load(L10n.vi);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pumpAndSettle();
}

DioException _apiError(String code) {
  final options = RequestOptions(path: '/api/drone-technician');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: 403, data: {'code': code, 'message': 'vi'}),
  );
}

Map<String, dynamic> _flight(int id, {required bool mine}) => {
      'missionId': id,
      'orderId': 100 + id,
      'orderCode': 'ORD-$id',
      'missionStatus': 'DEPOSITED',
      'sourceLockerName': 'Trạm A',
      'destinationLockerName': 'Trạm B',
      'launchedAt': '2026-12-01T02:00:00',
      'endedAt': '2026-12-01T02:20:00',
      'batteryPercentAtLaunch': 92,
      'technicianName': mine ? 'Tôi' : 'KTV Khác',
      'handledByMe': mine,
    };

void main() {
  group('Lịch sử chuyến bay của drone (F3-G19)', () {
    testWidgets('chuyến của mình mở được chi tiết, chuyến người khác chỉ xem', (tester) async {
      final opened = <int>[];
      await _pump(
        tester,
        DroneFlightHistorySheet(
          droneLabel: 'DRONE-09',
          load: (page) async => {
            'content': [_flight(2, mine: false), _flight(1, mine: true)],
            'totalPages': 1,
          },
          onOpenOrder: opened.add,
        ),
      );
      expect(find.text('Các chuyến của DRONE-09, mới nhất trước'), findsOneWidget);
      expect(find.text('Trạm A → Trạm B'), findsNWidgets(2));
      expect(find.text('KTV: KTV Khác'), findsOneWidget);
      expect(find.text('Bạn phụ trách'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('drone-flight-2')));
      await tester.pump();
      expect(opened, isEmpty);
      await tester.tap(find.byKey(const ValueKey('drone-flight-1')));
      await tester.pump();
      expect(opened, [101]);
    });

    testWidgets('Xem thêm tải trang sau', (tester) async {
      final pages = <int>[];
      await _pump(
        tester,
        DroneFlightHistorySheet(
          droneLabel: 'DRONE-09',
          load: (page) async {
            pages.add(page);
            return {
              'content': [_flight(10 - page, mine: true)],
              'totalPages': 2,
            };
          },
          onOpenOrder: (_) {},
        ),
      );
      await tester.tap(find.byKey(const ValueKey('drone-history-more')));
      await tester.pumpAndSettle();
      expect(pages, [0, 1]);
      expect(find.text('ORD-10'), findsOneWidget);
      expect(find.text('ORD-9'), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-history-more')), findsNothing);
    });

    testWidgets('KTV khác mở ⇒ báo chỉ KTV phụ trách xem được', (tester) async {
      await _pump(
        tester,
        DroneFlightHistorySheet(
          droneLabel: 'DRONE-09',
          load: (page) async => throw _apiError('DRONE_NOT_ASSIGNED_TO_YOU'),
          onOpenOrder: (_) {},
        ),
      );
      expect(find.textContaining('Chỉ KTV phụ trách drone này'), findsOneWidget);
    });
  });

  testWidgets('Đơn đã xong: trống thì báo, có đơn thì bấm mở chi tiết', (tester) async {
    final opened = <int>[];
    await _pump(
      tester,
      DroneOrderHistorySheet(
        load: (page) async => {
          'content': [
            {
              'orderId': 31,
              'orderCode': 'ORD-31',
              'status': 'COMPLETED',
              'sourceLocker': {'name': 'Trạm A'},
              'destinationLocker': {'name': 'Trạm B'},
              'droneCode': 'DRONE-09',
              'completedAt': '2026-12-01T03:00:00',
            },
          ],
          'totalPages': 1,
        },
        onOpenOrder: opened.add,
      ),
    );
    expect(find.text('ORD-31'), findsOneWidget);
    expect(find.text('Trạm A → Trạm B'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('drone-history-order-31')));
    await tester.pump();
    expect(opened, [31]);

    await _pump(
      tester,
      DroneOrderHistorySheet(
        key: const ValueKey('empty'),
        load: (page) async => {'content': [], 'totalPages': 0},
        onOpenOrder: (_) {},
      ),
    );
    expect(find.text('Bạn chưa có đơn nào đã xong'), findsOneWidget);
  });

  testWidgets('Nhật ký drone – tủ chỉ tải khi mở ra, chỉ dòng lỗi thật tô đỏ', (tester) async {
    var loads = 0;
    await _pump(
      tester,
      DroneCommLogSection(
        orderId: 31,
        load: (id) async {
          loads++;
          return [
            {
              'id': 2,
              'timestamp': '2026-12-01T02:10:00',
              'eventType': 'LID_OPEN_REQUEST',
              'sourceDevice': 'DRONE-09',
              'destinationDevice': 'LOCKER-7',
              'processingStatus': 'FAILED',
              'errorMessage': 'Tủ không trả lời',
            },
            {
              'id': 1,
              'timestamp': '2026-12-01T02:05:00',
              'eventType': 'MARKER_DETECTED',
              'processingStatus': 'SUCCESS',
              'errorMessage': 'Xác thực mã ArUco hợp lệ',
            },
          ];
        },
      ),
    );
    expect(loads, 0);
    await tester.tap(find.byKey(const ValueKey('drone-comm-log-toggle')));
    await tester.pumpAndSettle();
    expect(loads, 1);
    expect(find.text('2 thông điệp'), findsOneWidget);
    expect(find.text('LID_OPEN_REQUEST'), findsOneWidget);
    expect(find.text('Tủ không trả lời'), findsOneWidget);
    expect(find.textContaining('DRONE-09 → LOCKER-7'), findsOneWidget);
    Color? noteColor(int id) => tester.widget<Text>(find.byKey(ValueKey('drone-comm-log-note-$id'))).style?.color;
    expect(noteColor(2), const Color(0xFFB91C1C));
    expect(noteColor(1), isNot(const Color(0xFFB91C1C)), reason: 'ghi chú của bước thành công không phải lỗi');
  });

  test('isDroneCommLogError khớp quy tắc của web admin', () {
    expect(isDroneCommLogError({'processingStatus': 'SUCCESS', 'errorMessage': 'Xác thực mã ArUco hợp lệ'}), isFalse);
    expect(isDroneCommLogError({'processingStatus': 'IGNORED', 'errorCode': 'DUPLICATE_MARKER'}), isFalse);
    expect(isDroneCommLogError({'processingStatus': 'PENDING', 'errorMessage': 'Đã gửi lệnh mở nắp'}), isFalse);
    expect(isDroneCommLogError({'processingStatus': 'REJECTED', 'errorCode': 'WRONG_MARKER'}), isTrue);
    expect(isDroneCommLogError({'processingStatus': 'FAILED'}), isTrue);
    expect(isDroneCommLogError({'processingStatus': 'PENDING', 'errorCode': 'LOCKER_NO_ACK'}), isTrue);
  });

  group('Tạm dừng bay ở trạm (F3-G19)', () {
    Widget host(Future<void> Function(String reason, String note) submit, List<bool> results) => Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showDroneStationPauseDialog(context, stationName: 'Trạm A', submit: submit),
            ),
            child: const Text('open'),
          ),
        );

    testWidgets('bắt buộc ghi chú, gửi đúng lý do đã chọn', (tester) async {
      final sent = <String>[];
      final results = <bool>[];
      await _pump(tester, host((reason, note) async => sent.add('$reason|$note'), results));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Tạm dừng bay ở Trạm A?'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('station-pause-confirm')));
      await tester.pumpAndSettle();
      expect(sent, isEmpty);
      expect(find.text('Ghi rõ vì sao cần dừng bay ở trạm.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('station-pause-reason-LANDING_PAD')));
      await tester.enterText(find.byKey(const ValueKey('station-pause-note')), 'Có người vào bãi đáp');
      await tester.tap(find.byKey(const ValueKey('station-pause-confirm')));
      await tester.pumpAndSettle();
      expect(sent, ['LANDING_PAD|Có người vào bãi đáp']);
      expect(results, [true]);
    });

    testWidgets('lỗi server hiện trong hộp thoại, không đóng', (tester) async {
      final results = <bool>[];
      await _pump(tester, host((reason, note) async => throw _apiError('DRONE_STATION_OFF_DUTY'), results));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('station-pause-note')), 'Mưa to');
      await tester.tap(find.byKey(const ValueKey('station-pause-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Vào ca trước khi tạm dừng bay ở trạm.'), findsOneWidget);
      expect(results, isEmpty);
    });
  });

  group('Danh sách trạm: nút tạm dừng bay', () {
    Map<String, dynamic> station(int id, {bool suspended = false}) => {
          'lockerId': id,
          'name': 'Trạm $id',
          'weather': {'status': 'SAFE', 'safe': true, 'message': 'Trời đẹp', 'windowMinutes': 30},
          if (suspended) 'suspension': {'reason': 'WEATHER', 'reasonLabel': 'Thời tiết tại trạm'},
        };

    Future<void> openList(WidgetTester tester, {required bool onDuty, List<int> paused = const []}) async {
      await _pump(
        tester,
        SingleChildScrollView(
          child: DroneLockerWeatherList(
            load: () async => [station(1), station(2), station(3, suspended: true)],
            loadMyStations: () async => {'onDuty': onDuty, 'lockerIds': [1, 3]},
            onPauseStation: (locker) async {
              paused.add(locker['lockerId'] as int);
              return true;
            },
          ),
        ),
      );
      await tester.tap(find.text('Thời tiết tại các tủ drone'));
      await tester.pumpAndSettle();
    }

    testWidgets('chỉ trạm của mình, chưa dừng mới có nút', (tester) async {
      final paused = <int>[];
      await openList(tester, onDuty: true, paused: paused);
      expect(find.byKey(const ValueKey('drone-station-pause-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('drone-station-pause-2')), findsNothing);
      expect(find.byKey(const ValueKey('drone-station-pause-3')), findsNothing);
      // Nút và dòng "đang tạm dừng" nằm trong khung của chính trạm đó, không lơ lửng giữa hai trạm.
      Finder inCard(int id, Finder child) =>
          find.descendant(of: find.byKey(ValueKey('drone-station-card-$id')), matching: child);
      expect(inCard(1, find.byKey(const ValueKey('drone-station-pause-1'))), findsOneWidget);
      expect(inCard(2, find.byKey(const ValueKey('drone-station-pause-1'))), findsNothing);
      expect(inCard(3, find.byKey(const ValueKey('drone-station-suspended-3'))), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('drone-station-pause-1')));
      await tester.pumpAndSettle();
      expect(paused, [1]);
    });

    testWidgets('chưa vào ca thì nút bị khoá và nhắc vào ca', (tester) async {
      await openList(tester, onDuty: false);
      final button = tester.widget<TextButton>(find.byKey(const ValueKey('drone-station-pause-1')));
      expect(button.onPressed, isNull);
      expect(find.text('Vào ca để tạm dừng bay ở trạm'), findsOneWidget);
    });
  });
}
