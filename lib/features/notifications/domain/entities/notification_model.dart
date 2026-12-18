import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// PhÃ¢n loáº¡i má»™t thÃ´ng bÃ¡o thuá»™c giao diá»‡n vai trÃ² nÃ o (`customer`, `lockerTechnician`,
/// `droneTechnician`), khá»›p vá»›i `NotificationRoleScope.matchesRole` á»Ÿ backend.
bool notificationMatchesRole({
  String? type,
  String? referenceType,
  required AppRole role,
}) {
  if (role == AppRole.admin) return true;
  final kind = (type ?? '').trim().toLowerCase().replaceAll('_', '.');
  final refType = (referenceType ?? '').trim().toUpperCase();

  // `DRONE_RETURN_STATION` sau khi chuẩn hoá — khớp `NotificationRoleScope.STATION_RETURN_KIND` ở backend.
  const stationReturnKind = 'drone.return.station';

  bool isReporterCustomerOverride() =>
      kind == 'locker.report.claimed' ||
      kind == 'locker.report.resolved' ||
      kind == 'drone.parcel.recovery.verified' ||
      kind == 'drone.parcel.drop.reported' ||
      kind == 'drone.incident.resolution.proposed';

  bool isDroneTech() {
    if (isReporterCustomerOverride()) return false;
    if (kind.startsWith('drone.report.') ||
        kind.startsWith('drone.schedule.') ||
        // F1-G22 — `DRONE_RETURN_FLIGHT`: drone đang bay về / quá hạn / đã về trạm, gửi KTV đã phóng chuyến.
        // Trừ bản gửi KTV tủ ở trạm (F1-G23).
        (kind.startsWith('drone.return.') && kind != stationReturnKind) ||
        kind == 'drone.order.created' ||
        refType == 'DRONE_REPORT') {
      return true;
    }
    return kind.startsWith('drone.parcel.recovery.') ||
        refType == 'DRONE_PARCEL_INCIDENT' ||
        refType == 'RECOVERY';
  }

  bool isLockerTech() {
    if (isReporterCustomerOverride()) return false;
    // F1-G23 — `DRONE_RETURN_STATION`: drone đang bay về / quá hạn về trạm (tủ) mà KTV tủ này phụ trách.
    if (kind == stationReturnKind) return true;
    if (kind.startsWith('drone.report.') ||
        kind.startsWith('drone.schedule.') ||
        // F1-G22 — `DRONE_RETURN_FLIGHT`: drone đang bay về / quá hạn / đã về trạm, gửi KTV đã phóng chuyến.
        kind.startsWith('drone.return.') ||
        kind == 'drone.order.created' ||
        refType == 'DRONE_REPORT') {
      return false;
    }
    if (kind.startsWith('drone.parcel.recovery.') ||
        refType == 'DRONE_PARCEL_INCIDENT' ||
        refType == 'RECOVERY') {
      return true;
    }
    if (kind.startsWith('locker.installation.') ||
        refType == 'LOCKER_INSTALLATION') {
      return true;
    }
    if (kind == 'locker.schedule.due' ||
        kind == 'locker.report.routed' ||
        kind == 'locker.report.assigned' ||
        kind == 'locker.report.rated' ||
        kind == 'locker.box.fault' ||
        kind == 'iot.device.status.changed') {
      return true;
    }
    return refType == 'MAINTENANCE_SCHEDULE' ||
        refType == 'SCHEDULE' ||
        refType == 'LOCKER' ||
        refType == 'LOCKER_REPORT_RATING' ||
        refType == 'DEVICE' ||
        refType == 'LOCKER_REPORT' ||
        refType == 'REPORT';
  }

  return switch (role) {
    AppRole.lockerTechnician => isLockerTech(),
    AppRole.droneTechnician => isDroneTech(),
    AppRole.customer => !isLockerTech() && !isDroneTech(),
    AppRole.admin => true,
  };
}

class NotificationDataPayload {
  final String actionType;
  final String? referenceId;

  /// `ORDER`, `DELIVERY` (má»‘c cháº·ng giao drone), `LOCKER`â€¦ â€” backend gá»­i kÃ¨m
  /// `type`. Hai noti cÃ¹ng `type = ORDER_STATUS_CHANGED` má»Ÿ hai mÃ n khÃ¡c nhau
  /// tuá»³ field nÃ y.
  final String? referenceType;
  final String? url;
  final Map<String, dynamic>? additionalContext;

  const NotificationDataPayload({
    required this.actionType,
    this.referenceId,
    this.referenceType,
    this.url,
    this.additionalContext,
  });

  factory NotificationDataPayload.fromJson(Map<String, dynamic> json) {
    return NotificationDataPayload(
      actionType:
          (json['actionType'] ?? json['type'] ?? json['referenceType'] ?? '')
              .toString(),
      referenceId: json['referenceId']?.toString(),
      referenceType: json['referenceType']?.toString(),
      url: json['url']?.toString(),
      additionalContext: json['additionalContext'] as Map<String, dynamic>?,
    );
  }

  /// Noti vá» hÃ nh trÃ¬nh giao drone cá»§a khÃ¡ch: má»‘c cháº·ng (`DELIVERY`) hoáº·c Ä‘á»™i
  /// bay huá»· nhiá»‡m vá»¥.
  bool get isDroneDelivery =>
      actionType == 'DRONE_DELIVERY_STATUS_CHANGED' ||
      actionType == 'DRONE_PARCEL_DROP_REPORTED' ||
      actionType == 'DRONE_INCIDENT_RESOLUTION_PROPOSED' ||
      actionType == 'DRONE_INCIDENT_TECHNICIAN_ASSIGNED' ||
      actionType == 'DRONE_INCIDENT_REDELIVERY_CREATED' ||
      actionType == 'DRONE_INCIDENT_COMPENSATION_PAID' ||
      actionType == 'DRONE_INCIDENT_RESOLVED' ||
      (referenceType ?? '').toUpperCase() == 'DELIVERY';

  /// Noti bÃ¡o Ä‘á»™i bay cÃ³ Ä‘Æ¡n drone má»›i cáº§n tiáº¿p nháº­n.
  bool get isDroneDispatch => actionType == 'DRONE_ORDER_CREATED';
}

class NotificationModel {
  final String id;
  final String? userId;
  final String title;
  final String body;
  final NotificationDataPayload? dataPayload;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const NotificationModel({
    required this.id,
    this.userId,
    required this.title,
    required this.body,
    this.dataPayload,
    this.isRead = false,
    required this.createdAt,
    this.updatedAt,
  });

  /// Kiá»ƒm tra thÃ´ng bÃ¡o cÃ³ thuá»™c UI vai trÃ² [role] hay khÃ´ng (tÃ i khoáº£n nhiá»u vai
  /// trÃ² vÃ o UI nÃ o chá»‰ tháº¥y thÃ´ng bÃ¡o vÃ  badge chÆ°a Ä‘á»c cá»§a UI Ä‘Ã³).
  bool matchesRole(AppRole role) => notificationMatchesRole(
    type: dataPayload?.actionType,
    referenceType: dataPayload?.referenceType,
    role: role,
  );

  static bool matchesTypeForRole(
    String? type,
    String? referenceType,
    AppRole role,
  ) => notificationMatchesRole(
    type: type,
    referenceType: referenceType,
    role: role,
  );

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      body: body,
      dataPayload: dataPayload,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawTitle =
        (json['title'] ?? L10n.current.commonNotifications).toString();
    final bodyContent =
        (json['body'] ?? json['content'] ?? json['message'] ?? '').toString();

    final createdAtStr = (json['createdAt'] ?? DateTime.now().toIso8601String())
        .toString();
    final updatedAtStr = (json['updatedAt'] ?? json['readAt'] ?? createdAtStr)
        .toString();
    final payload = json['dataPayload'] is Map<String, dynamic>
        ? json['dataPayload'] as Map<String, dynamic>
        : <String, dynamic>{
            if (json['type'] != null) 'type': json['type'],
            if (json['referenceId'] != null) 'referenceId': json['referenceId'],
            if (json['referenceType'] != null)
              'referenceType': json['referenceType'],
          };

    return NotificationModel(
      id: (json['id'] ?? json['notificationId'] ?? '').toString(),
      userId: json['userId']?.toString(),
      // Báº£n tiáº¿ng Anh giá»¯ nguyÃªn cÃ¢u tiáº¿ng Anh server gá»­i.
      title: L10n.isEnglish ? rawTitle : _translateTitle(rawTitle),
      body: L10n.isEnglish ? bodyContent : _translateBody(bodyContent),
      dataPayload: payload.isNotEmpty
          ? NotificationDataPayload.fromJson(payload)
          : null,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: parseServerDateTimeOr(createdAtStr),
      updatedAt: parseServerDateTimeOr(updatedAtStr),
    );
  }

  // â”€â”€ Translation helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static const _titleMap = <String, String>{
    'Rental expired': 'ÄÆ¡n thuÃª Ä‘Ã£ háº¿t háº¡n',
    'Pickup overdue': 'QuÃ¡ háº¡n láº¥y hÃ ng',
    'Rental extended': 'Gia háº¡n thuÃª thÃ nh cÃ´ng',
    'Parcel waiting for you': 'CÃ³ bÆ°u kiá»‡n Ä‘ang chá» báº¡n',
    'Parcel stored': 'ÄÃ£ lÆ°u bÆ°u kiá»‡n',
    'Order delegated': 'á»¦y quyá»n láº¥y hÃ ng',
    'Order confirmed': 'ÄÆ¡n hÃ ng Ä‘Ã£ xÃ¡c nháº­n',
    'Order cancelled': 'ÄÆ¡n hÃ ng Ä‘Ã£ bá»‹ há»§y',
    'Order canceled': 'ÄÆ¡n hÃ ng Ä‘Ã£ bá»‹ há»§y',
    'Payment successful': 'Thanh toÃ¡n thÃ nh cÃ´ng',
    'Payment failed': 'Thanh toÃ¡n tháº¥t báº¡i',
    'New order': 'ÄÆ¡n hÃ ng má»›i',
    'Order initialized': 'ÄÆ¡n hÃ ng Ä‘Ã£ táº¡o',
    'Order storing': 'Äang lÆ°u trá»¯',
    'Order ready': 'Sáºµn sÃ ng láº¥y hÃ ng',
    'Order completed': 'ÄÆ¡n hÃ ng hoÃ n táº¥t',
    'Order returned': 'ÄÃ£ tráº£ láº¡i',
  };

  static String _translateTitle(String title) =>
      _titleMap[title] ?? _translateDynamicTitle(title);

  // Handles "Order <status>" patterns not in the static map
  static String _translateDynamicTitle(String title) {
    final orderStatusMatch = RegExp(
      r'^Order\s+(\w+)$',
      caseSensitive: false,
    ).firstMatch(title);
    if (orderStatusMatch != null) {
      final status = orderStatusMatch.group(1)!.toLowerCase();
      final vn = _statusVn(status);
      return 'ÄÆ¡n hÃ ng â€” $vn';
    }
    return title;
  }

  static String _translateBody(String body) {
    // "Rental ORD-xxx expired at <ISO>. Overtime fee applies."
    body = body.replaceAllMapped(
      RegExp(
        r'Rental (ORD-\S+) expired at (\S+)\. Overtime fee applies\.',
      ),
      (m) =>
          'ÄÆ¡n thuÃª ${m[1]} Ä‘Ã£ háº¿t háº¡n lÃºc ${_fmtIso(m[2]!)}. PhÃ­ quÃ¡ giá» sáº½ Ä‘Æ°á»£c Ã¡p dá»¥ng.',
    );

    // "Order ORD-xxx passed its pickup deadline <ISO>. Overtime fee applies."
    body = body.replaceAllMapped(
      RegExp(
        r'Order (ORD-\S+) passed its pickup deadline (\S+)\. Overtime fee applies\.',
      ),
      (m) =>
          'ÄÆ¡n ${m[1]} Ä‘Ã£ quÃ¡ háº¡n láº¥y hÃ ng lÃºc ${_fmtIso(m[2]!)}. PhÃ­ quÃ¡ giá» sáº½ Ä‘Æ°á»£c Ã¡p dá»¥ng.',
    );

    // "Parcel ORD-xxx is still waiting. Overtime fee applies."
    body = body.replaceAllMapped(
      RegExp(r'Parcel (ORD-\S+) is still waiting\. Overtime fee applies\.'),
      (m) =>
          'BÆ°u kiá»‡n ${m[1]} váº«n Ä‘ang chá» láº¥y. PhÃ­ quÃ¡ giá» sáº½ Ä‘Æ°á»£c Ã¡p dá»¥ng.',
    );

    // "Rental ORD-xxx extended until <ISO>"
    body = body.replaceAllMapped(
      RegExp(r'Rental (ORD-\S+) extended until (\S+)'),
      (m) => 'ÄÆ¡n thuÃª ${m[1]} Ä‘Ã£ Ä‘Æ°á»£c gia háº¡n Ä‘áº¿n ${_fmtIso(m[2]!)}.',
    );

    // "Parcel ORD-xxx is waiting in locker <id>"
    body = body.replaceAllMapped(
      RegExp(r'Parcel (ORD-\S+) is waiting in locker (\S+)'),
      (m) => 'BÆ°u kiá»‡n ${m[1]} Ä‘ang chá» táº¡i tá»§ ${m[2]}.',
    );

    // "Parcel ORD-xxx stored. Receiver <phone>..."
    body = body.replaceAllMapped(
      RegExp(r'Parcel (ORD-\S+) stored\. Receiver (\S+)'),
      (m) => 'ÄÃ£ lÆ°u bÆ°u kiá»‡n ${m[1]}. NgÆ°á»i nháº­n: ${m[2]}.',
    );

    // "Order ORD-xxx pickup delegated to <phone>"
    body = body.replaceAllMapped(
      RegExp(r'Order (ORD-\S+) pickup delegated to (\S+)'),
      (m) => 'ÄÆ¡n ${m[1]} Ä‘Ã£ Ä‘Æ°á»£c á»§y quyá»n láº¥y cho ${m[2]}.',
    );

    // "Order ORD-xxx changed from <STATUS> to <STATUS>"
    body = body.replaceAllMapped(
      RegExp(r'Order (ORD-\S+) changed from (\w+) to (\w+)'),
      (m) =>
          'ÄÆ¡n ${m[1]} chuyá»ƒn tráº¡ng thÃ¡i tá»« ${_statusVn(m[2]!.toLowerCase())} sang ${_statusVn(m[3]!.toLowerCase())}.',
    );

    return body;
  }

  static String _statusVn(String status) {
    const map = <String, String>{
      'initialized': 'ÄÃ£ táº¡o',
      'storing': 'Äang lÆ°u trá»¯',
      'ready': 'Sáºµn sÃ ng láº¥y',
      'completed': 'HoÃ n táº¥t',
      'canceled': 'ÄÃ£ há»§y',
      'cancelled': 'ÄÃ£ há»§y',
      'returned': 'ÄÃ£ tráº£',
      'pending': 'Chá» xá»­ lÃ½',
      'active': 'Äang hoáº¡t Ä‘á»™ng',
      'expired': 'Háº¿t háº¡n',
      'overdue': 'QuÃ¡ háº¡n',
    };
    return map[status] ?? status;
  }

  static String _fmtIso(String iso) {
    try {
      final dt = parseServerDateTimeOr(iso);
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      final dd = dt.day.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      return '$hh:$mm $dd/$mo/${dt.year}';
    } catch (_) {
      return iso;
    }
  }
}

class NotificationListResponse {
  final List<NotificationModel> items;
  final NotificationMeta meta;

  const NotificationListResponse({required this.items, required this.meta});

  factory NotificationListResponse.fromApiPayload(
    dynamic payload, {
    required int page,
    required int limit,
  }) {
    if (payload is List) {
      final items = payload
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
      return NotificationListResponse(
        items: items,
        meta: NotificationMeta(
          itemCount: items.length,
          totalItems: items.length,
          itemsPerPage: limit,
          totalPages: 1,
          currentPage: page,
        ),
      );
    }
    if (payload is Map<String, dynamic>) {
      return NotificationListResponse.fromJson(payload);
    }
    return NotificationListResponse(
      items: const [],
      meta: NotificationMeta(
        itemCount: 0,
        totalItems: 0,
        itemsPerPage: limit,
        totalPages: 1,
        currentPage: page,
      ),
    );
  }

  factory NotificationListResponse.fromJson(Map<String, dynamic> json) {
    final hasMeta = json.containsKey('meta') && json['meta'] != null;
    final hasItems = json.containsKey('items') && json['items'] != null;

    List<NotificationModel> parsedItems = [];
    if (hasItems) {
      parsedItems = (json['items'] as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    NotificationMeta parsedMeta;
    if (hasMeta) {
      parsedMeta = NotificationMeta.fromJson(
        json['meta'] as Map<String, dynamic>,
      );
    } else {
      // Fallback for empty state where pagination is flattened in the response
      parsedMeta = NotificationMeta(
        itemCount: 0,
        totalItems: json['total'] as int? ?? 0,
        itemsPerPage: json['limit'] as int? ?? 15,
        totalPages: json['totalPages'] as int? ?? 0,
        currentPage: json['page'] as int? ?? 1,
      );
    }

    return NotificationListResponse(items: parsedItems, meta: parsedMeta);
  }
}

class NotificationMeta {
  final int itemCount;
  final int totalItems;
  final int itemsPerPage;
  final int totalPages;
  final int currentPage;

  const NotificationMeta({
    required this.itemCount,
    required this.totalItems,
    required this.itemsPerPage,
    required this.totalPages,
    required this.currentPage,
  });

  factory NotificationMeta.fromJson(Map<String, dynamic> json) {
    return NotificationMeta(
      itemCount: (json['itemCount'] ?? 0) as int,
      totalItems: (json['totalItems'] ?? 0) as int,
      itemsPerPage: (json['itemsPerPage'] ?? 15) as int,
      totalPages: (json['totalPages'] ?? 0) as int,
      currentPage: (json['currentPage'] ?? 1) as int,
    );
  }
}
