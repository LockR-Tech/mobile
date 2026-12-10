import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/media/media.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/complete_inspection_sheet.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/schedule_deleted_notice.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/schedule_substitution.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}

/// Modal BottomSheet hiển thị 100% đầy đủ thông tin chi tiết của lịch kiểm tra định kỳ:
/// 1. Tất cả các trường thông tin Admin thiết lập khi tạo lịch (Thiết bị Kiosk, Mã lịch,
///    Tên kế hoạch, Ưu tiên, Vị trí toà nhà, Ca/khung giờ, Chu kỳ lặp lại, KTV phụ trách,
///    Bộ tiêu chí checklist SOP, Hướng dẫn nghiệp vụ SOP).
/// 2. Chi tiết kết quả kiểm tra lần trước (Đạt/Không đạt, chi tiết từng hạng mục checklist
///    kèm ghi chú riêng từng mục, ghi chú hiện trường KTV, ảnh minh chứng hiện trường KTV đã chụp,
///    phiếu sự cố kỹ thuật liên quan phát sinh nếu không đạt).
/// Kết quả chung của lần kiểm tra trước: `true` = ĐẠT, `false` = KHÔNG ĐẠT,
/// `null` = nhật ký không ghi kết quả (không mặc định là ĐẠT).
bool? previousInspectionOutcome(dynamic status) {
  final raw = status?.toString().trim().toUpperCase();
  if (raw == null || raw.isEmpty) return null;
  if (raw == 'FAILED' || raw == 'FAIL') return false;
  if (raw == 'PASSED' || raw == 'PASS') return true;
  return null;
}

class ScheduleDetailModalSheet extends StatefulWidget {
  const ScheduleDetailModalSheet({
    required this.schedule,
    required this.service,
    required this.isMine,
    required this.onOpenDirections,
    required this.onOpenReport,
    required this.onStartInspection,
    super.key,
  });

  final Map<String, dynamic> schedule;
  final LockerOpsService service;
  final bool isMine;
  final void Function(Map<String, dynamic> item) onOpenDirections;
  final void Function(int reportId) onOpenReport;
  final void Function(Map<String, dynamic> schedule) onStartInspection;

  @override
  State<ScheduleDetailModalSheet> createState() =>
      _ScheduleDetailModalSheetState();
}

class _ScheduleDetailModalSheetState extends State<ScheduleDetailModalSheet> {
  bool _loadingLogs = true;
  String? _logsError;
  List<Map<String, dynamic>> _logs = [];

  /// Bản đang hiện — thay bằng bản mới khi admin/KTV khác sửa lịch này.
  late Map<String, dynamic> _schedule = widget.schedule;
  StreamSubscription<AppEvent>? _eventSub;
  Timer? _refreshDebounce;

  @override
  void initState() {
    super.initState();
    _loadInspectionLogs();
    // Admin sửa/giao lại lịch, KTV khác ghi kết quả kiểm tra ⇒ cập nhật ngay.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted ||
          event is! MaintenanceChangedEvent ||
          !event.isSchedule ||
          event.id != '${_schedule['id']}') {
        return;
      }
      _refreshDebounce?.cancel();
      _refreshDebounce = Timer(
        const Duration(milliseconds: 800),
        _refreshSchedule,
      );
    });
  }

  @override
  void dispose() {
    _refreshDebounce?.cancel();
    _eventSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshSchedule() async {
    final id = _asInt(_schedule['id']);
    if (id == null) return;
    try {
      final schedules = await widget.service.maintenanceSchedules(mine: true);
      final fresh = schedules.where((s) => _asInt(s['id']) == id).firstOrNull;
      if (!mounted || fresh == null) return;
      setState(() => _schedule = fresh);
      await _loadInspectionLogs();
    } catch (_) {
      // Giữ bản đang hiện; mở lại lịch sẽ tải mới.
    }
  }

  List<Map<String, dynamic>> _parseChecklistList(dynamic raw) {
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw.toString());
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _loadInspectionLogs() async {
    final id = _asInt(_schedule['id']);
    if (id == null) {
      if (mounted) setState(() => _loadingLogs = false);
      return;
    }
    if (mounted && !_loadingLogs) {
      setState(() {
        _loadingLogs = true;
        _logsError = null;
      });
    }
    try {
      final logs = await widget.service.scheduleInspectionLogs(id);
      if (mounted) {
        setState(() {
          _logs = logs;
          _logsError = null;
          _loadingLogs = false;
        });
      }
    } catch (e) {
      // Lỗi tải ≠ "chưa có lần kiểm tra": báo lỗi + cho thử lại.
      if (mounted) {
        setState(() {
          _logsError = LockerOpsService.errorMessage(e);
          _loadingLogs = false;
        });
      }
    }
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return context.l10n.commonUndetermined;
    final dt = parseServerDateTime(value);
    if (dt == null) return '$value';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)} ${two(dt.day)}/${two(dt.month)}/${dt.year}';
  }

  String _formatDateOnly(dynamic value) {
    if (value == null) return context.l10n.commonUndetermined;
    final dt = parseServerDateTime(value);
    if (dt == null) return '$value';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year}';
  }

  (String, bool) _remainingInfo(dynamic nextDueAtValue) {
    final nextDue = parseServerDateTime(nextDueAtValue);
    if (nextDue == null) return ('', false);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(nextDue.year, nextDue.month, nextDue.day);
    final dayDiff = targetDate.difference(today).inDays;

    if (dayDiff < 0) {
      return (context.l10n.techUiOverdueDays(-dayDiff), true);
    } else if (dayDiff == 0) {
      return (context.l10n.techUiDueToday, true);
    } else {
      // Gồm cả 1 ngày: bản tiếng Việt "Còn 1 ngày nữa đến hạn" giữ nguyên.
      return (context.l10n.techUiDueInDays(dayDiff), false);
    }
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? highlightColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: highlightColor ?? opsMutedText),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: opsMutedText),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: highlightColor ?? opsDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    final isDrone = s['droneUnitId'] != null;
    final lockerCode = s['lockerCode'];
    final lockerName = s['lockerName'];
    final targetLabel = isDrone
        ? 'Drone ${s['droneCode'] ?? s['droneUnitId'] ?? '—'}'
        : '${lockerName ?? context.l10n.urdKioskStation}${lockerCode != null ? " ($lockerCode)" : ""}';
    final lastDone = s['lastDoneAt'] != null
        ? _formatDateTime(s['lastDoneAt'])
        : null;
    final id = _asInt(s['id']);
    final rem = _remainingInfo(s['nextDueAt']);
    final due = s['due'] == true;
    final lifecycleStatus = (s['lifecycleStatus'] ??
            (s['active'] == false ? 'ENDED' : (due ? 'ONGOING' : 'UPCOMING')))
        .toString()
        .toUpperCase();
    final awaitingAdminReview = s['awaitingAdminReview'] == true;
    final pendingReportId = _asInt(s['pendingReportId']);
    final pendingReportStatus = s['pendingReportStatus']?.toString().toUpperCase();
    final pendingReportClosed = pendingReportStatus == 'RESOLVED' ||
        pendingReportStatus == 'REJECTED' ||
        pendingReportStatus == 'CLOSED';
    final hasOpenPendingReport = pendingReportId != null && !pendingReportClosed;
    final assignedId = s['assignedTechnicianId']?.toString();
    // KTV được giao kiểm tra thay 1 kỳ không phải "đã chuyển KTV" dù lịch vẫn đứng tên KTV thiết bị.
    final isSubstitute = scheduleIsSubstituteView(s);
    final substituteDone = isSubstitute && !scheduleIsActiveSubstitute(s);
    final substitutedAway = scheduleCycleSubstitutedAway(s);
    final isReassignedAway = !isSubstitute &&
        (s['reassignedToOther'] == true ||
            (assignedId != null && !widget.isMine));
    final assignedToMe = widget.isMine && !isReassignedAway;
    final assignedDisplayName =
        (s['assignedTechnicianName']?.toString().trim().isNotEmpty == true)
            ? s['assignedTechnicianName'].toString().trim()
            : (assignedId != null
                ? context.l10n.urdTechId(assignedId)
                : L10n.current.schedOtherTechnician);
    final substituteName =
        (s['substituteTechnicianName']?.toString().trim().isNotEmpty == true)
            ? s['substituteTechnicianName'].toString().trim()
            : L10n.current.schedOtherTechnician;
    final blockedReason = isReassignedAway
        ? L10n.current.schedAssignedToOther(assignedDisplayName)
        : substitutedAway
            ? L10n.current.schedPeriodGivenTo(substituteName)
        : substituteDone
            ? L10n.current.schedSubstituteDoneNext(assignedDisplayName)
        : hasOpenPendingReport
            ? context.l10n.techUiPrevFailedFinishTicket(pendingReportId)
            : assignedId != null && !assignedToMe && !isSubstitute
                ? context.l10n.techUiScheduleOtherTech
                : null;
    final canStartInspection = id != null &&
        !isReassignedAway &&
        !substituteDone &&
        !substitutedAway &&
        (!isSubstitute || widget.isMine) &&
        due &&
        lifecycleStatus == 'ONGOING' &&
        !awaitingAdminReview &&
        blockedReason == null;

    final rawPriority = (s['priority'] ?? 'NORMAL').toString().toUpperCase();
    final (priorityLabel, priorityColor) = switch (rawPriority) {
      'URGENT' => (context.l10n.techUiPriorityUrgent, const Color(0xFFDC2626)),
      'HIGH' => (context.l10n.techUiPriorityHigh, const Color(0xFFEA580C)),
      'LOW' => (context.l10n.techUiPriorityLow, const Color(0xFF64748B)),
      _ => (
        isDrone
            ? context.l10n.techUiPriorityNormalDrone
            : context.l10n.techUiPriorityNormalStation,
        const Color(0xFF0284C7),
      ),
    };

    final checklistItems = inspectionChecklistItems(s);
    final sopDescription = (s['description'] ?? '').toString().trim();
    final locationNote = (s['locationNote'] ?? '').toString().trim();

    // Dữ liệu đánh giá lịch sử kiểm tra (ưu tiên danh sách log từ API; fallback từ summary lịch nếu chưa có log)
    final hasPreviousRecord =
        _logs.isNotEmpty ||
        (!isReassignedAway && (s['lastDoneAt'] != null || s['lastResult'] != null));

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.88,
      child: Column(
        children: [
          // Thanh kéo drag handle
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

          // Header Modal
          TourAnchor('schedule-sheet-head', child: Padding(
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
                          if (id != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A)
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'SCH-$id',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: opsDark,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              s['title'] ?? context.l10n.techUiRoutineSchedule,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: opsDark,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF0284C7,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isDrone
                                  ? ((_asInt(s['intervalDays']) ?? 0) <= 0
                                      ? context.l10n.techUiDroneOneTime
                                      : context.l10n.techUiDroneRoutine)
                                  : context.l10n.techUiKioskRoutine,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0284C7),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.l10n.techUiSchedulePlanRecord,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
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
          )),
          const Divider(height: 1),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner phân biệt rõ ràng: Lịch định kỳ KHÔNG PHẢI sự cố
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDDD6FE)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.event_repeat,
                          size: 20,
                          color: Color(0xFF7C3AED),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isDrone
                                    ? ((_asInt(s['intervalDays']) ?? 0) <= 0
                                        ? context.l10n.techUiDroneOneTimePlan
                                        : context.l10n.techUiDroneMaintenancePlan)
                                    : context.l10n.techUiKioskInspectionPlan,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF5B21B6),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isDrone
                                    ? ((_asInt(s['intervalDays']) ?? 0) <= 0
                                        ? context.l10n.techUiDroneOneTimeNote
                                        : context.l10n.techUiDronePlanNote)
                                    : context.l10n.techUiKioskPlanNote,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF6D28D9),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Banner cảnh báo khi lịch đã được Admin phân công sang KTV khác
                  if (isReassignedAway) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.swap_horiz_rounded,
                            size: 20,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  L10n.current.schedAssignedToOtherTitle,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  L10n.current.schedPlanOwnedBy(assignedDisplayName),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFB45309),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Kỳ giao thay: KTV thay thấy mình chỉ làm 1 lần; KTV thiết bị thấy kỳ này đã giao cho ai.
                  if (isSubstitute || substitutedAway)
                    ScheduleSubstitutionBanner(
                      schedule: s,
                      padding: const EdgeInsets.only(bottom: 14),
                    ),

                  // Trạng thái ngắn gọn (không lặp lại thông tin đã nằm trong thẻ kế hoạch)
                  TourAnchor('schedule-sheet-badges', child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (scheduleIsDeleted(s))
                        _buildMiniPill(
                          icon: Icons.delete_outline_rounded,
                          text: L10n.current.schedDeletedBadge,
                          color: scheduleDeletedFg,
                        )
                      else if (isReassignedAway)
                        _buildMiniPill(
                          icon: Icons.swap_horiz_rounded,
                          text: L10n.current.schedReassignedLabel,
                          color: const Color(0xFFD97706),
                        )
                      else ...[
                        _buildMiniPill(
                          icon: lifecycleStatus == 'ENDED'
                              ? Icons.check_circle_outline
                              : lifecycleStatus == 'ONGOING'
                                  ? Icons.verified_outlined
                                  : Icons.schedule_outlined,
                          text: lifecycleStatus == 'ENDED'
                              ? L10n.current.schedLifecycleEnded
                              : lifecycleStatus == 'ONGOING'
                                  ? L10n.current.schedLifecycleOngoing
                                  : L10n.current.schedLifecycleUpcoming,
                          color: lifecycleStatus == 'ENDED'
                              ? const Color(0xFF64748B)
                              : lifecycleStatus == 'ONGOING'
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF2563EB),
                        ),
                        if (lifecycleStatus != 'ENDED' && rem.$1.isNotEmpty)
                          _buildMiniPill(
                            icon: Icons.timer_outlined,
                            text: rem.$1,
                            color: due
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF2563EB),
                          ),
                        if (awaitingAdminReview)
                          _buildMiniPill(
                            icon: Icons.hourglass_bottom_rounded,
                            text: L10n.current.schedAwaitingAdmin,
                            color: const Color(0xFF059669),
                          ),
                      ],
                    ],
                  )),
                  ScheduleDeletedNotice(schedule: s),
                  const SizedBox(height: 14),

                  // 1. THÔNG TIN CHUNG KẾ HOẠCH (GỘP 1 KHỐI DUY NHẤT, KHÔNG LẶP LẠI)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TourAnchor('schedule-sheet-location', child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isDrone ? LucideIcons.drone : Icons.inventory_2_outlined,
                                  size: 16,
                                  color: opsPrimary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    targetLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: opsDark,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    widget.onOpenDirections(s);
                                  },
                                  icon: const Icon(
                                    Icons.near_me_outlined,
                                    size: 13,
                                    color: opsPrimary,
                                  ),
                                  label: Text(
                                    L10n.current.commonDirections,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: opsPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    side: BorderSide(
                                      color: opsPrimary.withValues(alpha: 0.35),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if ((s['address']?.toString() ?? '').trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: opsMutedText,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      s['address'].toString(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: opsMutedText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (locationNote.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.push_pin_outlined,
                                    size: 14,
                                    color: Color(0xFF4F46E5),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      locationNote,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4F46E5),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        )),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                        ),
                        TourAnchor('schedule-sheet-plan', child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(
                              icon: Icons.event_available_outlined,
                              label: L10n.current.schedStartDateLabel,
                              value: _formatDateOnly(s['startDate'] ?? s['nextDueAt']),
                            ),
                            if (s['endDate'] != null) ...[
                              const SizedBox(height: 7),
                              _buildDetailRow(
                                icon: Icons.event_busy_outlined,
                                label: L10n.current.schedEndDateLabel,
                                value: _formatDateOnly(s['endDate']),
                              ),
                            ],
                            if (!isReassignedAway) ...[
                              const SizedBox(height: 7),
                              _buildDetailRow(
                                icon: Icons.event,
                                label: L10n.current.schedPeriodDueLabel,
                                value: lifecycleStatus == 'ENDED'
                                    ? L10n.current.schedNoRepeat
                                    : _formatDateOnly(s['nextDueAt']),
                                highlightColor: lifecycleStatus == 'ENDED'
                                    ? opsMutedText
                                    : due
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF16A34A),
                              ),
                            ],
                            const SizedBox(height: 7),
                            _buildDetailRow(
                              icon: Icons.repeat,
                              label: context.l10n.techUiRepeatCycleLabel,
                              value: (_asInt(s['intervalDays']) ?? 0) <= 0
                                  ? context.l10n.techHomeScheduleOneTime
                                  : context.l10n.techUiEveryDaysOnce(
                                      '${s['intervalDays']}',
                                    ),
                            ),
                            const SizedBox(height: 7),
                            _buildDetailRow(
                              icon: Icons.flag_outlined,
                              label: context.l10n.techUiPriorityLevelLabel,
                              value: priorityLabel,
                              highlightColor: priorityColor,
                            ),
                            const SizedBox(height: 7),
                            _buildDetailRow(
                              icon: Icons.engineering_outlined,
                              label: context.l10n.techUiTechnicianLabel,
                              value: isReassignedAway
                                  ? L10n.current.schedAssignedToName(assignedDisplayName)
                                  : assignedId == null
                                      ? context.l10n.techUiUnassignedWaiting
                                      : assignedToMe
                                          ? context.l10n.techUiYouAssigned
                                          : assignedDisplayName,
                              highlightColor: isReassignedAway
                                  ? const Color(0xFFD97706)
                                  : assignedToMe
                                      ? const Color(0xFF16A34A)
                                      : null,
                            ),
                            const SizedBox(height: 7),
                            _buildDetailRow(
                              icon: Icons.history,
                              label: isReassignedAway
                                  ? L10n.current.schedYourLastInspectionLabel
                                  : L10n.current.schedLastInspectionLabel,
                              value:
                                  lastDone ?? context.l10n.techUiNoInspectionHistory,
                            ),
                          ],
                        )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. BỘ TIÊU CHÍ KIỂM ĐỊNH KTV CẦN THỰC HIỆN (CHECKLIST SOP ADMIN TẠO)
                  TourAnchor('schedule-sheet-checklist', child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.checklist_rounded,
                              size: 16,
                              color: Color(0xFFEA580C),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                context.l10n.techUiChecklistCriteria(
                                  checklistItems.length,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: opsDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (checklistItems.isNotEmpty)
                          for (var i = 0; i < checklistItems.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 3.5,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFEA580C,
                                      ).withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${i + 1}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFEA580C),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      checklistItems[i].trim(),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: opsDark,
                                        fontWeight: FontWeight.w500,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ]
                        else
                          Text(
                            isDrone
                                ? context.l10n.techUiDroneFullCheck
                                : context.l10n.techUiKioskFullCheck,
                            style: const TextStyle(
                              fontSize: 12,
                              color: opsMutedText,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 14),

                  // 4. HƯỚNG DẪN NGHIỆP VỤ CHO KTV (GHI CHÚ SOP TỪ ADMIN - Ảnh 1)
                  if (sopDescription.isNotEmpty) ...[
                    TourAnchor('schedule-sheet-sop', child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                                color: Color(0xFFD97706),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  context.l10n.techUiSopGuide,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sopDescription,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF78350F),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 14),
                  ],

                  // 5. LỊCH SỬ KIỂM TRA (HIỂN THỊ TẤT CẢ CÁC LẦN ĐƯỢC PHÉP XEM; KTV CŨ CHỈ THẤY LỊCH SỬ CỦA MÌNH)
                  TourAnchor('schedule-sheet-history', child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.assignment_turned_in_outlined,
                              size: 16,
                              color: opsPrimary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isReassignedAway
                                    ? (_logs.length > 1
                                        ? L10n.current.schedYourHistoryCount(_logs.length)
                                        : L10n.current.schedYourHistory)
                                    : (_logs.length > 1
                                        ? '${context.l10n.techUiPrevResultLabel} (${L10n.current.schedTimes(_logs.length)})'
                                        : context.l10n.techUiPrevResultLabel),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: opsDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if (_loadingLogs) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                        ] else if (_logsError != null) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 16,
                                color: Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  context.l10n.techUiInspectionLogsFailed(
                                    _logsError!,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF991B1B),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _loadInspectionLogs,
                                child: Text(context.l10n.commonRetry),
                              ),
                            ],
                          ),
                        ] else if (_logs.isNotEmpty) ...[
                          for (var idx = 0; idx < _logs.length; idx++) ...[
                            if (idx > 0) ...[
                              const SizedBox(height: 14),
                              const Divider(height: 1, color: Color(0xFFCBD5E1)),
                              const SizedBox(height: 14),
                            ],
                            _buildInspectionLogBlock(
                              context,
                              log: _logs[idx],
                              schedule: s,
                              index: idx,
                              total: _logs.length,
                              fallbackPendingReportId:
                                  idx == 0 && !isReassignedAway ? pendingReportId : null,
                              isReassignedAway: isReassignedAway,
                            ),
                          ],
                        ] else if (hasPreviousRecord) ...[
                          _buildInspectionLogBlock(
                            context,
                            log: {
                              'status': s['lastResult'],
                              'createdAt': s['lastDoneAt'],
                              'createdReportId': pendingReportId,
                              'createdReportStatus': s['pendingReportStatus'],
                            },
                            schedule: s,
                            index: 0,
                            total: 1,
                            fallbackPendingReportId: pendingReportId,
                            isReassignedAway: isReassignedAway,
                          ),
                        ] else ...[
                          Text(
                            context.l10n.techUiNoPrevInspection,
                            style: const TextStyle(
                              fontSize: 12,
                              color: opsMutedText,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),

          // Bottom Action Buttons
          TourAnchor('schedule-sheet-actions', child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isReassignedAway)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.swap_horiz_rounded,
                            size: 16,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              L10n.current.schedAssignedOnlyYourHistory(assignedDisplayName),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (hasOpenPendingReport)
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onOpenReport(pendingReportId);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.assignment_turned_in_outlined,
                          size: 16,
                        ),
                        label: Text(
                          context.l10n.techUiHandleTicket(pendingReportId),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    )
                  else if (canStartInspection)
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onStartInspection(s);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.fact_check_outlined, size: 16),
                        label: Text(
                          context.l10n.techUiStartInspectionDue,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            awaitingAdminReview
                                ? Icons.hourglass_bottom_rounded
                                : lifecycleStatus == 'ENDED'
                                    ? Icons.check_circle_outline
                                    : Icons.schedule_outlined,
                            size: 16,
                            color: const Color(0xFF475569),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              awaitingAdminReview
                                  ? L10n.current.schedRecordedAwaitingAdmin
                                  : lifecycleStatus == 'ENDED'
                                      ? L10n.current.schedPlanEnded
                                      : blockedReason ?? L10n.current.schedNotDueUntil(_formatDateOnly(s['nextDueAt'])),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildInspectionLogBlock(
    BuildContext context, {
    required Map<String, dynamic> log,
    required Map<String, dynamic> schedule,
    required int index,
    required int total,
    required int? fallbackPendingReportId,
    required bool isReassignedAway,
  }) {
    final logCreatedAt = log['createdAt'];
    final logTechName = log['technicianName']?.toString().trim();
    final itemsToShow = _parseChecklistList(log['checklistResults']);
    final adminItems = _parseChecklistList(log['adminChecklistResults']);
    final repId = _asInt(log['createdReportId']) ?? fallbackPendingReportId;
    final repStatus = (log['createdReportStatus'] ??
            (repId == fallbackPendingReportId ? schedule['pendingReportStatus'] : '') ??
            '')
        .toString()
        .toUpperCase();
    final isReportClosed =
        repStatus == 'RESOLVED' || repStatus == 'REJECTED' || repStatus == 'CLOSED';
    final adminReviewedAt = log['adminReviewedAt'];
    final remediationReason = (log['remediationReason'] ?? '').toString().trim();
    final remediatedAt = log['remediatedAt'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (total > 1) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: index == 0
                        ? opsPrimary.withValues(alpha: 0.12)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    index == 0 ? L10n.current.schedLatestRound(total) : L10n.current.schedRound(total - index),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: index == 0 ? opsPrimary : const Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Thông tin thời gian & KTV thực hiện lượt kiểm tra (ẩn kết quả chung Đạt/Không đạt)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: 16,
                color: opsPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  logTechName != null && logTechName.isNotEmpty
                      ? context.l10n.techUiLogTimeWithTech(
                          _formatDateTime(logCreatedAt),
                          logTechName,
                        )
                      : context.l10n.techUiLogTime(
                          _formatDateTime(logCreatedAt),
                        ),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: opsDark,
                  ),
                ),
              ),
              if (log['bySubstitute'] == true)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFECDD3)),
                  ),
                  child: Text(
                    L10n.current.schedSubstituteTechnician,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFBE123C),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (remediationReason.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 15,
                      color: Color(0xFF059669),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        L10n.current.schedRelatedTicketResolved,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ],
                ),
                if (remediatedAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    L10n.current.schedRemediatedAt(_formatDateTime(remediatedAt)),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF047857),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  L10n.current.schedReasonText(remediationReason),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF065F46),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),

        // Chi tiết từng hạng mục checklist
        if (itemsToShow.isNotEmpty) ...[
          Row(
            children: [
              const Icon(
                Icons.checklist_rtl_rounded,
                size: 15,
                color: Color(0xFF0284C7),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.l10n.techUiItemDetails(itemsToShow.length),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < itemsToShow.length; i++) ...[
            Builder(
              builder: (_) {
                final item = itemsToShow[i];
                final itemLabel = (item['label'] ?? '').toString();
                final itemResult =
                    (item['result'] ?? 'NA').toString().toUpperCase();
                final itemNote = (item['note'] ?? '').toString().trim();
                final (resText, resBg, resFg, resBorder) = switch (itemResult) {
                  'PASS' => (
                    '✓ ${context.l10n.ddPass}',
                    const Color(0xFFDCFCE7),
                    const Color(0xFF166534),
                    const Color(0xFF86EFAC),
                  ),
                  'FAIL' => (
                    '✕ ${context.l10n.ddFail}',
                    const Color(0xFFFEE2E2),
                    const Color(0xFF991B1B),
                    const Color(0xFFFCA5A5),
                  ),
                  _ => (
                    '— ${context.l10n.techUiNotApplicable}',
                    const Color(0xFFF1F5F9),
                    const Color(0xFF475569),
                    const Color(0xFFCBD5E1),
                  ),
                };

                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: itemResult == 'FAIL'
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (itemResult == 'FAIL'
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF0284C7))
                                  .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: itemResult == 'FAIL'
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF0284C7),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              itemLabel.trim(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: itemResult == 'FAIL'
                                    ? const Color(0xFF991B1B)
                                    : opsDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: resBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: resBorder),
                            ),
                            child: Text(
                              resText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: resFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (itemNote.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.only(left: 28),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.edit_note_outlined,
                                size: 13,
                                color: Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  context.l10n.techUiTechNote(itemNote),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFB91C1C),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (item['photoUrls'] is List &&
                          (item['photoUrls'] as List).isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(left: 28),
                          child: AttachmentStrip(
                            attachments: (item['photoUrls'] as List)
                                .map(
                                  (u) => ReportAttachment(
                                    url: u.toString(),
                                    stage: ReportStage.inspection,
                                    createdAt:
                                        parseServerDateTime(logCreatedAt),
                                  ),
                                )
                                .toList(),
                            viewerTitle: itemLabel,
                          ),
                        ),
                      ],
                      if (itemResult == 'FAIL' && repId != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 28, top: 6),
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              widget.onOpenReport(repId);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isReportClosed
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isReportClosed
                                      ? const Color(0xFFA7F3D0)
                                      : const Color(0xFFFED7AA),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isReportClosed
                                        ? Icons.check_circle_outline
                                        : Icons.assignment_turned_in_outlined,
                                    size: 14,
                                    color: isReportClosed
                                        ? const Color(0xFF047857)
                                        : const Color(0xFFEA580C),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isReportClosed
                                        ? L10n.current.schedReportResolved(repId)
                                        : L10n.current.schedViewReport(repId),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isReportClosed
                                          ? const Color(0xFF047857)
                                          : const Color(0xFFC2410C),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 12,
                                    color: isReportClosed
                                        ? const Color(0xFF047857)
                                        : const Color(0xFFEA580C),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 6),
        ] else ...[
          Text(
            context.l10n.techUiNoItemResultsInLog,
            style: const TextStyle(
              fontSize: 11.5,
              color: opsMutedText,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Ghi chú chung của KTV khi kiểm tra
        if (log['note'] != null && log['note'].toString().trim().isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.comment_outlined, size: 14, color: opsDark),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.techUiTechNoteQuoted('${log['note']}'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: opsDark,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Ảnh minh chứng hiện trường KTV đã chụp (cho các bản ghi cũ nếu có)
        if (log['photoUrls'] is List && (log['photoUrls'] as List).isNotEmpty) ...[
          Builder(
            builder: (_) {
              final rawPhotos = log['photoUrls'] as List;
              final attachments = rawPhotos
                  .map(
                    (u) => ReportAttachment(
                      url: u.toString(),
                      stage: ReportStage.inspection,
                      createdAt: parseServerDateTime(logCreatedAt),
                    ),
                  )
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.techUiFieldPhotosCount(attachments.length),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AttachmentStrip(
                    attachments: attachments,
                    viewerTitle: context.l10n.techUiPrevInspectionPhotos,
                  ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ],

        // KẾT QUẢ QUẢN TRỊ VIÊN GHI NHẬN
        const SizedBox(height: 8),
        if (adminReviewedAt == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 16,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    repId != null && !isReportClosed
                        ? L10n.current.schedResolveBeforeReview(repId)
                        : L10n.current.schedNotRecordedByAdmin,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Builder(
            builder: (_) {
              final adminName =
                  (log['adminReviewerName'] ?? L10n.current.schedAdministrator).toString();
              final adminNote = (log['adminNote'] ?? '').toString().trim();
              final adminPhotos = log['adminPhotoUrls'] is List
                  ? (log['adminPhotoUrls'] as List)
                  : const [];
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFBBF7D0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 17,
                          color: Color(0xFF15803D),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            L10n.current.schedReviewedByAdmin,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      L10n.current.schedConfirmedBy(adminName, _formatDateTime(adminReviewedAt)),
                      style: const TextStyle(
                        fontSize: 11,
                        color: opsMutedText,
                      ),
                    ),
                    if (adminItems.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      for (final aItem in adminItems) ...[
                        Builder(
                          builder: (_) {
                            final lbl = (aItem['label'] ?? '').toString();
                            final res = (aItem['result'] ?? 'NA')
                                .toString()
                                .toUpperCase();
                            final nt = (aItem['note'] ?? '').toString().trim();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    res == 'PASS'
                                        ? '✓ '
                                        : res == 'FAIL'
                                            ? '✕ '
                                            : '— ',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: res == 'PASS'
                                          ? const Color(0xFF15803D)
                                          : res == 'FAIL'
                                              ? const Color(0xFFDC2626)
                                              : opsMutedText,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      nt.isNotEmpty ? '$lbl — $nt' : lbl,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: opsDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                    if (adminNote.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        L10n.current.schedAdminNote(adminNote),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          color: opsDark,
                        ),
                      ),
                    ],
                    if (adminPhotos.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      AttachmentStrip(
                        attachments: adminPhotos
                            .map(
                              (u) => ReportAttachment(
                                url: u.toString(),
                                stage: ReportStage.resolution,
                                createdAt:
                                    parseServerDateTime(adminReviewedAt),
                              ),
                            )
                            .toList(),
                        viewerTitle: L10n.current.schedAdminPhotos,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

        // Chỉ hiển thị link phiếu dự phòng ở dưới cùng nếu bản ghi cũ không có danh sách checklist mục không đạt
        if (repId != null &&
            !itemsToShow.any(
              (it) => (it['result'] ?? '').toString().toUpperCase() == 'FAIL',
            )) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              widget.onOpenReport(repId);
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isReportClosed
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isReportClosed
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFFED7AA),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isReportClosed
                        ? Icons.check_circle_outline
                        : Icons.assignment_turned_in_outlined,
                    size: 14,
                    color: isReportClosed
                        ? const Color(0xFF047857)
                        : const Color(0xFFEA580C),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isReportClosed
                        ? L10n.current.schedReportResolved(repId)
                        : L10n.current.schedViewReport(repId),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isReportClosed
                          ? const Color(0xFF047857)
                          : const Color(0xFFC2410C),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 12,
                    color: isReportClosed
                        ? const Color(0xFF047857)
                        : const Color(0xFFEA580C),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMiniPill({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
