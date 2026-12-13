import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_laundry_locker/core/presentation/pages/directions_map_page.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_booking.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/services/pickup_geocoder.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/locker_maps.dart';

class _FakeGeocoder extends PickupGeocoder {
  _FakeGeocoder(this.results);

  /// Kết quả lần lượt của từng lần tra (hết thì lặp lại lần cuối).
  final List<List<PickupLocation>> results;
  final searched = <String>[];

  @override
  Future<List<PickupLocation>> search(String query) async {
    searched.add(query);
    return results[(searched.length - 1).clamp(0, results.length - 1)];
  }
}

const _tu = LatLng(10.8432, 106.8415);
const _toi = LatLng(10.7769, 106.7009);

http.Response _route() => http.Response(
  jsonEncode({
    'routes': [
      {'geometry': '_p~iF~ps|U_ulLnnqC', 'distance': 21420.4, 'duration': 1476.1},
    ],
  }),
  200,
);

void main() {
  late List<Uri> requested;

  setUp(() => requested = []);

  Future<void> pumpPage(
    WidgetTester tester, {
    LatLng? destination,
    String? address,
    bool viewOnly = false,
    PickupGeocoder? geocoder,
    http.Response Function(Uri url)? onRoute,
    Future<LatLng?> Function()? readPosition,
    Stream<Position>? positionStream,
    Stream<double>? headingStream,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DirectionsMapPage(
          destination: destination,
          address: address,
          title: 'Tủ Vinhomes',
          viewOnly: viewOnly,
          geocoder: geocoder,
          httpClient: MockClient((request) async {
            requested.add(request.url);
            return (onRoute ?? (_) => _route())(request.url);
          }),
          readPosition: readPosition ?? () async => _toi,
          positionStream: positionStream,
          headingStream: headingStream,
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Position fakePos(double lat, double lng, {double heading = 0, double speed = 0}) => Position(
        longitude: lng,
        latitude: lat,
        timestamp: DateTime(2026, 12, 13),
        accuracy: 5,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: heading,
        headingAccuracy: 0,
        speed: speed,
        speedAccuracy: 0,
      );

  group('DirectionsMapPage', () {
    testWidgets('vẽ đường trong app, không có nút mở app bản đồ khác', (tester) async {
      await pumpPage(tester, destination: _tu);

      expect(find.textContaining('21.4 km'), findsOneWidget);
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(find.text('Bắt đầu dẫn đường'), findsOneWidget);
      expect(find.textContaining('Google'), findsNothing);
      expect(find.byIcon(Icons.open_in_new), findsNothing);
      expect(requested.single.host, 'router.project-osrm.org');
    });

    testWidgets('máy chủ vẽ đường chính lỗi ⇒ dùng máy chủ dự phòng', (tester) async {
      await pumpPage(
        tester,
        destination: _tu,
        onRoute: (url) => url.host == 'router.project-osrm.org'
            ? http.Response('bận', 503)
            : _route(),
      );

      expect(requested.map((u) => u.host), [
        'router.project-osrm.org',
        'routing.openstreetmap.de',
      ]);
      expect(find.textContaining('21.4 km'), findsOneWidget);
    });

    testWidgets('không vẽ được đường ⇒ báo rõ, bấm Thử lại thì tìm lại', (tester) async {
      var ok = false;
      await pumpPage(
        tester,
        destination: _tu,
        onRoute: (_) => ok ? _route() : http.Response('', 500),
      );
      expect(find.textContaining('Chưa vẽ được đường đi'), findsOneWidget);

      ok = true;
      await tester.tap(find.byKey(const ValueKey('directions-retry')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('Chưa vẽ được đường đi'), findsNothing);
      expect(find.textContaining('21.4 km'), findsOneWidget);
    });

    testWidgets('chỉ có địa chỉ ⇒ tự tra vị trí và nói rõ là gần đúng', (tester) async {
      final geocoder = _FakeGeocoder([
        [
          const PickupLocation(
            latitude: 10.8432,
            longitude: 106.8415,
            address: 'Vinhomes Grand Park',
          ),
        ],
      ]);
      await pumpPage(
        tester,
        address: 'Vinhomes Grand Park, Thủ Đức',
        geocoder: geocoder,
      );

      expect(geocoder.searched, ['Vinhomes Grand Park, Thủ Đức']);
      expect(find.text('Vị trí gần đúng, tìm theo địa chỉ.'), findsOneWidget);
      expect(find.textContaining('21.4 km'), findsOneWidget);
      expect(requested.single.path, contains('106.8415,10.8432'));
    });

    testWidgets('không tra ra địa chỉ ⇒ báo rõ và cho thử lại', (tester) async {
      final geocoder = _FakeGeocoder([
        const [],
        [
          const PickupLocation(
            latitude: 10.8432,
            longitude: 106.8415,
            address: 'x',
          ),
        ],
      ]);
      await pumpPage(tester, address: 'Địa chỉ lạ', geocoder: geocoder);
      expect(find.textContaining('Không tìm thấy địa chỉ này'), findsOneWidget);
      expect(find.text('Bắt đầu dẫn đường'), findsNothing);
      expect(requested, isEmpty);

      await tester.tap(find.byKey(const ValueKey('directions-retry')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('21.4 km'), findsOneWidget);
    });

    testWidgets('không lấy được vị trí ⇒ vẫn xem được tủ trên bản đồ', (tester) async {
      await pumpPage(tester, destination: _tu, readPosition: () async => null);

      expect(find.byIcon(Icons.location_on), findsOneWidget);
      expect(find.text('Lấy vị trí của bạn'), findsOneWidget);
      expect(requested, isEmpty);
    });

    testWidgets('viewOnly: chỉ xem điểm, không xin vị trí, không vẽ đường', (tester) async {
      var asked = false;
      await pumpPage(
        tester,
        destination: _tu,
        viewOnly: true,
        readPosition: () async {
          asked = true;
          return _toi;
        },
      );

      expect(asked, isFalse);
      expect(requested, isEmpty);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
      expect(find.text('Bắt đầu dẫn đường'), findsNothing);
      expect(find.text('Lấy vị trí của bạn'), findsNothing);
    });

    testWidgets('đóng trang giữa lúc đang tải không lỗi', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DirectionsMapPage(
            destination: _tu,
            title: 'Tủ',
            httpClient: MockClient((_) async {
              await Future<void>.delayed(const Duration(seconds: 1));
              return _route();
            }),
            readPosition: () async => _toi,
          ),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('quay điện thoại cập nhật hướng mũi tên và xoay bản đồ khi bật la bàn', (tester) async {
      final headingCtrl = StreamController<double>.broadcast();
      addTearDown(headingCtrl.close);

      await pumpPage(
        tester,
        destination: _tu,
        headingStream: headingCtrl.stream,
      );

      headingCtrl.add(90);
      await tester.pump(const Duration(milliseconds: 50));

      final headingRotate = tester.widget<Transform>(
        find.byKey(const ValueKey('directions-user-heading')),
      );
      expect(
        headingRotate.transform.getRotation().row0.x,
        closeTo(math.cos(math.pi / 2), 1e-4),
      );

      await tester.tap(find.byKey(const ValueKey('directions-compass')));
      await tester.pump(const Duration(milliseconds: 50));

      headingCtrl.add(180);
      await tester.pump(const Duration(milliseconds: 50));

      final updatedRotate = tester.widget<Transform>(
        find.byKey(const ValueKey('directions-user-heading')),
      );
      expect(
        updatedRotate.transform.getRotation().row0.x,
        closeTo(math.cos(math.pi), 1e-4),
      );
    });

    testWidgets('di chuyển cập nhật vị trí người dùng và quãng đường còn lại', (tester) async {
      final posCtrl = StreamController<Position>.broadcast();
      addTearDown(posCtrl.close);

      await pumpPage(
        tester,
        destination: _tu,
        positionStream: posCtrl.stream,
      );

      await tester.tap(find.text('Bắt đầu dẫn đường'));
      await tester.pump(const Duration(milliseconds: 50));

      // Di chuyển đến sát điểm đến (cách ~10m)
      posCtrl.add(fakePos(_tu.latitude + 0.00005, _tu.longitude));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Bạn đã tới gần điểm đến'), findsOneWidget);
    });
  });

  group('openLockerDirections', () {
    Future<bool> open(
      WidgetTester tester, {
      double? latitude,
      double? longitude,
      String? address,
      String? title,
    }) async {
      late bool opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => opened = openLockerDirections(
                context,
                latitude: latitude,
                longitude: longitude,
                address: address,
                title: title,
              ),
              child: const Text('mở'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('mở'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      return opened;
    }

    testWidgets('có toạ độ ⇒ mở trang chỉ đường trong app', (tester) async {
      expect(
        await open(
          tester,
          latitude: 10.8432,
          longitude: 106.8415,
          address: 'Sảnh S5.02',
          title: 'Tủ S5.02',
        ),
        isTrue,
      );
      final page = tester.widget<DirectionsMapPage>(find.byType(DirectionsMapPage));
      expect(page.destination, _tu);
      expect(page.title, 'Tủ S5.02');
      expect(page.subtitle, 'Sảnh S5.02');
    });

    testWidgets('không có toạ độ lẫn địa chỉ ⇒ trả false, không mở gì', (tester) async {
      expect(await open(tester, address: '  '), isFalse);
      expect(find.byType(DirectionsMapPage), findsNothing);
    });

    testWidgets('toạ độ hỏng thì dùng địa chỉ', (tester) async {
      expect(
        await open(
          tester,
          latitude: double.nan,
          longitude: 106,
          address: 'Vinhomes Grand Park',
        ),
        isTrue,
      );
      final page = tester.widget<DirectionsMapPage>(find.byType(DirectionsMapPage));
      expect(page.destination, isNull);
      expect(page.address, 'Vinhomes Grand Park');
      // Trang tra địa chỉ qua máy chủ trước (F1-G20); trong test không có máy chủ nên chờ hết
      // hạn của lời gọi đó để nó rơi về gọi thẳng, không để hẹn giờ treo sau khi test xong.
      await tester.pump(const Duration(seconds: 15));
    });
  });

  // LUẬT F3-G16: xem bản đồ / chỉ đường ngay trong app, không nhảy sang app bản đồ khác.
  test('không còn chỗ nào trong app mở Google Maps / Apple Maps / geo:', () {
    final external = RegExp(
      r'google\.(com|[a-z.]{2,6})/maps|maps\.google|maps\.app\.goo\.gl|goo\.gl/maps'
      r'|google\.navigation|comgooglemaps|maps\.apple|geo:[0-9$]'
      r"|'geo'|www\.google\.com'",
      caseSensitive: false,
    );
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') && !file.path.endsWith('.arb')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (external.hasMatch(lines[i])) {
          found.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(
      found,
      isEmpty,
      reason: 'Dùng openLockerDirections / DirectionsMapPage thay vì app bản đồ ngoài.',
    );
  });
}
