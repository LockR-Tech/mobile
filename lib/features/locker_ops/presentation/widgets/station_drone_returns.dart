import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

/// F1-G23 — tab "Kiểm tra tủ" của KTV tủ: drone đang bay về (hoặc quá hạn chưa về) các trạm mình phụ trách
/// (`GET /api/locker-technician/drone-orders/returning`). Mỗi chuyến một thẻ có nút "Drone đã về trạm"; KTV drone
/// đã phóng chuyến cũng xác nhận được, ai bấm trước thì chuyến được ghi nhận. Không có chuyến ⇒ không hiện gì.
class StationDroneReturnsSection extends StatelessWidget {
  const StationDroneReturnsSection({
    required this.items,
    required this.busyOrderIds,
    required this.onConfirm,
    super.key,
  });

  /// Bản ghi `StationDroneReturnView` của server.
  final List<Map<String, dynamic>> items;

  /// Đơn đang gửi xác nhận — khoá nút để không bấm hai lần.
  final Set<int> busyOrderIds;

  final void Function(Map<String, dynamic> item) onConfirm;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final anyOverdue = items.any((i) => '${i['status']}' == 'OVERDUE');
    return Column(
      key: const ValueKey('station-drone-returns'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpsBanner(
          tone: anyOverdue ? OpsBannerTone.danger : OpsBannerTone.info,
          icon: LucideIcons.drone,
          title: context.l10n.techDroneReturnsTitle(items.length),
          text: context.l10n.techDroneReturnsHint,
        ),
        for (final item in items) ...[
          const SizedBox(height: 8),
          _ReturnCard(
            item: item,
            busy: busyOrderIds.contains(_asInt(item['orderId'])),
            onConfirm: () => onConfirm(item),
          ),
        ],
      ],
    );
  }
}

class _ReturnCard extends StatelessWidget {
  const _ReturnCard({
    required this.item,
    required this.busy,
    required this.onConfirm,
  });

  final Map<String, dynamic> item;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final orderId = _asInt(item['orderId']);
    final overdue = '${item['status']}' == 'OVERDUE';
    final color = overdue ? const Color(0xFFDC2626) : const Color(0xFF0369A1);
    final station = _text(item['stationName']) ?? l10n.dtReturnHomeStation;
    final deadline = parseServerDateTime(item['deadlineAt']);
    final statusLine = overdue
        ? l10n.dtReturnOverdue(station)
        : deadline == null
            ? l10n.dtReturnInProgress(station)
            : l10n.dtReturnInProgressBy(station, formatDateTimeVn(deadline));
    final drone = _text(item['droneCode']) ?? '#${item['droneUnitId'] ?? '?'}';
    final order = _text(item['orderCode']) ?? '#${orderId ?? '?'}';
    final launchedBy = _text(item['launchedByName']);
    return OpsCard(
      key: ValueKey('station-drone-return-$orderId'),
      padding: const EdgeInsets.all(14),
      border: Border.all(color: color.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(LucideIcons.drone, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.techDroneReturnDrone(drone, order),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: opsDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            statusLine,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (launchedBy != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.techDroneReturnLaunchedBy(launchedBy),
              style: const TextStyle(fontSize: 12, color: opsMutedText),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton.icon(
            key: ValueKey('station-drone-return-confirm-$orderId'),
            onPressed: busy || orderId == null ? null : onConfirm,
            style: FilledButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: busy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(LucideIcons.drone, size: 16),
            label: Text(
              l10n.dtReturnConfirmAction,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

int? _asInt(Object? value) =>
    value is int ? value : int.tryParse('${value ?? ''}');

String? _text(Object? value) {
  final s = value?.toString().trim() ?? '';
  return s.isEmpty ? null : s;
}
