/// Phiếu sự cố giao hàng drone (INC-…) phía khách — dùng chung cho thẻ đơn, chi tiết đơn,
/// "Báo cáo sự cố" và màn theo dõi drone, theo cùng cách hiển thị phiếu sự cố tủ (RPT-…):
///
/// - [droneIncidentCustomerSummary]: câu tình trạng cho khách ("Đơn của bạn đang được giao lại
///   ORD-…", "Đã bồi thường 150.000đ"…) tính từ các trạng thái của sự cố và đơn giao lại.
/// - [DroneIncidentOrderBanner]: dải cảnh báo trên đơn gặp sự cố và trên đơn giao lại.
/// - [DroneIncidentDetailSheet]: hồ sơ phiếu (tiến trình, đơn liên quan, nhật ký, phương án) với
///   liên kết sang đơn gốc / đơn giao lại / theo dõi drone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_incident_labels.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/customer_drone_incident_card.dart';

/// Nhóm trạng thái phiếu cho bộ lọc "Báo cáo sự cố" (cùng nhóm với phiếu tủ).
abstract final class DroneIncidentBucket {
  /// Vừa ghi nhận, chưa có KTV nhận việc thu hồi.
  static const open = 'OPEN';
  static const inProgress = 'IN_PROGRESS';

  /// Lock.R đã gửi phương án, chờ khách (người gửi) đồng ý / xin xem xét.
  static const awaitingYou = 'AWAITING_YOU';
  static const resolved = 'RESOLVED';
}

enum DroneIncidentTone { danger, warning, info, success }

class DroneIncidentCustomerSummary {
  const DroneIncidentCustomerSummary({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.bucket,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final DroneIncidentTone tone;

  /// Một trong [DroneIncidentBucket].
  final String bucket;
  final IconData icon;

  ({Color bg, Color border, Color fg}) get colors => droneIncidentToneColors(tone);
}

({Color bg, Color border, Color fg}) droneIncidentToneColors(DroneIncidentTone tone) =>
    switch (tone) {
      DroneIncidentTone.danger => (
        bg: const Color(0xFFFEF2F2),
        border: const Color(0xFFFCA5A5),
        fg: const Color(0xFFDC2626),
      ),
      DroneIncidentTone.warning => (
        bg: const Color(0xFFFFF7ED),
        border: const Color(0xFFFED7AA),
        fg: const Color(0xFFC2410C),
      ),
      DroneIncidentTone.info => (
        bg: const Color(0xFFEFF6FF),
        border: const Color(0xFFBFDBFE),
        fg: const Color(0xFF1D4ED8),
      ),
      DroneIncidentTone.success => (
        bg: const Color(0xFFF0FDF4),
        border: const Color(0xFFBBF7D0),
        fg: const Color(0xFF15803D),
      ),
    };

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}'.trim());

String _up(Object? v) => '${v ?? ''}'.trim().toUpperCase();

String? _text(Object? v) {
  final s = '${v ?? ''}'.trim();
  return s.isEmpty || s == 'null' ? null : s;
}

bool droneIncidentClosed(Map incident) =>
    const {'RESOLVED', 'CLOSED'}.contains(_up(incident['status']));

bool droneIncidentIsStall(Map incident) => _up(incident['incidentKind']) == 'DRONE_STALLED';

/// "Sự cố rơi kiện" / "Drone dừng bất thường".
String droneIncidentKindLabel(Map incident) => droneIncidentIsStall(incident)
    ? L10n.current.dicKindStall
    : L10n.current.dicKindDrop;

/// Mã phiếu hiển thị: `INC-…`, server cũ chưa có mã thì `#id`.
String droneIncidentCode(Map incident) =>
    _text(incident['incidentCode']) ?? '#${incident['id'] ?? ''}';

/// Mã đơn giao lại; server cũ chưa trả mã thì `#id`; null khi chưa có đơn giao lại.
String? droneIncidentRedeliveryCode(Map incident) {
  final code = _text(incident['redeliveryOrderCode']);
  if (code != null) return code;
  final id = _int(incident['redeliveryOrderId']);
  return id == null ? null : '#$id';
}

/// Đơn [orderId] là đơn giao lại của sự cố (không phải đơn gặp sự cố).
bool isDroneRedeliveryOrder(Map incident, int? orderId) =>
    orderId != null && _int(incident['redeliveryOrderId']) == orderId;

/// Phương án mới nhất theo `version` (server cũ: `proposalVersion`).
Map? latestDroneProposal(Map incident) {
  final proposals = (incident['proposals'] as List?)?.whereType<Map>() ?? const <Map>[];
  Map? latest;
  var best = -1;
  for (final p in proposals) {
    final v = _int(p['version'] ?? p['proposalVersion']) ?? 0;
    if (latest == null || v >= best) {
      latest = p;
      best = v;
    }
  }
  return latest;
}

String formatDroneIncidentMoney(num amount) =>
    '${NumberFormat.decimalPattern('vi_VN').format(amount)}đ';

/// "Giao lại miễn phí · Bồi thường 150.000đ · hoàn phí giao".
String droneProposalText(Map proposal) {
  final amount = (proposal['compensationAmount'] as num?)?.toDouble() ?? 0;
  final parts = <String>[
    droneResolutionTypeLabel(proposal['resolutionType']),
    if (amount > 0) L10n.current.cdiCompensation(formatDroneIncidentMoney(amount)),
    // "Giao lại miễn phí" đã là tên loại phương án ⇒ không lặp lại.
    if (proposal['redeliveryOffered'] == true &&
        proposal['resolutionType'] != 'FREE_REDELIVERY')
      L10n.current.cdiFreeRedelivery,
    if (proposal['refundShippingFee'] == true) L10n.current.cdiRefundShipping,
  ];
  return parts.join(' · ');
}

/// Số tiền bồi thường của phương án mới nhất (null / 0 ⇒ không có bồi thường).
num? _compensationAmount(Map incident) {
  final amount = latestDroneProposal(incident)?['compensationAmount'];
  return amount is num && amount > 0 ? amount : null;
}

/// KTV đã gửi kết quả tìm kiện mà admin chưa xác minh: chưa báo khách "tìm thấy / không thấy".
bool _resultVerified(Map incident) {
  final rec = _up(incident['recoveryStatus']);
  final parcel = _up(incident['parcelStatus']);
  final status = _up(incident['status']);
  return const {'VERIFIED', 'CLOSED'}.contains(rec) ||
      const {'RETURNED_TO_HUB', 'TRANSFERRED_TO_STORAGE', 'REDELIVERY_PENDING', 'REDELIVERED', 'LOST', 'COMPENSATED'}
          .contains(parcel) ||
      const {'RESOLUTION_PROPOSED', 'AWAITING_CUSTOMER_RESPONSE', 'RESOLUTION_IN_PROGRESS', 'DISPUTED', 'RESOLVED', 'CLOSED'}
          .contains(status);
}

/// Kết quả tìm kiện đã xác minh: true tìm thấy, false không thấy / không thu hồi được, null chưa có.
bool? droneIncidentParcelFound(Map incident) {
  if (!_resultVerified(incident)) return null;
  final outcome = _up(incident['recoveryOutcome']);
  final parcel = _up(incident['parcelStatus']);
  if (outcome == 'FOUND') return true;
  if (outcome == 'NOT_FOUND' || outcome == 'UNSAFE' || parcel == 'LOST') return false;
  if (const {'FOUND', 'RECOVERED', 'RETURNED_TO_HUB', 'DAMAGED', 'REDELIVERED', 'REDELIVERY_PENDING'}
      .contains(parcel)) {
    return true;
  }
  return null;
}

/// Khoản bồi thường đã được đồng ý và đang trên đường chuyển (chưa PAID, chưa lỗi).
const _compensationOpen = {'AWAITING_APPROVAL', 'PAYMENT_PENDING', 'PROCESSING'};

bool _redeliveryDone(Map incident) =>
    _up(incident['redeliveryStatus']) == 'COMPLETED' ||
    _up(incident['redeliveryOrderStatus']) == 'COMPLETED' ||
    _up(incident['parcelStatus']) == 'REDELIVERED';

/// Đơn giao lại đã tới tủ, chờ người nhận lấy.
bool _redeliveryArrived(Map incident) =>
    const {'STORING', 'RETURNED'}.contains(_up(incident['redeliveryOrderStatus']));

/// Tình trạng phiếu nói cho khách hiểu, theo đơn đang xem ([forOrderId]: đơn giao lại thì nói
/// "Đơn giao lại cho sự cố INC-…"). [isSender]: chỉ người gửi đồng ý / xin xem xét phương án.
DroneIncidentCustomerSummary droneIncidentCustomerSummary(
  Map incident, {
  int? forOrderId,
  bool isSender = true,
}) {
  final base = _baseSummary(incident, isSender: isSender);
  if (!isDroneRedeliveryOrder(incident, forOrderId)) return base;
  final l = L10n.current;
  final done = _redeliveryDone(incident);
  final oldCode = _text(incident['orderCode']) ?? '#${incident['orderId'] ?? ''}';
  return DroneIncidentCustomerSummary(
    title: l.dicTitleRedeliveryOf(droneIncidentCode(incident)),
    subtitle: done ? l.dicSubRedeliveryOfDone(oldCode) : l.dicSubRedeliveryOf(oldCode),
    tone: done ? DroneIncidentTone.success : DroneIncidentTone.info,
    bucket: base.bucket,
    icon: done ? LucideIcons.circleCheck : LucideIcons.repeat,
  );
}

DroneIncidentCustomerSummary _baseSummary(Map incident, {required bool isSender}) {
  final l = L10n.current;
  final status = _up(incident['status']);
  final rec = _up(incident['recoveryStatus']);
  final comp = _up(incident['compensationStatus']);
  final closed = droneIncidentClosed(incident);
  final latest = latestDroneProposal(incident);
  final proposalStatus = _up(latest?['status']);
  final redeliveryCode = droneIncidentRedeliveryCode(incident);
  final amount = _compensationAmount(incident);
  final amountText = amount == null ? null : formatDroneIncidentMoney(amount);
  final found = droneIncidentParcelFound(incident);
  final techName = _text(incident['recoveryTechnicianName']);
  final station = _text(incident['recoveryStationName']);
  final awaitingYou = proposalStatus == 'AWAITING_CUSTOMER_ACCEPTANCE';
  final noTechYet = const {'', 'OPEN', 'AWAITING_ASSIGNMENT', 'OFFERED'}.contains(rec);

  String bucket() {
    if (closed) return DroneIncidentBucket.resolved;
    if (awaitingYou && isSender) return DroneIncidentBucket.awaitingYou;
    if (noTechYet && found == null && latest == null) return DroneIncidentBucket.open;
    return DroneIncidentBucket.inProgress;
  }

  DroneIncidentCustomerSummary s(
    String title,
    String subtitle,
    DroneIncidentTone tone,
    IconData icon,
  ) =>
      DroneIncidentCustomerSummary(
        title: title,
        subtitle: subtitle,
        tone: tone,
        bucket: bucket(),
        icon: icon,
      );

  // 1. Đơn giao lại: tạo rồi ⇒ "đang được giao lại", tới tủ ⇒ mời lấy, lấy xong ⇒ đã giao lại xong.
  if (redeliveryCode != null && _redeliveryDone(incident)) {
    // Giao xong mà khoản bồi thường kèm theo còn đang chuyển ⇒ phiếu chưa khép, không nói "đã khép lại".
    final String sub;
    if (comp == 'PAYMENT_FAILED') {
      sub = l.dicSubCompensationFailed;
    } else if (_compensationOpen.contains(comp)) {
      sub = amountText == null ? l.dicSubCompensatingNoAmount : l.dicSubCompensating(amountText);
    } else if (!closed) {
      sub = l.dicSubRedeliveredOpen;
    } else if (comp == 'PAID' && amountText != null) {
      sub = l.dicSubRedeliveredWithMoney(amountText);
    } else {
      sub = l.dicSubRedelivered;
    }
    return s(
      l.dicTitleRedelivered(redeliveryCode),
      sub,
      comp == 'PAYMENT_FAILED' ? DroneIncidentTone.warning : DroneIncidentTone.success,
      LucideIcons.circleCheck,
    );
  }
  if (redeliveryCode != null && _up(incident['redeliveryOrderStatus']) != 'CANCELED') {
    if (_redeliveryArrived(incident)) {
      return s(
        l.dicTitleRedeliveryArrived(redeliveryCode),
        l.dicSubRedeliveryArrived,
        DroneIncidentTone.info,
        LucideIcons.packageCheck,
      );
    }
    return s(
      l.dicTitleRedelivering(redeliveryCode),
      l.dicSubRedelivering,
      DroneIncidentTone.info,
      LucideIcons.truck,
    );
  }
  // 2. Bồi thường (mất kiện / kiện hỏng).
  if (comp == 'PAID') {
    return s(
      amountText == null ? l.dicTitleCompensatedNoAmount : l.dicTitleCompensated(amountText),
      l.dicSubCompensated,
      DroneIncidentTone.success,
      LucideIcons.badgeCheck,
    );
  }
  if (closed) {
    return s(l.dicTitleResolved, l.dicSubResolved, DroneIncidentTone.success, LucideIcons.circleCheck);
  }
  if (_compensationOpen.contains(comp)) {
    return s(
      l.dicTitleCompensating,
      amountText == null ? l.dicSubCompensatingNoAmount : l.dicSubCompensating(amountText),
      DroneIncidentTone.info,
      LucideIcons.banknote,
    );
  }
  if (comp == 'PAYMENT_FAILED') {
    return s(l.dicTitleCompensating, l.dicSubCompensationFailed, DroneIncidentTone.warning, LucideIcons.banknote);
  }
  // 3. Phương án.
  if (awaitingYou) {
    return s(
      l.dicTitleProposal,
      isSender ? l.dicSubProposalSender : l.dicSubProposalReceiver,
      DroneIncidentTone.warning,
      LucideIcons.fileQuestion,
    );
  }
  if (status == 'DISPUTED' || proposalStatus == 'DISPUTED') {
    return s(l.dicTitleReview, l.dicSubReview, DroneIncidentTone.warning, LucideIcons.scale);
  }
  if (status == 'RESOLUTION_IN_PROGRESS') {
    return s(l.dicTitleResolving, l.dicSubResolving, DroneIncidentTone.info, LucideIcons.loader);
  }
  // 4. Kết quả tìm kiện (đã xác minh).
  if (found == true) {
    return s(
      l.dicTitleFound,
      station == null ? l.dicSubFound : l.dicSubFoundAt(station),
      DroneIncidentTone.info,
      LucideIcons.packageSearch,
    );
  }
  if (found == false) {
    return s(l.dicTitleNotFound, l.dicSubNotFound, DroneIncidentTone.warning, LucideIcons.packageX);
  }
  // 5. KTV đang đi tìm / vừa gửi kết quả.
  if (rec == 'SUBMITTED') {
    return s(l.dicTitleVerifying, l.dicSubVerifying, DroneIncidentTone.warning, LucideIcons.clipboardCheck);
  }
  if (!noTechYet) {
    return s(
      l.dicTitleSearching,
      techName == null ? l.dicSubSearching : l.dicSubSearchingNamed(techName),
      DroneIncidentTone.warning,
      LucideIcons.searchCheck,
    );
  }
  return s(
    droneIncidentIsStall(incident) ? l.dicTitleStalled : l.dicTitleReported,
    l.dicSubDispatching,
    DroneIncidentTone.danger,
    LucideIcons.triangleAlert,
  );
}

/// Nhãn trạng thái ngắn theo nhóm (dùng cho chip trên thẻ / tiêu đề phiếu).
String droneIncidentBucketLabel(String bucket) => switch (bucket) {
  DroneIncidentBucket.open => L10n.current.mrAwaiting,
  DroneIncidentBucket.awaitingYou => L10n.current.dicStYourTurn,
  DroneIncidentBucket.resolved => L10n.current.stDone,
  _ => L10n.current.stProcessing,
};

({Color bg, Color fg}) droneIncidentBucketColors(String bucket) => switch (bucket) {
  DroneIncidentBucket.open => (bg: const Color(0xFFE0F2FE), fg: const Color(0xFF0284C7)),
  DroneIncidentBucket.awaitingYou => (bg: const Color(0xFFFFEDD5), fg: const Color(0xFFC2410C)),
  DroneIncidentBucket.resolved => (bg: const Color(0xFFDCFCE7), fg: const Color(0xFF15803D)),
  _ => (bg: const Color(0xFFFEF3C7), fg: const Color(0xFFD97706)),
};

/// Ghép sự cố với đơn: theo đơn gặp sự cố (`orderId`) và đơn giao lại (`redeliveryOrderId`).
/// Danh sách server trả mới nhất trước ⇒ giữ phiếu đầu tiên gặp.
Map<int, Map<String, dynamic>> droneIncidentsByOrderId(List<Map<String, dynamic>> incidents) {
  final byOrder = <int, Map<String, dynamic>>{};
  for (final incident in incidents) {
    final orderId = _int(incident['orderId']);
    if (orderId != null) byOrder.putIfAbsent(orderId, () => incident);
    final redeliveryId = _int(incident['redeliveryOrderId']);
    if (redeliveryId != null) byOrder.putIfAbsent(redeliveryId, () => incident);
  }
  return byOrder;
}

String _fmt(Object? value) {
  final parsed = parseServerDateTime(value);
  return parsed == null ? '' : DateFormat('HH:mm dd/MM/yyyy').format(parsed);
}

/// Dải cảnh báo sự cố drone trên thẻ đơn / chi tiết đơn — cùng dáng banner sự cố ô tủ (RPT-…),
/// không có hồ sơ điều chuyển ô.
class DroneIncidentOrderBanner extends StatelessWidget {
  const DroneIncidentOrderBanner({
    super.key,
    required this.incident,
    required this.orderId,
    required this.onViewTicket,
    this.isSender = true,
  });

  final Map<String, dynamic> incident;

  /// Đơn đang hiện banner (đơn gặp sự cố hoặc đơn giao lại).
  final int? orderId;
  final VoidCallback onViewTicket;
  final bool isSender;

  @override
  Widget build(BuildContext context) {
    final summary = droneIncidentCustomerSummary(
      incident,
      forOrderId: orderId,
      isSender: isSender,
    );
    final c = summary.colors;
    return Material(
      key: ValueKey('drone-incident-banner-${incident['id']}'),
      color: c.bg,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewTicket,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(summary.icon, size: 16, color: c.fg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                summary.title,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: c.fg,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: c.fg.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                droneIncidentCode(incident),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: c.fg,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: c.fg.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.fg.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.fg.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.fileText, size: 12, color: c.fg),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          context.l10n.dicViewTicket,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: c.fg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(LucideIcons.chevronRight, size: 13, color: c.fg),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hồ sơ chi tiết phiếu sự cố drone cho khách — cùng bố cục "Hồ sơ chi tiết phiếu sự cố kỹ thuật"
/// của phiếu tủ: tiêu đề + trạng thái, các nhãn, tình trạng hiện tại, đơn liên quan, tiến trình 5 bước,
/// chi tiết thu hồi & phương án (đồng ý / xin xem xét), nhật ký.
class DroneIncidentDetailSheet extends StatefulWidget {
  const DroneIncidentDetailSheet({
    super.key,
    required this.incident,
    this.currentOrderId,
    this.service,
    this.onChanged,
    this.onOpenOrder,
    this.onTrackOrder,
  });

  final Map<String, dynamic> incident;

  /// Đơn đang mở phía sau (chi tiết đơn) ⇒ không hiện nút "Xem đơn" của chính đơn đó.
  final int? currentOrderId;
  final LockerOpsService? service;

  /// Khách phản hồi phương án / phiếu đổi ⇒ trang phía sau tải lại.
  final Future<void> Function()? onChanged;

  /// Mở chi tiết một đơn (mặc định: đóng phiếu rồi mở `/locker/my-orders?orderId=`).
  final void Function(int orderId)? onOpenOrder;

  /// Mở theo dõi drone của đơn giao lại (mặc định `/drone-delivery?orderId=`).
  final void Function(int orderId)? onTrackOrder;

  static Future<void> show(
    BuildContext context, {
    required Map<String, dynamic> incident,
    int? currentOrderId,
    LockerOpsService? service,
    Future<void> Function()? onChanged,
    void Function(int orderId)? onOpenOrder,
    void Function(int orderId)? onTrackOrder,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DroneIncidentDetailSheet(
        incident: incident,
        currentOrderId: currentOrderId,
        service: service,
        onChanged: onChanged,
        onOpenOrder: onOpenOrder,
        onTrackOrder: onTrackOrder,
      ),
    );
  }

  @override
  State<DroneIncidentDetailSheet> createState() => _DroneIncidentDetailSheetState();
}

class _DroneIncidentDetailSheetState extends State<DroneIncidentDetailSheet> {
  late Map<String, dynamic> _incident = widget.incident;
  late final LockerOpsService _service = widget.service ?? LockerOpsService();
  int? _myUserId;
  StreamSubscription<AppEvent>? _eventSub;
  Timer? _eventDebounce;
  Timer? _pollTimer;
  bool _reloading = false;

  static const Duration _pollInterval = Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    TokenService.getUserId().then((id) {
      if (mounted) setState(() => _myUserId = int.tryParse(id ?? ''));
    }).catchError((Object _) {});
    _eventSub = AppEventBus.instance.events.listen(_handleAppEvent);
    // Làm mới ngay khi mở sheet phòng dữ liệu truyền vào đã cũ, và bật vòng dự phòng khi sự cố còn mở.
    unawaited(_reload(notifyParent: false));
    _syncPollTimer();
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _eventDebounce?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  void _syncPollTimer() {
    if (droneIncidentClosed(_incident)) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }
    _pollTimer ??= Timer.periodic(_pollInterval, (_) {
      if (mounted) unawaited(_reload(notifyParent: false));
    });
  }

  void _handleAppEvent(AppEvent event) {
    if (!mounted) return;
    final incidentIdStr = _incident['id']?.toString();
    final orderIdStr = _incident['orderId']?.toString();
    final redeliveryIdStr = _incident['redeliveryOrderId']?.toString();
    final matches = switch (event) {
      DroneIncidentChangedEvent e =>
        (e.incidentId == null && e.orderId == null) ||
            (incidentIdStr != null && e.incidentId == incidentIdStr) ||
            (orderIdStr != null && e.orderId == orderIdStr) ||
            (redeliveryIdStr != null && e.orderId == redeliveryIdStr),
      OrderChangedEvent e =>
        e.orderId == null ||
            (orderIdStr != null && e.orderId == orderIdStr) ||
            (redeliveryIdStr != null && e.orderId == redeliveryIdStr),
      RealtimeResyncEvent _ => true,
      _ => false,
    };
    if (!matches) return;
    _eventDebounce?.cancel();
    _eventDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) unawaited(_reload(notifyParent: true));
    });
  }

  /// Đọc lại chi tiết phiếu để tiêu đề, thẻ tóm tắt, 5 bước tiến trình và nhật ký cập nhật realtime.
  Future<void> _reload({bool notifyParent = true}) async {
    if (_reloading) return;
    _reloading = true;
    try {
      Map<String, dynamic>? fresh;
      final id = int.tryParse('${_incident['id'] ?? ''}');
      if (id != null) {
        try {
          final single = await _service.myDroneIncident(id);
          if (single.isNotEmpty) fresh = single;
        } catch (_) {}
      }
      if (fresh == null) {
        final all = await _service.myDroneIncidents();
        fresh = all.where((i) => '${i['id']}' == '${_incident['id']}').firstOrNull;
      }
      if (fresh != null && mounted) {
        setState(() => _incident = fresh!);
        _syncPollTimer();
      }
    } catch (_) {
    } finally {
      _reloading = false;
    }
    if (notifyParent) {
      await widget.onChanged?.call();
    }
  }

  void _openOrder(int orderId) {
    if (widget.onOpenOrder != null) {
      widget.onOpenOrder!(orderId);
      return;
    }
    final router = GoRouter.maybeOf(context);
    Navigator.of(context).pop();
    router?.push(
      Uri(path: AppRouter.myLockerOrders, queryParameters: {'orderId': '$orderId'}).toString(),
    );
  }

  void _trackOrder(int orderId) {
    if (widget.onTrackOrder != null) {
      widget.onTrackOrder!(orderId);
      return;
    }
    final router = GoRouter.maybeOf(context);
    Navigator.of(context).pop();
    router?.push(
      Uri(path: AppRouter.droneDeliveryTracking, queryParameters: {'orderId': '$orderId'}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = _incident;
    final l = context.l10n;
    final isSender = _myUserId == null || _int(i['customerUserId']) == _myUserId;
    final summary = droneIncidentCustomerSummary(i, forOrderId: widget.currentOrderId, isSender: isSender);
    final bucketColors = droneIncidentBucketColors(summary.bucket);
    final c = summary.colors;
    final orderId = _int(i['orderId']);
    final orderCode = _text(i['orderCode']) ?? '#${orderId ?? ''}';
    final techName = _text(i['recoveryTechnicianName']);
    final createdAt = _fmt(i['createdAt']);
    final resolvedAt = _fmt(i['resolvedAt']);
    final timeline = ((i['timeline'] as List?) ?? const []).whereType<Map>().toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.88,
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${droneIncidentCode(i)} · ${droneIncidentKindLabel(i)}',
                              key: const ValueKey('drone-incident-sheet-title'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: bucketColors.bg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              droneIncidentBucketLabel(summary.bucket),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: bucketColors.fg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.dicSheetSubtitle,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Pill(
                        icon: LucideIcons.drone,
                        text: droneIncidentKindLabel(i),
                        color: const Color(0xFF475569),
                      ),
                      if (createdAt.isNotEmpty)
                        _Pill(icon: Icons.access_time, text: l.dicReportedAt(createdAt)),
                      _Pill(
                        icon: Icons.receipt_long_outlined,
                        text: l.urdOrder(orderCode),
                        color: const Color(0xFF0D9488),
                      ),
                      if (techName != null)
                        _Pill(
                          icon: Icons.engineering_outlined,
                          text: l.dicTech(techName),
                          color: const Color(0xFF0284C7),
                        ),
                      if (resolvedAt.isNotEmpty)
                        _Pill(
                          icon: Icons.check_circle_outline,
                          text: l.urdResolvedAt(resolvedAt),
                          color: const Color(0xFF16A34A),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Tình trạng hiện tại
                  Container(
                    key: const ValueKey('drone-incident-sheet-summary'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(summary.icon, size: 18, color: c.fg),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                summary.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: c.fg,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                summary.subtitle,
                                style: TextStyle(fontSize: 12.5, color: c.fg, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(l.dicRelatedOrders),
                  const SizedBox(height: 8),
                  _RelatedOrders(
                    incident: i,
                    currentOrderId: widget.currentOrderId,
                    onOpenOrder: _openOrder,
                    onTrackOrder: _trackOrder,
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(l.urdProgressTitle),
                  const SizedBox(height: 8),
                  _ProgressSteps(incident: i),
                  const SizedBox(height: 16),
                  // Ảnh / ghi chú thu hồi và phương án (đồng ý / xin xem xét) — dùng lại thẻ sự cố khách.
                  if (orderId != null)
                    CustomerDroneIncidentCard(
                      orderId: orderId,
                      service: widget.service,
                      embedded: true,
                      onChanged: _reload,
                      onIncidentLoaded: (fresh) {
                        if (!mounted) return;
                        if ('${fresh['id']}' == '${_incident['id']}') {
                          setState(() => _incident = fresh);
                          _syncPollTimer();
                        }
                      },
                    ),
                  if (timeline.isNotEmpty) ...[
                    _SectionTitle(l.dicLogTitle(timeline.length)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final event in timeline.reversed)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 5),
                                    child: Icon(Icons.circle, size: 6, color: Color(0xFF94A3B8)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      droneIncidentEventLabel(event['eventType']),
                                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _fmt(event['createdAt']),
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    l.commonClose,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 12.5,
      color: Color(0xFF0F172A),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, this.color = const Color(0xFF334155)});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

/// Đơn gặp sự cố và đơn giao lại (nếu có), mỗi đơn một nút mở chi tiết; đơn giao lại còn chạy thì
/// có thêm nút theo dõi drone.
class _RelatedOrders extends StatelessWidget {
  const _RelatedOrders({
    required this.incident,
    required this.currentOrderId,
    required this.onOpenOrder,
    required this.onTrackOrder,
  });

  final Map<String, dynamic> incident;
  final int? currentOrderId;
  final void Function(int orderId) onOpenOrder;
  final void Function(int orderId) onTrackOrder;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final orderId = _int(incident['orderId']);
    final orderCode = _text(incident['orderCode']) ?? '#${orderId ?? ''}';
    final redeliveryId = _int(incident['redeliveryOrderId']);
    final redeliveryCode = droneIncidentRedeliveryCode(incident);
    final redeliveryDone = _redeliveryDone(incident);
    final redeliveryCanceled = _up(incident['redeliveryOrderStatus']) == 'CANCELED';
    final originalNote = redeliveryCode != null
        ? l.dicOriginalReplaced(redeliveryCode)
        : (droneIncidentClosed(incident) ? l.dicOriginalClosed : l.dicOriginalInIncident);
    final redeliveryNote = redeliveryDone
        ? l.dicRedeliveryDone
        : (redeliveryCanceled
            ? l.dicRedeliveryCanceled
            : (_redeliveryArrived(incident) ? l.dicRedeliveryArrivedShort : l.dicRedeliveryOnTheWay));

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _OrderRow(
            key: const ValueKey('drone-incident-original-order'),
            icon: LucideIcons.packageX,
            label: l.dicOriginalOrder,
            code: orderCode,
            note: originalNote,
            isCurrent: orderId != null && orderId == currentOrderId,
            onOpen: orderId == null || orderId == currentOrderId ? null : () => onOpenOrder(orderId),
          ),
          if (redeliveryCode != null) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            _OrderRow(
              key: const ValueKey('drone-incident-redelivery-order'),
              icon: LucideIcons.repeat,
              label: l.dicRedeliveryOrder,
              code: redeliveryCode,
              note: redeliveryNote,
              isCurrent: redeliveryId != null && redeliveryId == currentOrderId,
              onOpen: redeliveryId == null || redeliveryId == currentOrderId
                  ? null
                  : () => onOpenOrder(redeliveryId),
              onTrack: redeliveryId == null || redeliveryDone || redeliveryCanceled
                  ? null
                  : () => onTrackOrder(redeliveryId),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    super.key,
    required this.icon,
    required this.label,
    required this.code,
    required this.note,
    required this.isCurrent,
    this.onOpen,
    this.onTrack,
  });

  final IconData icon;
  final String label;
  final String code;
  final String note;
  final bool isCurrent;
  final VoidCallback? onOpen;
  final VoidCallback? onTrack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF475569)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      code,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l.dicThisOrder,
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(note, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                if (onOpen != null || onTrack != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (onOpen != null)
                        OutlinedButton.icon(
                          onPressed: onOpen,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(LucideIcons.receipt, size: 14),
                          label: Text(l.dicViewOrder, style: const TextStyle(fontSize: 12)),
                        ),
                      if (onTrack != null)
                        OutlinedButton.icon(
                          onPressed: onTrack,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(LucideIcons.drone, size: 14),
                          label: Text(l.dicTrack, style: const TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepData {
  const _StepData(this.title, this.subtitle, this.done, this.active, this.icon);
  final String title;
  final String subtitle;
  final bool done;
  final bool active;
  final IconData icon;
}

/// 5 bước: ghi nhận → KTV đi tìm → kết quả tìm kiện → phương án → hoàn tất.
class _ProgressSteps extends StatelessWidget {
  const _ProgressSteps({required this.incident});
  final Map<String, dynamic> incident;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final i = incident;
    final rec = _up(i['recoveryStatus']);
    final status = _up(i['status']);
    final closed = droneIncidentClosed(i);
    final found = droneIncidentParcelFound(i);
    final latest = latestDroneProposal(i);
    final proposalStatus = _up(latest?['status']);
    final techName = _text(i['recoveryTechnicianName']);
    final noTechYet = const {'', 'OPEN', 'AWAITING_ASSIGNMENT', 'OFFERED'}.contains(rec);
    final redeliveryCode = droneIncidentRedeliveryCode(i);
    final amount = _compensationAmount(i);

    // 1. Ghi nhận
    final createdAt = _fmt(i['createdAt']);
    final step1 = _StepData(
      droneIncidentIsStall(i) ? l.dicStepDetected : l.dicStepReported,
      createdAt.isEmpty ? l.urdRecorded : l.dicReportedAt(createdAt),
      true,
      noTechYet && !closed,
      LucideIcons.fileCheck,
    );

    // 2. KTV đi tìm
    final techDone = !noTechYet || found != null || closed;
    final String techSub;
    if (techName != null) {
      techSub = rec == 'SEARCHING' ? l.dicStepTechSearching(techName) : l.dicStepTechNamed(techName);
    } else if (rec == 'OFFERED') {
      techSub = l.dicStepTechOffered;
    } else if (techDone) {
      techSub = l.dicStepTechAssigned;
    } else {
      techSub = l.dicStepTechWaiting;
    }
    final step2 = _StepData(
      l.dicStepTech,
      techSub,
      techDone,
      const {'ASSIGNED', 'ACCEPTED', 'SEARCHING'}.contains(rec),
      LucideIcons.userCheck,
    );

    // 3. Kết quả tìm kiện
    final String resultSub;
    if (found == true) {
      final state = droneParcelStateLabel(i['parcelStatus'], i['parcelCondition']);
      resultSub = l.dicStepFound(state);
    } else if (found == false) {
      resultSub = l.dicStepNotFound;
    } else if (rec == 'SUBMITTED') {
      resultSub = l.dicSubVerifying;
    } else {
      resultSub = l.dicStepResultWaiting;
    }
    final step3 = _StepData(
      l.dicStepResult,
      resultSub,
      found != null || closed,
      rec == 'SUBMITTED',
      LucideIcons.packageSearch,
    );

    // 4. Phương án
    final proposalAccepted = proposalStatus == 'ACCEPTED' ||
        const {'RESOLUTION_IN_PROGRESS', 'RESOLVED', 'CLOSED'}.contains(status);
    final String proposalSub = latest == null
        ? (closed ? l.dicStepProposalNone : l.dicStepProposalWaiting)
        : '${droneProposalText(latest)} · ${droneProposalStatusLabel(latest['status'])}';
    final step4 = _StepData(
      l.dicStepProposal,
      proposalSub,
      proposalAccepted || closed,
      proposalStatus == 'AWAITING_CUSTOMER_ACCEPTANCE' || proposalStatus == 'DISPUTED',
      LucideIcons.fileQuestion,
    );

    // 5. Hoàn tất
    final String doneSub;
    final comp = _up(i['compensationStatus']);
    if (redeliveryCode != null && _redeliveryDone(i)) {
      doneSub = _compensationOpen.contains(comp) || comp == 'PAYMENT_FAILED'
          ? '${l.dicTitleRedelivered(redeliveryCode)} · ${l.dicTitleCompensating}'
          : l.dicTitleRedelivered(redeliveryCode);
    } else if (redeliveryCode != null) {
      doneSub = l.dicTitleRedelivering(redeliveryCode);
    } else if (comp == 'PAID') {
      doneSub = amount == null
          ? l.dicTitleCompensatedNoAmount
          : l.dicTitleCompensated(formatDroneIncidentMoney(amount));
    } else if (closed) {
      final at = _fmt(i['resolvedAt']);
      doneSub = at.isEmpty ? l.dicSubResolved : l.urdResolvedAt(at);
    } else {
      doneSub = l.dicStepDoneWaiting;
    }
    final step5 = _StepData(
      l.dicStepDone,
      doneSub,
      closed,
      proposalAccepted && !closed,
      LucideIcons.circleCheck,
    );

    final steps = [step1, step2, step3, step4, step5];
    return Container(
      key: const ValueKey('drone-incident-progress'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          for (var idx = 0; idx < steps.length; idx++)
            _StepRow(step: steps[idx], last: idx == steps.length - 1),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.last});
  final _StepData step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    const blue = Color(0xFF0284C7);
    final color = step.done ? green : (step.active ? blue : Colors.grey.shade400);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: step.done
                      ? green.withValues(alpha: 0.12)
                      : (step.active ? blue.withValues(alpha: 0.12) : Colors.grey.shade100),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Icon(step.icon, size: 14, color: color),
              ),
              if (!last)
                Expanded(
                  child: Container(width: 2, color: step.done ? green : Colors.grey.shade200),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: step.done || step.active ? const Color(0xFF0F172A) : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(step.subtitle, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
