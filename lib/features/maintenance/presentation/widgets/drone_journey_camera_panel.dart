import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/core/media/widgets/photo_picker_field.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/core/widgets/mjpeg_view.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/drone_technician_errors.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Camera thật của Journey. Khi backend không có camera gateway, widget thể hiện
/// UNAVAILABLE và vẫn cho phép báo thủ công; không dựng video/evidence giả.
class DroneJourneyCameraPanel extends StatefulWidget {
  const DroneJourneyCameraPanel({
    super.key,
    required this.orderId,
    required this.service,
    required this.onIncidentReported,
    this.loadCamera,
    this.allowReport = true,
    this.hideWhenUnavailable = false,
    this.refreshBefore = const Duration(seconds: 60),
    this.metricsInterval = const Duration(seconds: 2),
    this.mjpegClientFactory,
  });

  /// Nhịp làm mới số đo bay + độ cao tới mã ArUco (không nối lại luồng video).
  final Duration metricsInterval;

  /// Thay client HTTP đọc luồng MJPEG (widget test).
  final http.Client Function()? mjpegClientFactory;

  /// Khách: chưa có camera (chưa cấu hình / drone hết bay) thì ẩn cả thẻ thay vì báo lỗi kỹ thuật.
  final bool hideWhenUnavailable;

  final int orderId;
  final LockerOpsService service;
  final Future<void> Function() onIncidentReported;

  /// Xin thông tin camera + link xem; mặc định là API của KTV / admin. Khách dùng
  /// `LockerOpsService.customerDroneCamera` (F1-G16).
  final Future<Map<String, dynamic>> Function()? loadCamera;

  /// Nút "Báo rơi kiện" — chỉ đội bay; người gửi / người nhận chỉ xem.
  final bool allowReport;

  /// Link xem camera có hạn: xin link mới trước lúc hết hạn chừng này.
  final Duration refreshBefore;

  @override
  State<DroneJourneyCameraPanel> createState() =>
      _DroneJourneyCameraPanelState();
}

class _DroneJourneyCameraPanelState extends State<DroneJourneyCameraPanel> {
  Map<String, dynamic>? _camera;
  VideoPlayerController? _player;
  String _state = 'CONNECTING';
  String? _error;

  /// Link MJPEG đang phát (đã ký, có hạn) và hẹn giờ xin link mới trước khi hết hạn.
  String? _mjpegUrl;
  bool _hasFrame = false;
  int _reconnectToken = 0;
  Timer? _renew;
  // Giữ một Idempotency-Key cho lần báo rơi kiện tới khi server xác nhận: bấm
  // lại sau lỗi mạng không tạo thêm sự cố/phiếu trùng.
  String? _dropIdempotencyKey;

  /// Làm mới số đo (độ cao tới mã ArUco, pin…) mỗi 2 giây mà không đụng tới luồng video đang phát.
  Timer? _metrics;

  @override
  void initState() {
    super.initState();
    _load();
    _metrics = Timer.periodic(widget.metricsInterval, (_) => _refreshMetrics());
  }

  /// Chỉ cập nhật `_camera` (số đo); link xem giữ nguyên để MjpegView không nối lại.
  Future<void> _refreshMetrics() async {
    if (!mounted || _state == 'CONNECTING') return;
    try {
      final camera = await _fetch();
      if (mounted) setState(() => _camera = camera);
    } catch (_) {
      // Mạng chập: giữ số đo cũ, lần sau thử lại.
    }
  }

  @override
  void dispose() {
    _metrics?.cancel();
    _renew?.cancel();
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetch() =>
      (widget.loadCamera ?? () => widget.service.droneOrderCamera(widget.orderId))();

  /// Hẹn xin link mới trước `streamExpiresAt`; link không có hạn thì thôi.
  void _scheduleRenew(Map<String, dynamic> camera) {
    _renew?.cancel();
    final expiresAt = DateTime.tryParse('${camera['streamExpiresAt'] ?? ''}');
    if (expiresAt == null) return;
    var wait = expiresAt.difference(DateTime.now()) - widget.refreshBefore;
    if (wait < const Duration(seconds: 5)) wait = const Duration(seconds: 5);
    _renew = Timer(wait, _renewLink);
  }

  static bool _isMjpegCamera(Map<String, dynamic> camera, String url) {
    final type = '${camera['streamType'] ?? ''}'.trim().toUpperCase();
    if (type == 'MJPEG') return true;
    if (type == 'HLS') return false;
    return !url.toLowerCase().contains('.m3u8');
  }

  /// Ký lại link khi sắp hết hạn hoặc sau khi đứt luồng: ảnh cũ vẫn trên màn tới khi luồng mới có ảnh.
  Future<void> _renewLink({bool forceReconnect = false}) async {
    try {
      final camera = await _fetch();
      if (!mounted) return;
      final available = camera['integrationAvailable'] == true;
      final url = camera['streamUrl']?.toString().trim();
      setState(() {
        _camera = camera;
        if (available && url != null && url.isNotEmpty && _isMjpegCamera(camera, url)) {
          _mjpegUrl = url;
          if (forceReconnect) _reconnectToken++;
        } else {
          _mjpegUrl = null;
          _hasFrame = false;
          _state = 'UNAVAILABLE';
        }
      });
      if (_mjpegUrl != null) _scheduleRenew(camera);
    } catch (_) {
      // Mạng chập: thử lại sau ít giây, luồng đang phát vẫn chạy tới khi hết hạn.
      if (mounted) {
        _renew = Timer(
          const Duration(seconds: 10),
          () => _renewLink(forceReconnect: forceReconnect),
        );
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _state = 'CONNECTING';
      _error = null;
      _hasFrame = false;
    });
    try {
      final camera = await _fetch();
      if (!mounted) return;
      await _player?.dispose();
      _player = null;
      _mjpegUrl = null;
      _renew?.cancel();
      final available = camera['integrationAvailable'] == true;
      final url = camera['streamUrl']?.toString().trim();
      final mjpeg = url != null && url.isNotEmpty && _isMjpegCamera(camera, url);
      if (available && url != null && url.isNotEmpty && mjpeg) {
        // F1-G16: camera Pi qua Cloudflare Tunnel — luồng MJPEG, trạng thái LIVE khi có ảnh đầu.
        _mjpegUrl = url;
        _reconnectToken++;
        _scheduleRenew(camera);
      } else if (available && url != null && url.isNotEmpty) {
        final player = VideoPlayerController.networkUrl(Uri.parse(url));
        _player = player;
        await player.initialize();
        await player.setLooping(true);
        await player.play();
        _state = 'LIVE';
      } else {
        _state = 'UNAVAILABLE';
      }
      if (mounted) setState(() => _camera = camera);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _state = 'ERROR';
        _error = droneTechnicianErrorMessage(error);
      });
    }
  }

  Future<void> _openFullscreen() async {
    final url = _mjpegUrl;
    if (url == null || !mounted) return;
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogCtx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: MjpegView(
                    url: url,
                    reconnectToken: _reconnectToken,
                    fit: BoxFit.contain,
                    clientFactory: widget.mjpegClientFactory,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    final player = _player;
    if (widget.hideWhenUnavailable && (_state == 'UNAVAILABLE' || _state == 'ERROR')) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFBAE6FD)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.videocam_outlined, color: Color(0xFF0369A1)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.dtCamTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (_mjpegUrl != null) ...[
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                    tooltip: context.l10n.commonRetry,
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, size: 18, color: Color(0xFF0369A1)),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                    onPressed: _openFullscreen,
                    icon: const Icon(Icons.fullscreen, size: 20, color: Color(0xFF0369A1)),
                  ),
                  const SizedBox(width: 4),
                ],
                _StatePill(state: _state),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(minHeight: 180),
              decoration: BoxDecoration(
                color: const Color(0xFF020617),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: _mjpegUrl != null
                  ? SizedBox(
                      // Khung 4:3 nhưng không cao quá 260 để còn thấy số đo bay bên dưới.
                      height: 260,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          MjpegView(
                            key: const ValueKey('drone-camera-mjpeg'),
                            url: _mjpegUrl!,
                            reconnectToken: _reconnectToken,
                            clientFactory: widget.mjpegClientFactory,
                            onFirstFrame: () {
                              if (!mounted) return;
                              if (!_hasFrame || _state != 'LIVE') {
                                setState(() {
                                  _hasFrame = true;
                                  _state = 'LIVE';
                                });
                              }
                            },
                            onError: (_) {
                              // Luồng đứt (hết hạn / mất mạng): xin link mới ngay, ảnh cuối vẫn hiện.
                              if (!mounted) return;
                              setState(() => _state = 'RECONNECTING');
                              _renew?.cancel();
                              _renew = Timer(
                                const Duration(seconds: 3),
                                () => _renewLink(forceReconnect: true),
                              );
                            },
                          ),
                          if (camera != null && _hasFrame)
                            Positioned(
                              left: 8,
                              bottom: 8,
                              right: 8,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: _ArucoHeightBadge(camera: camera),
                              ),
                            ),
                          if (!_hasFrame)
                            ColoredBox(
                              color: const Color(0x88020617),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 26,
                                      height: 26,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _state == 'RECONNECTING'
                                          ? 'RECONNECTING...'
                                          : context.l10n.dtCamConnecting,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (_state == 'RECONNECTING')
                                      TextButton(
                                        onPressed: _load,
                                        child: Text(context.l10n.commonRetry),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : player != null && player.value.isInitialized
                  ? AspectRatio(
                      aspectRatio: player.value.aspectRatio,
                      child: VideoPlayer(player),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_state == 'CONNECTING')
                              const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            else
                              const Icon(
                                Icons.videocam_off_outlined,
                                color: Colors.white54,
                                size: 36,
                              ),
                            const SizedBox(height: 10),
                            Text(
                              _error ??
                                  context.l10n.dtCamGatewayUnavailable,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            TextButton(
                              onPressed: _load,
                              child: Text(context.l10n.commonRetry),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (camera != null) ...[
              const SizedBox(height: 10),
              _ArucoHeightMetric(camera: camera),
              const SizedBox(height: 7),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _Metric('Telemetry', _telemetryState(camera)),
                  _Metric(context.l10n.dtCamBattery, _battery(camera)),
                  _Metric(context.l10n.dtCamFlightMode, _flightMode(camera)),
                  _Metric('GPS', _gps(camera)),
                  if (_num(camera['altitudeM']) != null)
                    _Metric(
                      context.l10n.dtCamAltitude,
                      '${_num(camera['altitudeM'])!.toStringAsFixed(1)} m',
                    ),
                  if (_num(camera['groundSpeedMs']) != null)
                    _Metric(
                      context.l10n.dtCamSpeed,
                      '${_num(camera['groundSpeedMs'])!.toStringAsFixed(1)} m/s',
                    ),
                  if (_num(camera['headingDeg']) != null)
                    _Metric(context.l10n.dtCamHeading, '${_num(camera['headingDeg'])!.round()}°'),
                  if (parseServerDateTime(camera['observedAt']) != null)
                    _Metric(
                      context.l10n.dtCamMeasuredAt,
                      formatDateTimeVn(
                        parseServerDateTime(camera['observedAt']),
                      ),
                    ),
                ],
              ),
            ],
            if (widget.allowReport) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                ),
                onPressed: () => _showReportDialog(camera),
                icon: const Icon(Icons.warning_amber_rounded),
                label: Text(context.l10n.dtCamReportDrop),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Backend luôn kèm số đo bay mới nhất; giá trị thiếu theo quy ước -1 /
  // "UNKNOWN" / 0 / "" ⇒ "Không có dữ liệu".
  String _battery(Map<String, dynamic> value) {
    final battery = value['batteryPercent'];
    return battery is num && battery >= 0
        ? '${battery.toInt()}%'
        : context.l10n.dtCamNoData;
  }

  String _telemetryState(Map<String, dynamic> value) {
    if (value['telemetryAvailable'] == false) return context.l10n.dtCamNoTelemetry;
    return value['telemetryLive'] == true ? context.l10n.dtCamOnline : context.l10n.dtCamStale;
  }

  String _flightMode(Map<String, dynamic> value) {
    final mode = '${value['flightMode'] ?? ''}'.trim();
    return mode.isEmpty || mode.toUpperCase() == 'UNKNOWN'
        ? context.l10n.dtCamNoData
        : mode;
  }

  String _gps(Map<String, dynamic> value) {
    final lat = value['latitude'];
    final lng = value['longitude'];
    if (lat is! num || lng is! num || (lat == 0 && lng == 0)) {
      return context.l10n.dtCamNoData;
    }
    final fix = _num(value['gpsFixType'])?.toInt();
    final satellites = _num(value['satellites'])?.toInt();
    return [
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
      if (fix != null) _fixLabel(fix),
      if (satellites != null) context.l10n.dtCamSatellites(satellites),
    ].join(' · ');
  }

  static String _fixLabel(int fixType) => switch (fixType) {
    0 || 1 => L10n.current.dtCamNoFix,
    2 => 'fix 2D',
    3 => 'fix 3D',
    4 => 'DGPS',
    5 => 'RTK float',
    6 => 'RTK fixed',
    _ => 'fix $fixType',
  };

  static num? _num(dynamic value) => value is num ? value : null;

  /// Chặng còn báo rơi kiện được (khớp `REPORTABLE_MISSION_STATES` / chặng đang bay của order-service).
  static const _reportableStages = {
    'LAUNCHING',
    'DEPARTED',
    'EN_ROUTE',
    'APPROACHING',
    'ARRIVED',
  };

  Future<void> _showReportDialog(Map<String, dynamic>? camera) async {
    final reason = TextEditingController();
    final photos = PhotoPickerController(maxPhotos: 1);
    var sending = false;
    String? dialogError;
    // Admin (hoặc người khác) có thể báo rơi kiện trong lúc hộp thoại đang mở: trước đây hộp vẫn
    // hiện "Đang bay tới tủ nhận" và nút Xác nhận với dữ liệu cũ (test 2026-10-29). Hỏi lại chặng
    // mỗi 5 giây; đơn đã DROP_REPORTED / không còn bay ⇒ đóng hộp và báo.
    BuildContext? openDialog;
    var closedElsewhere = false;
    void closeBecauseHandledElsewhere() {
      final ctx = openDialog;
      if (closedElsewhere || ctx == null || !ctx.mounted || sending) return;
      closedElsewhere = true;
      Navigator.of(ctx).pop(false);
    }

    final watch = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        final latest = await widget.service.droneOrderCamera(widget.orderId);
        final stage = '${latest['journeyStatus'] ?? ''}'.toUpperCase();
        if (stage.isNotEmpty &&
            stage != 'NULL' &&
            !_reportableStages.contains(stage)) {
          closeBecauseHandledElsewhere();
        }
      } catch (_) {
        // Mạng chập: giữ hộp thoại, lần sau hỏi lại.
      }
    });
    final reported = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          openDialog = dialogContext;
          return AlertDialog(
          title: Text(context.l10n.dtCamConfirmDropTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.dtCamDropWarning,
                  style: const TextStyle(color: Color(0xFF92400E), fontSize: 12),
                ),
                const SizedBox(height: 12),
                _DropIncidentSnapshot(
                  orderId: widget.orderId,
                  camera: camera,
                  cameraState: _state,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reason,
                  maxLength: 1000,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: context.l10n.dtCamObservation,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: photos,
                  builder: (_, __) => PhotoPickerField(
                    controller: photos,
                    enabled: !sending,
                    addLabel: context.l10n.dtCamPhotoLabel,
                    helperText: context.l10n.dtCamPhotoHelper,
                  ),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogError!,
                    key: const ValueKey('drop-report-error'),
                    style: const TextStyle(color: Color(0xFFB91C1C)),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(context, false),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      if (reason.text.trim().isEmpty) {
                        setDialogState(
                          () => dialogError = context.l10n.dtCamEnterObservation,
                        );
                        return;
                      }
                      setDialogState(() => dialogError = null);
                      setDialogState(() => sending = true);
                      try {
                        if (photos.isNotEmpty) await photos.uploadAll();
                        final lat = camera?['latitude'];
                        final lng = camera?['longitude'];
                        final idempotencyKey = _dropIdempotencyKey ??=
                            'drop-${widget.orderId}-${DateTime.now().microsecondsSinceEpoch}';
                        await widget.service.reportDroppedParcel(
                          widget.orderId,
                          idempotencyKey: idempotencyKey,
                          reason: reason.text,
                          latitude:
                              camera?['telemetryLive'] == true && lat is num
                              ? lat.toDouble()
                              : null,
                          longitude:
                              camera?['telemetryLive'] == true && lng is num
                              ? lng.toDouble()
                              : null,
                          cameraStatus: _state,
                          cameraSnapshot: photos.isNotEmpty
                              ? photos.photos.first.upload?.toJson()
                              : null,
                          snapshotCapturedAt: photos.isNotEmpty
                              ? photos.photos.first.capturedAt
                                    .toUtc()
                                    .toIso8601String()
                              : null,
                        );
                        _dropIdempotencyKey = null;
                        if (context.mounted) Navigator.pop(context, true);
                      } catch (error) {
                        final code = LockerOpsService.errorCode(error);
                        // Đã có người báo trước / chuyến bay đã dừng: hộp này không còn ý nghĩa.
                        if (code == 'DRONE_DROP_INCIDENT_EXISTS' ||
                            code == 'DRONE_DROP_NOT_REPORTABLE') {
                          sending = false;
                          closeBecauseHandledElsewhere();
                          return;
                        }
                        // Lỗi hiện ngay trong hộp thoại: SnackBar của trang nằm sau lớp phủ, KTV không thấy.
                        if (context.mounted) {
                          setDialogState(() {
                            sending = false;
                            dialogError = droneTechnicianErrorMessage(error);
                          });
                        }
                      }
                    },
              child: sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.commonConfirm),
            ),
          ],
        );
        },
      ),
    );
    watch.cancel();
    // `showDialog` hoàn tất Future trước khi route dialog tháo xong khỏi cây.
    // PhotoPickerField vẫn đang lắng nghe `photos` ở frame animation cuối; dispose
    // ngay tại đây sẽ làm Flutter báo `_dependents.isEmpty`.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      reason.dispose();
      photos.dispose();
    });
    if (closedElsewhere && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.current.dtCamHandledElsewhere)),
      );
      await widget.onIncidentReported();
      return;
    }
    if (reported == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.current.dtCamDropCreated)),
      );
      await widget.onIncidentReported();
    }
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({required this.state});
  final String state;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: state == 'LIVE'
          ? const Color(0xFFDCFCE7)
          : const Color(0xFFFFF7ED),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      state.replaceAll('_', ' '),
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: state == 'LIVE'
            ? const Color(0xFF15803D)
            : const Color(0xFF9A3412),
      ),
    ),
  );
}

/// Ngữ cảnh bất biến được lưu cùng sự cố. KTV nhìn lại đúng telemetry đang có
/// trước khi mô tả, nhưng không thể sửa/suy diễn vị trí hay số liệu bay.
class _DropIncidentSnapshot extends StatelessWidget {
  const _DropIncidentSnapshot({
    required this.orderId,
    required this.camera,
    required this.cameraState,
  });

  final int orderId;
  final Map<String, dynamic>? camera;
  final String cameraState;

  static num? _num(dynamic value) => value is num ? value : null;

  @override
  Widget build(BuildContext context) {
    final telemetryLive = camera?['telemetryLive'] == true;
    final simulatedLocation = camera?['locationSource'] == 'SIMULATION_FPT_HCM';
    final lat = _num(camera?['latitude']);
    final lng = _num(camera?['longitude']);
    final hasLocation =
        (telemetryLive || simulatedLocation) &&
        lat != null &&
        lng != null &&
        (lat != 0 || lng != 0);
    final observedAt = parseServerDateTime(camera?['observedAt']);
    final battery = _num(camera?['batteryPercent']);
    final altitude = _num(camera?['altitudeM']);
    final speed = _num(camera?['groundSpeedMs']);
    final flightMode = '${camera?['flightMode'] ?? ''}'.trim();

    final rows = <_SnapshotValue>[
      _SnapshotValue(context.l10n.dtCamOrder, '#$orderId'),
      _SnapshotValue('Drone', '${camera?['droneCode'] ?? context.l10n.dtCamNoDataYet}'),
      _SnapshotValue(
        context.l10n.dtCamJourneyStage,
        _journeyLabel(camera?['journeyStatus']?.toString()),
      ),
      _SnapshotValue(
        'Telemetry',
        telemetryLive ? context.l10n.dtCamOnline : context.l10n.dtCamStaleNotConnected,
      ),
      _SnapshotValue(
        context.l10n.dtCamSavedLocation,
        hasLocation
            ? '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'
                  '${simulatedLocation ? context.l10n.dtCamSimulated : ''}'
            : context.l10n.dtCamEstimatedLocation,
        warning: !hasLocation,
      ),
      if (observedAt != null)
        _SnapshotValue(context.l10n.dtCamMeasuredAt, formatDateTimeVn(observedAt)),
      if (battery != null && battery >= 0)
        _SnapshotValue(context.l10n.dtCamBattery, '${battery.toInt()}%'),
      if (flightMode.isNotEmpty && flightMode.toUpperCase() != 'UNKNOWN')
        _SnapshotValue(context.l10n.dtCamFlightMode, flightMode),
      if (altitude != null)
        _SnapshotValue(context.l10n.dtCamAltitude, '${altitude.toStringAsFixed(1)} m'),
      if (speed != null)
        _SnapshotValue(context.l10n.dtCamSpeed, '${speed.toStringAsFixed(1)} m/s'),
      _SnapshotValue('Camera', _cameraLabel(cameraState)),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        border: Border.all(color: const Color(0xFFFED7AA)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_searching,
                size: 17,
                color: Color(0xFF9A3412),
              ),
              const SizedBox(width: 7),
              Text(
                context.l10n.dtCamAutoRecorded,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7C2D12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final row in rows) ...[
            _SnapshotRow(value: row),
            if (row != rows.last) const SizedBox(height: 4),
          ],
          if (!hasLocation) ...[
            const SizedBox(height: 7),
            Text(
              context.l10n.dtCamOfflineHint,
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A3412)),
            ),
          ],
        ],
      ),
    );
  }

  static String _cameraLabel(String state) => switch (state) {
    'LIVE' => L10n.current.dtCamLive,
    'UNAVAILABLE' => L10n.current.dtCamUnavailable,
    'ERROR' => L10n.current.dtCamError,
    _ => L10n.current.dtCamConnecting,
  };

  static String _journeyLabel(String? status) =>
      switch ((status ?? '').toUpperCase()) {
        'LAUNCHING' => L10n.current.dtCamStageLaunching,
        'DEPARTED' => L10n.current.dtCamStageDeparted,
        'EN_ROUTE' => L10n.current.dtCamStageEnRoute,
        'APPROACHING' => L10n.current.dtCamStageApproaching,
        'ARRIVED' => L10n.current.dtCamStageArrived,
        _ => status?.trim().isNotEmpty == true ? status! : L10n.current.dtCamNoDataYet,
      };
}

class _SnapshotValue {
  const _SnapshotValue(this.label, this.value, {this.warning = false});

  final String label;
  final String value;
  final bool warning;
}

class _SnapshotRow extends StatelessWidget {
  const _SnapshotRow({required this.value});

  final _SnapshotValue value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 126,
        child: Text(
          value.label,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF78716C)),
        ),
      ),
      Expanded(
        child: Text(
          value.value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: value.warning
                ? const Color(0xFF9A3412)
                : const Color(0xFF292524),
          ),
        ),
      ),
    ],
  );
}

/// Độ cao tới mã ArUco camera Pi đang đo (backend trả kèm API camera: `arucoHeightM`, `releaseMaxHeightM`…).
/// Nắp ô đã mở nhưng drone chỉ nhả hàng khi độ cao tới mã ô đích ≤ ngưỡng (admin cấu hình, mặc định 0,5 m).
class _ArucoHeightView {
  _ArucoHeightView(BuildContext context, Map<String, dynamic> camera) {
    final l10n = context.l10n;
    num? asNum(Object? v) => v is num ? v : null;
    final visible = camera['arucoVisible'] == true;
    final h = visible ? asNum(camera['arucoHeightM']) : null;
    final max = asNum(camera['releaseMaxHeightM']) ?? 0;
    final targetId = camera['arucoTargetMarkerId'];
    final counts = h != null && (camera['arucoIsTarget'] == true || targetId == null);
    height = h;
    value = h == null ? '—' : '${_fmt(h)} m';
    marker = h != null && camera['arucoMarkerId'] != null ? '#${camera['arucoMarkerId']}' : null;
    threshold = max > 0 ? l10n.dtCamArucoReleaseAt(_fmt(max)) : null;
    if (camera['arucoAvailable'] != true) {
      tone = 0;
      hint = l10n.dtCamArucoNoData;
    } else if (h == null) {
      tone = 0;
      hint = l10n.dtCamArucoNotVisible;
    } else if (max <= 0) {
      tone = 0;
      hint = l10n.dtCamArucoDisabled;
    } else if (!counts) {
      tone = 0;
      hint = l10n.dtCamArucoOtherMarker('$targetId');
    } else if (camera['arucoHeightOk'] == true) {
      tone = 1;
      hint = l10n.dtCamArucoOk;
    } else {
      tone = 2;
      hint = l10n.dtCamArucoTooHigh(_fmt(h - max < 0 ? 0 : h - max));
    }
  }

  static String _fmt(num v) => v.toStringAsFixed(2).replaceAll('.', ',');

  late final num? height;
  late final String value;
  late final String? marker;
  late final String? threshold;
  late final String hint;

  /// 0 = chưa đo / không áp dụng, 1 = đủ thấp, 2 = còn cao.
  late final int tone;
}

class _ArucoHeightBadge extends StatelessWidget {
  const _ArucoHeightBadge({required this.camera});
  final Map<String, dynamic> camera;

  @override
  Widget build(BuildContext context) {
    final view = _ArucoHeightView(context, camera);
    final bg = switch (view.tone) {
      1 => const Color(0xE6059669),
      2 => const Color(0xE6F59E0B),
      _ => const Color(0xB3000000),
    };
    final fg = view.tone == 2 ? Colors.black : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${context.l10n.dtCamArucoHeight}: ${view.value}${view.marker != null ? ' · ${view.marker}' : ''}',
            style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800),
          ),
          Text(
            [if (view.threshold != null) view.threshold!, view.hint].join(' · '),
            style: TextStyle(color: fg, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ArucoHeightMetric extends StatelessWidget {
  const _ArucoHeightMetric({required this.camera});
  final Map<String, dynamic> camera;

  @override
  Widget build(BuildContext context) {
    final view = _ArucoHeightView(context, camera);
    final (bg, border) = switch (view.tone) {
      1 => (const Color(0xFFECFDF5), const Color(0xFF6EE7B7)),
      2 => (const Color(0xFFFFFBEB), const Color(0xFFFCD34D)),
      _ => (const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)),
    };
    return Container(
      key: const ValueKey('drone-camera-aruco-height'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(Icons.height, size: 18, color: Color(0xFF0369A1)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.l10n.dtCamArucoHeight}: ${view.value}'
                  '${view.threshold != null ? ' (${view.threshold})' : ''}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                Text(view.hint, style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      border: Border.all(color: const Color(0xFFE2E8F0)),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      '$label: $value',
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}
