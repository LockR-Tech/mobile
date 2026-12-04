import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

/// Lịch kiểm tra định kỳ: KTV phụ trách lịch luôn là KTV phụ trách thiết bị. Khi một kỳ quá hạn mà KTV đó
/// chưa làm, Admin có thể giao RIÊNG kỳ đó cho KTV khác (KTV thay thế). Server trả `viewerRole` theo người xem:
/// - `PRIMARY`: KTV phụ trách thiết bị (có `substituteTechnicianId` khi kỳ hiện tại đã giao cho người khác);
/// - `SUBSTITUTE`: KTV được giao thay 1 kỳ (`substitutionStatus` ACTIVE = đang làm, COMPLETED = đã nộp biên bản);
/// - `FORMER`: KTV cũ của thiết bị (chỉ xem lần mình đã làm).

bool scheduleIsSubstituteView(Map<String, dynamic> s) =>
    '${s['viewerRole'] ?? ''}'.toUpperCase() == 'SUBSTITUTE';

/// KTV đang được giao kiểm tra thay kỳ hiện tại (được kiểm tra như lịch của mình).
bool scheduleIsActiveSubstitute(Map<String, dynamic> s) =>
    scheduleIsSubstituteView(s) &&
    '${s['substitutionStatus'] ?? ''}'.toUpperCase() == 'ACTIVE';

/// KTV phụ trách thiết bị nhưng kỳ hiện tại đã được Admin giao cho KTV khác.
bool scheduleCycleSubstitutedAway(Map<String, dynamic> s) =>
    '${s['viewerRole'] ?? ''}'.toUpperCase() == 'PRIMARY' &&
    (s['substituteTechnicianId']?.toString().isNotEmpty ?? false);

String? _vnDate(dynamic value) {
  final d = parseServerDateTime(value);
  if (d == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year}';
}

String _name(dynamic value, dynamic id, String fallback) {
  final text = value?.toString().trim() ?? '';
  if (text.isNotEmpty) return text;
  return id != null ? 'KTV #$id' : fallback;
}

/// Khoá nhóm theo thiết bị: drone theo mã drone, kiosk theo tủ.
String scheduleDeviceKey(Map<String, dynamic> s) {
  if (s['droneUnitId'] != null || (s['droneCode']?.toString().isNotEmpty ?? false)) {
    return 'D:${s['droneUnitId'] ?? s['droneCode']}';
  }
  return 'L:${s['lockerId'] ?? s['lockerCode'] ?? ''}';
}

String scheduleDeviceLabel(Map<String, dynamic> s) {
  if (s['droneUnitId'] != null || (s['droneCode']?.toString().isNotEmpty ?? false)) {
    final code = '${s['droneCode'] ?? s['droneUnitId']}';
    final station = '${s['lockerName'] ?? ''}'.trim();
    return station.isEmpty ? 'Drone $code' : 'Drone $code · $station';
  }
  final name = '${s['lockerName'] ?? ''}'.trim();
  final code = '${s['lockerCode'] ?? ''}'.trim();
  if (name.isNotEmpty) return code.isNotEmpty ? '$name · $code' : name;
  return code.isNotEmpty ? code : 'Tủ #${s['lockerId'] ?? '?'}';
}

/// Gom danh sách (đã sắp xếp) theo thiết bị, giữ thứ tự xuất hiện đầu tiên của mỗi thiết bị.
List<(String key, String label, List<Map<String, dynamic>> items)> groupSchedulesByDevice(
  List<Map<String, dynamic>> schedules,
) {
  final order = <String>[];
  final labels = <String, String>{};
  final items = <String, List<Map<String, dynamic>>>{};
  for (final s in schedules) {
    final key = scheduleDeviceKey(s);
    if (!items.containsKey(key)) {
      order.add(key);
      labels[key] = scheduleDeviceLabel(s);
      items[key] = [];
    }
    items[key]!.add(s);
  }
  return [for (final k in order) (k, labels[k]!, items[k]!)];
}

/// Tiêu đề nhóm lịch theo thiết bị trong tab Định kỳ.
class ScheduleDeviceHeader extends StatelessWidget {
  const ScheduleDeviceHeader({
    required this.label,
    required this.count,
    this.icon = Icons.precision_manufacturing_outlined,
    super.key,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: opsPrimary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: opsDark,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: opsPrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count lịch',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: opsPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiêu đề phần "Kỳ được giao kiểm tra thay" (tách riêng khỏi lịch theo thiết bị của mình).
class ScheduleSubstituteSectionHeader extends StatelessWidget {
  const ScheduleSubstituteSectionHeader({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_add_alt_1_outlined, size: 17, color: Color(0xFFBE123C)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Kỳ được giao kiểm tra thay ($count)',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFBE123C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Admin giao bạn kiểm tra thay 1 lần vì kỳ đã quá hạn. Các kỳ sau vẫn do KTV phụ trách thiết bị làm.',
            style: TextStyle(fontSize: 11.5, color: opsMutedText, height: 1.3),
          ),
        ],
      ),
    );
  }
}

/// Banner trên thẻ / chi tiết lịch nói rõ ai đang làm kỳ hiện tại. Không liên quan thì trả SizedBox rỗng.
class ScheduleSubstitutionBanner extends StatelessWidget {
  const ScheduleSubstitutionBanner({
    required this.schedule,
    this.padding = const EdgeInsets.only(top: 8),
    super.key,
  });

  final Map<String, dynamic> schedule;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final text = scheduleSubstitutionMessage(schedule);
    if (text == null) return const SizedBox.shrink();
    final isSubstitute = scheduleIsSubstituteView(schedule);
    return Padding(
      padding: padding,
      child: OpsBanner(
        tone: isSubstitute ? OpsBannerTone.info : OpsBannerTone.warning,
        icon: isSubstitute ? Icons.person_add_alt_1_outlined : Icons.swap_horiz_rounded,
        text: text,
      ),
    );
  }
}

/// Nội dung thông báo về kỳ giao thay theo góc nhìn người xem (null nếu không có).
String? scheduleSubstitutionMessage(Map<String, dynamic> s) {
  final primary = _name(s['assignedTechnicianName'], s['assignedTechnicianId'], 'KTV phụ trách thiết bị');
  if (scheduleIsSubstituteView(s)) {
    final cycle = _vnDate(s['substitutionCycleDueAt']);
    final cyclePart = cycle == null ? '' : ' (hạn $cycle)';
    if (scheduleIsActiveSubstitute(s)) {
      return 'Admin giao bạn kiểm tra thay kỳ quá hạn$cyclePart. Bạn chỉ phụ trách 1 lần này; '
          'các kỳ sau vẫn do $primary phụ trách.';
    }
    return 'Bạn đã kiểm tra thay kỳ$cyclePart. Bạn chỉ xem được lượt kiểm tra gần nhất trước đó '
        'và kết quả của chính mình.';
  }
  if (scheduleCycleSubstitutedAway(s)) {
    final who = _name(s['substituteTechnicianName'], s['substituteTechnicianId'], 'KTV khác');
    final due = _vnDate(s['nextDueAt']);
    final duePart = due == null ? '' : ' (hạn $due)';
    return 'Kỳ kiểm tra này$duePart đã quá hạn và được Admin phân công cho $who. '
        'Các kỳ sau bạn vẫn phụ trách kiểm tra.';
  }
  return null;
}
