import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Đọc hướng la bàn (0..360° theo chiều kim đồng hồ từ hướng Bắc) từ cảm biến thiết bị.
/// Trả stream rỗng trên web hoặc môi trường chưa cài plugin (vd. widget test).
class CompassService {
  CompassService._();

  static const EventChannel _channel = EventChannel('lockr/compass');

  static Stream<double> headingStream() {
    if (kIsWeb) return const Stream<double>.empty();

    late final StreamController<double> controller;
    StreamSubscription<dynamic>? sub;

    controller = StreamController<double>(
      onListen: () {
        try {
          sub = _channel.receiveBroadcastStream().listen(
            (event) {
              if (event is num) {
                final deg = event.toDouble();
                if (deg.isFinite) {
                  controller.add((deg % 360 + 360) % 360);
                }
              }
            },
            onError: (_) {
              // Thiết bị/máy ảo không có la bàn hoặc test không đăng ký channel -> im lặng.
            },
          );
        } on MissingPluginException {
          // Bỏ qua trong test hoặc nền tảng chưa hỗ trợ.
        } on PlatformException {
          // Bỏ qua lỗi cảm biến nền tảng.
        }
      },
      onCancel: () => sub?.cancel(),
    );

    return controller.stream;
  }
}
