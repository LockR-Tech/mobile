import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';

/// Lịch kiểm tra đã bị Admin xoá: server vẫn trả về trong nhóm "Đã kết thúc" (`lifecycleStatus = ENDED`)
/// kèm `deletedAt` / `deletedReason` để KTV xem lại lịch sử tới thời điểm xoá; không còn đến hạn, không nhắc.
bool scheduleIsDeleted(Map<String, dynamic> s) => s['deleted'] == true;

const scheduleDeletedBg = Color(0xFFFFF1F2);
const scheduleDeletedFg = Color(0xFFBE123C);
const scheduleDeletedBorder = Color(0xFFFECDD3);

/// Dải thông báo "Lịch đã bị xoá lúc … — Lý do: …". Trả về khoảng trống khi lịch chưa bị xoá.
class ScheduleDeletedNotice extends StatelessWidget {
  const ScheduleDeletedNotice({
    super.key,
    required this.schedule,
    this.margin = const EdgeInsets.only(top: 10),
  });

  final Map<String, dynamic> schedule;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    if (!scheduleIsDeleted(schedule)) return const SizedBox.shrink();
    final at = parseServerDateTime(schedule['deletedAt']);
    final reason = '${schedule['deletedReason'] ?? ''}'.trim();
    final l10n = L10n.current;
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheduleDeletedBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheduleDeletedBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.delete_outline_rounded, size: 15, color: scheduleDeletedFg),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '${at == null ? l10n.schedDeletedNoticeNoTime : l10n.schedDeletedNotice(formatDateTimeVn(at))}'
              ' ${l10n.schedDeletedReason(reason.isEmpty ? '—' : reason)}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF9F1239),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
