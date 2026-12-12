import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';

/// Một chỗ duy nhất báo "có thể đã lỡ tin realtime" ([RealtimeResyncEvent]).
///
/// Tin STOMP gửi lúc socket đang rớt hoặc app đang ở nền thì mất hẳn, không
/// có gì tự tải lại sau đó. Hai lúc cần làm mới:
/// * STOMP nối lại (từ lần kết nối thứ hai) — gọi [request];
/// * app trở lại từ nền (đã qua `paused`/`hidden`, không tính `inactive` khi
///   kéo thanh thông báo).
///
/// Hai lý do thường tới sát nhau (mở lại app ⇒ socket nối lại) nên gom bằng
/// [debounce] để màn hình chỉ tải lại một lần.
class RealtimeResyncService with WidgetsBindingObserver {
  RealtimeResyncService._();

  static final RealtimeResyncService instance = RealtimeResyncService._();

  static const Duration debounce = Duration(milliseconds: 1200);

  bool _attached = false;
  bool _wentBackground = false;
  Timer? _timer;

  /// Gắn vào vòng đời app một lần lúc khởi động.
  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wentBackground = true;
    } else if (state == AppLifecycleState.resumed && _wentBackground) {
      _wentBackground = false;
      request();
    }
  }

  /// Xin một lần làm mới; nhiều lần sát nhau gộp thành một.
  void request() {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      _timer = null;
      if (!TokenService.authState.value) return;
      AppEventBus.instance.emit(const RealtimeResyncEvent());
    });
  }
}
