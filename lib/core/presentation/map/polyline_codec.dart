import 'package:latlong2/latlong.dart';

/// Giải mã tuyến đường dạng "encoded polyline" (OSRM, độ chính xác 5 chữ số).
///
/// Không dùng `~` để đổi dấu: trên bản web, phép bit của Dart trả số KHÔNG dấu 32 bit nên `~x` thành
/// số rất lớn thay vì số âm — mọi đoạn đi về phía tây / nam bị văng khỏi bản đồ và đường không hiện.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  int nextDelta() {
    var shift = 0;
    var result = 0;
    int b;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    final half = result >> 1;
    return (result & 1) != 0 ? -half - 1 : half;
  }

  while (index < encoded.length) {
    lat += nextDelta();
    lng += nextDelta();
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}
