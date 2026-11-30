import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/presentation/map/app_base_tile_layer.dart';
import 'package:smart_laundry_locker/core/presentation/map/polyline_codec.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/services/pickup_geocoder.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Trang bản đồ chỉ đường dùng chung TRONG APP: vẽ đường lái xe từ vị trí người dùng tới
/// [destination] (OSRM). Không có lối nào nhảy sang Google Maps hay app bản đồ khác (F3-G16).
///
/// - Chỉ có [address] (tủ / trạm chưa có toạ độ): tự tra ra vị trí gần đúng và nói rõ là gần đúng.
/// - [viewOnly]: chỉ xem một điểm trên bản đồ, không vẽ đường, không xin quyền vị trí.
class DirectionsMapPage extends StatefulWidget {
  const DirectionsMapPage({
    this.destination,
    this.address,
    required this.title,
    this.subtitle,
    this.viewOnly = false,
    this.geocoder,
    this.httpClient,
    this.readPosition,
    super.key,
  }) : assert(
         destination != null || address != null,
         'Cần toạ độ hoặc địa chỉ điểm đến',
       );

  final LatLng? destination;
  final String? address;
  final String title;
  final String? subtitle;
  final bool viewOnly;

  /// Thay dịch vụ tra địa chỉ, gọi mạng và đọc GPS (test).
  final PickupGeocoder? geocoder;
  final http.Client? httpClient;
  final Future<LatLng?> Function()? readPosition;

  @override
  State<DirectionsMapPage> createState() => _DirectionsMapPageState();
}

class _DirectionsMapPageState extends State<DirectionsMapPage> {
  final MapController _mapController = MapController();
  late final http.Client _http = widget.httpClient ?? http.Client();

  late LatLng? _destination = widget.destination;

  /// Điểm đến tra từ địa chỉ nên chỉ gần đúng.
  bool _approximate = false;
  bool _addressNotFound = false;
  bool _routeFailed = false;

  LatLng? _me;
  List<LatLng> _routePoints = const [];
  double? _distanceMeters;
  double? _durationSeconds;
  bool _loading = true;
  String? _hint;

  bool _isNavigating = false;
  double? _remainingMeters;
  StreamSubscription<Position>? _positionSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    if (widget.httpClient == null) _http.close();
    super.dispose();
  }

  /// Xác định điểm đến → vị trí người dùng → đường đi. Dùng cho lần mở đầu và nút thử lại.
  Future<void> _init() async {
    setState(() {
      _loading = true;
      _hint = null;
      _addressNotFound = false;
      _routeFailed = false;
    });
    await _resolveDestination();
    final destination = _destination;
    if (mounted && destination != null && !widget.viewOnly) {
      final me = await _currentLocation();
      if (!mounted) return;
      setState(() => _me = me);
      if (me != null) {
        await _fetchRoute(me, destination);
        if (!mounted) return;
        _fitBounds(me, destination);
      } else {
        setState(() => _hint = context.l10n.mapNoLocation);
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resolveDestination() async {
    if (_destination != null) return;
    final found = await (widget.geocoder ?? PickupGeocoder()).search(
      widget.address ?? '',
    );
    if (!mounted) return;
    if (found.isEmpty) {
      setState(() => _addressNotFound = true);
      return;
    }
    final point = LatLng(found.first.latitude, found.first.longitude);
    setState(() {
      _destination = point;
      _approximate = true;
    });
    _afterFrame(() => _mapController.move(point, 15));
  }

  /// Chạy sau khi bản đồ đã dựng xong; bỏ qua nếu trang đã đóng.
  void _afterFrame(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  void _startNavigation() {
    final destination = _destination;
    if (_me == null || destination == null) return;
    setState(() {
      _isNavigating = true;
      _remainingMeters = _distanceMeters;
    });
    _mapController.move(_me!, 16);
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) {
      if (!mounted) return;
      final newMe = LatLng(pos.latitude, pos.longitude);
      const calc = Distance();
      final remaining = calc(newMe, destination);
      setState(() {
        _me = newMe;
        _remainingMeters = remaining;
      });
      _mapController.move(newMe, _mapController.camera.zoom.clamp(15.0, 18.0));
    });
  }

  void _stopNavigation() {
    _positionSub?.cancel();
    _positionSub = null;
    setState(() => _isNavigating = false);
    if (_me != null && _destination != null) _fitBounds(_me!, _destination!);
  }

  Future<LatLng?> _currentLocation() async {
    final read = widget.readPosition;
    if (read != null) return read();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return _lastKnownLocation();
    }
  }

  /// GPS chưa kịp định vị (trong nhà) ⇒ dùng vị trí gần nhất máy còn nhớ.
  Future<LatLng?> _lastKnownLocation() async {
    if (kIsWeb) return null;
    try {
      final pos = await Geolocator.getLastKnownPosition();
      return pos == null ? null : LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Máy chủ vẽ đường OSRM công cộng; máy chủ sau là dự phòng của máy chủ trước.
  static const _routeServers = [
    'https://router.project-osrm.org/route/v1/driving/',
    'https://routing.openstreetmap.de/routed-car/route/v1/driving/',
  ];

  Future<void> _fetchRoute(LatLng start, LatLng end) async {
    for (final server in _routeServers) {
      if (await _fetchRouteFrom(server, start, end)) return;
      if (!mounted) return;
    }
    // Không còn app bản đồ khác để dựa vào ⇒ phải nói rõ và cho tìm lại.
    setState(() => _routeFailed = true);
  }

  Future<bool> _fetchRouteFrom(String server, LatLng start, LatLng end) async {
    try {
      final response = await _http
          .get(
            Uri.parse(
              '$server'
              '${start.longitude},${start.latitude};'
              '${end.longitude},${end.latitude}'
              '?overview=full&geometries=polyline',
            ),
            // Trình duyệt tự gửi User-Agent; đặt tay trên web có thể bị chặn CORS.
            headers: kIsWeb
                ? null
                : const {'User-Agent': 'SmartLaundryLocker/1.0'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return false;
      final data = json.decode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List?;
      if (routes == null || routes.isEmpty) return false;
      final route = routes.first as Map<String, dynamic>;
      final points = decodePolyline(route['geometry'] as String);
      if (points.isEmpty) return false;
      if (!mounted) return true;
      setState(() {
        _routePoints = points;
        _distanceMeters = (route['distance'] as num?)?.toDouble();
        _durationSeconds = (route['duration'] as num?)?.toDouble();
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Thu phóng vừa cả hai điểm và tuyến đường, chừa chỗ cho tiêu đề (trên) và thẻ thông tin (dưới).
  void _fitBounds(LatLng a, LatLng b) {
    final bounds = LatLngBounds.fromPoints([a, b, ..._routePoints]);
    _afterFrame(
      () => _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(50, 120, 50, 230),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // ── Map fills full screen ──────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              // Chưa tra xong địa chỉ thì tạm ở trung tâm TP.HCM.
              initialCenter: _destination ?? const LatLng(10.7769, 106.7009),
              initialZoom: _destination == null
                  ? 11
                  : (widget.viewOnly ? 16 : 14),
            ),
            children: [
              appBaseTileLayer(),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      color: AISLShadcnTheme.navyPrimary,
                      strokeWidth: 5,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_me != null)
                    Marker(
                      point: _me!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        LucideIcons.navigation,
                        color: Colors.blue,
                        size: 28,
                      ),
                    ),
                  if (_destination != null)
                    Marker(
                      point: _destination!,
                      width: 40,
                      height: 40,
                      // Mũi ghim chạm đúng toạ độ (mặc định là tâm hình ghim).
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // ── Floating header ────────────────────────────────────────────────
          Positioned(
            top: topPad + 10,
            left: 12,
            right: 12,
            child: TourAnchor(
              'directions-header',
              child: Row(
              children: [
                // Back button
                _MapFab(
                  onTap: () => Navigator.maybePop(context),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AISLShadcnTheme.navyPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                // Title chip
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.mapPin,
                          color: AISLShadcnTheme.navyPrimary,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AISLShadcnTheme.navyPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              ),
            ),
          ),

          // ── Loading chip ───────────────────────────────────────────────────
          if (_loading)
            Positioned(
              top: topPad + 66,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AISLShadcnTheme.navyPrimary,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        _destination == null
                            ? context.l10n.mapFindingAddress
                            : context.l10n.mapFindingRoute,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Re-center FAB ─────────────────────────────────────────────────
          if ((_me ?? _destination) != null && !_isNavigating)
            Positioned(
              right: 14,
              bottom: (widget.viewOnly ? 120 : 190) + bottomPad,
              child: TourAnchor(
                'directions-recenter',
                child: _MapFab(
                onTap: () => _mapController.move((_me ?? _destination)!, 16),
                child: const Icon(
                  LucideIcons.locate,
                  color: AISLShadcnTheme.navyPrimary,
                  size: 20,
                ),
                ),
              ),
            ),

          // ── Bottom info card ───────────────────────────────────────────────
          Align(
            alignment: Alignment.bottomCenter,
            child: TourAnchor('directions-card', child: _buildInfoCard(bottomPad)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(double bottomPad) {
    return Container(
      margin: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomPad),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          if ((widget.subtitle ?? '').isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              widget.subtitle!,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
          if (_approximate) ...[
            const SizedBox(height: 4),
            Text(
              context.l10n.mapApproximateByAddress,
              style: const TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ],
          const SizedBox(height: 8),

          // ── Route info / hint ────────────────────────────────────────────
          if (_addressNotFound)
            _HintText(context.l10n.mapAddressNotFound)
          else if (_routeFailed && !_isNavigating)
            _HintText(context.l10n.mapRouteFailed)
          else if (_isNavigating && _remainingMeters != null)
            _RouteInfoRow(
              icon: LucideIcons.navigation,
              iconColor: Colors.green,
              text: _remainingMeters! >= 1000
                  ? context.l10n.mapRemaining('${(_remainingMeters! / 1000).toStringAsFixed(1)} km')
: context.l10n.mapRemaining('${_remainingMeters!.round()} m'),
            )
          else if (_distanceMeters != null && _durationSeconds != null)
            _RouteInfoRow(
              icon: LucideIcons.route,
              iconColor: AISLShadcnTheme.navyAccent,
              text:
                  '${(_distanceMeters! / 1000).toStringAsFixed(1)} km'
                  '  ·  ~${context.l10n.minutesShort((_durationSeconds! / 60).round())}',
            )
          else if (_hint != null)
            _HintText(_hint!),

          if (!widget.viewOnly || _addressNotFound) const SizedBox(height: 12),

          // ── Primary action button ────────────────────────────────────────
          if (_addressNotFound || (_routeFailed && !_isNavigating))
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('directions-retry'),
                onPressed: _loading ? null : _init,
                style: FilledButton.styleFrom(
                  backgroundColor: AISLShadcnTheme.navyPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(LucideIcons.refreshCw, size: 18),
                label: Text(context.l10n.commonRetry),
              ),
            )
          else if (widget.viewOnly)
            const SizedBox.shrink()
          else if (_isNavigating)
            TourAnchor(
              'directions-start',
              child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _stopNavigation,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: Text(context.l10n.mapStopNavigation),
                  ),
                ),
                const SizedBox(width: 8),
                _MapFab(
                  onTap: () => _mapController.move(_me!, 16),
                  child: const Icon(
                    LucideIcons.locate,
                    color: AISLShadcnTheme.navyPrimary,
                    size: 20,
                  ),
                ),
              ],
              ),
            )
          else
            TourAnchor(
              'directions-start',
              child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loading
                    ? null
                    : (_me != null ? _startNavigation : _init),
                style: FilledButton.styleFrom(
                  backgroundColor: AISLShadcnTheme.navyPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: Icon(
                  _me != null
                      ? LucideIcons.navigation
                      : LucideIcons.locateFixed,
                  size: 18,
                ),
                label: Text(
                  _me != null ? context.l10n.mapStartNavigation : context.l10n.mapGetMyLocation,
                ),
              ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: Colors.orange),
    ),
  );
}

class _RouteInfoRow extends StatelessWidget {
  const _RouteInfoRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _MapFab extends StatelessWidget {
  const _MapFab({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}
