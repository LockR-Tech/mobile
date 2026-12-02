import 'dart:typed_data';

/// Tách ảnh JPEG khỏi luồng MJPEG: nhận từng mẩu byte, trả các ảnh trọn vẹn (FFD8 … FFD9) theo thứ tự.
/// Không dựa vào chuỗi boundary — Pi và các camera khác đặt boundary khác nhau.
class MjpegFrameSplitter {
  MjpegFrameSplitter({this.maxBufferBytes = 4 * 1024 * 1024});

  /// Bộ đệm quá cỡ này mà chưa thấy ảnh trọn ⇒ bỏ (luồng hỏng), tránh ăn hết RAM.
  final int maxBufferBytes;
  final _buffer = BytesBuilder(copy: false);
  bool _inFrame = false;
  int _scanFrom = 0;

  List<Uint8List> add(List<int> chunk) {
    if (chunk.isEmpty) return const [];
    _buffer.add(chunk);
    var data = _buffer.takeBytes();
    final frames = <Uint8List>[];
    var offset = 0;

    while (true) {
      if (!_inFrame) {
        final start = _find(data, 0xD8, offset);
        if (start < 0) {
          // Giữ byte cuối: có thể là nửa đầu của dấu FFD8.
          data = data.isEmpty
              ? data
              : Uint8List.sublistView(data, data.length - 1);
          _scanFrom = 0;
          break;
        }
        offset = start;
        _inFrame = true;
        _scanFrom = start + 2;
      }

      // Chỉ quét từ phần dữ liệu mới nhận (lùi 1 byte phòng dấu FFD9 bị cắt đôi giữa hai chunk).
      final endSearchFrom = _scanFrom > offset + 2 ? _scanFrom : offset + 2;
      final end = _find(data, 0xD9, endSearchFrom);
      if (end < 0) {
        data = offset == 0 ? data : Uint8List.sublistView(data, offset);
        _scanFrom = data.length > 2 ? data.length - 1 : 2;
        break;
      }

      frames.add(
        Uint8List.fromList(Uint8List.sublistView(data, offset, end + 2)),
      );
      offset = end + 2;
      _inFrame = false;
      _scanFrom = 0;
    }

    if (data.length <= maxBufferBytes) {
      _buffer.add(data);
    } else {
      _inFrame = false;
      _scanFrom = 0;
    }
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
