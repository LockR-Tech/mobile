import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_labels.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Tải một trang (Spring Page: `content`, `totalPages`, `number`/`page`).
typedef DroneHistoryPageLoader = Future<Map<String, dynamic>> Function(int page);

/// Danh sách có "Xem thêm" dùng chung cho lịch sử chuyến bay và đơn đã xong của KTV drone (F3-G19).
class _PagedHistoryList extends StatefulWidget {
  const _PagedHistoryList({
    required this.title,
    required this.subtitle,
    required this.emptyText,
    required this.load,
    required this.itemBuilder,
    required this.firstItemTour,
    this.scrollController,
  });

  final String title;
  final String subtitle;
  final String emptyText;
  final DroneHistoryPageLoader load;
  final Widget Function(BuildContext context, Map<String, dynamic> item) itemBuilder;
  /// Bọc thẻ đầu tiên bằng neo hướng dẫn (viết thẳng `TourAnchor('…')` để test quét được).
  final Widget Function(Widget child) firstItemTour;
  final ScrollController? scrollController;

  @override
  State<_PagedHistoryList> createState() => _PagedHistoryListState();
}

class _PagedHistoryListState extends State<_PagedHistoryList> {
  final List<Map<String, dynamic>> _items = [];
  int _nextPage = 0;
  int _totalPages = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  bool get _hasMore => _nextPage < _totalPages;

  Future<void> _loadMore() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_nextPage);
      final content = (page['content'] as List?)
              ?.whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _items.addAll(content);
        _totalPages = (page['totalPages'] as num?)?.toInt() ?? 0;
        _nextPage += 1;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = LockerOpsService.errorMessage(error);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(widget.subtitle, style: const TextStyle(fontSize: 12.5, color: opsMutedText)),
        const SizedBox(height: 14),
        for (final (index, item) in _items.indexed)
          index == 0
              ? widget.firstItemTour(widget.itemBuilder(context, item))
              : widget.itemBuilder(context, item),
        if (_error != null) ...[
          OpsBanner(tone: OpsBannerTone.danger, icon: Icons.cloud_off_outlined, text: _error!),
          const SizedBox(height: 8),
          Center(child: OutlinedButton(onPressed: _loadMore, child: Text(context.l10n.commonRetry))),
        ] else if (_loading)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text(widget.emptyText, style: const TextStyle(color: opsMutedText))),
          )
        else if (_hasMore)
          Center(
            child: TextButton.icon(
              key: const ValueKey('drone-history-more'),
              onPressed: _loadMore,
              icon: const Icon(Icons.expand_more),
              label: Text(context.l10n.dtHistoryLoadMore),
            ),
          ),
      ],
    );
  }
}

Widget _historyCard({
  required Key key,
  required String title,
  required String chip,
  required Color chipColor,
  required List<String> lines,
  String? footer,
  VoidCallback? onTap,
}) {
  return Padding(
    key: key,
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: opsBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: chipColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      chip,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: chipColor),
                    ),
                  ),
                  if (onTap != null) const Icon(Icons.chevron_right, color: opsMutedText),
                ],
              ),
              for (final line in lines) ...[
                const SizedBox(height: 4),
                Text(line, style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155))),
              ],
              if (footer != null) ...[
                const SizedBox(height: 6),
                Text(footer, style: const TextStyle(fontSize: 12, color: opsMutedText)),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

Color _outcomeColor(String? status) => switch ((status ?? '').toUpperCase()) {
      'COMPLETED' || 'DEPOSITED' => const Color(0xFF15803D),
      'CANCELED' || 'FAILED' || 'DROP_REPORTED' => const Color(0xFFB91C1C),
      'EXPIRED' => const Color(0xFFB45309),
      _ => opsPrimary,
    };

String _route(Object? from, Object? to) => '${from ?? '—'} → ${to ?? '—'}';

/// Lịch sử chuyến bay của một drone KTV phụ trách. Chuyến do KTV khác làm chỉ xem tóm tắt;
/// chuyến của mình bấm mở được chi tiết đơn.
class DroneFlightHistorySheet extends StatelessWidget {
  const DroneFlightHistorySheet({
    super.key,
    required this.droneLabel,
    required this.load,
    required this.onOpenOrder,
    this.scrollController,
  });

  final String droneLabel;
  final DroneHistoryPageLoader load;
  final void Function(int orderId) onOpenOrder;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PagedHistoryList(
      title: l10n.dtFlightHistory,
      subtitle: l10n.dtFlightHistoryOf(droneLabel),
      emptyText: l10n.dtFlightHistoryEmpty,
      load: load,
      firstItemTour: (child) => TourAnchor('drone-flights-first', child: child),
      scrollController: scrollController,
      itemBuilder: (context, flight) {
        final orderId = (flight['orderId'] as num?)?.toInt();
        final mine = flight['handledByMe'] == true;
        final launched = parseServerDateTime(flight['launchedAt']);
        final ended = parseServerDateTime(flight['endedAt']);
        final battery = flight['batteryPercentAtLaunch'];
        final technician = '${flight['technicianName'] ?? ''}'.trim();
        return _historyCard(
          key: ValueKey('drone-flight-${flight['missionId']}'),
          title: '${flight['orderCode'] ?? '#${orderId ?? ''}'}',
          chip: droneMissionStatusLabel(flight['missionStatus'] as String?),
          chipColor: _outcomeColor(flight['missionStatus'] as String?),
          lines: [
            _route(flight['sourceLockerName'], flight['destinationLockerName']),
            if (launched != null) l10n.dtFlightLaunchedAt(formatDateTimeVn(launched)),
            if (ended != null) l10n.dtFlightEndedAt(formatDateTimeVn(ended)),
            if (battery != null) l10n.dtFlightBattery('$battery'),
          ],
          footer: mine
              ? l10n.dtFlightHandledByMe
              : technician.isEmpty
                  ? null
                  : l10n.dtFlightHandledBy(technician),
          onTap: mine && orderId != null ? () => onOpenOrder(orderId) : null,
        );
      },
    );
  }
}

/// Đơn đã xong (hoàn tất / huỷ / quá hạn) mà KTV từng phụ trách; bấm mở chi tiết đơn.
class DroneOrderHistorySheet extends StatelessWidget {
  const DroneOrderHistorySheet({
    super.key,
    required this.load,
    required this.onOpenOrder,
    this.scrollController,
  });

  final DroneHistoryPageLoader load;
  final void Function(int orderId) onOpenOrder;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PagedHistoryList(
      title: l10n.dtOrderHistory,
      subtitle: l10n.dtOrderHistoryHint,
      emptyText: l10n.dtOrderHistoryEmpty,
      load: load,
      firstItemTour: (child) => TourAnchor('drone-history-first', child: child),
      scrollController: scrollController,
      itemBuilder: (context, order) {
        final orderId = (order['orderId'] as num?)?.toInt();
        final source = order['sourceLocker'] is Map ? (order['sourceLocker'] as Map)['name'] : null;
        final destination =
            order['destinationLocker'] is Map ? (order['destinationLocker'] as Map)['name'] : null;
        final updated = parseServerDateTime(order['completedAt'] ?? order['updatedAt']);
        final drone = '${order['droneCode'] ?? ''}'.trim();
        return _historyCard(
          key: ValueKey('drone-history-order-$orderId'),
          title: '${order['orderCode'] ?? '#${orderId ?? ''}'}',
          chip: droneOrderStatusLabel(order['status'] as String?),
          chipColor: _outcomeColor(order['status'] as String?),
          lines: [
            _route(source, destination),
            if (drone.isNotEmpty) drone,
          ],
          footer: updated == null ? null : l10n.dtOrderHistoryUpdated(formatDateTimeVn(updated)),
          onTap: orderId == null ? null : () => onOpenOrder(orderId),
        );
      },
    );
  }
}

/// Nhật ký drone ↔ tủ của một đơn, thu gọn mặc định; mở ra mới tải (F3-G19).
/// Một thông điệp drone – tủ có phải lỗi không — cùng quy tắc với web admin (`isDroneCommLogError`).
/// SUCCESS / PROCESSED / IGNORED có mã hay ghi chú vẫn là thông tin (vd. "Xác thực mã ArUco hợp lệ",
/// DUPLICATE_MARKER); còn lại là lỗi khi có mã lỗi hoặc trạng thái xử lý báo lỗi.
bool isDroneCommLogError(Map<String, dynamic> log) {
  final processing = '${log['processingStatus'] ?? ''}'.toUpperCase();
  if (const {'IGNORED', 'SUCCESS', 'PROCESSED'}.contains(processing)) return false;
  final status = processing.isNotEmpty ? processing : '${log['ackStatus'] ?? log['publishStatus'] ?? ''}'.toUpperCase();
  final code = log['errorCode'];
  return (code != null && '$code'.trim().isNotEmpty) ||
      const {'REJECTED', 'FAILED', 'ERROR', 'ABORTED', 'TIMEOUT'}.contains(status);
}

class DroneCommLogSection extends StatefulWidget {
  const DroneCommLogSection({super.key, required this.orderId, required this.load});

  final int orderId;
  final Future<List<Map<String, dynamic>>> Function(int orderId) load;

  @override
  State<DroneCommLogSection> createState() => _DroneCommLogSectionState();
}

class _DroneCommLogSectionState extends State<DroneCommLogSection> {
  bool _expanded = false;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>>? _logs;

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await widget.load(widget.orderId);
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = LockerOpsService.errorMessage(error);
        _loading = false;
      });
    }
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded && _logs == null && !_loading) _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logs = _logs;
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: opsBorder),
      ),
      child: Column(
        children: [
          ListTile(
            key: const ValueKey('drone-comm-log-toggle'),
            leading: const Icon(Icons.swap_vert_circle_outlined, color: opsPrimary),
            title: Text(l10n.dtCommLogTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(
              logs == null ? l10n.dtCommLogHint : l10n.dtCommLogCount('${logs.length}'),
              style: const TextStyle(fontSize: 12.5),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_expanded)
                  IconButton(
                    tooltip: l10n.commonRetry,
                    onPressed: _loading ? null : _fetch,
                    icon: const Icon(Icons.refresh),
                  ),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: _toggle,
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_loading && logs == null)
                    const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                  else if (_error != null)
                    OpsBanner(tone: OpsBannerTone.danger, icon: Icons.cloud_off_outlined, text: _error!)
                  else if (logs == null || logs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(l10n.dtCommLogEmpty, style: const TextStyle(color: opsMutedText)),
                    )
                  else
                    for (final log in logs) _logRow(log),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _logRow(Map<String, dynamic> log) {
    final at = parseServerDateTime(log['timestamp']);
    final status = '${log['processingStatus'] ?? log['ackStatus'] ?? log['publishStatus'] ?? ''}'.toUpperCase();
    final failed = isDroneCommLogError(log);
    final pending = !failed && const {'PENDING', 'PROCESSING'}.contains(status);
    final source = '${log['sourceDevice'] ?? ''}'.trim();
    final destination = '${log['destinationDevice'] ?? ''}'.trim();
    final devices = source.isEmpty && destination.isEmpty ? null : '${source.isEmpty ? '?' : source} → ${destination.isEmpty ? '?' : destination}';
    // Backend ghi cả ghi chú của bước thành công vào errorMessage ⇒ chỉ tô đỏ và hiện mã lỗi khi bước lỗi thật.
    final note = [if (failed) log['errorCode'], log['errorMessage']]
        .whereType<Object>()
        .map((e) => '$e'.trim())
        .where((e) => e.isNotEmpty)
        .join(' — ');
    return Container(
      key: ValueKey('drone-comm-log-${log['id']}'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: failed ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: failed ? const Color(0xFFFECACA) : opsBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${log['eventType'] ?? '—'}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
              if (status.isNotEmpty)
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: failed
                        ? const Color(0xFFB91C1C)
                        : pending
                            ? const Color(0xFFB45309)
                            : const Color(0xFF15803D),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [formatDateTimeVn(at), if (devices != null) devices].join(' · '),
            style: const TextStyle(fontSize: 11.5, color: opsMutedText),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note,
              key: ValueKey('drone-comm-log-note-${log['id']}'),
              style: TextStyle(fontSize: 12, color: failed ? const Color(0xFFB91C1C) : opsMutedText),
            ),
          ],
        ],
      ),
    );
  }
}
