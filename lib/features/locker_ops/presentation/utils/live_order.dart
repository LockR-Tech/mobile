import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';

/// Giai đoạn của đơn gửi hàng / thuê ô, theo trạng thái server (không theo nút người dùng vừa bấm).
enum LockerOrderPhase {
  /// `INITIALIZED` — chờ bỏ hàng / cất đồ (mở ô + xác nhận, trên app hoặc kiosk).
  awaitingDrop,

  /// `STORING` — đồ đang trong ô (gửi hàng: chờ người nhận lấy; thuê ô: đang thuê).
  inLocker,

  /// Hoàn tất, huỷ, quá hạn… — không còn thao tác bỏ hàng / mở ô trên màn đặt đơn.
  closed,
}

LockerOrderPhase lockerOrderPhase(Map<String, dynamic> order) {
  final status = '${order['status'] ?? ''}'.trim().toUpperCase();
  if (status.isEmpty || status == 'INITIALIZED') return LockerOrderPhase.awaitingDrop;
  if (status == 'STORING') return LockerOrderPhase.inLocker;
  return LockerOrderPhase.closed;
}

/// Nút "Tôi đã bỏ hàng vào ô" của đơn gửi hàng chỉ bấm được khi server sẽ nhận: đơn còn chờ bỏ hàng và ô
/// đã được mở bằng mã gửi (`dropOpenedAt`) — trừ khi admin tắt "Chỉ xác nhận bỏ hàng sau khi đã mở ô".
bool canConfirmSendDrop(Map<String, dynamic> order, {bool requiresOpen = true}) =>
    lockerOrderPhase(order) == LockerOrderPhase.awaitingDrop &&
    (!requiresOpen || order['dropOpenedAt'] != null);

/// Màn đang hiện MỘT đơn: tự tải lại khi server báo đơn đổi (`/user/queue/orders` / FCM ⇒
/// [OrderChangedEvent], thanh toán ⇒ [PaymentCompletedEvent]) và tải lại ngầm định kỳ khi đơn còn chạy —
/// phòng mất kết nối realtime và các thay đổi không kèm thông báo (VD ô vừa được mở bằng mã ở kiosk).
///
/// Dùng: gọi [startLiveOrder] trong `initState`, [stopLiveOrder] trong `dispose`, [scheduleLiveOrderPoll]
/// sau khi màn tự đổi đơn (vừa tạo, vừa xác nhận…); muốn tải lại thì gọi [refreshLiveOrder].
mixin LiveOrderRefresh<T extends StatefulWidget> on State<T> {
  StreamSubscription<AppEvent>? _liveSub;
  Timer? _livePoll;
  Timer? _liveDebounce;
  bool _liveBusy = false;
  bool _liveAgain = false;

  /// Đơn đang hiện; null = chưa có đơn (bỏ qua tin, không hẹn tải lại).
  Map<String, dynamic>? get liveOrder;

  /// Tải đơn từ server và cập nhật màn (lỗi thì giữ bản đang hiện).
  Future<void> loadLiveOrder();

  /// Nhịp tải lại ngầm theo giai đoạn; null = thôi (đơn đã kết thúc).
  Duration? livePollInterval(LockerOrderPhase phase) => switch (phase) {
        LockerOrderPhase.awaitingDrop => const Duration(seconds: 5),
        LockerOrderPhase.inLocker => const Duration(seconds: 15),
        LockerOrderPhase.closed => null,
      };

  /// Gộp các tin tới sát nhau (đổi trạng thái + thông báo) thành một lượt tải.
  static const Duration liveEventDebounce = Duration(milliseconds: 300);

  void startLiveOrder() {
    _liveSub ??= AppEventBus.instance.events.listen(_onLiveEvent);
    scheduleLiveOrderPoll();
  }

  void stopLiveOrder() {
    _liveSub?.cancel();
    _liveSub = null;
    _livePoll?.cancel();
    _liveDebounce?.cancel();
  }

  void _onLiveEvent(AppEvent event) {
    final id = liveOrder?['id'];
    if (!mounted || id == null) return;
    final String? eventOrderId;
    if (event is OrderChangedEvent) {
      eventOrderId = event.orderId;
    } else if (event is PaymentCompletedEvent) {
      eventOrderId = event.orderId;
    } else if (event is PaymentFailedEvent) {
      eventOrderId = event.orderId;
    } else {
      return;
    }
    if (eventOrderId != null && eventOrderId != '$id') return;
    _liveDebounce?.cancel();
    _liveDebounce = Timer(liveEventDebounce, () {
      if (mounted) unawaited(refreshLiveOrder());
    });
  }

  /// Hẹn lượt tải lại ngầm kế tiếp theo giai đoạn hiện tại của đơn.
  void scheduleLiveOrderPoll() {
    _livePoll?.cancel();
    _livePoll = null;
    final order = liveOrder;
    if (!mounted || order == null || order['id'] == null) return;
    final interval = livePollInterval(lockerOrderPhase(order));
    if (interval == null) return;
    _livePoll = Timer(interval, () {
      if (mounted) unawaited(refreshLiveOrder());
    });
  }

  /// Tải lại đơn (một lượt mỗi lúc). Có tin đơn đổi đúng lúc đang tải ⇒ tải thêm một lượt sau khi xong, để
  /// bản vừa tải (có thể lấy trước khi đơn đổi) không che mất thay đổi mới nhất.
  Future<void> refreshLiveOrder() async {
    if (liveOrder?['id'] == null) return;
    if (_liveBusy) {
      _liveAgain = true;
      return;
    }
    _liveBusy = true;
    _livePoll?.cancel();
    try {
      await loadLiveOrder();
    } catch (_) {
      // Giữ bản đang hiện; lượt sau thử lại.
    } finally {
      _liveBusy = false;
      if (mounted) {
        if (_liveAgain) {
          _liveAgain = false;
          unawaited(refreshLiveOrder());
        } else {
          scheduleLiveOrderPoll();
        }
      }
    }
  }
}
