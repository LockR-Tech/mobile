import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/core/presentation/pages/directions_map_page.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/core/media/widgets/photo_picker_field.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_incident_labels.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/incident_recovery_map_card.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

class DroneRecoveryQueue extends StatelessWidget {
  const DroneRecoveryQueue({
    super.key,
    required this.items,
    required this.service,
    required this.onRefresh,
    this.error,
    this.isDroneTechnician = false,
  });

  final List<Map<String, dynamic>> items;
  final LockerOpsService service;
  final Future<void> Function() onRefresh;

  /// Màn KTV Drone: KTV tự giữ kiện tại trạm gần nhất rồi bay giao lại — không mở / gửi ô tủ.
  final bool isDroneTechnician;

  /// Lỗi tải danh sách (câu tiếng Việt) — hiện kèm "Thử lại", không coi là
  /// "chưa có nhiệm vụ".
  final String? error;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      children: [
        TourAnchor('tech-recovery-banner', child: const _Banner()),
        const SizedBox(height: 12),
        if (error != null) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 18,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.techRecLoadError('$error'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRefresh,
                  child: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (items.isEmpty && error == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 64),
            child: Column(
              children: [
                const Icon(
                  Icons.travel_explore_outlined,
                  size: 48,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.techRecEmptyTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.techRecEmptyHint,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          )
        else
          for (final item in items) ...[
            _tourFirstCard(identical(item, items.first), _RecoveryCard(
              item: item,
              onTap: () async {
                await showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  backgroundColor: const Color(0xFFF8FAFC),
                  builder: (_) => FractionallySizedBox(
                    heightFactor: .92,
                    child: DroneRecoveryDetail(
                      incidentId: (item['id'] as num).toInt(),
                      service: service,
                      isDroneTechnician: isDroneTechnician,
                    ),
                  ),
                );
                await onRefresh();
              },
            )),
            const SizedBox(height: 10),
          ],
      ],
    ),
  );
}

/// Neo hướng dẫn (F3-G13) cho thẻ nhiệm vụ đầu danh sách.
Widget _tourFirstCard(bool first, Widget card) =>
    first ? TourAnchor('tech-recovery-first-card', child: card) : card;

class _Banner extends StatelessWidget {
  const _Banner();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFE0F2FE),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFBAE6FD)),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: Color(0xFF0369A1)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            context.l10n.techRecBanner,
            style: const TextStyle(fontSize: 12, color: Color(0xFF075985)),
          ),
        ),
      ],
    ),
  );
}

class _RecoveryCard extends StatelessWidget {
  const _RecoveryCard({required this.item, required this.onTap});
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final status = '${item['recoveryStatus'] ?? 'OPEN'}';
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 15,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        _isStalled(item)
                            ? ('${item['recoveryStatus']}'.toUpperCase() == 'OFFERED'
                                  ? context.l10n.techRecStallOfferedTag
                                  : context.l10n.techRecStallTag)
                            : context.l10n.techRecUrgentTag,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item['incidentCode'] ?? context.l10n.techRecIncidentHash('${item['id']}')}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  _Pill(droneRecoveryStatusLabel(status)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${item['orderCode'] ?? context.l10n.orderHash('${item['orderId']}')} · ${item['droneCode'] ?? 'Drone'}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 5),
              Text(
                '${item['reason'] ?? ''}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _location(context, item),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _location(BuildContext context, Map<String, dynamic> item) =>
      item['dropLatitude'] == null
      ? context.l10n.techRecNoGps
      : '${item['dropLatitude']}, ${item['dropLongitude']}';
}

class DroneRecoveryDetail extends StatefulWidget {
  const DroneRecoveryDetail({
    super.key,
    required this.incidentId,
    required this.service,
    this.isDroneTechnician = false,
  });
  final int incidentId;
  final LockerOpsService service;
  final bool isDroneTechnician;
  @override
  State<DroneRecoveryDetail> createState() => _DroneRecoveryDetailState();
}

class _DroneRecoveryDetailState extends State<DroneRecoveryDetail> {
  Map<String, dynamic>? _item;
  String? _error;
  bool _busy = false;
  Timer? _poll;
  StreamSubscription<AppEvent>? _eventSub;
  int? _myUserId;

  @override
  void initState() {
    super.initState();
    TokenService.getUserId().then((id) {
      if (mounted) setState(() => _myUserId = int.tryParse(id ?? ''));
    });
    _load();
    // Sự cố này đổi (admin xác minh, KTV khác thao tác — tin `DRONE_INCIDENT`)
    // hoặc socket nối lại / app mở lại từ nền ⇒ tải lại ngầm.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted || _busy) return;
      final same = event is MaintenanceChangedEvent &&
          event.isDroneIncident &&
          (event.id == null || event.id == '${widget.incidentId}');
      if (same || event is RealtimeResyncEvent) _load(silent: true);
    });
    // Đã gửi kết quả thì bước kế tiếp do admin làm (xác minh): hỏi lại mỗi 10 giây để nút
    // "Bàn giao về Hub" tự hiện — trước đây phải đóng sheet mở lại (test 2026-10-29).
    _poll = Timer.periodic(const Duration(seconds: 10), (_) {
      final status = '${_item?['recoveryStatus'] ?? ''}'.toUpperCase();
      if (!_busy && status == 'SUBMITTED') _load();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _eventSub?.cancel();
    super.dispose();
  }

  /// [silent]: làm mới ngầm — lỗi thoáng qua giữ dữ liệu đang hiện.
  Future<void> _load({bool silent = false}) async {
    try {
      final item = await widget.service.droneRecovery(widget.incidentId);
      if (mounted) {
        setState(() {
          _item = item;
          _error = null;
        });
      }
    } catch (error) {
      if (silent && _item != null) return;
      if (mounted) {
        setState(() => _error = LockerOpsService.errorMessage(error));
      }
    }
  }

  Future<void> _action(String action) async {
    setState(() => _busy = true);
    try {
      unawaited(_pushCachedPresence());
      await widget.service.updateDroneRecovery(widget.incidentId, action);
      await _load();
    } catch (error) {
      if (mounted) _message(LockerOpsService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// F1-G30 — bấm "Nhận việc": ai bấm trước được giao; người đến sau nhận thông báo đã có người nhận.
  Future<void> _claim() async {
    setState(() => _busy = true);
    try {
      unawaited(_pushCachedPresence());
      await widget.service.claimDroneRecovery(widget.incidentId);
      await _load();
    } catch (error) {
      if (!mounted) return;
      final code = LockerOpsService.errorCode(error);
      _message(LockerOpsService.errorMessage(error));
      if (code == 'RECOVERY_ALREADY_CLAIMED' || code == 'RECOVERY_OFFER_NOT_FOUND') {
        // Việc đã thuộc người khác: đóng màn này, danh sách tự làm mới.
        Navigator.of(context).maybePop();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  LatLng? _latestGps;

  /// Gửi ngầm toạ độ GPS đã có tới server (không chặn thao tác Nhận việc / Bắt đầu tìm).
  Future<void> _pushCachedPresence() async {
    final pos = _latestGps;
    if (pos == null) return;
    try {
      await widget.service.updateTechnicianPresence(
        onDuty: true,
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } catch (_) {}
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final item = _item;
    if (item == null) {
      return Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(
                    onPressed: _load,
                    child: Text(context.l10n.commonRetry),
                  ),
                ],
              ),
      );
    }
    final status = '${item['recoveryStatus']}';
    final stalled = _isStalled(item);
    final myOffer = _myOffer(item, _myUserId);
    final evidence =
        (item['evidence'] as List?)?.whereType<Map>().toList() ?? const [];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
      children: [
        // Màu chữ đặt rõ: sheet nằm trong theme tối của app KTV nên chữ mặc định là trắng trên nền
        // trắng (test 2026-10-29).
        Text(
          '${item['incidentCode']}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${item['orderCode']} · ${item['droneCode']}',
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 12),
        TourAnchor('tech-recovery-detail-status', child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Pill(droneRecoveryStatusLabel(status)),
            _Pill(
              droneParcelStateLabel(item['parcelStatus'], item['parcelCondition']),
            ),
          ],
        )),
        if (status == 'OFFERED') ...[
          const SizedBox(height: 12),
          _OfferCard(
            radiusM: item['recoveryOfferRadiusM'] as num?,
            distanceM: myOffer?['distanceM'] as num?,
          ),
        ],
        if (item['dropLatitude'] != null && item['dropLongitude'] != null) ...[
          const SizedBox(height: 12),
          TourAnchor(
            'tech-recovery-drop-directions',
            child: IncidentRecoveryMapCard(
              incident: item,
              myUserId: _myUserId,
              height: 185,
              onLocationChanged: (pos) => _latestGps = pos,
              onOpenDirections: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DirectionsMapPage(
                    destination: LatLng(
                      (item['dropLatitude'] as num).toDouble(),
                      (item['dropLongitude'] as num).toDouble(),
                    ),
                    title: stalled
                        ? context.l10n.techRecDirectionsToStall
                        : context.l10n.techRecDirectionsToDrop,
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (status == 'OFFERED' && myOffer != null)
          TourAnchor('tech-recovery-action', child: FilledButton.icon(
            key: const ValueKey('drone-recovery-claim'),
            onPressed: _busy ? null : _claim,
            icon: const Icon(Icons.pan_tool_alt_outlined),
            label: Text(context.l10n.techRecClaim),
          )),
        if (status == 'ASSIGNED')
          TourAnchor('tech-recovery-action', child: FilledButton(
            onPressed: _busy ? null : () => _action('ACCEPT'),
            child: Text(context.l10n.techRecAccept),
          )),
        if (status == 'ACCEPTED')
          TourAnchor('tech-recovery-action', child: FilledButton(
            onPressed: _busy ? null : () => _action('START_SEARCHING'),
            child: Text(context.l10n.techRecStartSearch),
          )),
        if (status == 'SEARCHING')
          TourAnchor('tech-recovery-action', child: TourAnchor('tech-recovery-record-result', child: FilledButton.icon(
            onPressed: _busy ? null : () => _submitSheet(item),
            icon: const Icon(Icons.fact_check_outlined),
            label: Text(context.l10n.techRecRecordResult),
          ))),
        if (status == 'VERIFIED' && item['recoveryOutcome'] == 'FOUND') ...[
          if (!_isDroneTech(item) &&
              (item['recoveryBoxId'] != null ||
                  item['recoveryBoxNumber'] != null)) ...[
            OutlinedButton.icon(
              key: const ValueKey('drone-recovery-open-box'),
              onPressed: _busy ? null : _openRecoveryBox,
              icon: const Icon(Icons.lock_open_outlined),
              label: Text(
                context.l10n.techRecOpenBox('${item['recoveryBoxNumber'] ?? item['recoveryBoxId']}'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          TourAnchor('tech-recovery-action', child: FilledButton(
            onPressed: _busy ? null : _handover,
            child: Text(
              _isDroneTech(item)
                  ? (_stationName(item) == null
                        ? context.l10n.techRecDroneConfirmNearest
                        : context.l10n.techRecDroneConfirmStation(
                            '${_stationName(item)}',
                          ))
                  : (_stationName(item) == null
                        ? context.l10n.techRecConfirmHubHandover
                        : context.l10n.techRecConfirmStationHandover(
                            '${_stationName(item)}',
                          )),
            ),
          )),
        ],
        if (status == 'SUBMITTED')
          TourAnchor('tech-recovery-action', child: _Info(
            title: context.l10n.techRecSubmittedTitle,
            value: context.l10n.techRecSubmittedBody,
          )),
        if (status == 'CLOSED')
          TourAnchor('tech-recovery-action', child: _Info(
            title: _isDroneTech(item)
                ? context.l10n.techRecDroneClosedTitle
                : context.l10n.techRecClosedTitle,
            value: _isDroneTech(item)
                ? (item['redeliveryOrderId'] != null
                      ? context.l10n.techRecDroneClosedRedeliveryReady(
                          '${item['redeliveryOrderId']}',
                          _stationName(item) ?? '',
                        )
                      : (_stationName(item) == null
                            ? context.l10n.techRecDroneClosedNearestBody
                            : context.l10n.techRecDroneClosedBody(
                                '${_stationName(item)}',
                              )))
                : (_stationName(item) == null
                      ? context.l10n.techRecClosedHubBody
                      : context.l10n.techRecClosedStationBody(
                          '${_stationName(item)}',
                        )),
          )),
        const SizedBox(height: 12),
        TourAnchor('tech-recovery-detail-info', child: _Info(title: context.l10n.techRecSituation, value: '${item['reason']}')),
        const SizedBox(height: 10),
        TourAnchor('tech-recovery-detail-accuracy', child: _Info(
          title: context.l10n.techRecDataAccuracy,
          value: context.l10n.techRecAccuracyLine(
            _gpsSourceLabel(item['gpsSource']),
            item['gpsAccuracyM'] == null
                ? context.l10n.techRecUnknown
                : '±${item['gpsAccuracyM']} m',
            item['telemetryStale'] == true
                ? context.l10n.techRecTelemetryStale
                : context.l10n.techRecTelemetryLive,
          ),
        )),
        if (evidence.isNotEmpty) ...[
          const SizedBox(height: 14),
          TourAnchor('tech-recovery-evidence', child: Text(
            context.l10n.techRecEvidence,
            style: const TextStyle(fontWeight: FontWeight.w700),
          )),
          const SizedBox(height: 8),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: evidence.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final value = evidence[index];
                final rawUrl = (value['secureUrl'] ?? value['url'])
                    ?.toString()
                    .trim();
                final isValidUrl =
                    rawUrl != null &&
                    rawUrl.isNotEmpty &&
                    rawUrl != 'null' &&
                    (rawUrl.startsWith('http://') ||
                        rawUrl.startsWith('https://'));
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: isValidUrl
                      ? Image.network(
                          rawUrl,
                          width: 120,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 120,
                            height: 100,
                            color: const Color(0xFFE2E8F0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.broken_image_outlined,
                                  color: Color(0xFF94A3B8),
                                  size: 24,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.l10n.techRecImageLoadError,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Container(
                          width: 120,
                          height: 100,
                          color: const Color(0xFFE2E8F0),
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
        // Trạm bay hệ thống điều phối kiện về lúc admin xác minh: KTV mang kiện tới đây, đơn giao lại bay từ đây.
        if (_stationName(item) != null) ...[
          const SizedBox(height: 14),
          TourAnchor('tech-recovery-station', child: _RecoveryStationCard(
            incident: item,
            isDroneTechnician: _isDroneTech(item),
            onDirections: _hasStationCoordinates(item)
                ? () => _openStationDirections(item)
                : null,
            onOpenBox: !_isDroneTech(item) &&
                    status == 'VERIFIED' &&
                    item['recoveryOutcome'] == 'FOUND' &&
                    item['recoveryBoxId'] != null
                ? _openRecoveryBox
                : null,
            openBoxBusy: _busy,
          )),
        ],
      ],
    );
  }

  /// Vị trí hiện tại (xin quyền nếu cần); `null` khi tắt định vị / từ chối /
  /// hết giờ chờ.
  Future<Position?> _currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Không lấy được GPS ⇒ hỏi KTV có gửi không kèm toạ độ hay không.
  Future<bool> _confirmWithoutGps() async {
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.techRecNoGpsTitle),
        content: Text(ctx.l10n.techRecNoGpsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.techRecRetryLater),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
            ),
            child: Text(ctx.l10n.techRecSendWithoutGps),
          ),
        ],
      ),
    );
    return ok == true;
  }

  bool _isDroneTech(Map<String, dynamic> item) {
    if (widget.isDroneTechnician) return true;
    return '${item['recoveryTechnicianRole'] ?? ''}'.toUpperCase() ==
        'DRONE_TECHNICIAN';
  }

  static String? _stationName(Map<String, dynamic> item) {
    final name = '${item['recoveryStationName'] ?? ''}'.trim();
    return name.isEmpty || name == 'null' ? null : name;
  }

  static bool _hasStationCoordinates(Map<String, dynamic> item) =>
      item['recoveryStationLatitude'] is num &&
      item['recoveryStationLongitude'] is num;

  void _openStationDirections(Map<String, dynamic> item) {
    final address = '${item['recoveryStationAddress'] ?? ''}'.trim();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DirectionsMapPage(
          destination: LatLng(
            (item['recoveryStationLatitude'] as num).toDouble(),
            (item['recoveryStationLongitude'] as num).toDouble(),
          ),
          title: context.l10n.techRecStationTitle(_stationName(item) ?? ''),
          subtitle: address.isEmpty || address == 'null' ? null : address,
        ),
      ),
    );
  }

  Future<void> _openRecoveryBox() async {
    setState(() => _busy = true);
    try {
      await widget.service.openDroneRecoveryBox(widget.incidentId);
      _message(L10n.current.techRecBoxOpened);
    } catch (error) {
      _message(LockerOpsService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handover() async {
    // Bàn giao là mốc trách nhiệm (kiện rời tay KTV) và không hoàn tác được ⇒ hỏi lại trước khi gửi.
    final station = _item == null ? null : _stationName(_item!);
    final droneTech = _item != null && _isDroneTech(_item!);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          droneTech
              ? (station == null
                    ? dialogContext.l10n.techRecDroneArrivedNearestTitle
                    : dialogContext.l10n.techRecDroneArrivedTitle(station))
              : (station == null
                    ? dialogContext.l10n.techRecHandoverHubTitle
                    : dialogContext.l10n.techRecHandoverStationTitle(station)),
        ),
        content: Text(
          droneTech
              ? (station == null
                    ? dialogContext.l10n.techRecDroneArrivedNearestBody
                    : dialogContext.l10n.techRecDroneArrivedBody(station))
              : (station == null
                    ? dialogContext.l10n.techRecHandoverHubBody
                    : dialogContext.l10n.techRecHandoverStationBody(station)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.commonNotYet),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              droneTech
                  ? dialogContext.l10n.techRecDroneArrivedConfirm
                  : dialogContext.l10n.techRecHandedOver,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.service.confirmDroneRecoveryHubHandover(widget.incidentId);
      await _load();
      _message(
        droneTech
            ? (station == null
                  ? L10n.current.techRecDroneArrivedNearestDone
                  : L10n.current.techRecDroneArrivedDone(station))
            : (station == null
                  ? L10n.current.techRecHubHandoverDone
                  : L10n.current.techRecStationHandoverDone(station)),
      );
    } catch (error) {
      _message(LockerOpsService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitSheet(Map<String, dynamic> item) async {
    final photos = PhotoPickerController(maxPhotos: 5);
    final note = TextEditingController();
    var outcome = 'FOUND';
    var condition = 'INTACT';
    var sending = false;
    String? formError;
    Position? confirmedPosition;
    bool checkingGps = false;
    double? distanceMeters;

    final dropLat = (item['dropLatitude'] as num?)?.toDouble();
    final dropLng = (item['dropLongitude'] as num?)?.toDouble();

    final quickNoteTags = [
      context.l10n.techRecTagIntact,
      context.l10n.techRecTagPackagingDamaged,
      context.l10n.techRecTagDroneStuck,
      context.l10n.techRecTagNotFound,
      context.l10n.techRecTagUnsafe,
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // Ảnh và ghi chú chỉ được huỷ khi sheet đã gỡ hẳn khỏi cây (sau animation đóng): huỷ ngay khi
      // `showModalBottomSheet` trả về làm ô nhập còn đang vẽ dùng controller đã huỷ ⇒ crash màn đỏ.
      builder: (sheetContext) => _DisposeOnUnmount(
        onDispose: () {
          photos.dispose();
          note.dispose();
        },
        child: StatefulBuilder(
          builder: (context, setLocal) => Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.viewInsetsOf(context).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.techRecSheetTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.techRecSheetHint,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ---- Phần 1: Bấm xác nhận tọa độ hiện trường ----
                  TourAnchor('tech-recovery-gps', child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: confirmedPosition != null
                          ? const Color(0xFFF0FDF4)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: confirmedPosition != null
                            ? const Color(0xFFBBF7D0)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              confirmedPosition != null
                                  ? Icons.check_circle_outline
                                  : Icons.my_location,
                              size: 18,
                              color: confirmedPosition != null
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                confirmedPosition != null
                                    ? context.l10n.techRecGpsConfirmed
                                    : context.l10n.techRecConfirmGpsTitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: confirmedPosition != null
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (confirmedPosition == null) ...[
                          Text(
                            context.l10n.techRecConfirmGpsHint,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: checkingGps
                                  ? null
                                  : () async {
                                      setLocal(() => checkingGps = true);
                                      try {
                                        final pos = await _currentPosition();
                                        if (pos != null) {
                                          double? dist;
                                          if (dropLat != null &&
                                              dropLng != null) {
                                            dist = Geolocator.distanceBetween(
                                              pos.latitude,
                                              pos.longitude,
                                              dropLat,
                                              dropLng,
                                            );
                                          }
                                          setLocal(() {
                                            confirmedPosition = pos;
                                            distanceMeters = dist;
                                          });
                                        } else {
                                          _message(
                                            L10n.current.techRecGpsUnavailable,
                                          );
                                        }
                                      } finally {
                                        if (sheetContext.mounted) {
                                          setLocal(() => checkingGps = false);
                                        }
                                      }
                                    },
                              icon: checkingGps
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.gps_fixed, size: 16),
                              label: Text(
                                checkingGps
                                    ? context.l10n.techRecReadingGps
                                    : context.l10n.techRecConfirmGpsButton,
                              ),
                            ),
                          ),
                        ] else ...[
                          Text(
                            context.l10n.techRecCoordinates(
                              confirmedPosition!.latitude.toStringAsFixed(6),
                              confirmedPosition!.longitude.toStringAsFixed(6),
                              confirmedPosition!.accuracy.toStringAsFixed(1),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          if (distanceMeters != null) ...[
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: distanceMeters! <= 100
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                distanceMeters! <= 100
                                    ? context.l10n.techRecWithinRange(
                                        distanceMeters!.round(),
                                      )
                                    : context.l10n.techRecOutOfRange(
                                        distanceMeters!.round(),
                                      ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: distanceMeters! <= 100
                                      ? const Color(0xFF166534)
                                      : const Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: checkingGps
                                  ? null
                                  : () async {
                                      setLocal(() => checkingGps = true);
                                      try {
                                        final pos = await _currentPosition();
                                        if (pos != null) {
                                          double? dist;
                                          if (dropLat != null &&
                                              dropLng != null) {
                                            dist = Geolocator.distanceBetween(
                                              pos.latitude,
                                              pos.longitude,
                                              dropLat,
                                              dropLng,
                                            );
                                          }
                                          setLocal(() {
                                            confirmedPosition = pos;
                                            distanceMeters = dist;
                                          });
                                        }
                                      } finally {
                                        if (sheetContext.mounted) {
                                          setLocal(() => checkingGps = false);
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.refresh, size: 14),
                              label: Text(
                                context.l10n.techRecRefreshGps,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )),
                  const SizedBox(height: 14),

                  // ---- Phần 2: Kết quả & Tình trạng kiện ----
                  TourAnchor('tech-recovery-outcome', child: DropdownButtonFormField<String>(
                    initialValue: outcome,
                    decoration: InputDecoration(
                      labelText: context.l10n.techRecSearchResult,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'FOUND',
                        child: Text(context.l10n.techRecOutcomeFound),
                      ),
                      DropdownMenuItem(
                        value: 'NOT_FOUND',
                        child: Text(context.l10n.techRecOutcomeNotFound),
                      ),
                      DropdownMenuItem(
                        value: 'UNSAFE',
                        child: Text(context.l10n.techRecOutcomeUnsafe),
                      ),
                    ],
                    onChanged: (value) =>
                        setLocal(() => outcome = value ?? outcome),
                  )),
                  if (outcome == 'FOUND') ...[
                    const SizedBox(height: 10),
                    TourAnchor('tech-recovery-condition', child: DropdownButtonFormField<String>(
                      initialValue: condition,
                      decoration: InputDecoration(
                        labelText: context.l10n.cdiParcelState,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'INTACT',
                          child: Text(context.l10n.techRecCondIntact),
                        ),
                        DropdownMenuItem(
                          value: 'MINOR_DAMAGE',
                          child: Text(context.l10n.techRecCondMinor),
                        ),
                        DropdownMenuItem(
                          value: 'MAJOR_DAMAGE',
                          child: Text(context.l10n.techRecCondMajor),
                        ),
                        DropdownMenuItem(
                          value: 'UNUSABLE',
                          child: Text(context.l10n.techRecCondUnusable),
                        ),
                        DropdownMenuItem(
                          value: 'UNKNOWN',
                          child: Text(context.l10n.commonUndetermined),
                        ),
                      ],
                      onChanged: (value) =>
                          setLocal(() => condition = value ?? condition),
                    )),
                  ],
                  const SizedBox(height: 12),

                  // ---- Phần 3: Ghi chú hiện trường ----
                  TourAnchor('tech-recovery-note', child: TextField(
                    controller: note,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: context.l10n.techRecNoteLabel,
                      hintText: context.l10n.techRecNoteHint,
                      border: const OutlineInputBorder(),
                    ),
                  )),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in quickNoteTags)
                        InkWell(
                          onTap: () {
                            setLocal(() {
                              final current = note.text.trim();
                              note.text = current.isEmpty
                                  ? tag
                                  : '$current. $tag';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: Text(
                              '+ $tag',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ---- Phần 4: Hình ảnh hiện trường ----
                  TourAnchor('tech-recovery-photos', child: AnimatedBuilder(
                    animation: photos,
                    builder: (_, __) => PhotoPickerField(
                      controller: photos,
                      enabled: !sending,
                      cameraOnly: true,
                      helperText: context.l10n.techRecPhotoHelper,
                    ),
                  )),
                  const SizedBox(height: 16),
                  if (formError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        formError!,
                        key: const ValueKey('recovery-form-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  TourAnchor('tech-recovery-submit', child: FilledButton(
                    onPressed: sending
                        ? null
                        : () async {
                            if (photos.isEmpty) {
                              setLocal(
                                () => formError =
                                    context.l10n.techRecPhotoRequired,
                              );
                              return;
                            }
                            if (note.text.trim().isEmpty) {
                              setLocal(
                                () => formError =
                                    context.l10n.techRecNoteRequired,
                              );
                              return;
                            }
                            setLocal(() {
                              formError = null;
                              sending = true;
                            });
                            try {
                              var position = confirmedPosition;
                              if (position == null) {
                                position = await _currentPosition();
                                if (position == null) {
                                  final proceed = await _confirmWithoutGps();
                                  if (!proceed) {
                                    if (sheetContext.mounted) {
                                      setLocal(() => sending = false);
                                    }
                                    return;
                                  }
                                }
                              }
                              final uploaded = await photos.uploadAll(
                                caption: 'Bằng chứng thu hồi kiện',
                              );
                              final evidence = buildRecoveryEvidence(
                                uploaded,
                                photos.photos,
                                latitude: position?.latitude,
                                longitude: position?.longitude,
                                gpsAccuracyM: position?.accuracy,
                              );
                              await widget.service.submitDroneRecovery(
                                widget.incidentId,
                                outcome: outcome,
                                parcelCondition: outcome == 'FOUND'
                                    ? condition
                                    : 'UNKNOWN',
                                note: note.text,
                                latitude: position?.latitude,
                                longitude: position?.longitude,
                                gpsAccuracyM: position?.accuracy,
                                evidence: evidence,
                              );
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                              await _load();
                            } catch (error) {
                              if (sheetContext.mounted) {
                                setLocal(() {
                                  formError = LockerOpsService.errorMessage(
                                    error,
                                  );
                                  sending = false;
                                });
                              }
                            }
                          },
                    child: sending
                        ? const CircularProgressIndicator()
                        : Text(context.l10n.techRecSubmit),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gọi [onDispose] khi phần tử bị gỡ khỏi cây — lúc đó mọi widget con (ô nhập, lưới ảnh) đã được gỡ trước.
class _DisposeOnUnmount extends StatefulWidget {
  const _DisposeOnUnmount({required this.onDispose, required this.child});

  final VoidCallback onDispose;
  final Widget child;

  @override
  State<_DisposeOnUnmount> createState() => _DisposeOnUnmountState();
}

class _DisposeOnUnmountState extends State<_DisposeOnUnmount> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Dựng `evidence[]` gửi kèm kết quả thu hồi: `capturedAt` = lúc chụp từng
/// ảnh (UTC ISO); toạ độ ưu tiên toạ độ gắn với ảnh lúc chụp, rồi tới vị trí
/// lúc gửi. [uploaded] và [photos] cùng thứ tự (`PhotoPickerController.uploadAll`).
@visibleForTesting
List<Map<String, dynamic>> buildRecoveryEvidence(
  List<Map<String, dynamic>> uploaded,
  List<PendingPhoto> photos, {
  double? latitude,
  double? longitude,
  double? gpsAccuracyM,
}) {
  final result = <Map<String, dynamic>>[];
  for (var i = 0; i < uploaded.length; i++) {
    final value = uploaded[i];
    final photo = i < photos.length ? photos[i] : null;
    final photoLat = photo?.latitude;
    final photoLng = photo?.longitude;
    final hasPhotoGps = photoLat != null && photoLng != null;
    final lat = hasPhotoGps ? photoLat : latitude;
    final lng = hasPhotoGps ? photoLng : longitude;
    result.add({
      'media': {
        for (final key in [
          'publicId',
          'version',
          'signature',
          'format',
          'bytes',
          'width',
          'height',
        ])
          if (value[key] != null) key: value[key],
      },
      'caption': value['caption'],
      'capturedAt': (photo?.capturedAt ?? DateTime.now())
          .toUtc()
          .toIso8601String(),
      if (lat != null && lng != null) ...{
        'latitude': lat,
        'longitude': lng,
        if (!hasPhotoGps && gpsAccuracyM != null) 'gpsAccuracyM': gpsAccuracyM,
      },
    });
  }
  return result;
}

/// Trạm bay nhận kiện: tên, địa chỉ, khoảng cách từ nơi tìm thấy, trạm còn drone hay đang chờ drone.
class _RecoveryStationCard extends StatelessWidget {
  const _RecoveryStationCard({
    required this.incident,
    this.isDroneTechnician = false,
    this.onDirections,
    this.onOpenBox,
    this.openBoxBusy = false,
  });
  final Map<String, dynamic> incident;
  final bool isDroneTechnician;
  final VoidCallback? onDirections;
  final VoidCallback? onOpenBox;
  final bool openBoxBusy;

  @override
  Widget build(BuildContext context) {
    final name = '${incident['recoveryStationName'] ?? ''}'.trim();
    final address = '${incident['recoveryStationAddress'] ?? ''}'.trim();
    final distance = incident['recoveryStationDistanceM'];
    final boxNumber = incident['recoveryBoxNumber'];
    final boxPin = '${incident['recoveryBoxPin'] ?? ''}'.trim();
    final noDrone = incident['recoveryStationDroneAvailable'] == false;
    final tone = noDrone ? const Color(0xFFB45309) : const Color(0xFF4338CA);
    return Container(
      key: const ValueKey('drone-recovery-station'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.place_outlined, color: tone),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.techRecBringToStation(name),
                  style: TextStyle(fontWeight: FontWeight.w800, color: tone),
                ),
              ),
            ],
          ),
          if (address.isNotEmpty && address != 'null') ...[
            const SizedBox(height: 6),
            Text(address, style: const TextStyle(color: Color(0xFF0F172A))),
          ],
          const SizedBox(height: 4),
          Text(
            [
              if (distance is num)
                context.l10n.techRecDistanceFromFound(
                  (distance / 1000).toStringAsFixed(1),
                ),
              noDrone
                  ? context.l10n.techRecStationNoDrone
                  : context.l10n.techRecStationHasDrone,
            ].join(' · '),
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          if (isDroneTechnician) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: tone.withValues(alpha: 0.28)),
              ),
              child: Text(
                context.l10n.techRecDroneDirectNote,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tone,
                ),
              ),
            ),
          ] else if (boxNumber != null ||
              (boxPin.isNotEmpty && boxPin != 'null')) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: tone.withValues(alpha: 0.28)),
              ),
              child: Text(
                context.l10n.techRecBoxAndPin(
                  '${boxNumber ?? '-'}',
                  boxPin.isNotEmpty && boxPin != 'null' ? boxPin : '------',
                ),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tone,
                ),
              ),
            ),
          ],
          if (!isDroneTechnician && onOpenBox != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('drone-recovery-station-open-box'),
              onPressed: openBoxBusy ? null : onOpenBox,
              icon: const Icon(Icons.lock_open_outlined, size: 17),
              label: Text(context.l10n.techRecOpenBox('${boxNumber ?? '-'}')),
            ),
          ],
          if (onDirections != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('drone-recovery-station-directions'),
              onPressed: onDirections,
              icon: const Icon(Icons.directions_outlined),
              label: Text(context.l10n.techRecDirectionsToStation),
            ),
          ],
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Color(0xFF0F172A))),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFE0F2FE),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      value,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0369A1),
      ),
    ),
  );
}

/// Toạ độ điểm rơi lấy từ đâu: GPS drone thật hay ước theo tuyến bay.
String _gpsSourceLabel(Object? source) => switch ('${source ?? ''}'.toUpperCase()) {
  'TELEMETRY' || 'DRONE_GPS' || 'GPS' => L10n.current.techRecGpsSourceDrone,
  'LAST_TELEMETRY' => L10n.current.techRecGpsSourceLast,
  'FLIGHT_PATH' => L10n.current.techRecGpsSourceFlightPath,
  'UNAVAILABLE' => L10n.current.techRecGpsSourceNone,
  '' => L10n.current.techRecUnknown,
  final other => other.toLowerCase(),
};

bool _isStalled(Map<String, dynamic> item) =>
    '${item['incidentKind'] ?? ''}'.toUpperCase() == 'DRONE_STALLED';

/// Lời báo việc hệ thống gửi cho chính KTV đang đăng nhập (còn hiệu lực), nếu có.
Map<String, dynamic>? _myOffer(Map<String, dynamic> item, int? myUserId) {
  if (myUserId == null) return null;
  final offers = item['recoveryOffers'];
  if (offers is! List) return null;
  for (final offer in offers.whereType<Map>()) {
    if ('${offer['technicianId']}' == '$myUserId' &&
        '${offer['status']}'.toUpperCase() == 'OFFERED') {
      return Map<String, dynamic>.from(offer);
    }
  }
  return null;
}

/// KTV này đang được hệ thống báo việc thu hồi sự cố [incident] (chưa ai nhận).
bool droneRecoveryOfferedTo(Map<String, dynamic> incident, int? myUserId) =>
    '${incident['recoveryStatus']}'.toUpperCase() == 'OFFERED' &&
    _myOffer(incident, myUserId) != null;

String _km(num meters) {
  final km = meters / 1000;
  // Cùng cách hiện quãng đường trên bản đồ chỉ đường; số tròn (bán kính 5 km) không kèm ",0".
  return km >= 10 || km == km.roundToDouble()
      ? '${km.round()} km'
      : '${km.toStringAsFixed(1)} km';
}

/// Thẻ "Hệ thống đã báo việc quanh vùng": bán kính đã quét, khoảng cách của mình tới drone.
class _OfferCard extends StatelessWidget {
  const _OfferCard({this.radiusM, this.distanceM});
  final num? radiusM;
  final num? distanceM;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('drone-recovery-offer-card'),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7ED),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFED7AA)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.radar, color: Color(0xFFEA580C)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (distanceM != null)
                Text(
                  context.l10n.techRecOfferDistance(_km(distanceM!)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF9A3412),
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                context.l10n.techRecOfferHint(
                  radiusM == null ? '—' : _km(radiusM!),
                ),
                style: const TextStyle(fontSize: 12, color: Color(0xFF7C2D12)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
