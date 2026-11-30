import 'dart:typed_data';

/// Tách ảnh JPEG khỏi luồng MJPEG: nhận từng mẩu byte, trả các ảnh trọn vẹn (FFD8 … FFD9) theo thứ tự.
/// Không dựa vào chuỗi boundary — Pi và các camera khác đặt boundary khác nhau.
class MjpegFrameSplitter {
  MjpegFrameSplitter({this.maxBufferBytes = 4 * 1024 * 1024});

  /// Bộ đệm quá cỡ này mà chưa thấy ảnh trọn ⇒ bỏ (luồng hỏng), tránh ăn hết RAM.
  final int maxBufferBytes;
  final _buffer = BytesBuilder(copy: false);

  List<Uint8List> add(List<int> chunk) {
    _buffer.add(chunk);
    var data = _buffer.takeBytes();
    final frames = <Uint8List>[];
    var searchFrom = 0;
    while (true) {
      final start = _find(data, 0xD8, searchFrom);
      if (start < 0) {
        // Giữ byte cuối: có thể là nửa đầu của dấu FFD8.
        data = data.isEmpty ? data : Uint8List.sublistView(data, data.length - 1);
        break;
      }
      final end = _find(data, 0xD9, start + 2);
      if (end < 0) {
        data = Uint8List.sublistView(data, start);
        break;
      }
      frames.add(Uint8List.fromList(Uint8List.sublistView(data, start, end + 2)));
      searchFrom = end + 2;
    }
    if (data.length <= maxBufferBytes) _buffer.add(data);
    return frames;
  }

  /// Vị trí byte 0xFF đứng trước [marker], từ [from]; -1 nếu không có.
  static int _find(Uint8List data, int marker, int from) {
    for (var i = from; i + 1 < data.length; i++) {
      if (data[i] == 0xFF && data[i + 1] == marker) return i;
    }
    return -1;
  }
}
