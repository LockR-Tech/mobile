import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:smart_laundry_locker/core/network/api_client.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_booking.dart';

/// Tra địa chỉ qua máy chủ Lock.R (F1-G20).
abstract class PickupGeocodeServer {
  /// Địa chỉ của điểm; null khi máy chủ không tra được. Ném lỗi khi không gọi được máy chủ.
  Future<String?> reverse(double latitude, double longitude);

  /// Gợi ý địa chỉ (chỉ Việt Nam). Ném lỗi khi không gọi được máy chủ.
  Future<List<PickupLocation>> search(String query);
}

/// `GET /api/orders/drone-deliveries/geocode/{reverse,search}` — máy chủ gọi Photon rồi
/// Nominatim, có nhớ kết quả; không bị nhà mạng chặn như khi điện thoại gọi thẳng.
class ApiPickupGeocodeServer implements PickupGeocodeServer {
  ApiPickupGeocodeServer({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static const _timeout = Duration(seconds: 12);

  @override
  Future<String?> reverse(double latitude, double longitude) async {
    final response = await _api
        .get<dynamic>(
          '/api/orders/drone-deliveries/geocode/reverse',
          queryParameters: {'lat': latitude, 'lng': longitude},
        )
        .timeout(_timeout);
    final place = _data(response.data);
    if (place is! Map) return null;
    final address = '${place['address'] ?? ''}'.trim();
    return address.isEmpty ? null : address;
  }

  @override
  Future<List<PickupLocation>> search(String query) async {
    final response = await _api
        .get<dynamic>(
          '/api/orders/drone-deliveries/geocode/search',
          queryParameters: {'q': query},
        )
        .timeout(_timeout);
    final list = _data(response.data);
    if (list is! List) return const [];
    final results = <PickupLocation>[];
    for (final item in list) {
      if (item is! Map) continue;
      final latitude = (item['latitude'] as num?)?.toDouble();
      final longitude = (item['longitude'] as num?)?.toDouble();
      final address = '${item['address'] ?? ''}'.trim();
      if (latitude == null || longitude == null || address.isEmpty) continue;
      results.add(
        PickupLocation(
          latitude: latitude,
          longitude: longitude,
          address: address,
        ),
      );
    }
    return results;
  }

  static Object? _data(Object? body) => body is Map ? body['data'] : null;
}

/// Đổi qua lại giữa toạ độ và địa chỉ cho điểm lấy hàng.
///
/// Hỏi máy chủ Lock.R trước (F1-G20): trước đây app gọi thẳng Photon rồi Nominatim, mà
/// Photon miễn phí có lúc lỗi còn Nominatim (openstreetmap.org) bị nhiều nhà mạng Việt Nam
/// chặn ⇒ màn chọn điểm báo "Chưa tra được địa chỉ". Máy chủ lỗi / không tới được thì vẫn
/// gọi thẳng như cũ: Photon (komoot) trước, Nominatim dự phòng.
class PickupGeocoder {
  PickupGeocoder({http.Client? client, PickupGeocodeServer? server})
    : _client = client ?? http.Client(),
      _serverOverride = server,
      // Test truyền `client` giả để kiểm phần gọi thẳng — không tự dựng máy chủ thật.
      _useDefaultServer = server == null && client == null;

  final http.Client _client;
  final PickupGeocodeServer? _serverOverride;
  final bool _useDefaultServer;
  late final PickupGeocodeServer? _server =
      _serverOverride ?? (_useDefaultServer ? ApiPickupGeocodeServer() : null);

  static const _timeout = Duration(seconds: 8);

  // Trung tâm TP.HCM — kéo kết quả gần vùng phục vụ lên trước (chỉ ưu tiên, không giới hạn).
  static const _biasLat = '10.7769';
  static const _biasLon = '106.7009';

  // Cả Photon và Nominatim đều yêu cầu User-Agent nhận diện ứng dụng — Photon trả 403
  // cho User-Agent mặc định của Dart (`Dart/x (dart:io)`).
  static const _headers = {
    'User-Agent': 'SmartLaundryLocker/1.0 (contact@laundrylocker.vn)',
    'Accept-Language': 'vi',
  };

  /// Địa chỉ của một điểm trên bản đồ; null khi không tra được (mất mạng, dịch vụ bận).
  Future<String?> addressOf(double latitude, double longitude) async {
    final server = _server;
    if (server != null) {
      try {
        final address = await server.reverse(latitude, longitude);
        if (address != null) return address;
      } catch (_) {
        // Máy chủ không tới được: thử gọi thẳng bên dưới.
      }
    }
    final photon = await _photon(
      Uri.https('photon.komoot.io', '/reverse', {
        'lat': '$latitude',
        'lon': '$longitude',
        'limit': '1',
      }),
    );
    if (photon.isNotEmpty) return photon.first.address;
    return _nominatimReverse(latitude, longitude);
  }

  /// Gợi ý địa chỉ cho chữ người dùng đang gõ (chỉ Việt Nam). Rỗng khi không có kết quả
  /// hoặc lỗi.
  Future<List<PickupLocation>> search(String query) async {
    final text = query.trim();
    if (text.length < 3) return const [];
    final server = _server;
    if (server != null) {
      try {
        final found = await server.search(text);
        if (found.isNotEmpty) return found.take(6).toList();
      } catch (_) {
        // Máy chủ không tới được: thử gọi thẳng bên dưới.
      }
    }
    final photon = await _photon(
      Uri.https('photon.komoot.io', '/api/', {
        'q': text,
        'lat': _biasLat,
        'lon': _biasLon,
        'limit': '10',
      }),
    );
    if (photon.isNotEmpty) return photon.take(6).toList();
    return _nominatimSearch(text);
  }

  Future<List<PickupLocation>> _photon(Uri uri) async {
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(_timeout);
      if (response.statusCode != 200) return const [];
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is! Map || data['features'] is! List) return const [];
      final results = <PickupLocation>[];
      final seen = <String>{};
      for (final feature in data['features'] as List) {
        if (feature is! Map) continue;
        final props = feature['properties'];
        final coords = feature['geometry'] is Map
            ? (feature['geometry'] as Map)['coordinates']
            : null;
        if (props is! Map || coords is! List || coords.length < 2) continue;
        if ('${props['countrycode'] ?? ''}'.toUpperCase() != 'VN') continue;
        final longitude = (coords[0] as num?)?.toDouble();
        final latitude = (coords[1] as num?)?.toDouble();
        final address = photonLabel(props);
        if (latitude == null || longitude == null || address.isEmpty) continue;
        if (!seen.add(address)) continue;
        results.add(
          PickupLocation(
            latitude: latitude,
            longitude: longitude,
            address: address,
          ),
        );
      }
      return results;
    } catch (_) {
      return const [];
    }
  }

  /// Ghép địa chỉ dễ đọc từ các trường Photon: tên địa điểm, số nhà + đường, khu phố,
  /// phường/quận, thành phố.
  static String photonLabel(Map props) {
    String field(String key) => '${props[key] ?? ''}'.trim();
    final street = [
      field('housenumber'),
      field('street'),
    ].where((part) => part.isNotEmpty).join(' ');
    final parts = <String>[];
    for (final part in [
      field('name'),
      street,
      field('locality'),
      field('district'),
      field('city'),
      field('state'),
    ]) {
      if (part.isNotEmpty && !parts.contains(part)) parts.add(part);
    }
    return parts.join(', ');
  }

  Future<String?> _nominatimReverse(double latitude, double longitude) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json'
        '&lat=$latitude&lon=$longitude&zoom=18&addressdetails=1',
      );
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is! Map) return null;
      final name = '${data['display_name'] ?? ''}'.trim();
      return name.isEmpty ? null : name;
    } catch (_) {
      return null;
    }
  }

  Future<List<PickupLocation>> _nominatimSearch(String text) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'format': 'json',
        'q': text,
        'countrycodes': 'vn',
        // Nominatim uses left,top,right,bottom for viewbox (bias, not bounded).
        'viewbox': '106.35,11.15,107.05,10.35',
        'addressdetails': '1',
        'dedupe': '1',
        'limit': '6',
      });
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(_timeout);
      if (response.statusCode != 200) return const [];
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is! List) return const [];
      final results = <PickupLocation>[];
      for (final item in data) {
        if (item is! Map) continue;
        final latitude = double.tryParse('${item['lat']}');
        final longitude = double.tryParse('${item['lon']}');
        final name = '${item['display_name'] ?? ''}'.trim();
        if (latitude == null || longitude == null || name.isEmpty) continue;
        results.add(
          PickupLocation(
            latitude: latitude,
            longitude: longitude,
            address: name,
          ),
        );
      }
      return results;
    } catch (_) {
      return const [];
    }
  }
}
