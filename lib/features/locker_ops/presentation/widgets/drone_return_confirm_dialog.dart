import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// Hộp "Drone đã về trạm". Dùng chung cho KTV drone đã phóng chuyến (tab Điều phối) và KTV tủ phụ trách trạm về
/// (tab Kiểm tra, F1-G23). `null` khi KTV bấm "Chưa".
///
/// F1-G26 — có [liveBatteryPercent] (Pi vừa đọc từ Pixhawk, máy chủ gửi kèm) ⇒ hiện sẵn số pin, KTV chỉ bấm xác
/// nhận; kết quả `battery: null` để máy chủ lấy số mới nhất lúc bấm. "Sửa số pin" mở ô nhập khi KTV thấy số trên
/// drone khác. Không có pin sống ⇒ KTV nhập mức pin đọc trên drone (bắt buộc, 0–100) như trước.
///
/// Không điền sẵn pin đang lưu của drone: số đó thường là pin lúc phóng, KTV bấm luôn thì drone pin yếu vẫn về
/// "Sẵn sàng" thay vì "Đang sạc".
Future<({int? battery, String note})?> showDroneReturnConfirmDialog(
  BuildContext context, {
  required bool overdue,
  required int minPreflightBatteryPercent,
  int? liveBatteryPercent,
  String? liveBatterySource,
  DateTime? liveBatteryAt,
}) async {
  final batteryCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String? error;
  final hasLive = liveBatteryPercent != null &&
      liveBatteryPercent >= 0 &&
      liveBatteryPercent <= 100;
  var manual = !hasLive;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final low = hasLive && liveBatteryPercent <= minPreflightBatteryPercent;
        final sourceLabel = liveBatterySource == 'VOLTAGE_ESTIMATE'
            ? ctx.l10n.dtReturnLiveBatterySourceVoltage
            : ctx.l10n.dtReturnLiveBatterySourcePixhawk;
        final at = liveBatteryAt == null
            ? ''
            : ' · ${ctx.l10n.dtReturnLiveBatteryAt(DateFormat('HH:mm:ss').format(liveBatteryAt.toLocal()))}';
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(ctx.l10n.dtReturnConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overdue
                    ? ctx.l10n.dtReturnConfirmHintOverdue
                    : manual
                        ? ctx.l10n.dtReturnConfirmHint(minPreflightBatteryPercent)
                        : ctx.l10n.dtReturnConfirmHintLive(minPreflightBatteryPercent),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              if (!manual)
                Container(
                  key: const ValueKey('drone-return-live-battery'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: low ? const Color(0xFFFFF7ED) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: low ? const Color(0xFFFDBA74) : const Color(0xFF86EFAC),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        low ? Icons.battery_alert_rounded : Icons.battery_full_rounded,
                        color: low ? const Color(0xFFEA580C) : const Color(0xFF16A34A),
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ctx.l10n.dtReturnLiveBatteryValue(liveBatteryPercent!),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$sourceLabel$at',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                TextField(
                  key: const ValueKey('drone-return-battery'),
                  controller: batteryCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: ctx.l10n.dtReturnBatteryLabel,
                    suffixText: '%',
                    errorText: error,
                    isDense: true,
                  ),
                ),
              if (hasLive)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('drone-return-toggle-manual'),
                    onPressed: () => setLocal(() {
                      manual = !manual;
                      error = null;
                    }),
                    child: Text(
                      manual ? ctx.l10n.dtReturnUseLiveBattery : ctx.l10n.dtReturnEditBattery,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                minLines: 1,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  label: OptionalText(ctx.l10n.dtNoteOptional),
                  isDense: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.commonNotYet),
            ),
            FilledButton(
              key: const ValueKey('drone-return-submit'),
              onPressed: () {
                if (manual) {
                  final value = int.tryParse(batteryCtrl.text.trim());
                  if (value == null || value < 0 || value > 100) {
                    setLocal(() => error = ctx.l10n.dtReturnBatteryInvalid);
                    return;
                  }
                }
                Navigator.pop(ctx, true);
              },
              child: Text(ctx.l10n.dtReturnConfirmAction),
            ),
          ],
        );
      },
    ),
  );
  final battery = manual ? int.tryParse(batteryCtrl.text.trim()) : null;
  final note = noteCtrl.text;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    batteryCtrl.dispose();
    noteCtrl.dispose();
  });
  if (ok != true || (manual && battery == null)) return null;
  return (battery: battery, note: note);
}
