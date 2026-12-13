import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' hide Path;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/presentation/map/app_base_tile_layer.dart';
import 'package:smart_laundry_locker/core/presentation/map/map_zoom_controls.dart';
import 'package:smart_laundry_locker/core/presentation/map/polyline_codec.dart';
import 'package:smart_laundry_locker/core/services/compass_service.dart';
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
    this.positionStream,
    this.headingStream,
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

  /// Thay dịch vụ tra địa chỉ, gọi mạng, đọc GPS và la bàn (test).
  final PickupGeocoder? geocoder;
  final http.Client? httpClient;
  final Future<LatLng?> Function()? readPosition;
  final Stream<Position>? positionStream;
  final Stream<double>? headingStream;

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
  bool _followMe = false;
  bool _rotateWithHeading = false;
  double? _remainingMeters;
  double? _headingDegrees;
  bool _hasCompassHeading = false;
  double _mapRotationDeg = 0;
  DateTime? _lastRouteFetchAt;
  bool _rerouting = false;

  StreamSubscription<Position>? _positionSub;
  StreamSubscription<double>? _headingSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _headingSub?.cancel();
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
      final remaining = me == null ? null : const Distance()(me, destination);
      setState(() {
        _me = me;
        _remainingMeters = remaining;
      });
      if (me != null) {
        await _fetchRoute(me, destination);
        if (!mounted) return;
        _fitBounds(me, destination);
        _startLiveTracking();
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

  /// Theo dõi vị trí & hướng xoay điện thoại liên tục ngay khi vào màn hình chỉ đường.
  void _startLiveTracking() {
    if (widget.viewOnly) return;

    if (_positionSub == null &&
        (widget.positionStream != null || widget.readPosition == null)) {
      final posStream =
          widget.positionStream ??
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 2,
            ),
          );
      _positionSub = posStream.listen(
        (pos) => _onPositionUpdate(
          LatLng(pos.latitude, pos.longitude),
          gpsHeading: pos.heading,
          gpsSpeed: pos.speed,
        ),
        onError: (_) {},
      );
    }

    if (_headingSub == null &&
        (widget.headingStream != null || widget.readPosition == null)) {
      final headStream = widget.headingStream ?? CompassService.headingStream();
      _headingSub = headStream.listen(
        _onHeadingUpdate,
        onError: (_) {},
      );
    }
  }

  void _onPositionUpdate(
    LatLng newMe, {
    double? gpsHeading,
    double? gpsSpeed,
  }) {
    final destination = _destination;
    if (!mounted || destination == null) return;
    const calc = Distance();
    final remaining = calc(newMe, destination);

    // Nếu cảm biến la bàn không có, dùng hướng di chuyển GPS khi đang đi.
    double? nextHeading = _headingDegrees;
    if (!_hasCompassHeading &&
        gpsHeading != null &&
        gpsHeading.isFinite &&
        gpsHeading >= 0 &&
        (gpsSpeed ?? 0) > 0.8) {
      nextHeading = (gpsHeading % 360 + 360) % 360;
    }

    var trimmed = _routePoints;
    var needReroute = false;
    if (_routePoints.isNotEmpty) {
      var closestIdx = 0;
      var closestDist = double.infinity;
      for (var i = 0; i < _routePoints.length; i++) {
        final d = calc(newMe, _routePoints[i]);
        if (d < closestDist) {
          closestDist = d;
          closestIdx = i;
        }
      }
      if (closestDist <= 45) {
        final startIdx = closestIdx == 0 ? 1 : closestIdx;
        trimmed = startIdx < _routePoints.length
            ? [newMe, ..._routePoints.sublist(startIdx)]
            : [newMe, destination];
      } else {
        needReroute = true;
      }
    } else {
      needReroute = true;
    }

    setState(() {
      _me = newMe;
      _remainingMeters = remaining;
      _headingDegrees = nextHeading;
      _routePoints = trimmed;
    });

    if (needReroute) {
      _maybeReroute(newMe, destination);
    }

    if (_followMe) {
      _moveCameraToMe(newMe);
    }
  }

  void _onHeadingUpdate(double rawDeg) {
    if (!mounted || !rawDeg.isFinite) return;
    final deg = (rawDeg % 360 + 360) % 360;
    final prev = _headingDegrees;
    if (prev != null) {
      final diff = ((deg - prev + 540) % 360) - 180;
      if (diff.abs() < 1.2) return;
    }
    setState(() {
      _hasCompassHeading = true;
      _headingDegrees = deg;
    });

    if (_rotateWithHeading) {
      if (_followMe && _me != null) {
        _mapController.moveAndRotate(
          _me!,
          _mapController.camera.zoom.clamp(15.0, 18.5),
          -deg,
        );
      } else {
        _mapController.rotate(-deg);
      }
    }
  }

  Future<void> _maybeReroute(LatLng start, LatLng end) async {
    if (_rerouting) return;
    final now = DateTime.now();
    if (_lastRouteFetchAt != null &&
        now.difference(_lastRouteFetchAt!) < const Duration(seconds: 10)) {
      return;
    }
    _rerouting = true;
    try {
      await _fetchRoute(start, end);
    } finally {
      _rerouting = false;
    }
  }

  void _moveCameraToMe(LatLng pos) {
    final zoom = _mapController.camera.zoom.clamp(15.5, 18.5);
    if (_rotateWithHeading && _headingDegrees != null) {
      _mapController.moveAndRotate(pos, zoom, -_headingDegrees!);
    } else {
      _mapController.move(pos, zoom);
    }
  }

  void _toggleCompassRotation() {
    final next = !_rotateWithHeading;
    setState(() {
      _rotateWithHeading = next;
      if (next && _me != null) {
        _followMe = true;
      }
    });
    if (next) {
      final target = _me;
      final rot = _headingDegrees != null ? -_headingDegrees! : 0.0;
      if (target != null) {
        _mapController.moveAndRotate(
          target,
          _mapController.camera.zoom.clamp(15.5, 18.5),
          rot,
        );
      } else {
        _mapController.rotate(rot);
      }
    } else {
      _mapController.rotate(0);
    }
  }

  void _recenterOnMe() {
    final target = _me ?? _destination;
    if (target == null) return;
    setState(() => _followMe = _me != null);
    final zoom = _mapController.camera.zoom < 15.5 ? 16.0 : _mapController.camera.zoom;
    if (_rotateWithHeading && _headingDegrees != null && _me != null) {
      _mapController.moveAndRotate(_me!, zoom, -_headingDegrees!);
    } else {
      _mapController.move(target, zoom);
    }
  }

  void _startNavigation() {
    final destination = _destination;
    if (_me == null || destination == null) return;
    _startLiveTracking();
    final remaining = const Distance()(_me!, destination);
    setState(() {
      _isNavigating = true;
      _followMe = true;
      _rotateWithHeading = true;
      _remainingMeters = remaining;
    });
    _mapController.moveAndRotate(
      _me!,
      16.5,
      _headingDegrees != null ? -_headingDegrees! : 0,
    );
  }

  void _stopNavigation() {
    setState(() {
      _isNavigating = false;
      _followMe = false;
      _rotateWithHeading = false;
    });
    _mapController.rotate(0);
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
        _lastRouteFetchAt = DateTime.now();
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
              onPositionChanged: (camera, hasGesture) {
                if (!mounted) return;
                final rotChanged = (camera.rotation - _mapRotationDeg).abs() > 0.5;
                final pauseFollow = hasGesture && _followMe;
                if (rotChanged || pauseFollow) {
                  setState(() {
                    _mapRotationDeg = camera.rotation;
                    if (pauseFollow) _followMe = false;
                  });
                }
              },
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
                      width: 64,
                      height: 64,
                      // Giữ hướng theo Bắc địa lý để mũi tên xoay khớp hướng điện thoại.
                      rotate: false,
                      child: _UserHeadingPuck(headingDegrees: _headingDegrees),
                    ),
                  if (_destination != null)
                    Marker(
                      point: _destination!,
                      width: 40,
                      height: 40,
                      // Mũi ghim chạm đúng toạ độ và luôn dựng thẳng khi bản đồ xoay.
                      alignment: Alignment.topCenter,
                      rotate: true,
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

          // ── Zoom, Compass & Re-center FABs ──────────────────────────────────
          Positioned(
            right: 14,
            bottom: (widget.viewOnly ? 120 : 196) + bottomPad,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MapZoomControls(
                  controller: _mapController,
                  minZoom: 3,
                  maxZoom: 18.5,
                  buttonSize: 44,
                  gap: 10,
                  keyPrefix: 'directions',
                ),
                if ((_me ?? _destination) != null) ...[
                  const SizedBox(height: 10),
                  if (_me != null && !widget.viewOnly) ...[
                    Tooltip(
                      message: _rotateWithHeading
                          ? context.l10n.mapCompassNorth
                          : context.l10n.mapCompassFollow,
                      child: _MapFab(
                        key: const ValueKey('directions-compass'),
                        active: _rotateWithHeading,
                        onTap: _toggleCompassRotation,
                        child: Transform.rotate(
                          angle: _mapRotationDeg * math.pi / 180,
                          child: Icon(
                            LucideIcons.compass,
                            color: _rotateWithHeading
                                ? Colors.white
                                : AISLShadcnTheme.navyPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (!_isNavigating || !_followMe)
                    TourAnchor(
                      'directions-recenter',
                      child: _MapFab(
                        key: const ValueKey('directions-recenter'),
                        onTap: _recenterOnMe,
                        child: const Icon(
                          LucideIcons.locate,
                          color: AISLShadcnTheme.navyPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                ],
              ],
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
              text: _remainingMeters! <= 20
                  ? context.l10n.mapArrived
                  : (_remainingMeters! >= 1000
                      ? context.l10n.mapRemaining('${(_remainingMeters! / 1000).toStringAsFixed(1)} km')
                      : context.l10n.mapRemaining('${_remainingMeters!.round()} m')),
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
                  onTap: _recenterOnMe,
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
  const _MapFab({
    super.key,
    required this.onTap,
    required this.child,
    this.active = false,
  });
  final VoidCallback onTap;
  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: active ? AISLShadcnTheme.navyPrimary : Colors.white,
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

/// Chấm vị trí người dùng kèm nón/mũi tên xoay theo hướng thiết bị.
class _UserHeadingPuck extends StatelessWidget {
  const _UserHeadingPuck({required this.headingDegrees});

  final double? headingDegrees;

  @override
  Widget build(BuildContext context) {
    final angle = headingDegrees == null ? 0.0 : headingDegrees! * math.pi / 180;
    return SizedBox(
      key: const ValueKey('directions-user-puck'),
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (headingDegrees != null)
            Transform.rotate(
              key: const ValueKey('directions-user-heading'),
              angle: angle,
              child: CustomPaint(
                size: const Size(64, 64),
                painter: _HeadingConePainter(),
              ),
            ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0x332563EB),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadingConePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2);
    final conePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2563EB).withValues(alpha: 0.45),
          const Color(0xFF2563EB).withValues(alpha: 0.0),
        ],
      ).createShader(rect);

    // Hình quạt hướng lên trên (hướng Bắc khi angle = 0), góc mở ~54 độ.
    const startAngle = -math.pi / 2 - 0.47;
    const sweepAngle = 0.94;
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, startAngle, sweepAngle, false)
      ..close();
    canvas.drawPath(path, conePaint);

    // Mũi tam giác nhỏ chỉ hướng rõ nét ngay trên viền chấm xanh.
    final arrowPaint = Paint()..color = const Color(0xFF1D4ED8);
    final tip = Offset(center.dx, center.dy - 14);
    final left = Offset(center.dx - 4.5, center.dy - 7);
    final right = Offset(center.dx + 4.5, center.dy - 7);
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(arrow, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
