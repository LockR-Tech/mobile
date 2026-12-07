import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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

/// Tab "Lịch sử đơn" chuyên biệt cho KTV Drone: gộp các đơn KTV đã nhận (đang thực hiện + đã kết thúc),
/// có thẻ thống kê nhanh, bộ lọc trạng thái, tìm kiếm, kéo tải lại và phân trang.
class DroneOrderHistoryTab extends StatefulWidget {
  const DroneOrderHistoryTab({
    super.key,
    required this.load,
    required this.onOpenOrder,
    this.activeOrders = const [],
    this.myUserId,
    this.refreshRevision = 0,
  });

  final DroneHistoryPageLoader load;
  final void Function(int orderId) onOpenOrder;
  final List<Map<String, dynamic>> activeOrders;
  final String? myUserId;
  final int refreshRevision;

  @override
  State<DroneOrderHistoryTab> createState() => _DroneOrderHistoryTabState();
}

class _DroneOrderHistoryTabState extends State<DroneOrderHistoryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final List<Map<String, dynamic>> _finishedItems = [];
  final TextEditingController _searchController = TextEditingController();
  int _nextPage = 0;
  int _totalPages = 1;
  int _totalFinishedElements = 0;
  bool _loading = false;
  String? _error;
  String _statusFilter = 'ALL'; // ALL | ACTIVE | COMPLETED | FAILED

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant DroneOrderHistoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _reload();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasMore => _nextPage < _totalPages;

  Future<void> _reload() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _nextPage = 0;
      _totalPages = 1;
    });
    try {
      final page = await widget.load(0);
      final content = (page['content'] as List?)
              ?.whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _finishedItems
          ..clear()
          ..addAll(content);
        _totalPages = (page['totalPages'] as num?)?.toInt() ?? 0;
        _totalFinishedElements =
            (page['totalElements'] as num?)?.toInt() ?? content.length;
        _nextPage = 1;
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

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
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
        final existingIds = _finishedItems
            .map((e) => (e['orderId'] as num?)?.toInt())
            .whereType<int>()
            .toSet();
        for (final item in content) {
          final id = (item['orderId'] as num?)?.toInt();
          if (id == null || existingIds.add(id)) {
            _finishedItems.add(item);
          }
        }
        _totalPages = (page['totalPages'] as num?)?.toInt() ?? _totalPages;
        _totalFinishedElements =
            (page['totalElements'] as num?)?.toInt() ?? _finishedItems.length;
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

  bool _isMyActiveOrder(Map<String, dynamic> order) {
    final uid = widget.myUserId?.trim();
    if (uid == null || uid.isEmpty) return false;
    final pickup = order['pickup'];
    if (pickup is Map) {
      final pickupTechId = pickup['technicianId']?.toString().trim();
      final pickupStatus = '${pickup['status'] ?? ''}'.toUpperCase();
      if (pickupTechId == uid &&
          const {'ACCEPTED', 'PICKED_UP', 'CARRYING', 'LOADED', 'COMPLETED'}
              .contains(pickupStatus)) {
        return true;
      }
    }
    final assignedBy = order['assignedByUserId']?.toString().trim();
    if (assignedBy == uid) return true;
    final mission = order['mission'];
    if (mission is Map &&
        mission['assignedByUserId']?.toString().trim() == uid) {
      return true;
    }
    return false;
  }

  static bool _isCompletedStatus(String status) =>
      const {'COMPLETED', 'DEPOSITED'}.contains(status);

  static bool _isFailedOrCanceledStatus(String status) =>
      const {'CANCELED', 'CANCELLED', 'FAILED', 'EXPIRED', 'DROP_REPORTED'}
          .contains(status);

  List<Map<String, dynamic>> get _myActiveOrders => widget.activeOrders
      .where(_isMyActiveOrder)
      .toList(growable: false);

  List<Map<String, dynamic>> get _combinedOrders {
    final seen = <int>{};
    final out = <Map<String, dynamic>>[];
    for (final order in _myActiveOrders) {
      final id = (order['orderId'] as num?)?.toInt();
      if (id == null || seen.add(id)) {
        out.add({...order, '_isActiveOrder': true});
      }
    }
    for (final order in _finishedItems) {
      final id = (order['orderId'] as num?)?.toInt();
      if (id == null || seen.add(id)) {
        out.add({...order, '_isActiveOrder': false});
      }
    }
    return out;
  }

  List<Map<String, dynamic>> get _filteredOrders {
    final q = _searchController.text.trim().toLowerCase();
    return _combinedOrders.where((order) {
      final isActive = order['_isActiveOrder'] == true;
      final status = '${order['status'] ?? ''}'.toUpperCase();
      switch (_statusFilter) {
        case 'ACTIVE':
          if (!isActive) return false;
          break;
        case 'COMPLETED':
          if (isActive || !_isCompletedStatus(status)) return false;
          break;
        case 'FAILED':
          if (isActive || !_isFailedOrCanceledStatus(status)) return false;
          break;
      }
      if (q.isEmpty) return true;
      final orderCode = '${order['orderCode'] ?? ''}'.toLowerCase();
      final orderId = '${order['orderId'] ?? ''}'.toLowerCase();
      final drone = '${order['droneCode'] ?? ''}'.toLowerCase();
      final src = order['sourceLocker'] is Map
          ? '${(order['sourceLocker'] as Map)['name'] ?? ''}'.toLowerCase()
          : '';
      final dst = order['destinationLocker'] is Map
          ? '${(order['destinationLocker'] as Map)['name'] ?? ''}'.toLowerCase()
          : '';
      return orderCode.contains(q) ||
          orderId.contains(q) ||
          drone.contains(q) ||
          src.contains(q) ||
          dst.contains(q);
    }).toList(growable: false);
  }

  Widget _statBox({
    required String label,
    required int count,
    required Color accent,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: opsBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: accent),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: opsMutedText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final l10n = context.l10n;
    final orderId = (order['orderId'] as num?)?.toInt();
    final isActive = order['_isActiveOrder'] == true;
    final status = '${order['status'] ?? ''}'.toUpperCase();
    final source = order['sourceLocker'] is Map
        ? (order['sourceLocker'] as Map)['name']
        : null;
    final destination = order['destinationLocker'] is Map
        ? (order['destinationLocker'] as Map)['name']
        : null;
    final drone = '${order['droneCode'] ?? ''}'.trim();
    final updated = parseServerDateTime(
      order['completedAt'] ?? order['updatedAt'] ?? order['createdAt'],
    );
    final pickup = order['pickup'] is Map
        ? Map<String, dynamic>.from(order['pickup'] as Map)
        : null;
    final pickupAddress = '${pickup?['pickupAddress'] ?? ''}'.trim();
    final hasPickupRole = pickup != null &&
        widget.myUserId != null &&
        '${pickup['technicianId'] ?? ''}' == widget.myUserId;
    final failureReason =
        '${order['failureReason'] ?? order['cancelReason'] ?? ''}'.trim();
    final statusColor = isActive ? opsPrimary : _outcomeColor(status);
    final statusLabel = isActive
        ? (isEn ? 'In progress' : 'Đang thực hiện')
        : droneOrderStatusLabel(order['status'] as String?);

    return Padding(
      key: ValueKey('drone-history-order-$orderId'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: orderId == null ? null : () => widget.onOpenOrder(orderId),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isActive
                    ? opsPrimary.withValues(alpha: 0.35)
                    : opsBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isActive
                            ? LucideIcons.drone
                            : _isCompletedStatus(status)
                                ? Icons.check_circle_outline_rounded
                                : Icons.error_outline_rounded,
                        size: 18,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order['orderCode'] ?? '#${orderId ?? ''}'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (hasPickupRole)
                            Text(
                              isEn
                                  ? 'Home pickup & dispatch'
                                  : 'Lấy hàng tận nơi & điều phối',
                              style: const TextStyle(
                                fontSize: 11,
                                color: opsPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: opsMutedText,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.route_rounded,
                        size: 15,
                        color: opsMutedText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _route(source, destination),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
                if (pickupAddress.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: opsMutedText,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pickupAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: opsMutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (drone.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.precision_manufacturing_outlined,
                              size: 13,
                              color: Color(0xFF475569),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              drone,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (updated != null)
                      Text(
                        l10n.dtOrderHistoryUpdated(formatDateTimeVn(updated)),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: opsMutedText,
                        ),
                      ),
                  ],
                ),
                if (failureReason.isNotEmpty &&
                    _isFailedOrCanceledStatus(status)) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text(
                      failureReason,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final l10n = context.l10n;
    final activeCount = _myActiveOrders.length;
    final completedCount = _finishedItems
        .where((o) => _isCompletedStatus('${o['status'] ?? ''}'.toUpperCase()))
        .length;
    final failedCount = _finishedItems
        .where(
          (o) => _isFailedOrCanceledStatus('${o['status'] ?? ''}'.toUpperCase()),
        )
        .length;
    final totalCount = _totalFinishedElements + activeCount;
    final items = _filteredOrders;

    final filters = <(String, String)>[
      ('ALL', isEn ? 'All ($totalCount)' : 'Tất cả ($totalCount)'),
      (
        'ACTIVE',
        isEn ? 'In progress ($activeCount)' : 'Đang thực hiện ($activeCount)',
      ),
      (
        'COMPLETED',
        isEn ? 'Completed ($completedCount)' : 'Hoàn tất ($completedCount)',
      ),
      (
        'FAILED',
        isEn ? 'Canceled / Failed ($failedCount)' : 'Huỷ / Quá hạn ($failedCount)',
      ),
    ];

    return RefreshIndicator(
      onRefresh: _reload,
      color: opsPrimary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          // 3 thẻ tóm tắt số liệu đơn KTV đã nhận
          Row(
            children: [
              _statBox(
                label: isEn ? 'Total orders' : 'Tổng đã nhận',
                count: totalCount,
                accent: opsPrimary,
                icon: Icons.receipt_long_rounded,
              ),
              const SizedBox(width: 8),
              _statBox(
                label: isEn ? 'Completed' : 'Hoàn tất',
                count: completedCount,
                accent: const Color(0xFF15803D),
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 8),
              _statBox(
                label: isEn ? 'In progress' : 'Đang làm',
                count: activeCount,
                accent: const Color(0xFFD97706),
                icon: LucideIcons.drone,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Ô tìm kiếm nhanh
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: isEn
                  ? 'Search order code, drone, station...'
                  : 'Tìm mã đơn, mã drone, tên trạm...',
              hintStyle: const TextStyle(fontSize: 13, color: opsMutedText),
              prefixIcon: const Icon(Icons.search, size: 19, color: opsMutedText),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: opsBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: opsBorder),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Bộ lọc trạng thái
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (code, label) in filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: ValueKey('drone-history-filter-$code'),
                      label: Text(label),
                      selected: _statusFilter == code,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _statusFilter == code
                            ? Colors.white
                            : const Color(0xFF334155),
                      ),
                      selectedColor: opsPrimary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: _statusFilter == code ? opsPrimary : opsBorder,
                      ),
                      onSelected: (_) => setState(() => _statusFilter = code),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_error != null) ...[
            OpsBanner(
              tone: OpsBannerTone.danger,
              icon: Icons.cloud_off_outlined,
              text: _error!,
            ),
            const SizedBox(height: 8),
            Center(
              child: OutlinedButton(
                onPressed: _reload,
                child: Text(l10n.commonRetry),
              ),
            ),
          ] else if (_loading && items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: opsBorder),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 44,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _searchController.text.trim().isNotEmpty ||
                            _statusFilter != 'ALL'
                        ? (isEn
                            ? 'No matching orders found.'
                            : 'Không có đơn nào phù hợp với bộ lọc hiện tại.')
                        : l10n.dtOrderHistoryEmpty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: opsMutedText,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (final (index, order) in items.indexed)
              index == 0
                  ? TourAnchor(
                      'drone-history-first',
                      child: _buildOrderCard(context, order),
                    )
                  : _buildOrderCard(context, order),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_hasMore)
              Center(
                child: TextButton.icon(
                  key: const ValueKey('drone-history-more'),
                  onPressed: _loadMore,
                  icon: const Icon(Icons.expand_more),
                  label: Text(l10n.dtHistoryLoadMore),
                ),
              ),
          ],
        ],
      ),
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
