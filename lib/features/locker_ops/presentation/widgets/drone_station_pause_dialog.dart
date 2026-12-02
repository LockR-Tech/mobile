import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';

/// Lý do KTV tạm dừng bay ở trạm — khớp `DroneFlightControl.SUSPENSION_REASONS` ở order-service.
const droneStationPauseReasons = ['WEATHER', 'LANDING_PAD', 'AIRSPACE', 'OPERATIONAL', 'OTHER'];

String droneStationPauseReasonLabel(BuildContext context, String reason) {
  final l10n = context.l10n;
  return switch (reason) {
    'WEATHER' => l10n.dtStationReasonWeather,
    'LANDING_PAD' => l10n.dtStationReasonLandingPad,
    'AIRSPACE' => l10n.dtStationReasonAirspace,
    'OPERATIONAL' => l10n.dtStationReasonOperational,
    _ => l10n.dtStationReasonOther,
  };
}

/// Hỏi lý do + ghi chú rồi gọi [submit]. Trả `true` khi đã dừng được (F3-G19).
/// Lỗi của server hiện ngay trong hộp thoại để KTV sửa và thử lại.
Future<bool> showDroneStationPauseDialog(
  BuildContext context, {
  required String stationName,
  required Future<void> Function(String reason, String note) submit,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _DroneStationPauseDialog(stationName: stationName, submit: submit),
  );
  return result == true;
}

class _DroneStationPauseDialog extends StatefulWidget {
  const _DroneStationPauseDialog({required this.stationName, required this.submit});

  final String stationName;
  final Future<void> Function(String reason, String note) submit;

  @override
  State<_DroneStationPauseDialog> createState() => _DroneStationPauseDialogState();
}

class _DroneStationPauseDialogState extends State<_DroneStationPauseDialog> {
  final _note = TextEditingController();
  String _reason = 'WEATHER';
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _error = context.l10n.dtStationErrNote);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.submit(_reason, note);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = LockerOpsService.errorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.dtStationPauseTitle(widget.stationName)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dtStationPauseBody, style: const TextStyle(fontSize: 13.5, height: 1.35)),
            const SizedBox(height: 12),
            Text(l10n.dtStationPauseReason, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final reason in droneStationPauseReasons)
                  ChoiceChip(
                    key: ValueKey('station-pause-reason-$reason'),
                    label: Text(droneStationPauseReasonLabel(context, reason)),
                    selected: _reason == reason,
                    onSelected: _sending ? null : (_) => setState(() => _reason = reason),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('station-pause-note'),
              controller: _note,
              enabled: !_sending,
              maxLength: 500,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.dtStationPauseNote,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12.5)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton.icon(
          key: const ValueKey('station-pause-confirm'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB91C1C)),
          onPressed: _sending ? null : _confirm,
          icon: _sending
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.pause_circle_outline),
          label: Text(l10n.dtStationPauseConfirm),
        ),
      ],
    );
  }
}
