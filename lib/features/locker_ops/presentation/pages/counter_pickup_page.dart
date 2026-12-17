import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/presentation/map/app_base_tile_layer.dart';
import 'package:smart_laundry_locker/core/presentation/map/map_zoom_controls.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/locker_maps.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:url_launcher/url_launcher.dart';

/// Giai đoạn lưu kho của đơn quá hạn (EXPIRED) — server gửi `storageStage`.
enum CounterPickupStage {
  /// Đồ còn trong ô, KTV phụ trách tủ được giao mang về quầy.
  awaitingRetrieval,

  /// KTV đã lấy đồ ra, đang mang về quầy.
  inTransit,

  /// Đồ đã ở quầy, khách tới nhận được (cả đơn luồng cũ không có giai đoạn).
  atCounter;

  static CounterPickupStage parse(Object? raw) =>
      switch ('${raw ?? ''}'.toUpperCase()) {
        'AWAITING_RETRIEVAL' => CounterPickupStage.awaitingRetrieval,
        'IN_TRANSIT' || 'DELIVERED' => CounterPickupStage.inTransit,
        _ => CounterPickupStage.atCounter,
      };
}

/// Quầy nhận đồ lưu kho (`storagePlace` của đơn): cửa hàng của tủ.
class CounterPlace {
  const CounterPlace({
    this.name,
    this.address,
    this.phone,
    this.latitude,
    this.longitude,
  });

  final String? name;
  final String? address;
  final String? phone;
  final double? latitude;
  final double? longitude;

  static CounterPlace? fromOrder(Map<String, dynamic> order) {
    final raw = order['storagePlace'];
    if (raw is! Map) return null;
    String? text(Object? v) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    double? number(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
    return CounterPlace(
      name: text(raw['name']),
      address: text(raw['address']),
      phone: text(raw['contactPhone']),
      latitude: number(raw['latitude']),
      longitude: number(raw['longitude']),
    );
  }

  LatLng? get point {
    final lat = latitude, lng = longitude;
    if (lat == null || lng == null || !lat.isFinite || !lng.isFinite) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return LatLng(lat, lng);
  }
}

/// Trang "Nhận đồ tại quầy" của đơn quá hạn đã chuyển sang lưu kho: tình trạng (chờ KTV mang về / đang
/// mang về / đã ở quầy), bản đồ quầy, chỉ đường trong app, gọi quầy và thanh toán số tiền còn thiếu.
/// Trả `true` khi khách bấm thanh toán — nơi mở trang tự chạy luồng VietQR.
class CounterPickupPage extends StatelessWidget {
  const CounterPickupPage({
    required this.order,
    required this.amountDueLabel,
    required this.needsPayment,
    this.bringNote,
    super.key,
  });

  final Map<String, dynamic> order;
  final String amountDueLabel;
  final bool needsPayment;

  /// Câu nhắc mang gì tới quầy; null ⇒ câu của chủ đơn. Người nhận (F2-G20) đọc 4 số cuối SĐT người nhận.
  final String? bringNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stage = CounterPickupStage.parse(order['storageStage']);
    final place = CounterPlace.fromOrder(order);
    final code = '${order['orderCode'] ?? '#${order['id']}'}';
    final (IconData icon, Color color, String title, String body) = switch (stage) {
      CounterPickupStage.awaitingRetrieval => (
        LucideIcons.hourglass,
        const Color(0xFFD97706),
        l10n.counterPickupAwaitingTitle,
        l10n.counterPickupAwaitingBody,
      ),
      CounterPickupStage.inTransit => (
        LucideIcons.truck,
        const Color(0xFF2563EB),
        l10n.counterPickupInTransitTitle,
        l10n.counterPickupInTransitBody,
      ),
      CounterPickupStage.atCounter => (
        LucideIcons.packageCheck,
        const Color(0xFF059669),
        l10n.counterPickupReadyTitle,
        l10n.counterPickupReadyBody,
      ),
    };
    final point = place?.point;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ordPickupAtCounter)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            TourAnchor(
              'counter-pickup-stage',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.counterPickupOrderLine(code),
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                          ),
                          const SizedBox(height: 6),
                          Text(body, style: const TextStyle(fontSize: 13.5, height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (point != null)
              TourAnchor(
                'counter-pickup-map',
                child: _CounterPickupMapCard(
                  point: point,
                  title: place?.name ?? l10n.ordPickupAtCounter,
                ),
              ),
            if (point != null) const SizedBox(height: 14),
            TourAnchor(
              'counter-pickup-place',
              child: Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.counterPickupPlaceLabel,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        place?.name ?? l10n.counterPickupPlaceUnknown,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      if (place?.address != null) ...[
                        const SizedBox(height: 4),
                        Text(place!.address!, style: const TextStyle(fontSize: 13.5, height: 1.35)),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (place != null && (point != null || place.address != null))
                            FilledButton.icon(
                              onPressed: () => openLockerDirections(
                                context,
                                latitude: place.latitude,
                                longitude: place.longitude,
                                address: place.address,
                                title: place.name,
                              ),
                              icon: const Icon(LucideIcons.navigation, size: 18),
                              label: Text(l10n.counterPickupDirections),
                            ),
                          if (place?.phone != null)
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(Uri(scheme: 'tel', path: place!.phone)),
                              icon: const Icon(LucideIcons.phone, size: 18),
                              label: Text(l10n.counterPickupCall(place?.phone ?? '')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              bringNote ?? l10n.counterPickupBring,
              style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF374151)),
            ),
            if (needsPayment) ...[
              const SizedBox(height: 16),
              TourAnchor(
                'counter-pickup-pay',
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(LucideIcons.qrCode, size: 18),
                  label: Text(l10n.counterPickupPay(amountDueLabel)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CounterPickupMapCard extends StatefulWidget {
  const _CounterPickupMapCard({
    required this.point,
    required this.title,
  });

  final LatLng point;
  final String title;

  @override
  State<_CounterPickupMapCard> createState() => _CounterPickupMapCardState();
}

class _CounterPickupMapCardState extends State<_CounterPickupMapCard> {
  final MapController _controller = MapController();

  void _openFullscreen() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _CounterPickupFullscreenMap(
          point: widget.point,
          title: widget.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: widget.point,
                initialZoom: 16,
                minZoom: 3,
                maxZoom: 18.5,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                ),
              ),
              children: [
                appBaseTileLayer(),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.point,
                      width: 44,
                      height: 44,
                      child: const Icon(LucideIcons.store, color: Color(0xFF2563EB), size: 34),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 8,
              top: 8,
              child: MapZoomControls(
                controller: _controller,
                minZoom: 3,
                maxZoom: 18.5,
                buttonSize: 36,
                gap: 6,
                onExpand: _openFullscreen,
                keyPrefix: 'counter-pickup',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterPickupFullscreenMap extends StatefulWidget {
  const _CounterPickupFullscreenMap({
    required this.point,
    required this.title,
  });

  final LatLng point;
  final String title;

  @override
  State<_CounterPickupFullscreenMap> createState() =>
      _CounterPickupFullscreenMapState();
}

class _CounterPickupFullscreenMapState
    extends State<_CounterPickupFullscreenMap> {
  final MapController _controller = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: widget.point,
              initialZoom: 16,
              minZoom: 3,
              maxZoom: 18.5,
            ),
            children: [
              appBaseTileLayer(),
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.point,
                    width: 44,
                    height: 44,
                    child: const Icon(LucideIcons.store, color: Color(0xFF2563EB), size: 34),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 14,
            bottom: MediaQuery.of(context).padding.bottom + 24,
            child: MapZoomControls(
              controller: _controller,
              minZoom: 3,
              maxZoom: 18.5,
              buttonSize: 44,
              gap: 10,
              onExpand: () => Navigator.of(context).pop(),
              expanded: true,
              keyPrefix: 'counter-pickup-full',
            ),
          ),
        ],
      ),
    );
  }
}
