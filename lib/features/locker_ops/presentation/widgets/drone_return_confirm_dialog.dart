import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// Hộp "Drone đã về trạm": KTV nhập mức pin đọc trên drone (bắt buộc, 0–100) và ghi chú. Dùng chung cho KTV drone
/// đã phóng chuyến (tab Điều phối) và KTV tủ phụ trách trạm về (tab Kiểm tra, F1-G23). `null` khi KTV bấm "Chưa".
///
/// Ô pin để trống, không điền sẵn pin đang lưu: số đó thường là pin lúc phóng, KTV bấm luôn thì drone pin yếu vẫn
/// về "Sẵn sàng" thay vì "Đang sạc". KTV phải đọc pin thật trên drone.
Future<({int battery, String note})?> showDroneReturnConfirmDialog(
  BuildContext context, {
  required bool overdue,
  required int minPreflightBatteryPercent,
}) async {
  final batteryCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(ctx.l10n.dtReturnConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              overdue
                  ? ctx.l10n.dtReturnConfirmHintOverdue
                  : ctx.l10n.dtReturnConfirmHint(minPreflightBatteryPercent),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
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
              final value = int.tryParse(batteryCtrl.text.trim());
              if (value == null || value < 0 || value > 100) {
                setLocal(() => error = ctx.l10n.dtReturnBatteryInvalid);
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(ctx.l10n.dtReturnConfirmAction),
          ),
        ],
      ),
    ),
  );
  final battery = int.tryParse(batteryCtrl.text.trim());
  final note = noteCtrl.text;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    batteryCtrl.dispose();
    noteCtrl.dispose();
  });
  if (ok != true || battery == null) return null;
  return (battery: battery, note: note);
}
