import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/widgets/mjpeg_frames.dart';

List<int> _jpeg(int body) => [0xFF, 0xD8, body, body, 0xFF, 0xD9];

List<int> _part(List<int> jpeg) => [
  ...'--frame\r\nContent-Type: image/jpeg\r\nContent-Length: ${jpeg.length}\r\n\r\n'.codeUnits,
  ...jpeg,
  ...'\r\n'.codeUnits,
];

void main() {
  test('tách từng ảnh JPEG khỏi luồng multipart, kể cả khi dấu FFD8 / FFD9 bị cắt giữa hai mẩu', () {
    final stream = [..._part(_jpeg(1)), ..._part(_jpeg(2)), ..._part(_jpeg(3))];
    final splitter = MjpegFrameSplitter();
    final frames = <Uint8List>[];
    // Cắt từng 5 byte: dấu đầu / cuối ảnh rơi vào giữa hai mẩu.
    for (var i = 0; i < stream.length; i += 5) {
      frames.addAll(splitter.add(stream.sublist(i, (i + 5).clamp(0, stream.length))));
    }
    expect(frames.map((f) => f.toList()), [_jpeg(1), _jpeg(2), _jpeg(3)]);
  });

  test('ảnh chưa trọn thì chờ mẩu sau; rác quá cỡ thì bỏ', () {
    final splitter = MjpegFrameSplitter(maxBufferBytes: 16);
    expect(splitter.add([0xFF, 0xD8, 9, 9]), isEmpty);
    expect(splitter.add([0xFF, 0xD9]).single.toList(), [0xFF, 0xD8, 9, 9, 0xFF, 0xD9]);

    // Một "ảnh" không bao giờ đóng dài hơn giới hạn bộ đệm: bỏ, ảnh sau vẫn đọc được.
    expect(splitter.add([0xFF, 0xD8, ...List.filled(40, 1)]), isEmpty);
    expect(splitter.add(_jpeg(7)).single.toList(), _jpeg(7));
  });
}
