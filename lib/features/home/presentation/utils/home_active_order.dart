import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';

/// Các trạng thái đã kết thúc — không hiển thị trong thẻ theo dõi ở trang chủ.
const Set<String> homeFinishedOrderStatuses = {
  'COMPLETED',
  'CANCELED',
  'CANCELLED',
  'EXPIRED',
  'REFUNDED',
};

/// Một đơn đang hoạt động trên thẻ trang chủ: có thể là đơn của tôi (`/my-orders`)
/// hoặc đơn hàng gửi tới tôi (`/incoming`).
class HomeActiveOrderEntry {
  const HomeActiveOrderEntry({
    required this.data,
    required this.isIncoming,
    this.receiverOrder,
  });

  final Map<String, dynamic> data;
  final bool isIncoming;
  final ReceiverOrder? receiverOrder;

  int? get orderId => _parseInt(data['id'] ?? data['orderId']);

  HomeActiveOrderEntry copyWithLocation({String? lockerName, int? boxNumber}) {
    final next = Map<String, dynamic>.from(data);
    if (lockerName != null && lockerName.isNotEmpty) {
      next['lockerName'] = lockerName;
    }
    if (boxNumber != null) {
      next['boxNumber'] = boxNumber;
    }
    return HomeActiveOrderEntry(
      data: next,
      isIncoming: isIncoming,
      receiverOrder: isIncoming ? (ReceiverOrder.tryParse(next) ?? receiverOrder) : null,
    );
  }
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}');
}

/// Chọn đơn đang xử lý mới nhất giữa đơn khách tự tạo (`myOrders`) và đơn người khác
/// gửi cho khách (`incomingOrders`). Nếu trùng cùng ID (tự gửi cho chính mình),
/// giữ bản `myOrders`.
HomeActiveOrderEntry? pickHomeActiveOrder({
  required List<Map<String, dynamic>> myOrders,
  required List<Map<String, dynamic>> incomingOrders,
}) {
  final candidates = <HomeActiveOrderEntry>[];
  final seenIds = <int>{};

  for (final raw in myOrders) {
    final status = (raw['status'] as String? ?? '').toUpperCase();
    if (status.isEmpty || homeFinishedOrderStatuses.contains(status)) {
      continue;
    }
    final id = _parseInt(raw['id'] ?? raw['orderId']);
    if (id != null) seenIds.add(id);
    candidates.add(HomeActiveOrderEntry(data: raw, isIncoming: false));
  }

  for (final raw in incomingOrders) {
    final parsed = ReceiverOrder.tryParse(raw);
    if (parsed == null || parsed.isExpiredOrClosed || parsed.delegated) {
      continue;
    }
    if (seenIds.contains(parsed.id)) {
      continue;
    }
    seenIds.add(parsed.id);
    candidates.add(
      HomeActiveOrderEntry(
        data: raw,
        isIncoming: true,
        receiverOrder: parsed,
      ),
    );
  }

  if (candidates.isEmpty) return null;

  candidates.sort((a, b) {
    final da = parseServerDateTime(a.data['createdAt']);
    final db = parseServerDateTime(b.data['createdAt']);
    if (da != null && db != null) {
      final cmp = db.compareTo(da);
      if (cmp != 0) return cmp;
    } else if (db != null) {
      return 1;
    } else if (da != null) {
      return -1;
    }
    if (a.isIncoming != b.isIncoming) {
      return a.isIncoming ? 1 : -1;
    }
    return 0;
  });

  return candidates.first;
}

/// Số bước hoàn thành trên stepper 4 bước cho thẻ đơn trang chủ.
int computeHomeActiveStepCount(
  Map<String, dynamic> order, {
  bool isIncoming = false,
}) {
  final rawStatus = (order['status'] as String? ?? '').toUpperCase();
  final rawType = (order['type'] as String? ?? '').toUpperCase();
  final isDrone = rawType.contains('DRONE');
  final isRental = rawType.contains('RENT') || rawType.contains('STORAGE');

  if (isDrone) {
    final stage = '${order['deliveryStage'] ?? ''}'.toUpperCase();
    return switch (stage) {
      'ACCEPTED' || 'LOADING_CONFIRMED' => 2,
      'LAUNCHING' ||
      'DEPARTED' ||
      'EN_ROUTE' ||
      'APPROACHING' ||
      'ARRIVED' ||
      'DELAYED' =>
        3,
      'DROP_REPORTED' || 'READY_FOR_PICKUP' => 4,
      _ => 1,
    };
  }
  if (isRental) {
    if (rawStatus == 'INITIALIZED') return 1;
    if (rawStatus == 'STORING') return 3;
    return 2;
  }
  if (rawStatus == 'INITIALIZED') return 1;
  if (rawStatus == 'STORING') {
    return (isIncoming && order['readyForPickup'] == true) ? 4 : 2;
  }
  if (rawStatus == 'COLLECTED' ||
      rawStatus == 'PROCESSING' ||
      rawStatus == 'RETURNED' ||
      rawStatus == 'READY') {
    return 3;
  }
  if (rawStatus == 'READY_FOR_PICKUP') return 4;
  return 2;
}
