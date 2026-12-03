import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Kết quả kiểm tra thời tiết của server (`DroneWeatherAssessment`): cùng một
/// nguồn với bước chặn đặt đơn / phóng drone, nên khách, KTV và admin thấy như nhau.
class DroneWeather {
  const DroneWeather({
    required this.status,
    required this.message,
    this.checkedAt,
    this.maxWindKmh = 0,
    this.maxGustKmh = 0,
    this.maxPrecipitationMm = 0,
    this.provider,
    this.temperatureC,
    this.condition,
    this.windowMinutes = 30,
    this.flyable,
    this.checkDisabled = false,
  });

  /// SAFE | UNSAFE | UNAVAILABLE.
  final String status;
  final String message;
  final DateTime? checkedAt;
  final double maxWindKmh;
  final double maxGustKmh;
  final double maxPrecipitationMm;
  final String? provider;
  final double? temperatureC;
  final String? condition;

  /// Khoảng dự báo được xét (admin chỉnh, mặc định 30 phút).
  final int windowMinutes;

  /// Server cho bay hay không (`safe` của server). Admin có thể cho bay khi chưa có
  /// dự báo: lúc đó status UNAVAILABLE nhưng vẫn bay được.
  final bool? flyable;

  /// Admin đang tắt kiểm tra thời tiết (thử nghiệm): `status` là dự báo thật nhưng không chặn bay.
  final bool checkDisabled;

  bool get safe => status == 'SAFE';
  bool get canFly => flyable ?? safe;
  bool get unavailable => status == 'UNAVAILABLE';

  String? get providerLabel => switch (provider) {
    'OPEN_METEO' => 'Open-Meteo',
    'MET_NORWAY' => 'MET Norway',
    _ => null,
  };

  static DroneWeather? fromJson(Object? raw) {
    if (raw is! Map) return null;
    double num0(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    final temp = raw['temperatureC'];
    final condition = raw['condition']?.toString();
    return DroneWeather(
      status: '${raw['status'] ?? 'UNAVAILABLE'}'.toUpperCase(),
      message: '${raw['message'] ?? L10n.current.dtWxCantConfirm}',
      checkedAt: DateTime.tryParse('${raw['checkedAt'] ?? ''}'),
      maxWindKmh: num0(raw['maxWindSpeedKmh']),
      maxGustKmh: num0(raw['maxWindGustKmh']),
      maxPrecipitationMm: num0(raw['maxPrecipitationMm']),
      provider: raw['provider']?.toString(),
      temperatureC: temp is num ? temp.toDouble() : double.tryParse('$temp'),
      condition: condition == null || condition.isEmpty || condition == 'null'
          ? null
          : condition,
      windowMinutes: num0(raw['windowMinutes']) > 0
          ? num0(raw['windowMinutes']).round()
          : 30,
      flyable: raw['safe'] is bool ? raw['safe'] as bool : null,
      checkDisabled: raw['checkDisabled'] == true,
    );
  }
}

typedef DroneRouteWeatherLoader =
    Future<Map<String, dynamic>> Function(int orderId);
typedef DroneLockerWeatherLoader =
    Future<List<Map<String, dynamic>>> Function();

/// Một dòng tóm tắt thời tiết (dùng trong thẻ tuyến bay và danh sách tủ).
class DroneWeatherSummary extends StatelessWidget {
  const DroneWeatherSummary({super.key, required this.weather, this.title, this.footer = const []});

  final DroneWeather weather;
  final String? title;

  /// Phần thuộc riêng trạm này (trạm đang tạm dừng, nút tạm dừng bay) — nằm trong cùng khung, dưới đường kẻ,
  /// để không lẫn với trạm kế bên trong danh sách.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final forecastLabel = weather.safe
        ? context.l10n.dtWxFlyable
        : weather.unavailable
        ? context.l10n.dtWxNoForecast
        : context.l10n.dtWxUnsafe;
    final (Color tone, Color bg, IconData icon, String label) = weather.checkDisabled
        ? (
            const Color(0xFF92400E),
            const Color(0xFFFFFBEB),
            Icons.science_outlined,
            context.l10n.dtWxCheckOff,
          )
        : weather.safe
        ? (
            const Color(0xFF15803D),
            const Color(0xFFF0FDF4),
            Icons.wb_sunny_outlined,
            context.l10n.dtWxFlyable,
          )
        : weather.unavailable
        ? (
            const Color(0xFF64748B),
            const Color(0xFFF1F5F9),
            Icons.cloud_off_outlined,
            context.l10n.dtWxNoForecast,
          )
        : (
            const Color(0xFFB91C1C),
            const Color(0xFFFEF2F2),
            Icons.thunderstorm_outlined,
            context.l10n.dtWxUnsafe,
          );
    final facts = <String>[
      if (weather.condition != null) weather.condition!,
      if (weather.temperatureC != null)
        '${weather.temperatureC!.toStringAsFixed(0)}°C',
      if (!weather.unavailable) ...[
        context.l10n.dtWxWind(weather.maxWindKmh.toStringAsFixed(0)),
        context.l10n.dtWxGust(weather.maxGustKmh.toStringAsFixed(0)),
        context.l10n.dtWxRain(weather.maxPrecipitationMm.toStringAsFixed(1)),
      ],
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tone, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                Text(
                  label,
                  style: TextStyle(color: tone, fontWeight: FontWeight.w800),
                ),
                if (weather.checkDisabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.l10n.dtWxForecastStatus(forecastLabel),
                      key: const ValueKey('drone-weather-check-off'),
                      style: TextStyle(fontSize: 12.5, color: tone),
                    ),
                  ),
                if (facts.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      facts.join(' · '),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                if (!weather.safe && !weather.checkDisabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      weather.message,
                      style: TextStyle(fontSize: 12, color: tone),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    [
                      context.l10n.dtWxForecastWindow(weather.windowMinutes),
                      if (weather.checkedAt != null)
                        context.l10n.dtWxUpdated(formatDateTimeVn(weather.checkedAt!.toLocal())),
                      if (weather.providerLabel != null)
                        context.l10n.dtWxSource('${weather.providerLabel}'),
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                if (footer.isNotEmpty) ...[
                  Divider(height: 16, thickness: 1, color: tone.withValues(alpha: 0.25)),
                  ...footer,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thời tiết dọc tuyến bay của một đơn: tủ bay → tủ nhận. Khách và KTV dùng chung.
class DroneRouteWeatherCard extends StatefulWidget {
  const DroneRouteWeatherCard({
    super.key,
    required this.orderId,
    this.asTechnician = false,
    this.load,
    this.refreshKey,
  });

  final int orderId;
  final bool asTechnician;
  final DroneRouteWeatherLoader? load;

  /// Đổi giá trị (vd. chặng đơn) ⇒ tải lại.
  final Object? refreshKey;

  @override
  State<DroneRouteWeatherCard> createState() => _DroneRouteWeatherCardState();
}

class _DroneRouteWeatherCardState extends State<DroneRouteWeatherCard> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant DroneRouteWeatherCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey ||
        oldWidget.orderId != widget.orderId) {
      _fetch();
    }
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loader =
          widget.load ??
          (id) => LockerOpsService().droneRouteWeather(
            id,
            asTechnician: widget.asTechnician,
          );
      final data = await loader(widget.orderId);
      if (!mounted) return;
      setState(() {
        _data = data;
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
    final weather = DroneWeather.fromJson(_data?['weather']);
    if (!_loading && _error == null && weather == null) {
      return const SizedBox.shrink();
    }
    final from = _data?['sourceLockerName']?.toString();
    final to = _data?['destinationLockerName']?.toString();
    return Container(
      key: const ValueKey('drone-route-weather'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.air_rounded, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.dtWxRouteTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              IconButton(
                key: const ValueKey('drone-route-weather-refresh'),
                tooltip: context.l10n.dtWxReload,
                visualDensity: VisualDensity.compact,
                onPressed: _loading ? null : _fetch,
                icon: const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
          if (from != null || to != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${from ?? context.l10n.dtWxFromLocker} → ${to ?? context.l10n.dtWxToLocker}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          if (_loading && weather == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(minHeight: 3),
            )
          else if (_error != null && weather == null)
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12.5),
            )
          else if (weather != null)
            DroneWeatherSummary(weather: weather),
        ],
      ),
    );
  }
}

/// Thời tiết tại các tủ có bãi đáp drone — KTV xem trước khi nhận / phóng đơn.
class DroneLockerWeatherList extends StatefulWidget {
  const DroneLockerWeatherList({
    super.key,
    this.load,
    this.onLoaded,
    this.refreshKey,
    this.loadMyStations,
    this.onPauseStation,
  });

  final DroneLockerWeatherLoader? load;

  /// Báo danh sách vừa tải cho màn cha (khoá trước nút Tiếp nhận / Phóng).
  final ValueChanged<List<Map<String, dynamic>>>? onLoaded;

  /// Đổi giá trị ⇒ tải lại lặng lẽ (vd. mỗi lần màn điều phối làm mới).
  final Object? refreshKey;

  /// KTV drone (F3-G19): `{onDuty, lockerIds}` — trạm KTV được tạm dừng bay.
  final Future<Map<String, dynamic>> Function()? loadMyStations;

  /// KTV bấm "Tạm dừng bay ở trạm này"; trả `true` khi đã dừng được ⇒ tải lại danh sách.
  final Future<bool> Function(Map<String, dynamic> locker)? onPauseStation;

  @override
  State<DroneLockerWeatherList> createState() => _DroneLockerWeatherListState();
}

class _DroneLockerWeatherListState extends State<DroneLockerWeatherList> {
  List<Map<String, dynamic>> _lockers = const [];
  String? _error;
  bool _loading = true;
  bool _expanded = false;
  Set<String> _myStations = const {};
  bool _onDuty = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant DroneLockerWeatherList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) _fetch(silent: true);
  }

  Future<void> _fetch({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final lockers =
          await (widget.load ?? LockerOpsService().droneLockerWeather)();
      await _fetchMyStations();
      if (!mounted) return;
      setState(() {
        _lockers = lockers;
        _error = null;
        _loading = false;
      });
      widget.onLoaded?.call(lockers);
    } catch (error) {
      if (!mounted) return;
      // Làm mới ngầm mà lỗi: giữ dữ liệu cũ, không đè bằng thông báo lỗi.
      if (silent && _lockers.isNotEmpty) return;
      setState(() {
        _error = LockerOpsService.errorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _fetchMyStations() async {
    final load = widget.loadMyStations;
    if (load == null) return;
    try {
      final mine = await load();
      _onDuty = mine['onDuty'] == true;
      _myStations = {
        for (final id in (mine['lockerIds'] as List? ?? const [])) '$id',
      };
    } catch (_) {
      // Không tải được thì ẩn nút dừng; danh sách thời tiết vẫn hiện.
      _myStations = const {};
    }
  }

  Future<void> _pause(Map<String, dynamic> locker) async {
    final ok = await widget.onPauseStation!(locker);
    if (ok && mounted) await _fetch(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    // Chưa có tủ nào có bãi đáp: không chiếm chỗ trên màn điều phối.
    if (!_loading && _error == null && _lockers.isEmpty) {
      return const SizedBox.shrink();
    }
    // Trạm admin đang tạm dừng bay cũng không bay được, dù trời tốt.
    bool grounded((Map<String, dynamic>, DroneWeather?) e) =>
        (e.$2 != null && !e.$2!.canFly) || e.$1['suspension'] is Map;
    // Trạm không bay được lên đầu để KTV thấy ngay khi mở danh sách.
    final all = [
      for (final locker in _lockers)
        (locker, DroneWeather.fromJson(locker['weather'])),
    ];
    final weathers = [...all.where(grounded), ...all.where((e) => !grounded(e))];
    final unsafe = weathers.where(grounded).length;
    // Trạm KTV được tạm dừng (F3-G19); nút đầu tiên mang neo hướng dẫn.
    bool pausable(Map<String, dynamic> locker) =>
        widget.onPauseStation != null &&
        locker['suspension'] is! Map &&
        _myStations.contains('${locker['lockerId']}');
    final firstPausable = weathers.map((e) => e.$1).where(pausable).firstOrNull;
    final windowMinutes = weathers
            .map((e) => e.$2?.windowMinutes)
            .whereType<int>()
            .firstOrNull ??
        30;
    final headline = _loading
        ? context.l10n.dtWxLoadingLockers
        : _error != null
        ? _error!
        : unsafe == 0
        ? context.l10n.dtWxAllFlyable(weathers.length, windowMinutes)
        : context.l10n.dtWxSomeGrounded(unsafe, weathers.length);
    // Material (không phải Container có màu) để ListTile vẽ được nền và hiệu ứng chạm.
    return Padding(
      key: const ValueKey('drone-locker-weather'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            ListTile(
              leading: Icon(
                unsafe == 0
                    ? Icons.wb_sunny_outlined
                    : Icons.thunderstorm_outlined,
                color: unsafe == 0
                    ? const Color(0xFF15803D)
                    : const Color(0xFFB91C1C),
              ),
              title: Text(
                context.l10n.dtWxLockersTitle,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(headline, style: const TextStyle(fontSize: 12.5)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.l10n.dtWxReload,
                    onPressed: _loading ? null : _fetch,
                    icon: const Icon(Icons.refresh),
                  ),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
              onTap: () => setState(() => _expanded = !_expanded),
            ),
            if (_expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  children: [
                    for (final (locker, weather) in weathers)
                      if (weather != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          // Trạm đang dừng / nút tạm dừng nằm trong khung của chính trạm đó (F3-G19).
                          child: DroneWeatherSummary(
                            key: ValueKey('drone-station-card-${locker['lockerId']}'),
                            weather: weather,
                            title:
                                '${locker['name'] ?? locker['code'] ?? context.l10n.dtWxLockerNumber('${locker['lockerId']}')}',
                            footer: [
                              if (locker['suspension'] case final Map stop)
                                Text(
                                  context.l10n.dtWxStationSuspended(
                                    '${stop['reasonLabel'] ?? stop['reason'] ?? ''}'
                                    '${stop['note'] == null ? '' : ' — ${stop['note']}'}',
                                  ),
                                  key: ValueKey('drone-station-suspended-${locker['lockerId']}'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              if (pausable(locker))
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: _pauseButton(locker, tour: identical(locker, firstPausable)),
                                ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _pauseButton(Map<String, dynamic> locker, {required bool tour}) {
    final l10n = context.l10n;
    final button = TextButton.icon(
      key: ValueKey('drone-station-pause-${locker['lockerId']}'),
      onPressed: _onDuty ? () => _pause(locker) : null,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFB91C1C),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.pause_circle_outline, size: 18),
      label: Text(
        _onDuty ? l10n.dtStationPause : l10n.dtStationPauseOffDuty,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
    return tour ? TourAnchor('drone-dispatch-station-pause', child: button) : button;
  }
}
