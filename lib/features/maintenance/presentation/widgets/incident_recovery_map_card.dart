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
import 'package:smart_laundry_locker/core/presentation/map/map_zoom_controls.dart';
import 'package:smart_laundry_locker/core/presentation/map/polyline_codec.dart';

/// Bản đồ thu gọn ngay trong modal chi tiết sự cố rơi kiện / drone dừng:
/// KTV thấy ngay vị trí sự cố, vị trí hiện tại, tuyến đường đi, hành trình đã lưu,
/// điểm tìm thấy kiện và trạm bàn giao mà không cần phải bấm rời khỏi modal mới xem được.
class IncidentRecoveryMapCard extends StatefulWidget {
  const IncidentRecoveryMapCard({
    super.key,
    required this.incident,
    this.myUserId,
    this.onOpenDirections,
    this.height = 230,
    this.fullScreen = false,
    this.readPosition,
    this.positionStream,
    this.httpClient,
    this.onLocationChanged,
  });

  final Map<String, dynamic> incident;
  final int? myUserId;
  final VoidCallback? onOpenDirections;
  final double height;
  final bool fullScreen;
  final Future<LatLng?> Function()? readPosition;
  final Stream<Position>? positionStream;
  final http.Client? httpClient;
  final void Function(LatLng pos)? onLocationChanged;

  @override
  State<IncidentRecoveryMapCard> createState() =>
      _IncidentRecoveryMapCardState();
}

class _IncidentRecoveryMapCardState extends State<IncidentRecoveryMapCard> {
  static const _routeServers = [
    'https://router.project-osrm.org/route/v1/driving/',
    'https://routing.openstreetmap.de/routed-car/route/v1/driving/',
  ];

  final MapController _mapController = MapController();
  late final http.Client _http = widget.httpClient ?? http.Client();

  LatLng? _me;
  List<LatLng> _routePoints = const [];
  double? _routeDistanceMeters;
  double? _routeDurationSeconds;
  StreamSubscription<Position>? _positionSub;
  DateTime? _lastRouteFetchAt;
  bool _fetchingRoute = false;

  LatLng? get _dropPoint => _readLatLng(
    widget.incident['dropLatitude'],
    widget.incident['dropLongitude'],
  );

  LatLng? get _recoveredPoint => _readLatLng(
    widget.incident['recoveredLatitude'],
    widget.incident['recoveredLongitude'],
  );

  LatLng? get _stationPoint => _readLatLng(
    widget.incident['recoveryStationLatitude'],
    widget.incident['recoveryStationLongitude'],
  );

  bool get _isStalled =>
      '${widget.incident['incidentKind'] ?? ''}'.toUpperCase() ==
      'DRONE_STALLED';

  bool get _isActivePhase {
    final st = '${widget.incident['recoveryStatus'] ?? 'OPEN'}'.toUpperCase();
    return st == 'OPEN' ||
        st == 'AWAITING_ASSIGNMENT' ||
        st == 'OFFERED' ||
        st == 'ASSIGNED' ||
        st == 'ACCEPTED' ||
        st == 'SEARCHING';
  }

  List<LatLng> get _savedTrackPoints {
    final raw = widget.incident['recoveryTrackPoints'];
    if (raw is! List) return const [];
    final pts = <LatLng>[];
    for (final entry in raw.whereType<Map>()) {
      final pt = _readLatLng(entry['latitude'], entry['longitude']);
      if (pt != null) pts.add(pt);
    }
    return pts;
  }

  @override
  void initState() {
    super.initState();
    _me = _snapshotMyCoord(widget.incident, widget.myUserId);
    _initLocationAndRoute();
  }

  @override
  void didUpdateWidget(covariant IncidentRecoveryMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.incident['id'] != widget.incident['id'] ||
        oldWidget.incident['recoveryStatus'] !=
            widget.incident['recoveryStatus']) {
      _me ??= _snapshotMyCoord(widget.incident, widget.myUserId);
      _fitAll();
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _mapController.dispose();
    if (widget.httpClient == null) _http.close();
    super.dispose();
  }

  Future<void> _initLocationAndRoute() async {
    final drop = _dropPoint;
    if (drop == null || !_isActivePhase) return;

    final current = await _readCurrentLocation();
    if (!mounted) return;
    if (current != null) {
      setState(() => _me = current);
      widget.onLocationChanged?.call(current);
      _fitAll();
      await _fetchRouteIfNeeded(current, drop, force: true);
    } else if (_me != null) {
      await _fetchRouteIfNeeded(_me!, drop, force: true);
    }

    if (!mounted || !_isActivePhase) return;
    _startLocationStream();
  }

  void _startLocationStream() {
    try {
      final stream =
          widget.positionStream ??
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          );
      _positionSub = stream.listen(
        (pos) {
          if (!mounted) return;
          final next = LatLng(pos.latitude, pos.longitude);
          setState(() => _me = next);
          widget.onLocationChanged?.call(next);
          final drop = _dropPoint;
          if (drop != null) {
            _fetchRouteIfNeeded(next, drop);
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Bỏ qua trên môi trường không hỗ trợ location stream (web / widget test).
    }
  }

  Future<LatLng?> _readCurrentLocation() async {
    if (widget.readPosition != null) {
      try {
        return await widget.readPosition!();
      } catch (_) {
        return null;
      }
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      if (!kIsWeb) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null && mounted && _me == null) {
          setState(() => _me = LatLng(last.latitude, last.longitude));
          _fitAll();
        }
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetchRouteIfNeeded(
    LatLng start,
    LatLng end, {
    bool force = false,
  }) async {
    if (_fetchingRoute) return;
    final now = DateTime.now();
    if (!force &&
        _lastRouteFetchAt != null &&
        now.difference(_lastRouteFetchAt!) < const Duration(seconds: 15)) {
      return;
    }
    _fetchingRoute = true;
    try {
      for (final server in _routeServers) {
        if (await _fetchRouteFrom(server, start, end)) break;
        if (!mounted) return;
      }
    } finally {
      _fetchingRoute = false;
    }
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
            headers: kIsWeb
                ? null
                : const {'User-Agent': 'SmartLaundryLocker/1.0'},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return false;
      final data = json.decode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List?;
      if (routes == null || routes.isEmpty) return false;
      final route = routes.first as Map<String, dynamic>;
      final points = decodePolyline(route['geometry'] as String);
      if (points.isEmpty || !mounted) return false;
      setState(() {
        _routePoints = points;
        _routeDistanceMeters = (route['distance'] as num?)?.toDouble();
        _routeDurationSeconds = (route['duration'] as num?)?.toDouble();
        _lastRouteFetchAt = DateTime.now();
      });
      _fitAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  List<LatLng> _allPoints() {
    final pts = <LatLng>[];
    final drop = _dropPoint;
    if (drop != null) pts.add(drop);
    if (_me != null) pts.add(_me!);
    pts.addAll(_savedTrackPoints);
    pts.addAll(_routePoints);
    final recovered = _recoveredPoint;
    if (recovered != null) pts.add(recovered);
    final station = _stationPoint;
    if (station != null) pts.add(station);
    return pts;
  }

  void _fitAll() {
    final pts = _allPoints();
    if (pts.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (pts.length == 1) {
        _mapController.move(pts.first, 15.5);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(pts),
          padding: const EdgeInsets.all(42),
          maxZoom: 16.5,
        ),
      );
    });
  }

  CameraFit? _initialFit() {
    final pts = _allPoints();
    if (pts.length <= 1) return null;
    return CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(pts),
      padding: const EdgeInsets.all(42),
      maxZoom: 16.5,
    );
  }

  double? get _displayDistanceM {
    if (_routeDistanceMeters != null) return _routeDistanceMeters;
    final drop = _dropPoint;
    if (_me != null && drop != null) {
      return const Distance()(_me!, drop);
    }
    return null;
  }

  void _openFullscreen() {
    final l10n = context.l10n;
    final code = '${widget.incident['incidentCode'] ?? ''}'.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(
              code.isEmpty ? l10n.techRecMapTitle : '${l10n.techRecMapTitle} · $code',
            ),
          ),
          body: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IncidentRecoveryMapCard(
                incident: widget.incident,
                myUserId: widget.myUserId,
                onOpenDirections: widget.onOpenDirections,
                fullScreen: true,
                readPosition: widget.readPosition,
                positionStream: widget.positionStream,
                httpClient: widget.httpClient,
                onLocationChanged: widget.onLocationChanged,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drop = _dropPoint;
    if (drop == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final recovered = _recoveredPoint;
    final station = _stationPoint;
    final track = _savedTrackPoints;
    final radiusM = (widget.incident['recoveryOfferRadiusM'] as num?)
        ?.toDouble();
    final distanceM = _displayDistanceM;
    final initialFit = _initialFit();

    final mapWidget = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: drop,
              initialZoom: 15.2,
              initialCameraFit: initialFit,
              minZoom: 3,
              maxZoom: 19,
              interactionOptions: InteractionOptions(
                flags: widget.fullScreen
                    ? InteractiveFlag.all & ~InteractiveFlag.rotate
                    : InteractiveFlag.pinchZoom |
                          InteractiveFlag.pinchMove |
                          InteractiveFlag.doubleTapZoom,
              ),
            ),
            children: [
              appBaseTileLayer(),
              if (radiusM != null && radiusM > 0 && _isActivePhase)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: drop,
                      radius: radiusM,
                      useRadiusInMeter: true,
                      color: const Color(0xFF10B981).withValues(alpha: 0.06),
                      borderColor: const Color(
                        0xFF10B981,
                      ).withValues(alpha: 0.55),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
              PolylineLayer(
                polylines: [
                  if (_routePoints.isNotEmpty)
                    Polyline(
                      points: _routePoints,
                      color: const Color(0xFF0EA5E9),
                      strokeWidth: 4,
                    )
                  else if (_me != null && _isActivePhase)
                    Polyline(
                      points: [_me!, drop],
                      color: const Color(0xFF0EA5E9),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: const [8, 6]),
                    ),
                  if (track.length > 1)
                    Polyline(
                      points: track,
                      color: const Color(0xFF0284C7),
                      strokeWidth: 3.5,
                    ),
                  if (recovered != null)
                    Polyline(
                      points: [drop, recovered],
                      color: const Color(0xFF10B981),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: const [6, 5]),
                    ),
                  if (station != null)
                    Polyline(
                      points: [recovered ?? drop, station],
                      color: const Color(0xFF4F46E5),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: const [6, 5]),
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: drop,
                    width: 88,
                    height: 54,
                    alignment: Alignment.topCenter,
                    child: _PinMarker(
                      icon: Icons.warning_amber_rounded,
                      color: const Color(0xFFDC2626),
                      label: _isStalled
                          ? l10n.techRecMapPinStall
                          : l10n.techRecMapPinDrop,
                    ),
                  ),
                  if (_me != null)
                    Marker(
                      point: _me!,
                      width: 72,
                      height: 50,
                      alignment: Alignment.topCenter,
                      child: _PinMarker(
                        icon: Icons.my_location_rounded,
                        color: const Color(0xFF0284C7),
                        label: l10n.techRecMapPinYou,
                      ),
                    ),
                  if (recovered != null)
                    Marker(
                      point: recovered,
                      width: 96,
                      height: 54,
                      alignment: Alignment.topCenter,
                      child: _PinMarker(
                        icon: Icons.check_circle_outline,
                        color: const Color(0xFF059669),
                        label: l10n.techRecMapPinRecovered,
                      ),
                    ),
                  if (station != null)
                    Marker(
                      point: station,
                      width: 88,
                      height: 54,
                      alignment: Alignment.topCenter,
                      child: _PinMarker(
                        icon: Icons.storefront_outlined,
                        color: const Color(0xFF4F46E5),
                        label: l10n.techRecMapPinStation,
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 8,
            right: 8,
            child: MapOverlayIconButton(
              key: const ValueKey('drone-recovery-map-fit'),
              icon: LucideIcons.locateFixed,
              tooltip: l10n.techRecMapFit,
              size: 34,
              onPressed: _fitAll,
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: MapZoomControls(
              controller: _mapController,
              minZoom: 3,
              maxZoom: 19,
              buttonSize: 34,
              onExpand: widget.fullScreen ? null : _openFullscreen,
              expanded: widget.fullScreen,
              keyPrefix: 'drone-recovery',
            ),
          ),
        ],
      ),
    );

    return Container(
      key: ValueKey(
        widget.fullScreen
            ? 'drone-recovery-fullscreen-map-card'
            : 'drone-recovery-inline-map-card',
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.mapPin,
                size: 16,
                color: Color(0xFFDC2626),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.techRecMapTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              if (distanceM != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    _formatDistanceEta(l10n, distanceM, _routeDurationSeconds),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0369A1),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.fullScreen)
            Expanded(child: mapWidget)
          else
            SizedBox(height: widget.height, child: mapWidget),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              _LegendDot(
                color: const Color(0xFFDC2626),
                label: _isStalled
                    ? l10n.techRecMapPinStall
                    : l10n.techRecMapPinDrop,
              ),
              if (_me != null)
                _LegendDot(
                  color: const Color(0xFF0284C7),
                  label: l10n.techRecMapPinYou,
                ),
              if (recovered != null)
                _LegendDot(
                  color: const Color(0xFF059669),
                  label: l10n.techRecMapPinRecovered,
                ),
              if (station != null)
                _LegendDot(
                  color: const Color(0xFF4F46E5),
                  label: l10n.techRecMapPinStation,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${drop.latitude.toStringAsFixed(5)}, ${drop.longitude.toStringAsFixed(5)} · ${l10n.techRecMapHint}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          if (widget.onOpenDirections != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('drone-recovery-open-directions'),
              onPressed: widget.onOpenDirections,
              icon: const Icon(Icons.directions_outlined, size: 18),
              label: Text(
                _isStalled
                    ? l10n.techRecDirectionsToStall
                    : l10n.techRecDirectionsToDrop,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

LatLng? _readLatLng(Object? latRaw, Object? lngRaw) {
  if (latRaw is! num || lngRaw is! num) return null;
  final lat = latRaw.toDouble();
  final lng = lngRaw.toDouble();
  if (!lat.isFinite || !lng.isFinite) return null;
  if (lat.abs() < 1e-6 && lng.abs() < 1e-6) return null;
  return LatLng(lat, lng);
}

LatLng? _snapshotMyCoord(Map<String, dynamic> incident, int? myUserId) {
  if (myUserId == null) return null;
  final offers = incident['recoveryOffers'];
  if (offers is List) {
    for (final offer in offers.whereType<Map>()) {
      if ('${offer['technicianId']}' == '$myUserId') {
        final claimed = _readLatLng(
          offer['claimedLatitude'],
          offer['claimedLongitude'],
        );
        if (claimed != null) return claimed;
        final offered = _readLatLng(
          offer['offeredLatitude'],
          offer['offeredLongitude'],
        );
        if (offered != null) return offered;
      }
    }
  }
  return null;
}

String _formatDistanceEta(
  AppLocalizations l10n,
  double meters,
  double? durationSeconds,
) {
  final distText = meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1)} km'
      : '${meters.round()} m';
  if (durationSeconds == null || durationSeconds <= 0) return distText;
  final mins = (durationSeconds / 60).ceil().clamp(1, 999);
  return l10n.techRecMapEta(distText, '$mins');
}

class _PinMarker extends StatelessWidget {
  const _PinMarker({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
      const SizedBox(height: 2),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: const Color(0xE60F172A),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    ],
  );
}
