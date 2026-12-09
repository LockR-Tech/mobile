import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_booking.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/services/pickup_geocoder.dart';

http.Response _json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object> _feature(
  double lat,
  double lon,
  Map<String, Object> props,
) => {
  'type': 'Feature',
  'properties': props,
  'geometry': {
    'type': 'Point',
    'coordinates': [lon, lat],
  },
};

class _FakeServer implements PickupGeocodeServer {
  _FakeServer({this.address, this.places = const [], this.fail = false});

  final String? address;
  final List<PickupLocation> places;
  final bool fail;
  final calls = <String>[];

  @override
  Future<String?> reverse(double latitude, double longitude) async {
    calls.add('reverse $latitude,$longitude');
    if (fail) throw Exception('server down');
    return address;
  }

  @override
  Future<List<PickupLocation>> search(String query) async {
    calls.add('search $query');
    if (fail) throw Exception('server down');
    return places;
  }
}

void main() {
  test(
    'gợi ý địa chỉ qua Photon, ưu tiên quanh TP.HCM và chỉ giữ kết quả ở Việt Nam',
    () async {
      final requested = <Uri>[];
      String? userAgent;
      final client = MockClient((request) async {
        requested.add(request.url);
        userAgent = request.headers['User-Agent'];
        return _json({
          'features': [
            _feature(10.8414, 106.8098, {
              'name': 'Trường Đại học FPT',
              'street': 'Đường D1',
              'district': 'Tăng Nhơn Phú',
              'city': 'Thành phố Hồ Chí Minh',
              'countrycode': 'VN',
            }),
            _feature(1.3, 103.8, {
              'name': 'FPT Singapore',
              'countrycode': 'SG',
            }),
          ],
        });
      });

      final results = await PickupGeocoder(
        client: client,
      ).search('dai hoc fpt');

      expect(requested.single.host, 'photon.komoot.io');
      // Photon chặn (403) User-Agent mặc định của Dart.
      expect(userAgent, startsWith('SmartLaundryLocker/'));
      expect(requested.single.queryParameters['q'], 'dai hoc fpt');
      expect(requested.single.queryParameters['lat'], '10.7769');
      expect(results, hasLength(1));
      expect(results.single.latitude, 10.8414);
      expect(results.single.longitude, 106.8098);
      expect(
        results.single.address,
        'Trường Đại học FPT, Đường D1, Tăng Nhơn Phú, Thành phố Hồ Chí Minh',
      );
    },
  );

  test('Photon lỗi thì tìm qua Nominatim dự phòng', () async {
    final hosts = <String>[];
    final client = MockClient((request) async {
      hosts.add(request.url.host);
      if (request.url.host == 'photon.komoot.io') {
        return http.Response('down', 503);
      }
      expect(request.url.queryParameters['countrycodes'], 'vn');
      return _json([
        {'lat': '10.78', 'lon': '106.69', 'display_name': '45 Lê Lợi, Quận 1'},
      ]);
    });

    final results = await PickupGeocoder(client: client).search('45 Le Loi');

    expect(hosts, ['photon.komoot.io', 'nominatim.openstreetmap.org']);
    expect(results.single.address, '45 Lê Lợi, Quận 1');
  });

  test('tra ngược toạ độ ra địa chỉ có số nhà', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/reverse');
      return _json({
        'features': [
          _feature(10.84, 106.80, {
            'housenumber': '123A',
            'street': 'Lê Văn Việt',
            'district': 'Tăng Nhơn Phú',
            'city': 'Thành phố Hồ Chí Minh',
            'countrycode': 'VN',
          }),
        ],
      });
    });

    final address = await PickupGeocoder(
      client: client,
    ).addressOf(10.84, 106.80);

    expect(address, '123A Lê Văn Việt, Tăng Nhơn Phú, Thành phố Hồ Chí Minh');
  });

  test('hỏi máy chủ Lock.R trước, không gọi thẳng dịch vụ bản đồ (F1-G20)', () async {
    var direct = 0;
    final client = MockClient((_) async {
      direct++;
      return http.Response('blocked', 503);
    });
    final server = _FakeServer(
      address: 'Đại học FPT, Thủ Đức',
      places: const [
        PickupLocation(latitude: 10.84, longitude: 106.81, address: 'Đại học FPT'),
      ],
    );
    final geocoder = PickupGeocoder(client: client, server: server);

    expect(await geocoder.addressOf(10.84, 106.81), 'Đại học FPT, Thủ Đức');
    expect((await geocoder.search('dai hoc fpt')).single.address, 'Đại học FPT');
    expect(server.calls, ['reverse 10.84,106.81', 'search dai hoc fpt']);
    expect(direct, 0);
  });

  test('máy chủ lỗi hoặc không tra được thì vẫn gọi thẳng Photon như cũ', () async {
    final client = MockClient((request) async => _json({
      'features': [
        _feature(10.84, 106.80, {
          'street': 'Lê Văn Việt',
          'city': 'Thành phố Hồ Chí Minh',
          'countrycode': 'VN',
        }),
      ],
    }));

    final down = PickupGeocoder(client: client, server: _FakeServer(fail: true));
    expect(
      await down.addressOf(10.84, 106.80),
      'Lê Văn Việt, Thành phố Hồ Chí Minh',
    );
    final empty = PickupGeocoder(client: client, server: _FakeServer());
    expect(
      await empty.addressOf(10.84, 106.80),
      'Lê Văn Việt, Thành phố Hồ Chí Minh',
    );
  });

  test('gõ dưới 3 ký tự thì không gọi dịch vụ', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return _json({'features': []});
    });

    expect(await PickupGeocoder(client: client).search('ab'), isEmpty);
    expect(calls, 0);
  });
}
