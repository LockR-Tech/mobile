import 'dart:convert';

import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';

/// Tem QR dán trên từng ô (web admin › Tủ › "Mã QR & Tem dán ô tủ"): JSON
/// `{"app":"Lock.R","type":"LOCKER_BOX","lockerId":7,"lockerCode":"CAB-TU01","boxId":41,"boxNumber":4,…}`.
class LockerBoxQr {
  const LockerBoxQr({
    required this.lockerId,
    required this.boxId,
    this.lockerCode,
    this.boxNumber,
  });

  final int lockerId;
  final int boxId;
  final String? lockerCode;

  /// Số in trên ô — chỉ để hiển thị, không dùng để chọn ô.
  final int? boxNumber;

  static LockerBoxQr? tryParse(String raw) {
    final text = raw.trim();
    if (!text.startsWith('{')) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      return null;
    }
    if (decoded is! Map) return null;
    if ('${decoded['type']}'.toUpperCase() != 'LOCKER_BOX') return null;
    final lockerId = _int(decoded['lockerId']);
    final boxId = _int(decoded['boxId']);
    if (lockerId == null || lockerId <= 0 || boxId == null || boxId <= 0) {
      return null;
    }
    return LockerBoxQr(
      lockerId: lockerId,
      boxId: boxId,
      lockerCode: _text(decoded['lockerCode']),
      boxNumber: _int(decoded['boxNumber']),
    );
  }
}

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}'.trim());

String? _text(Object? v) {
  final s = '${v ?? ''}'.trim();
  return s.isEmpty ? null : s;
}

String _upper(Object? v) => '${v ?? ''}'.trim().toUpperCase();

/// Mở ô để làm gì — quyết định câu hỏi lại khách trước khi mở.
enum BoxStickerPurpose { drop, rentalAccess, pickup }

/// Đơn của khách đang dùng một ô của tủ vừa quét.
class BoxStickerOrder {
  const BoxStickerOrder({
    required this.orderId,
    required this.code,
    required this.boxId,
    required this.purpose,
    required this.isReceiver,
    this.pin,
    this.boxNumber,
  });

  final int orderId;

  /// Mã đơn để hiện (`#ORD-…`).
  final String code;
  final int boxId;
  final BoxStickerPurpose purpose;

  /// Đơn người khác gửi tới mình ⇒ mở bằng mã lấy hàng (`/api/iot/unlock-with-code`).
  final bool isReceiver;
  final String? pin;
  final int? boxNumber;
}

/// Kết quả đối chiếu tem ô với đơn của khách.
class BoxStickerMatch {
  const BoxStickerMatch({this.order, this.sameLocker});

  /// Đơn dùng đúng ô vừa quét.
  final BoxStickerOrder? order;

  /// Không có đơn ở ô này nhưng có đơn ở ô khác của cùng tủ.
  final BoxStickerOrder? sameLocker;
}

/// Tìm đơn của khách ứng với tem vừa quét. Chỉ chọn đơn khách CÓ THỂ mở ở bước hiện tại (cùng luật với nút
/// "Mở ô" của đơn); chưa thanh toán, quá hạn… thì vẫn chọn để server trả đúng lý do.
/// Ô của đơn = `receiveBoxId ?? sendBoxId`, tủ = `lockerId` — y như server (`BleOrderAccessService`).
BoxStickerMatch matchBoxSticker(
  LockerBoxQr qr, {
  required List<Map<String, dynamic>> myOrders,
  required List<ReceiverOrder> incoming,
}) {
  final candidates = <BoxStickerOrder>[
    for (final o in myOrders)
      if (_int(o['lockerId']) == qr.lockerId) ?_fromOwn(o),
    for (final o in incoming)
      if (o.lockerId == qr.lockerId) ?_fromIncoming(o),
  ];
  for (final c in candidates) {
    if (c.boxId == qr.boxId) return BoxStickerMatch(order: c);
  }
  return BoxStickerMatch(
    sameLocker: candidates.isEmpty ? null : candidates.first,
  );
}

BoxStickerOrder? _fromOwn(Map<String, dynamic> o) {
  final id = _int(o['id']);
  final boxId = _int(o['receiveBoxId'] ?? o['sendBoxId']);
  final purpose = _ownPurpose(o);
  if (id == null || boxId == null || purpose == null) return null;
  final code = _text(o['orderCode']);
  return BoxStickerOrder(
    orderId: id,
    code: code == null ? '#$id' : '#$code',
    boxId: boxId,
    purpose: purpose,
    isReceiver: false,
    pin: _text(o['pinCode']),
  );
}

/// `null` = chủ đơn không mở được ô ở bước này.
BoxStickerPurpose? _ownPurpose(Map<String, dynamic> o) {
  final status = _upper(o['status']);
  final type = _upper(o['type']);
  final rental = type == 'RENTAL';
  final drone = type == 'DRONE_DELIVERY';
  switch (status) {
    case 'INITIALIZED':
      // Đơn drone không bỏ hàng qua tủ bằng mã.
      return drone ? null : BoxStickerPurpose.drop;
    case 'STORING':
      if (rental) return BoxStickerPurpose.rentalAccess;
      // Đơn gửi hàng đã bỏ hàng: mã lấy hàng chỉ của người nhận — người gửi không mở lại được,
      // kể cả đơn tự gửi cũ (F2-G14). Đơn drone giao cho chính mình vẫn lấy được.
      if (type == 'SEND') return null;
      final owner = _int(o['userId']);
      final delegated =
          o['delegatedAt'] != null || _text(o['delegatePhone']) != null;
      if (owner == null || owner != _int(o['receiverId']) || delegated) {
        return null;
      }
      if (drone && _upper(o['deliveryStage']) != 'READY_FOR_PICKUP') return null;
      return BoxStickerPurpose.pickup;
    case 'RETURNED':
      return rental ? BoxStickerPurpose.rentalAccess : BoxStickerPurpose.pickup;
    default:
      return null;
  }
}

BoxStickerOrder? _fromIncoming(ReceiverOrder o) {
  final boxId = o.boxId;
  if (boxId == null || !o.canUnlockWithCode) return null;
  return BoxStickerOrder(
    orderId: o.id,
    code: o.displayCode,
    boxId: boxId,
    purpose: BoxStickerPurpose.pickup,
    isReceiver: true,
    pin: o.pickupPin,
    boxNumber: o.boxNumber,
  );
}
