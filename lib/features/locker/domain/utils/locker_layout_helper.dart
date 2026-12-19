import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Helper chuẩn hoá và đồng bộ sơ đồ tủ vật lý, phân loại ô và trạng thái cửa/hệ thống
/// giữa trang hiển thị Tủ Kiosk (StoreLockersPage) và trang Báo cáo sự cố (CreateReportPage).
class LockerLayoutHelper {
  LockerLayoutHelper._();

  /// Chuẩn hoá toàn bộ layout Map nhận được từ API hoặc event bus
  static Map<String, dynamic> enrichLayout(Map<String, dynamic> raw) {
    if (raw.isEmpty) return raw;
    final enriched = Map<String, dynamic>.from(raw);
    final rawCells = raw['cells'] as List?;
    if (rawCells != null) {
      enriched['cells'] = enrichCells(rawCells);
    }
    return enriched;
  }

  /// Chuẩn hoá danh sách ô tủ. Loại ô lấy NGUYÊN từ `cellType` của backend
  /// (STANDARD / DRONE / XL — `CellType` ở locker-service); không suy ra từ vị
  /// trí cột hay số ô. Thiếu `cellType` (dữ liệu cũ) thì chỉ ô `size == XL` là
  /// ô vali, còn lại là ô thường — không bao giờ tự coi là ô drone.
  static List<Map<String, dynamic>> enrichCells(List rawCells) {
    final enrichedCells = rawCells.map((c) {
      if (c is! Map) return <String, dynamic>{};
      final map = Map<String, dynamic>.from(c);
      final type = cellType(map);
      map['cellType'] = type;
      map['isDrone'] = type == 'DRONE';
      // Ô tắt cờ hoạt động thì server không cho đặt ⇒ không hiện là ô trống (lỗi cũ: bấm ô "trống" lại
      // bị báo "Ô vừa được đặt"). Server mới đã tự báo OUT_OF_SERVICE; đây là lưới an toàn (F3-G15).
      if (map['active'] == false &&
          (map['status'] as String?)?.toUpperCase() == 'AVAILABLE') {
        map['status'] = 'OUT_OF_SERVICE';
      }
      return map;
    }).toList();

    // Sắp xếp theo boxNumber tăng dần theo mặc định
    enrichedCells.sort((a, b) =>
        ((a['boxNumber'] as num?) ?? 0).compareTo((b['boxNumber'] as num?) ?? 0));

    return enrichedCells;
  }

  /// Loại ô đã chuẩn hoá: `cellType` của backend, thiếu thì suy từ `size`.
  static String cellType(Map<String, dynamic> cell) {
    final raw = (cell['cellType'] as String?)?.trim().toUpperCase() ?? '';
    if (raw.isNotEmpty) return raw;
    final size = (cell['size'] as String?)?.trim().toUpperCase();
    return size == 'XL' ? 'XL' : 'STANDARD';
  }

  /// Ô vali lớn XL — chỉ theo loại ô backend trả.
  static bool isXl(Map<String, dynamic> cell) => cellType(cell) == 'XL';

  /// Ô nhận hàng drone — chỉ theo loại ô backend trả.
  static bool isDrone(Map<String, dynamic> cell) => cellType(cell) == 'DRONE';

  /// Lý do không cho đặt ô ở tủ này; `null` = đặt được.
  ///
  /// [online] là cờ `online` của `GET /api/lockers` hoặc của layout (`null` khi
  /// server cũ chưa trả — không tự đoán là mất kết nối).
  static String? bookingBlockReason({String? status, bool? online}) {
    final st = (status ?? 'ACTIVE').trim().toUpperCase();
    if (online == false || st == 'DISCONNECTED') {
      return L10n.current.lockerOfflinePickOther;
    }
    if (st == 'MAINTENANCE') {
      return L10n.current.lockerMaintenancePickOther;
    }
    if (st != 'ACTIVE') {
      return L10n.current.lockerSuspendedCantBook;
    }
    return null;
  }

  /// Đếm ô theo loại cho thẻ thông tin tủ (bản đồ): ô thường theo kích cỡ, ô
  /// vali XL, ô drone. Thứ tự: S, M, L, XL, Drone, khác.
  static List<LockerCellGroupCount> summarizeCells(List rawCells) {
    final groups = <String, LockerCellGroupCount>{};
    for (final c in rawCells) {
      if (c is! Map) continue;
      final cell = Map<String, dynamic>.from(c);
      final type = cellType(cell);
      final size = (cell['size'] as String?)?.trim().toUpperCase() ?? '';
      final key = switch (type) {
        'DRONE' => 'DRONE',
        'XL' => 'XL',
        _ => switch (size) {
          'SMALL' || 'S' => 'SMALL',
          'MEDIUM' || 'M' => 'MEDIUM',
          'LARGE' || 'L' => 'LARGE',
          _ => 'STANDARD',
        },
      };
      final available = status(cell) == 'AVAILABLE' ? 1 : 0;
      final prev = groups[key];
      groups[key] = LockerCellGroupCount(
        key: key,
        label: _groupLabels[key] ?? key,
        available: (prev?.available ?? 0) + available,
        total: (prev?.total ?? 0) + 1,
      );
    }
    final order = _groupLabels.keys.toList();
    final result = groups.values.toList()
      ..sort((a, b) => order.indexOf(a.key).compareTo(order.indexOf(b.key)));
    return result;
  }

  static Map<String, String> get _groupLabels => <String, String>{
    'SMALL': L10n.current.groupSmall,
    'MEDIUM': L10n.current.groupMedium,
    'LARGE': L10n.current.groupLarge,
    'STANDARD': L10n.current.groupStandard,
    'XL': L10n.current.groupXl,
    'DRONE': L10n.current.groupDrone,
  };

  /// Trạng thái mở cửa
  static bool isDoorOpen(Map<String, dynamic> cell) {
    return cell['doorOpen'] == true ||
        ((cell['hwState'] as String?)?.toUpperCase() == 'OPEN');
  }

  /// Ô drone khách đặt được làm ô nhận: đang trống và cửa trước đã đóng. Cửa còn mở (khách trước lấy hàng xong
  /// quên đóng) thì máy chủ từ chối giữ ô (`BOX_DOOR_OPEN`, F3-G34) nên không mời chọn.
  static bool isBookableDroneCell(Map<dynamic, dynamic> cell) =>
      cell['active'] != false &&
      '${cell['cellType']}'.toUpperCase() == 'DRONE' &&
      '${cell['status']}'.toUpperCase() == 'AVAILABLE' &&
      cell['doorOpen'] != true;

  /// Trạng thái hoạt động của ô đã chuẩn hoá (xử lý ô inactive + đồng nhất alias).
  static String status(Map<String, dynamic> cell) {
    final raw = ((cell['status'] as String?) ?? 'AVAILABLE').trim().toUpperCase();
    if (cell['active'] == false && raw == 'AVAILABLE') {
      return 'OUT_OF_SERVICE';
    }
    return switch (raw) {
      'IN_USE' || 'RENTED' || 'STORING' => 'OCCUPIED',
      'BOOKED' => 'RESERVED',
      _ => raw,
    };
  }

  /// Nhãn loại ô cho người dùng
  static String typeLabel(Map<String, dynamic> cell) {
    if (isDrone(cell)) return L10n.current.cellTypeDroneRoof;
    if (isXl(cell)) return L10n.current.cellTypeSuitcase;
    return L10n.current.cellTypeStandard;
  }

  /// Nhãn trạng thái hiển thị (đồng bộ giữa màn khách, KTV và Kiosk)
  static String statusLabel(Map<String, dynamic> cell) {
    final st = status(cell);
    return switch (st) {
      'AVAILABLE' => isDrone(cell)
          ? L10n.current.lockerDroneReceive
          : L10n.current.cellAvailable,
      'OCCUPIED' => L10n.current.commonInUseShort,
      'RESERVED' => L10n.current.commonReservedShort,
      'FAULT' => L10n.current.commonBroken,
      // Khách báo sự cố: tạm ngưng nhận đơn mới, chờ KTV kiểm tra.
      'PENDING_CHECK' => L10n.current.cellAwaitingTechCheck,
      'CLEANING' => L10n.current.cellCleaning,
      'OUT_OF_SERVICE' => L10n.current.cellOutOfService,
      'MAINTENANCE' || 'OFFLINE' => L10n.current.enumMaintenance,
      _ => st,
    };
  }

  /// Icon nhận diện cho ô
  static IconData cellIcon(Map<String, dynamic> cell) {
    if (isDrone(cell)) return LucideIcons.drone;
    if (isXl(cell)) return LucideIcons.luggage;
    return LucideIcons.box;
  }

  /// Màu trạng thái chính (đồng bộ giữa màn khách, KTV và Kiosk)
  static Color statusColor(String? statusStr) {
    return switch (statusStr?.trim().toUpperCase()) {
      'AVAILABLE' => const Color(0xFF16A34A),
      'OCCUPIED' || 'IN_USE' || 'RENTED' || 'STORING' => const Color(0xFFD97706),
      'RESERVED' || 'BOOKED' => const Color(0xFF7C3AED),
      'FAULT' => const Color(0xFFDC2626),
      'PENDING_CHECK' => const Color(0xFFEA580C),
      'CLEANING' => const Color(0xFF0891B2),
      'OUT_OF_SERVICE' || 'MAINTENANCE' || 'OFFLINE' => const Color(0xFF6B7280),
      _ => const Color(0xFF6B7280),
    };
  }

  /// Gradient nền đồng bộ 100% với sơ đồ tủ vật lý
  static LinearGradient bgGradient(Map<String, dynamic> cell) {
    final st = status(cell);
    final drone = isDrone(cell);
    final xl = isXl(cell);

    if (drone && st == 'AVAILABLE') {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
      );
    }
    return switch (st) {
      'AVAILABLE' when xl => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF22C55E), Color(0xFF15803D)],
        ),
      'AVAILABLE' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
        ),
      'OCCUPIED' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
        ),
      'RESERVED' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
        ),
      'FAULT' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCA5A5), Color(0xFFDC2626)],
        ),
      'PENDING_CHECK' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDBA74), Color(0xFFEA580C)],
        ),
      'CLEANING' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF22D3EE), Color(0xFF0891B2)],
        ),
      'OUT_OF_SERVICE' || 'MAINTENANCE' || 'OFFLINE' => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE5E7EB), Color(0xFF9CA3AF)],
        ),
      _ => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE5E7EB), Color(0xFF9CA3AF)],
        ),
    };
  }
}

/// Số ô (trống / tổng) của một nhóm loại ô trong tủ.
class LockerCellGroupCount {
  const LockerCellGroupCount({
    required this.key,
    required this.label,
    required this.available,
    required this.total,
  });

  final String key;
  final String label;
  final int available;
  final int total;
}
