import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';

/// Ai đang xem màn theo dõi đơn drone. Server kiểm quyền mọi thao tác
/// (`ORDER_FORBIDDEN`); app chỉ ẩn nút không dành cho người đang xem.
enum DroneViewerRole {
  /// Người đặt đơn (`userId`).
  booker,

  /// Người nhận có tài khoản Lock.R (`receiverUserId`), không phải người đặt.
  receiver,

  /// Không khớp ai (vd. được chia sẻ link) — chỉ xem.
  other,
}

/// Xác định vai trò của [currentUserId] với đơn. Server cũ chưa trả `userId`
/// thì không phân biệt được ⇒ coi như người đặt (hành vi cũ; server vẫn chặn).
DroneViewerRole droneViewerRole(DroneDeliveryStatus status, int? currentUserId) {
  final booker = status.userId;
  if (booker == null) return DroneViewerRole.booker;
  if (currentUserId == null) return DroneViewerRole.other;
  if (booker == currentUserId) return DroneViewerRole.booker;
  if (status.receiverUserId == currentUserId) return DroneViewerRole.receiver;
  return DroneViewerRole.other;
}

/// Người đặt cũng là người nhận: không ghi người nhận khác, hoặc người nhận
/// chính là tài khoản người đặt.
bool droneBookerReceivesSelf(DroneDeliveryStatus status) {
  final receiver = status.receiverUserId;
  if (receiver != null) return receiver == status.userId;
  final phone = (status.receiverPhone ?? '').trim();
  if (phone.isEmpty) return true;
  final receiverDigits = _normalizePhone(phone);
  // So với cả SĐT tài khoản người đặt lẫn SĐT người gửi ghi trên đơn (F1-G22).
  return [status.customerPhone, status.senderPhone].any(
    (p) => (p ?? '').trim().isNotEmpty && _normalizePhone(p!) == receiverDigits,
  );
}

/// F1-G21 — người đang xem có phải người sẽ ra tủ lấy hàng không: người nhận,
/// hoặc người đặt tự nhận. Chỉ người này thấy lời nhắc "Drone sắp đến nơi".
bool droneViewerPicksUp(DroneDeliveryStatus status, int? currentUserId) {
  switch (droneViewerRole(status, currentUserId)) {
    case DroneViewerRole.receiver:
      return true;
    case DroneViewerRole.booker:
      return droneBookerReceivesSelf(status);
    case DroneViewerRole.other:
      return false;
  }
}

/// So số điện thoại bỏ khoảng trắng / dấu, đầu "84" coi như "0" (khớp server).
String _normalizePhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.startsWith('84') ? '0${digits.substring(2)}' : digits;
}

/// Nút "Nhận hàng" ở chặng sẵn sàng nhận dẫn tới đâu.
enum DronePickupAction {
  /// Không có nút.
  none,

  /// Người đặt tự nhận: mở chi tiết đơn (mã PIN, mở ô) trong "Đơn hàng".
  bookerOrder,

  /// Người đặt gửi cho người khác: xem chi tiết đơn (mã đã gửi cho người nhận).
  bookerOrderForOther,

  /// Người nhận: lấy mã PIN từ `GET /api/orders/incoming`.
  receiverPin,
}

/// F1-G23 — đơn quá hạn lấy tại tủ, đồ đã chuyển về quầy (`EXPIRED`): làm như đơn gửi tủ. Người đặt mở trang
/// "Nhận đồ tại quầy" (tình trạng, bản đồ, thanh toán số còn thiếu); người nhận chỉ được dẫn tới quầy — không đọc
/// được đơn của người đặt (`GET /api/orders/{id}` chỉ cho chủ đơn). Quầy trao cho người gửi hoặc người nhận.
enum DroneCounterView {
  /// Đơn chưa chuyển về quầy, hoặc người xem không liên quan.
  none,

  /// Người đặt: nút "Nhận đồ tại quầy".
  booker,

  /// Người nhận có tài khoản: lời dẫn tới quầy.
  receiver,
}

/// Thao tác khách được thấy trên màn theo dõi, theo vai trò và trạng thái đơn.
class DroneCustomerActions {
  const DroneCustomerActions({
    required this.canPay,
    required this.canDeclineSurcharge,
    required this.canConfirmDrop,
    required this.canCancel,
    required this.pickup,
    this.counter = DroneCounterView.none,
  });

  factory DroneCustomerActions.of(
    DroneDeliveryStatus status,
    DroneViewerRole role,
  ) {
    final booker = role == DroneViewerRole.booker;
    final ready = status.stage == DroneDeliveryStage.readyForPickup;
    final DronePickupAction pickup;
    if (!ready) {
      pickup = DronePickupAction.none;
    } else if (booker) {
      pickup = droneBookerReceivesSelf(status)
          ? DronePickupAction.bookerOrder
          : DronePickupAction.bookerOrderForOther;
    } else if (role == DroneViewerRole.receiver) {
      pickup = DronePickupAction.receiverPin;
    } else {
      pickup = DronePickupAction.none;
    }
    return DroneCustomerActions(
      canPay:
          booker &&
          (status.needsPaymentBeforeDispatch || status.needsSurchargePayment),
      canDeclineSurcharge: booker && status.needsSurchargePayment,
      canConfirmDrop: booker && status.needsParcelDrop,
      canCancel: booker && status.canCustomerCancel,
      pickup: pickup,
      counter: status.stage != DroneDeliveryStage.expired
          ? DroneCounterView.none
          : switch (role) {
              DroneViewerRole.booker => DroneCounterView.booker,
              DroneViewerRole.receiver => DroneCounterView.receiver,
              DroneViewerRole.other => DroneCounterView.none,
            },
    );
  }

  final bool canPay;
  final bool canDeclineSurcharge;
  final bool canConfirmDrop;
  final bool canCancel;
  final DronePickupAction pickup;
  final DroneCounterView counter;
}
