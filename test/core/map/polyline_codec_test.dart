import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/presentation/map/polyline_codec.dart';

void main() {
  test('giải mã đúng, kể cả đoạn đi về phía tây / nam (số âm)', () {
    // Ví dụ chuẩn của định dạng encoded polyline.
    final points = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
    expect(points.map((p) => [p.latitude, p.longitude]), [
      [closeTo(38.5, 1e-9), closeTo(-120.2, 1e-9)],
      [closeTo(40.7, 1e-9), closeTo(-120.95, 1e-9)],
      [closeTo(43.252, 1e-9), closeTo(-126.453, 1e-9)],
    ]);
  });

  test('chuỗi rỗng ⇒ không có điểm nào', () {
    expect(decodePolyline(''), isEmpty);
  });
}
