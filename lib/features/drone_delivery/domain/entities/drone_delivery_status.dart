import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Trạng thái một chuyến giao hàng bằng drone — read model chung cho khách,
/// điều phối viên và admin (`DroneDeliveryOrderResponse` của order-service).
///
/// Mirror `DispatchStatusEntity` của logistics_send: giữ `status` dạng chuỗi
/// thô từ backend, đồng thời expose [stage] đã parse để UI vẽ timeline.
class DroneDeliveryStatus {
  /// Chặng hiệu lực: `deliveryStage`, hoặc trạng thái đơn khi đơn đã kết thúc
  /// (COMPLETED / CANCELED / EXPIRED) — xem `DroneDeliveryResponse.toEntity`.
  final String status;
  final String? deliveryId;
  final String? orderId;
  final String? orderCode;
  final String? droneCode;
  final int? droneUnitId;
  final int? etaMinutes;
  final DateTime? updatedAt;
  final String? orderStatus;
  final String? paymentStatus;
  final String? missionStatus;
  final String? fulfillmentMode;

  /// Người đặt đơn (`userId`) và người nhận có tài khoản (`receiverUserId`) —
  /// app dùng để chỉ cho người đặt thấy thao tác trả phí/huỷ/bỏ kiện, còn người
  /// nhận thấy nút nhận hàng. Null với server cũ chưa trả.
  final int? userId;
  final int? receiverUserId;

  /// Backend đang có nguồn vị trí trực tiếp cho đơn này (đơn DEMO đang bay, hoặc drone
  /// thật còn gửi telemetry); null với server cũ chưa trả field này.
  final bool? liveTracking;

  /// Vị trí hiện tại dùng chung cho khách, admin và KTV. Backend có thể trả
  /// null cho tới khi telemetry được nối vào read model trạng thái đơn.
  final double? currentLatitude;
  final double? currentLongitude;
  final double? totalPrice;

  /// Phí thu thêm vì đội bay cân kiện nặng hơn khối lượng khai báo; null khi không lệch.
  final double? weightSurcharge;

  /// Phần còn phải trả (tổng hiện tại trừ phần đã trả); null với server cũ.
  final double? amountDue;

  /// Phí gốc trước giảm giá / điểm thưởng (đã gồm phụ thu cân lệch); null với server cũ.
  /// totalPrice = max(originalPrice − discount − pointsDiscount, 0).
  final double? originalPrice;
  final double? discount;
  final String? promotionCode;
  final int? pointsUsed;
  final double? pointsDiscount;
  final int? sourceLockerId;
  final int? destinationLockerId;
  final int? reservedBoxId;

  /// Số ô in trên tủ nhận. Người dùng chỉ thấy số này, không thấy id nội bộ.
  final int? reservedBoxNumber;

  /// Ô DRONE tạm giữ cho drone đang đỗ ở tủ bay; không phải ô để gửi kiện.
  /// Thường null với đơn lấy hàng tận nhà.
  final int? sourceBoxNumber;
  final String? description;
  final int? expectedWeightGrams;
  final int? payloadWeightGrams;
  final String? sealCode;
  final String? loadingNote;

  /// Ba mục checklist nạp hàng; null khi chưa xác nhận nạp.
  final bool? parcelMatched;
  final bool? payloadSecured;
  final bool? compartmentLocked;
  final String? customerName;
  final String? customerPhone;
  final String? receiverName;
  final String? receiverPhone;
  final int? assignedByUserId;
  final String? assignedByName;
  final int? loadedByUserId;
  final String? loadedByName;
  final int? cancelReason;
  final String? cancelNote;
  final DateTime? createdAt;
  final DateTime? paidAt;

  /// Lần thanh toán thành công gần nhất: phương thức, mã tham chiếu Lock.R và mã
  /// giao dịch phía cổng/ngân hàng (null với ví Lock.R, tiền mặt).
  final String? paymentMethod;
  final String? paymentReference;
  final String? paymentTransactionId;

  /// Thời điểm điều phối viên tiếp nhận (= lúc tạo mission).
  final DateTime? acceptedAt;
  final DateTime? loadedAt;
  final DateTime? readyToLaunchAt;
  final DateTime? launchingAt;
  final DateTime? pickupDeadline;
  final DateTime? completedAt;
  final DroneLockerPoint? sourceLocker;
  final DroneLockerPoint? destinationLocker;

  /// Khai báo kiện lúc đặt đơn; kích thước và giá trị khai báo có thể null.
  final String? parcelCategory;
  final int? parcelLengthCm;
  final int? parcelWidthCm;
  final int? parcelHeightCm;
  final double? declaredValue;
  final bool? fragile;

  /// Khoảng cách đường chim bay tủ gửi → tủ nhận (mét).
  final int? routeDistanceMeters;

  /// Người gửi xác nhận đã bỏ kiện vào ô gửi; null ⇒ đội bay chưa tiếp nhận được.
  final DateTime? parcelDroppedAt;

  /// Đơn đã đóng mà kiện chưa được trả cho người gửi. Null với server cũ chưa
  /// theo dõi việc bàn giao kiện.
  final bool? parcelReturnPending;

  /// `SOURCE_BOX` | `FLIGHT_TEAM` khi kiện đang chờ trả.
  final String? parcelHeldAt;
  final DateTime? parcelReturnedAt;
  final String? parcelReturnNote;

  /// Tài khoản đã đặt đơn (người gửi). Người nhận có tài khoản cũng xem được hành
  /// trình nhưng không được thao tác thay người gửi.
  final int? senderUserId;

  /// Lấy hàng tận nhà; null với đơn cũ (người gửi tự gửi kiện vào ô tại tủ bay).
  final DronePickupInfo? pickup;
  final String? senderName;
  final String? senderPhone;
  final String? senderEmail;
  final String? receiverEmail;

  /// Đơn đang gặp sự cố nhưng chưa kết thúc; null khi không bị chặn.
  final DroneIncidentLink? block;

  /// Đơn đã kết thúc "giao không hoàn tất"; null với đơn khác.
  final DroneIncidentLink? failure;

  /// Mốc hành trình, mới nhất trước.
  final List<DroneJourneyEvent> journeyEvents;

  /// F1-G19/F1-G21 — chặng drone bay về trạm sau khi thả hàng; null khi chưa thả
  /// hàng, đơn cũ, hoặc (với khách) chặng về đã đóng.
  final DroneReturnInfo? returnFlight;

  const DroneDeliveryStatus({
    required this.status,
    this.deliveryId,
    this.orderId,
    this.orderCode,
    this.droneCode,
    this.droneUnitId,
    this.etaMinutes,
    this.updatedAt,
    this.orderStatus,
    this.paymentStatus,
    this.missionStatus,
    this.fulfillmentMode,
    this.userId,
    this.receiverUserId,
    this.liveTracking,
    this.currentLatitude,
    this.currentLongitude,
    this.totalPrice,
    this.weightSurcharge,
    this.amountDue,
    this.originalPrice,
    this.discount,
    this.promotionCode,
    this.pointsUsed,
    this.pointsDiscount,
    this.sourceLockerId,
    this.destinationLockerId,
    this.reservedBoxId,
    this.reservedBoxNumber,
    this.sourceBoxNumber,
    this.description,
    this.expectedWeightGrams,
    this.payloadWeightGrams,
    this.sealCode,
    this.loadingNote,
    this.parcelMatched,
    this.payloadSecured,
    this.compartmentLocked,
    this.customerName,
    this.customerPhone,
    this.receiverName,
    this.receiverPhone,
    this.assignedByUserId,
    this.assignedByName,
    this.loadedByUserId,
    this.loadedByName,
    this.cancelReason,
    this.cancelNote,
    this.createdAt,
    this.paidAt,
    this.paymentMethod,
    this.paymentReference,
    this.paymentTransactionId,
    this.acceptedAt,
    this.loadedAt,
    this.readyToLaunchAt,
    this.launchingAt,
    this.pickupDeadline,
    this.completedAt,
    this.sourceLocker,
    this.destinationLocker,
    this.parcelCategory,
    this.parcelLengthCm,
    this.parcelWidthCm,
    this.parcelHeightCm,
    this.declaredValue,
    this.fragile,
    this.routeDistanceMeters,
    this.parcelDroppedAt,
    this.parcelReturnPending,
    this.parcelHeldAt,
    this.parcelReturnedAt,
    this.parcelReturnNote,
    this.senderUserId,
    this.pickup,
    this.senderName,
    this.senderPhone,
    this.senderEmail,
    this.receiverEmail,
    this.block,
    this.failure,
    this.journeyEvents = const [],
    this.returnFlight,
  });

  /// Drone đã thả hàng và đang bay về trạm (kể cả quá hạn chưa ai xác nhận).
  bool get droneReturning => returnFlight?.isReturning ?? false;

  /// Drone đã về và đậu ở trạm.
  bool get droneReturned => returnFlight?.isReturned ?? false;

  /// Mốc timeline suy ra từ `status` (không phân biệt hoa thường).
  DroneDeliveryStage get stage => DroneDeliveryStage.fromRaw(status);

  /// Mốc mới nhất trong nhật ký — thời điểm chặng hiện tại bắt đầu.
  bool get isPaid => (paymentStatus ?? '').toUpperCase() == 'PAID';

  /// Đơn còn chờ đội bay nhưng chưa trả tiền — đội bay không tiếp nhận được.
  bool get needsPaymentBeforeDispatch =>
      stage == DroneDeliveryStage.awaitingDispatch && !isPaid;

  /// Đội bay đã nạp hàng nhưng kiện nặng hơn khai báo: khách phải trả phần chênh thì
  /// drone mới được phóng (`DRONE_SURCHARGE_UNPAID`).
  bool get needsSurchargePayment =>
      (stage == DroneDeliveryStage.accepted &&
          !isPaid &&
          (weightSurcharge ?? 0) > 0) ||
      needsPickupSurchargePayment;

  /// F1-G15: kỹ thuật viên cân kiện tại nhà người gửi nặng hơn khai báo — người gửi trả phần chênh
  /// bằng QR thì kỹ thuật viên mới nhận kiện; hoặc bớt hàng để cân lại, hoặc không đồng ý (đơn đóng,
  /// hoàn đủ).
  bool get needsPickupSurchargePayment =>
      stage == DroneDeliveryStage.pickupAssigned &&
      !isPaid &&
      (pickup?.weightSurcharge ?? 0) > 0;

  /// Đơn đã trả tiền nhưng người gửi chưa xác nhận bỏ kiện vào ô gửi — đội bay
  /// chưa tiếp nhận được (`DRONE_PARCEL_NOT_DROPPED`). Server cũ không theo dõi
  /// mốc này ([parcelReturnPending] null) thì không nhắc.
  bool get needsParcelDrop =>
      pickup == null &&
      parcelReturnPending != null &&
      stage == DroneDeliveryStage.awaitingDispatch &&
      isPaid &&
      parcelDroppedAt == null;

  /// Số tiền khách cần trả lúc này.
  double? get payableAmount => (amountDue ?? 0) > 0
      ? amountDue
      : needsPickupSurchargePayment
      ? pickup?.weightSurcharge
      : (needsSurchargePayment ? weightSurcharge : totalPrice);

  /// Người đặt chỉ huỷ được khi đội bay chưa tiếp nhận (khớp
  /// `OrderService.assertDroneCancelable`); sau đó chỉ đội bay huỷ được.
  /// Đơn lấy hàng tận nhà: huỷ được tới khi kỹ thuật viên đã cầm kiện.
  bool get canCustomerCancel =>
      stage == DroneDeliveryStage.awaitingDispatch ||
      stage == DroneDeliveryStage.pickupAssigned;

  /// Người đang xem có phải người đặt đơn không. Không biết (server cũ, chưa đăng
  /// nhập) thì coi như phải, để không giấu thao tác của người gửi.
  bool isSender(int? viewerUserId) =>
      senderUserId == null ||
      viewerUserId == null ||
      senderUserId == viewerUserId;

  DateTime? get stageChangedAt =>
      journeyEvents.isEmpty ? updatedAt : journeyEvents.first.occurredAt;

  /// Lần ĐẦU nhật ký đạt chặng [rawStage] (nhật ký xếp mới nhất trước).
  DateTime? firstReachedAt(String rawStage) {
    final wanted = rawStage.toUpperCase();
    for (final event in journeyEvents.reversed) {
      if (event.toStage.toUpperCase() == wanted && !event.isPickupCodeSent) {
        return event.occurredAt;
      }
    }
    return null;
  }

  /// Gửi hàng: lúc drone rời trạm, chưa có thì lúc khởi phóng.
  DateTime? get sentAt => firstReachedAt('DEPARTED') ?? launchingAt;

  /// Hàng vào ô tủ nhận.
  DateTime? get depositedAt => firstReachedAt('READY_FOR_PICKUP');

  /// Dòng nhật ký hệ thống ghi đã gửi (hoặc chưa gửi được) mã nhận hàng.
  DroneJourneyEvent? get pickupCodeEvent {
    for (final event in journeyEvents) {
      if (event.isPickupCodeSent) return event;
    }
    return null;
  }
}

class DroneLockerPoint {
  const DroneLockerPoint({
    required this.id,
    this.code,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String? code;
  final String? name;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// Tên hiển thị: tên tủ, kèm mã tủ nếu có; không có gì thì rơi về `Tủ #id`.
  String get displayName {
    final n = (name ?? '').trim();
    final c = (code ?? '').trim();
    if (n.isNotEmpty && c.isNotEmpty) return '$n ($c)';
    if (n.isNotEmpty) return n;
    if (c.isNotEmpty) return c;
    return L10n.current.lockerHash(id);
  }

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Có đủ thông tin để mở chỉ đường (toạ độ hoặc địa chỉ).
  bool get canNavigate => hasCoordinates || (address ?? '').trim().isNotEmpty;
}

class DroneJourneyEvent {
  const DroneJourneyEvent({
    this.id,
    this.fromStage,
    required this.toStage,
    this.actorUserId,
    this.actorName,
    this.note,
    this.occurredAt,
    this.latitude,
    this.longitude,
    this.locationSource,
  });

  final int? id;
  final String? fromStage;
  final String toStage;
  final int? actorUserId;
  final String? actorName;
  final String? note;
  final DateTime? occurredAt;

  /// Vị trí của kiện lúc ghi mốc — backend ghi một lần, khách/KTV/admin thấy cùng số.
  /// Null ở mốc cũ hoặc khi không có số đo (drone thật mất tín hiệu).
  final double? latitude;
  final double? longitude;

  /// PICKUP_ADDRESS | TECHNICIAN | SOURCE_LOCKER | DRONE | DRONE_SIMULATED | DESTINATION_LOCKER
  final String? locationSource;

  bool get hasLocation => latitude != null && longitude != null;

  /// Backend ghi việc gửi mã nhận hàng thành dòng READY_FOR_PICKUP → READY_FOR_PICKUP.
  bool get isPickupCodeSent =>
      (fromStage ?? '').toUpperCase() == 'READY_FOR_PICKUP' &&
      toStage.toUpperCase() == 'READY_FOR_PICKUP';

  /// F1-G21 — mốc chặng drone bay về trạm (bắt đầu về / đã về / quá hạn / đóng).
  bool get isDroneReturn => toStage.toUpperCase() == droneReturnStage;

  static const droneReturnStage = 'DRONE_RETURN';
}

/// Chặng drone bay về trạm (`DroneReturnView` của order-service). Khách chỉ nhận
/// trạng thái, trạm và giờ — hạn về, người xác nhận… chỉ đội bay/admin thấy.
class DroneReturnInfo {
  const DroneReturnInfo({
    required this.status,
    this.confirmable = false,
    this.stationLockerId,
    this.stationName,
    this.stationLatitude,
    this.stationLongitude,
    this.startedAt,
    this.deadlineAt,
    this.returnedAt,
  });

  /// RETURNING | OVERDUE | RETURNED | CLOSED.
  final String status;
  final bool confirmable;
  final int? stationLockerId;
  final String? stationName;
  final double? stationLatitude;
  final double? stationLongitude;
  final DateTime? startedAt;
  final DateTime? deadlineAt;
  final DateTime? returnedAt;

  String get _status => status.toUpperCase();
  bool get isReturning => _status == 'RETURNING' || _status == 'OVERDUE';
  bool get isReturned => _status == 'RETURNED';
  bool get hasStationCoordinates =>
      stationLatitude != null && stationLongitude != null;
}

/// Việc lấy hàng tận nhà của một đơn drone (`DronePickupView` của order-service).
class DronePickupInfo {
  const DronePickupInfo({
    this.status,
    this.address,
    this.latitude,
    this.longitude,
    this.note,
    this.distanceToSourceLockerMeters,
    this.technicianId,
    this.technicianName,
    this.technicianPhone,
    this.technicianDistanceMeters,
    this.offerExpiresAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.pickupCode,
    this.failureReason,
    this.failureNote,
    this.technicianNote,
    this.pickupPhotoUrl,
    this.pickupPhotoCapturedAt,
    this.weighedGrams,
    this.weighCount,
    this.scalePhotoUrl,
    this.weightSurcharge,
    this.signerName,
    this.signatureUrl,
    this.anomalies = const [],
  });

  /// SEARCHING | OFFERED | ACCEPTED | PICKED_UP | FAILED | CANCELED; null khi đơn
  /// chưa thanh toán.
  final String? status;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// Chỉ dẫn của người gửi cho kỹ thuật viên.
  final String? note;
  final int? distanceToSourceLockerMeters;
  final int? technicianId;
  final String? technicianName;
  final String? technicianPhone;

  /// Kỹ thuật viên → điểm lấy hàng lúc được mời.
  final int? technicianDistanceMeters;

  /// Hạn kỹ thuật viên trả lời lời mời.
  final DateTime? offerExpiresAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;

  /// Mã người gửi đọc cho kỹ thuật viên khi giao kiện. Server chỉ trả cho người gửi.
  final String? pickupCode;
  final String? failureReason;
  final String? failureNote;
  final String? technicianNote;
  final String? pickupPhotoUrl;
  final DateTime? pickupPhotoCapturedAt;

  /// F1-G15 — kỹ thuật viên cân kiện tại nhà người gửi (lần gần nhất) và ảnh kiện trên cân.
  final int? weighedGrams;
  final int? weighCount;
  final String? scalePhotoUrl;

  /// Phụ phí cân lệch tính lúc cân tại nhà; null khi không lệch.
  final double? weightSurcharge;

  /// Người giao kiện ký xác nhận.
  final String? signerName;
  final String? signatureUrl;

  /// Mã điểm bất thường KTV ghi lúc nhận kiện (BOX_DENTED, WET…).
  final List<String> anomalies;

  String get _status => (status ?? '').toUpperCase();
  bool get isSearching => _status == 'SEARCHING';
  bool get isOffered => _status == 'OFFERED';
  bool get isAccepted => _status == 'ACCEPTED';
  bool get isPickedUp => _status == 'PICKED_UP';
}

/// Lý do và phiếu sự cố gắn với một đơn đang bị chặn hoặc đã giao không hoàn tất.
class DroneIncidentLink {
  const DroneIncidentLink({
    required this.reason,
    this.reasonLabel,
    this.ticketId,
    this.note,
    this.at,
    this.autoCloseAt,
  });

  final String reason;
  final String? reasonLabel;

  /// Phiếu sự cố của đội kỹ thuật; null khi không xác định được phiếu.
  final int? ticketId;
  final String? note;
  final DateTime? at;

  /// Đơn đang bị chặn sẽ tự kết thúc lúc này nếu chưa ai xử lý.
  final DateTime? autoCloseAt;
}
