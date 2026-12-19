import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/storage_retrieval_sheet.dart';
import 'package:smart_laundry_locker/core/utils/server_note_keys.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_laundry_locker/core/config/business_config_service.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/media/media.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/assistant/presentation/widgets/assistant_entry.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/locker_maps.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/technician_rules.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/technician_session.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/complete_inspection_sheet.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/schedule_deleted_notice.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_picker.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_cabinet_tools_sheet.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/schedule_detail_modal_sheet.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/schedule_substitution.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/features/profile/presentation/providers/profile_provider.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/technician_profile_page.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/network/api_client.dart';
import 'package:smart_laundry_locker/core/services/firebase_messaging_service.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/services/realtime_notification_service.dart';
import 'package:smart_laundry_locker/features/locker/domain/utils/locker_layout_helper.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_recovery_queue.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/drone_return_confirm_dialog.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/station_drone_returns.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/technician_shift_card.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/installation_api.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/installation_detail_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/installation_jobs_banner.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/installation_list_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/technician_location_permission_sheet.dart';
import 'package:smart_laundry_locker/core/services/platform_info.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/onboarding_controller.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/guide_button.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/process_link_button.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/features/profile/domain/utils/person_name.dart';

/// Home for the LOCKER_TECHNICIAN role (kỹ thuật viên tủ): physical locker
/// maintenance (fault cells, work queue, preventive schedules, landing pad)
/// + IoT device management. Drone fleet operations live with the
/// DRONE_TECHNICIAN role.
class TechnicianHomePage extends StatefulWidget {
  const TechnicianHomePage({
    this.initialTab = 0,
    this.reportId,
    this.scheduleId,
    super.key,
  });

  /// Tab mở sẵn (xem `technicianTabs` trong role_routes) — noti KTV tủ trỏ tới.
  final int initialTab;

  /// Deep link `?reportId=` ⇒ mở chi tiết phiếu sau khi tải xong.
  final int? reportId;

  /// Deep link `?scheduleId=` ⇒ mở chi tiết lịch kiểm tra định kỳ.
  final int? scheduleId;

  @override
  State<TechnicianHomePage> createState() => _TechnicianHomePageState();
}

/// Các phần dữ liệu tải độc lập trên trang KTV tủ — lỗi phần nào báo phần đó.
enum _Section {
  faults,
  reports,
  mine,
  routed,
  recoveries,
  lockers,
  myLockers,
  schedules,
  rating,
  performance,
  anomalies,
  devices,
  droneReturns,
}

class _TechnicianHomePageState extends State<TechnicianHomePage>
    with SingleTickerProviderStateMixin {
  final _service = LockerOpsService();
  late final _installationApi = InstallationApi();
  late final TabController _tabs = TabController(
    length: 6,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 5),
  );

  List<Map<String, dynamic>> _faults = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _myReports = [];
  // Phiếu OPEN của các tủ mình phụ trách, chờ mình nhận (`reports?routed=true`).
  List<Map<String, dynamic>> _routedReports = [];
  List<Map<String, dynamic>> _droneRecoveries = [];
  // F1-G23 — drone đang bay về các trạm (tủ) mình phụ trách, chờ "Drone đã về trạm".
  List<Map<String, dynamic>> _droneReturns = [];
  final Set<int> _droneReturnBusy = {};
  // Tủ mình phụ trách (`lockers?mine=true`).
  List<Map<String, dynamic>> _myLockers = [];
  String _queueView = 'ALL';

  /// Lọc tab Sự cố theo trạng thái phiếu: ALL / OPEN / IN_PROGRESS / RESOLVED.
  String _reportStatusFilter = 'ALL';
  List<Map<String, dynamic>> _schedules = [];
  String _scheduleFilter = 'ALL';
  String _scheduleLockerFilter = 'ALL';
  // Cảnh báo phần cứng toàn cục (GAP 2): ô cửa-mở-bất-thường trên mọi tủ.
  List<Map<String, dynamic>> _anomalies = [];
  bool _loading = true;
  // Đã tải xong ít nhất một lần — tải lại sau đó không che cả 6 tab bằng spinner.
  bool _loadedOnce = false;
  // Lỗi tải theo từng phần (câu tiếng Việt), hiện banner + "Thử lại" tại tab tương ứng.
  final Map<_Section, String> _errors = {};
  String? _myUserId;
  String? _jwtUserName;
  String? _jwtUserEmail;
  Map<String, dynamic>? _ratingAverage;
  Map<String, dynamic>? _myPerformance;
  bool? _onDuty;

  // Inspection tab state
  List<Map<String, dynamic>> _lockers = [];
  int? _selectedLockerId;
  Map<String, dynamic>? _layout;
  bool _layoutLoading = false;
  String? _layoutError;
  // Box-health (GAP 2): trạng thái phần cứng cửa từ iot-service cho tủ đang chọn.
  List<Map<String, dynamic>> _boxHealth = [];
  Installation? _selectedLockerInstallation;

  // IoT devices tab state
  List<Map<String, dynamic>> _devices = [];

  StreamSubscription<AppEvent>? _busSub;
  Timer? _busDebounceTimer;
  StreamSubscription<int>? _availabilitySub;
  Timer? _boxDebounceTimer;
  final Set<int> _changedLockerIds = {};
  Timer? _deviceDebounceTimer;
  Timer? _droneReturnsDebounceTimer;
  // Bộ điều khiển rớt mạng thì máy chủ không có tin nào để đẩy (online tính
  // theo nhịp tim) ⇒ tab Kiểm tra tủ hỏi lại định kỳ khi đang mở.
  Timer? _inspectPollTimer;
  Duration? _activeInspectPollInterval;
  static const _inspectPollInterval = Duration(seconds: 30);
  static const _inspectDisconnectedPollInterval = Duration(seconds: 10);

  List<Map<String, dynamic>> get _lockerOptions => _lockers
      .where((locker) => _asInt(locker['id']) != null)
      .toList(growable: false);

  Map<String, dynamic>? get _selectedLocker {
    final selectedId = _selectedLockerId;
    if (selectedId == null) return null;
    for (final locker in _lockerOptions) {
      if (_asInt(locker['id']) == selectedId) return locker;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Kiểm tra và hỏi quyền vị trí lần đầu cho KTV; xong mới tự mở hướng dẫn lần đầu (F3-G13)
        TechnicianLocationPermissionSheet.checkAndPrompt(context)
            .whenComplete(OnboardingController.instance.maybeAutoOpen);
        try {
          final profileProvider = context.read<ProfileProvider>();
          if (profileProvider.profile == null) {
            profileProvider.loadProfile();
          }
        } catch (_) {}
        try {
          context.read<NotificationProvider>().setActiveRole(AppRole.lockerTechnician);
        } catch (_) {}
        try {
          FirebaseMessagingService.instance.updateBackendDeviceToken(ApiClient());
        } catch (_) {}
      }
    });
    // Debounce sự kiện bus và cập nhật ngầm không giật màn hình
    _busSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      if (event is RealtimeResyncEvent) {
        // Socket nối lại / app mở lại từ nền ⇒ tin lúc đó đã mất: tải ngầm mọi
        // tab (Sự cố, Của tôi, Lịch, Thiết bị, Thu hồi), sơ đồ tủ đang xem và
        // phiếu đang mở.
        _syncInspectPolling();
        _scheduleSilentLoad();
        final selected = _selectedLockerId;
        if (selected != null) _scheduleBoxRefresh(selected);
        if (_openReportSheetId != null) _scheduleOpenReportRefresh();
        return;
      }
      if (event is MaintenanceChangedEvent) {
        // Việc của đội tủ do KTV khác/admin/khách đổi (phiếu, lịch, tủ, thu
        // hồi kiện drone). Đơn drone/drone thuộc KTV drone; thiết bị chỉ tải
        // lại mục Thiết bị (tin trạng thái đến theo nhịp heartbeat).
        if (event.isReport && event.id == '${_openReportSheetId ?? ''}') {
          _scheduleOpenReportRefresh();
        }
        if (event.isDevice) {
          _scheduleDeviceRefresh();
          // Tin thiết bị gồm cả cửa ô mở / đóng (`box-<id>`) và bộ điều khiển
          // của tủ ⇒ cập nhật sơ đồ + cảm biến cửa của tủ đó, như khi ô đổi trạng thái.
          final lockerId = int.tryParse(event.lockerId ?? '');
          _scheduleBoxRefresh(lockerId ?? _selectedLockerId);
        } else if (event.isDroneOrder) {
          // Drone bay về trạm mình phụ trách (F1-G23) — chỉ tải lại mục đó.
          _scheduleDroneReturnsRefresh();
        } else if (event.isReport ||
            event.isSchedule ||
            event.isLocker ||
            event.isDroneIncident) {
          _scheduleSilentLoad();
        }
        return;
      }
      if (event is LockerLayoutUpdatedEvent ||
          event is ReportUpdatedEvent ||
          (event is CatalogChangedEvent && event.isLocker)) {
        _scheduleSilentLoad();
      }
    });
    // Ô đổi trạng thái (khách đặt/trả ô, báo hỏng, kiosk…) ⇒ cập nhật sơ đồ tủ
    // đang xem và danh sách ô lỗi/bất thường, không tải lại cả trang.
    _availabilitySub = RealtimeNotificationService.instance.lockerAvailability
        .listen((lockerId) {
      if (!mounted) return;
      _scheduleBoxRefresh(lockerId);
    });
    _tabs.addListener(_syncInspectPolling);
    _syncInspectPolling();
    _load().then((_) => _openDeepLinkTarget(
          reportId: widget.reportId,
          scheduleId: widget.scheduleId,
        ));
  }

  @override
  void didUpdateWidget(covariant TechnicianHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Bấm noti khi đang ở sẵn trang này ⇒ đổi tab và mở đúng chi tiết.
    if (widget.initialTab != oldWidget.initialTab) {
      _tabs.animateTo(widget.initialTab.clamp(0, 5));
    }
    final reportChanged =
        widget.reportId != null && widget.reportId != oldWidget.reportId;
    final scheduleChanged =
        widget.scheduleId != null && widget.scheduleId != oldWidget.scheduleId;
    if (reportChanged || scheduleChanged) {
      final reportId = reportChanged ? widget.reportId : null;
      final scheduleId = scheduleChanged ? widget.scheduleId : null;
      // Chờ khung hình hiện tại dựng xong rồi mới tải lại (không setState giữa build).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _load().then(
          (_) => _openDeepLinkTarget(reportId: reportId, scheduleId: scheduleId),
        );
      });
    }
  }

  /// Deep link từ thông báo: mở chi tiết phiếu / lịch. Không có trong danh sách
  /// đã tải ⇒ tải riêng phiếu đó; không tải được ⇒ báo rõ.
  Future<void> _openDeepLinkTarget({int? reportId, int? scheduleId}) async {
    if (!mounted) return;
    if (reportId != null) {
      await _openReportById(reportId);
      return;
    }
    if (scheduleId != null) {
      _openScheduleById(scheduleId);
    }
  }

  void _openScheduleById(int scheduleId) {
    for (final s in _schedules) {
      if (_asInt(s['id']) == scheduleId) {
        _showScheduleDetailModal(s);
        return;
      }
    }
    _showErrorText(
      _errors[_Section.schedules] ??
          L10n.current.techHomeScheduleNotFound(scheduleId),
    );
  }

  /// Chạy một lần tải; lỗi ghi vào [errors] theo [section] và trả `null`.
  static Future<T?> _attempt<T>(
    Map<_Section, String> errors,
    _Section section,
    Future<T> Function() call,
  ) async {
    try {
      return await call();
    } catch (e) {
      errors[section] = LockerOpsService.errorMessage(e);
      return null;
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() => _loading = true);
    }
    try {
      _myUserId = await TokenService.getUserId();
      _jwtUserName = await TokenService.getUserName();
      _jwtUserEmail = await TokenService.getUserEmail();
      final errors = <_Section, String>{};
      // Các phần độc lập tải song song; phần lỗi giữ dữ liệu cũ và báo lỗi riêng.
      final faultsF = _attempt(errors, _Section.faults, _service.faults);
      final reportsF =
          _attempt(errors, _Section.reports, _service.allKioskReports);
      final mineF =
          _attempt(errors, _Section.mine, () => _service.reports(mine: true));
      final routedF = _attempt(errors, _Section.routed, _service.routedReports);
      final recoveriesF =
          _attempt(errors, _Section.recoveries, _service.droneRecoveries);
      final lockersF = _attempt(errors, _Section.lockers, _service.lockers);
      final myLockersF =
          _attempt(errors, _Section.myLockers, _service.myLockers);
      // Lịch bảo trì định kỳ — chỉ lịch Kiosk được phân công cho chính KTV đang đăng nhập.
      final schedulesF = _attempt(
        errors,
        _Section.schedules,
        () => _service.maintenanceSchedules(mine: true, target: 'LOCKER'),
      );
      final ratingF =
          _attempt(errors, _Section.rating, () => _service.myRatingAverage());
      final perfF = _attempt(
        errors,
        _Section.performance,
        () => _service.myPerformance(),
      );
      final anomaliesF =
          _attempt(errors, _Section.anomalies, _service.boxAnomalies);
      final devicesF = _attempt(errors, _Section.devices, _service.techDevices);
      final droneReturnsF = _attempt(
        errors,
        _Section.droneReturns,
        _service.stationDroneReturns,
      );

      final rawFaults = await faultsF;
      final rawReports = await reportsF;
      final rawMine = await mineF;
      final rawRouted = await routedF;
      final droneRecoveries = await recoveriesF;
      final fetchedLockers = await lockersF;
      final fetchedMyLockers = await myLockersF;
      final schedules = await schedulesF;
      final rating = await ratingF;
      final perf = await perfF;
      final anomalies = await anomaliesF;
      final devices = await devicesF;
      final droneReturns = await droneReturnsF;
      if (!mounted) return;

      final kioskAllReports = (rawReports ?? _reports)
          .where((r) => !_isDroneReport(r))
          .toList();
      kioskAllReports.sort(_compareReportsNewestFirst);
      // `assignedToUserId` là nguồn sự thật: phiếu KTV tủ tự báo đã được server
      // tự giao (IN_PROGRESS) — không đoán "của tôi" theo người báo nữa.
      final List<Map<String, dynamic>> myReportsList;
      if (rawMine == null && rawReports == null) {
        myReportsList = _myReports;
      } else {
        final Map<dynamic, Map<String, dynamic>> myReportsMap = {};
        for (final r in [...?rawMine, ...kioskAllReports]) {
          final id = r['id'];
          if (id != null && !_isDroneReport(r) && _isAssignedToMe(r)) {
            myReportsMap.putIfAbsent(id, () => r);
          }
        }
        myReportsList = myReportsMap.values.toList();
        myReportsList.sort(_compareReportsAssignedOrClaimedFirst);
      }
      final sortedRouted = (rawRouted ?? _routedReports)
          .where((r) => !_isDroneReport(r))
          .toList();
      sortedRouted.sort(_compareReportsNewestFirst);
      // Giữ nguyên danh sách server trả về (mine=true) như bên KTV Drone: gồm lịch đang phụ trách,
      // kỳ được giao kiểm tra thay (cả khi đã nộp biên bản) và lịch đã chuyển KTV khác.
      // Các chỗ chỉ cần lịch của mình (Việc của tôi, đếm đến hạn) tự lọc `_isScheduleMine`.
      final sortedSchedules = (schedules ?? _schedules)
          .where((s) => !_isDroneSchedule(s))
          .toList();
      sortedSchedules.sort(_compareSchedulesNearestFirst);
      final lockers = fetchedLockers ?? _lockers;
      final myLockers = fetchedMyLockers ?? _myLockers;
      setState(() {
        _errors
          ..clear()
          ..addAll(errors);
        if (rawFaults != null) {
          _faults = rawFaults.where((f) => !_isDroneFault(f)).toList();
        }
        _reports = kioskAllReports;
        _myReports = myReportsList;
        _routedReports = sortedRouted;
        if (droneRecoveries != null) _droneRecoveries = droneRecoveries;
        _lockers = lockers;
        _myLockers = myLockers;
        _schedules = sortedSchedules;
        if (rating != null) _ratingAverage = rating;
        if (perf != null) _myPerformance = perf;
        if (anomalies != null) {
          _anomalies = anomalies.where((a) => !_isDroneAnomaly(a)).toList();
        }
        if (devices != null) _devices = devices;
        if (droneReturns != null) _droneReturns = droneReturns;
      });
      final validSelected = lockers.any(
        (locker) => _asInt(locker['id']) == _selectedLockerId,
      );
      // Mặc định mở tủ đầu tiên mình phụ trách (nếu có).
      final myFirstId = myLockers
          .map((l) => _asInt(l['id']))
          .firstWhere(
            (id) => id != null && lockers.any((l) => _asInt(l['id']) == id),
            orElse: () => null,
          );
      final firstId = myFirstId ??
          (lockers.isNotEmpty ? _asInt(lockers.first['id']) : null);
      final nextSelectedId = validSelected ? _selectedLockerId : firstId;
      if (nextSelectedId == null) {
        setState(() {
          _selectedLockerId = null;
          _layout = null;
        });
      } else if (!silent || _selectedLockerId != nextSelectedId) {
        await _selectLocker(nextSelectedId);
      } else {
        // Tải ngầm (tin phiếu / tủ): sơ đồ + cảm biến cửa của tủ đang xem cũng
        // phải mới, nhưng không xoá lưới hay hiện vòng quay.
        await _refreshBoxes({nextSelectedId});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(LockerOpsService.errorMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadedOnce = true;
        });
      }
    }
  }

  void _scheduleSilentLoad() {
    _busDebounceTimer?.cancel();
    _busDebounceTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _load(silent: true);
    });
  }

  void _scheduleDeviceRefresh() {
    _deviceDebounceTimer?.cancel();
    _deviceDebounceTimer = Timer(const Duration(seconds: 2), () async {
      try {
        final devices = await _service.techDevices();
        if (mounted) setState(() => _devices = devices);
      } catch (_) {
        // Giữ danh sách đang hiện; lần tải lại sau sẽ báo lỗi nếu còn.
      }
    });
  }

  /// Gom các tủ vừa đổi (ô đổi trạng thái, cửa mở / đóng, bộ điều khiển) rồi
  /// tải ngầm một lần. [lockerId] null ⇒ chỉ tải lại danh sách ô lỗi / bất thường.
  void _scheduleBoxRefresh(int? lockerId) {
    if (lockerId != null) _changedLockerIds.add(lockerId);
    _boxDebounceTimer?.cancel();
    _boxDebounceTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final changed = Set<int>.of(_changedLockerIds);
      _changedLockerIds.clear();
      _refreshBoxes(changed);
    });
  }

  void _scheduleDroneReturnsRefresh() {
    _droneReturnsDebounceTimer?.cancel();
    _droneReturnsDebounceTimer = Timer(const Duration(seconds: 1), () async {
      try {
        final items = await _service.stationDroneReturns();
        if (mounted) {
          setState(() {
            _droneReturns = items;
            _errors.remove(_Section.droneReturns);
          });
        }
      } catch (_) {
        // Giữ danh sách đang hiện; lần tải lại sau sẽ báo lỗi nếu còn.
      }
    });
  }

  /// Chỉ hỏi lại định kỳ khi tab Kiểm tra tủ hoặc Thiết bị IoT đang mở: trạng
  /// thái trực tuyến (OFFLINE) server tính lúc đọc, không có tin đẩy khi tủ rớt mạng.
  /// Khi socket đang mất kết nối thì rút ngắn nhịp xuống 10s để đồng bộ nhanh.
  void _syncInspectPolling() {
    final onInspect = _tabs.index == 0 || _tabs.index == _devicesTabIndex;
    if (!onInspect) {
      _inspectPollTimer?.cancel();
      _inspectPollTimer = null;
      _activeInspectPollInterval = null;
      return;
    }
    final desired = RealtimeNotificationService.instance.connected
        ? _inspectPollInterval
        : _inspectDisconnectedPollInterval;
    if (_inspectPollTimer != null && _activeInspectPollInterval == desired) {
      return;
    }
    _inspectPollTimer?.cancel();
    _activeInspectPollInterval = desired;
    _inspectPollTimer = Timer.periodic(desired, (_) {
      _syncInspectPolling();
      _pollInspect();
    });
  }

  /// Tab Thiết bị IoT (chỉ số trong [_tabs]).
  static const _devicesTabIndex = 4;

  /// Danh sách tủ (cờ trực tuyến) + sơ đồ / cảm biến cửa của tủ đang xem; ở tab
  /// Thiết bị thì chỉ tải lại danh sách thiết bị.
  Future<void> _pollInspect() async {
    if (!mounted || _loading || _layoutLoading) return;
    final appState = WidgetsBinding.instance.lifecycleState;
    if (appState != null && appState != AppLifecycleState.resumed) return;
    if (_tabs.index == _devicesTabIndex) {
      try {
        final devices = await _service.techDevices();
        if (!mounted) return;
        setState(() {
          _devices = devices;
          _errors.remove(_Section.devices);
        });
      } catch (_) {
        // Giữ danh sách đang hiện; kéo làm mới vẫn báo lỗi như thường.
      }
      return;
    }
    try {
      final results = await Future.wait([_service.lockers(), _service.myLockers()]);
      if (!mounted) return;
      setState(() {
        _lockers = results[0];
        _myLockers = results[1];
      });
    } catch (_) {
      // Giữ dữ liệu cũ; kéo làm mới vẫn báo lỗi như thường.
    }
    final selected = _selectedLockerId;
    if (selected != null) await _refreshBoxes({selected});
  }

  /// Ô của các tủ [lockerIds] vừa đổi: tải ngầm sơ đồ, tóm tắt tủ và cảm biến
  /// cửa của tủ đang xem (không xoá lưới trong lúc tải) cùng danh sách ô lỗi và ô bất thường.
  Future<void> _refreshBoxes(Set<int> lockerIds) async {
    final selected = _selectedLockerId;
    final refreshSelected = selected != null && lockerIds.contains(selected);
    final refreshLockers = lockerIds.isNotEmpty;
    try {
      final results = await Future.wait<dynamic>([
        _service.faults(),
        _service.boxAnomalies(),
        if (refreshLockers) _service.lockers(),
        if (refreshLockers) _service.myLockers(),
        if (refreshSelected) _service.layout(selected),
      ]);
      if (!mounted) return;
      var idx = 0;
      final faults = results[idx++] as List<Map<String, dynamic>>;
      final anomalies = results[idx++] as List<Map<String, dynamic>>;
      final lockers = refreshLockers
          ? results[idx++] as List<Map<String, dynamic>>
          : null;
      final myLockers = refreshLockers
          ? results[idx++] as List<Map<String, dynamic>>
          : null;
      final layoutResult = refreshSelected
          ? results[idx++] as Map<String, dynamic>
          : null;
      setState(() {
        _faults = faults.where((f) => !_isDroneFault(f)).toList();
        _anomalies = anomalies.where((a) => !_isDroneAnomaly(a)).toList();
        if (lockers != null) _lockers = lockers;
        if (myLockers != null) _myLockers = myLockers;
        if (layoutResult != null && _selectedLockerId == selected) {
          _layout = LockerLayoutHelper.enrichLayout(layoutResult);
        }
      });
    } catch (_) {
      // Tải ngầm lỗi ⇒ giữ dữ liệu cũ; kéo làm mới vẫn báo lỗi như thường.
    }
    if (!refreshSelected) return;
    try {
      final health = await _service.boxHealth(selected);
      if (mounted && _selectedLockerId == selected) {
        setState(() => _boxHealth = health);
      }
    } catch (_) {}
  }

  Future<void> _selectLocker(int lockerId) async {
    setState(() {
      if (_selectedLockerId != lockerId) _layout = null;
      _selectedLockerId = lockerId;
      _layoutLoading = true;
      _layoutError = null;
      _boxHealth = [];
      _selectedLockerInstallation = null;
    });
    try {
      final layout = await _service.layout(lockerId);
      if (!mounted || _selectedLockerId != lockerId) return;
      setState(() => _layout = LockerLayoutHelper.enrichLayout(layout));
      // Box-health phần cứng (GAP 2) — không có dữ liệu cảm biến thì card tự báo.
      try {
        final health = await _service.boxHealth(lockerId);
        if (mounted && _selectedLockerId == lockerId) {
          setState(() => _boxHealth = health);
        }
      } catch (_) {}
      try {
        final inst = await _installationApi.latestForLocker(lockerId);
        if (mounted && _selectedLockerId == lockerId) {
          setState(() => _selectedLockerInstallation = inst);
        }
      } catch (_) {}
    } catch (e) {
      if (mounted && _selectedLockerId == lockerId) {
        setState(() {
          _layout = null;
          _layoutError = LockerOpsService.errorMessage(e);
        });
      }
    } finally {
      if (mounted) setState(() => _layoutLoading = false);
    }
  }

  /// Banner lỗi của các phần [sections] (gộp câu trùng) kèm nút "Thử lại".
  /// Không có lỗi ⇒ không chiếm chỗ.
  /// Bọc neo hướng dẫn (F3-G13) khi [on] — dùng cho mục đầu danh sách.
  static Widget _tourIf(bool on, Widget Function(Widget) wrap, Widget child) =>
      on ? wrap(child) : child;

  Widget _sectionErrorBanner(List<_Section> sections) {
    final messages = <String>{
      for (final s in sections)
        if (_errors[s] != null) _errors[s]!,
    };
    if (messages.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _RetryBanner(
        message: context.l10n.techHomeLoadPartialFailed(messages.join(' · ')),
        onRetry: _loading ? null : _load,
      ),
    );
  }

  bool _hasError(List<_Section> sections) =>
      sections.any((s) => _errors[s] != null);

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
            const SizedBox(width: 10),
            Text(context.l10n.techHomeLogoutShiftTitle),
          ],
        ),
        content: Text(
          context.l10n.techHomeLogoutShiftConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.commonCancel, style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.commonLogout),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await logoutTechnician(context);
    }
  }

  TechnicianSlaStatus get _slaStatus =>
      TechnicianSlaStatus.fromPerformance(_myPerformance);

  void _showKtvProfileSheet([String? resolvedName]) {
    final myOverdue = _myReports
        .where((r) => r['status'] == 'IN_PROGRESS' && _isReportOverdue(r))
        .length;
    final myResolved = _myReports.where((r) => isReportClosed(r['status'])).length;
    final myInProgress = _myReports.where((r) => r['status'] == 'IN_PROGRESS').length;
    final myTotal = _myReports.length;
    final rating = ratingSummary(_ratingAverage);
    final sla = _slaStatus;

    String? profileName;
    String? profileEmail;
    String? profilePhone;
    String? profileAvatar;

    try {
      final profile = context.read<ProfileProvider>().profile;
      if (profile != null) {
        if (!isPlaceholderName(profile.fullName)) {
          profileName = profile.fullName.trim();
        }
        if (profile.email.trim().isNotEmpty) {
          profileEmail = profile.email.trim();
        }
        if (profile.phoneNumber.trim().isNotEmpty) {
          profilePhone = profile.phoneNumber.trim();
        }
        profileAvatar = profile.avatarUrl;
      }
    } catch (_) {}

    final techName = resolvedName ?? profileName ?? _jwtUserName ?? context.l10n.techHomeLockerTechnician;
    final techEmail = profileEmail ?? _jwtUserEmail;
    final techPhone = profilePhone ?? context.l10n.techHomePhoneNotSet;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TourAnchor('tech-profile-sheet-identity', child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF0077B6), width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: (profileAvatar != null && profileAvatar.isNotEmpty)
                              ? Image.network(
                                  profileAvatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Text(
                                      AislBrand.initials(techName),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    AislBrand.initials(techName),
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            techName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: opsDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.l10n.techHomeLockerTechnicianRole,
                            style: const TextStyle(fontSize: 12.5, color: opsMutedText, fontWeight: FontWeight.w600),
                          ),
                          if (techEmail != null && techEmail.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              techEmail,
                              style: const TextStyle(fontSize: 12, color: opsMutedText),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 14),
                // Work statistics grid
                TourAnchor('tech-profile-sheet-stats', child: Row(
                  children: [
                    Expanded(
                      child: _buildProfileStatTile(context.l10n.techHomeStatReceived, '$myTotal', const Color(0xFF4F46E5)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildProfileStatTile(context.l10n.techHomeStatInProgress, '$myInProgress', const Color(0xFF2563EB)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildProfileStatTile(context.l10n.stDone, '$myResolved', const Color(0xFF16A34A)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildProfileStatTile(
                        context.l10n.enumOverdue,
                        '$myOverdue',
                        myOverdue > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 14),
                // SLA & Rating card
                TourAnchor('tech-profile-sheet-quality', child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(width: 8),
                          Text(context.l10n.techHomeQualityRatingLabel, style: const TextStyle(fontSize: 13, color: opsDark)),
                          Flexible(
                            child: Text(
                              rating ?? context.l10n.techHomeNoRatingYet,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: rating == null ? FontWeight.w500 : FontWeight.bold,
                                color: rating == null ? opsMutedText : opsDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            !sla.known
                                ? Icons.help_outline
                                : sla.level == 'NORMAL'
                                    ? Icons.verified_user_outlined
                                    : Icons.warning_amber_rounded,
                            color: _slaLevelColor(sla.level),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(context.l10n.techHomeSlaPolicyLabel, style: const TextStyle(fontSize: 13, color: opsDark)),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _slaLevelColor(sla.level).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: _slaLevelColor(sla.level).withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                sla.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _slaLevelColor(sla.level),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (sla.reason != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          sla.reason!,
                          style: const TextStyle(fontSize: 12, color: opsMutedText),
                        ),
                      ],
                      if (techPhone.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined, color: opsMutedText, size: 18),
                            const SizedBox(width: 8),
                            Text(context.l10n.techHomeTechPhoneLabel, style: const TextStyle(fontSize: 13, color: opsDark)),
                            Expanded(
                              child: Text(techPhone, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: opsDark)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                )),
                const SizedBox(height: 18),
                TourAnchor('tech-profile-sheet-actions', child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TechnicianProfilePage(droneTechnician: false),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: opsPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 20),
                        label: Text(context.l10n.techHomeViewEditProfile, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _logout();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.logout, size: 18),
                      label: Text(context.l10n.commonLogout, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    ),
                  ],
                )),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileStatTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }

  void _showSlaRestrictedDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.techHomeSlaRestrictedTitle,
                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF991B1B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.techHomeSlaRestrictedBody,
              style: const TextStyle(fontSize: 12.5, color: opsMutedText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.commonGotIt),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              _tabs.animateTo(2); // Jump to "Việc của tôi" tab
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: opsPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: Text(context.l10n.techHomeViewMyWork),
          ),
        ],
      ),
    );
  }

  Future<bool> _run(Future<Object?> Function() fn, String ok) async {
    try {
      await fn();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok)));
      }
      await _load();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  /// Báo lỗi server (message tiếng Việt từ ApiResponse). `REPORT_OPEN` (ô/bãi
  /// đáp còn phiếu mở) kèm nút mở phiếu đó để nghiệm thu đúng quy trình.
  void _showError(Object e) {
    if (!mounted) return;
    final msg = LockerOpsService.errorMessage(e);
    if (LockerOpsService.errorCode(e) == 'TECHNICIAN_SLA_RESTRICTED') {
      _showSlaRestrictedDialog(msg);
      return;
    }
    final openReportId = LockerOpsService.errorCode(e) == 'REPORT_OPEN'
        ? int.tryParse(RegExp(r'#(\d+)').firstMatch(msg)?.group(1) ?? '')
        : null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        duration: Duration(seconds: openReportId != null ? 6 : 4),
        content: Text(msg),
        action: openReportId == null
            ? null
            : SnackBarAction(
                label: context.l10n.techHomeOpenTicket,
                textColor: Colors.white,
                onPressed: () => _resolveViaTicket(openReportId),
              ),
      ),
    );
  }

  /// Snackbar đỏ như [_showError] nhưng cho câu lỗi có sẵn (không phải exception),
  /// ví dụ lý do mở ô khẩn cấp thất bại mà backend trả kèm HTTP 200.
  void _showErrorText(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        duration: const Duration(seconds: 6),
        content: Text(msg),
      ),
    );
  }

  /// F1-G23 — KTV tủ phụ trách trạm xác nhận drone đã đáp: nhập mức pin như KTV drone, server trả danh sách còn chờ.
  /// Lỗi (vd. KTV drone vừa xác nhận trước) ⇒ báo lỗi và tải lại danh sách.
  Future<void> _confirmStationDroneReturn(Map<String, dynamic> item) async {
    final orderId = _asInt(item['orderId']);
    if (orderId == null || _droneReturnBusy.contains(orderId)) return;
    final input = await showDroneReturnConfirmDialog(
      context,
      overdue: '${item['status']}' == 'OVERDUE',
      minPreflightBatteryPercent:
          BusinessConfigService.instance.current.droneLowBatteryPercent,
      // F1-G26 — pin Pi đọc từ Pixhawk: hiện sẵn, KTV chỉ bấm xác nhận.
      liveBatteryPercent: _asInt(item['liveBatteryPercent']),
      liveBatterySource: item['liveBatterySource']?.toString(),
      liveBatteryAt: parseServerDateTime(item['liveBatteryAt']),
    );
    if (input == null || !mounted) return;
    setState(() => _droneReturnBusy.add(orderId));
    try {
      final rest = await _service.confirmStationDroneReturn(
        orderId,
        batteryPercent: input.battery,
        note: input.note,
      );
      if (!mounted) return;
      setState(() => _droneReturns = rest);
      _showInfo(L10n.current.dtReturnConfirmed);
    } catch (e) {
      _showErrorText(LockerOpsService.errorMessage(e));
      try {
        final fresh = await _service.stationDroneReturns();
        if (mounted) setState(() => _droneReturns = fresh);
      } catch (_) {
        // Giữ danh sách cũ; kéo xuống để tải lại.
      }
    } finally {
      if (mounted) setState(() => _droneReturnBusy.remove(orderId));
    }
  }

  void _showInfo(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  bool _isAssignedToMe(Map<String, dynamic> r) {
    final me = _myUserId;
    return me != null &&
        me.isNotEmpty &&
        r['assignedToUserId']?.toString() == me;
  }

  /// "KTV Nguyễn Văn A" (tên server trả) hoặc "KTV #12" khi chưa có tên.
  String _assigneeLabel(Map<String, dynamic> r) {
    final name = r['assignedToTechnicianName']?.toString().trim() ?? '';
    if (name.isNotEmpty) return context.l10n.techHomeTechName(name);
    return context.l10n.techHomeTechNumber('${r['assignedToUserId']}');
  }

  Color _slaLevelColor(String? level) => switch (level) {
    'NORMAL' => const Color(0xFF16A34A),
    'WARNING' => const Color(0xFFD97706),
    'RESTRICTED' || 'SUSPENDED' => const Color(0xFFDC2626),
    _ => opsMutedText,
  };

  Set<int> get _myLockerIds =>
      _myLockers.map((l) => _asInt(l['id'])).whereType<int>().toSet();

  Map<String, dynamic>? _findReport(int reportId) {
    for (final r in [..._myReports, ..._routedReports, ..._reports]) {
      if (_asInt(r['id']) == reportId) return r;
    }
    return null;
  }

  /// Phiếu còn mở của 1 ô: `openReportId` trong danh sách ô lỗi, hoặc phiếu
  /// chưa RESOLVED gắn ô đó.
  int? _openReportIdForBox(int boxId) {
    for (final f in _faults) {
      if (_asInt(f['boxId']) == boxId && _asInt(f['openReportId']) != null) {
        return _asInt(f['openReportId']);
      }
    }
    for (final r in [..._myReports, ..._reports]) {
      if (_asInt(r['boxId']) == boxId && !isReportClosed(r['status'])) {
        return _asInt(r['id']);
      }
    }
    return null;
  }

  /// "Đã sửa" cho ô FAULT. Ô còn phiếu mở ⇒ hoàn tất qua phiếu (ảnh nghiệm
  /// thu, đúng luật backend); chỉ gọi clear-fault khi ô không có phiếu nào.
  Future<void> _markFaultFixed(int boxId, {int? openReportId}) async {
    final reportId = openReportId ?? _openReportIdForBox(boxId);
    if (reportId != null) {
      await _resolveViaTicket(reportId);
      return;
    }
    try {
      await _service.clearFault(boxId);
      _showInfo(L10n.current.techHomeBoxBackOnline);
      await _load();
    } catch (e) {
      _showError(e);
      // REPORT_OPEN / BOX_NOT_FAULT: dữ liệu trên máy đã cũ ⇒ tải lại.
      final code = LockerOpsService.errorCode(e);
      if (code == 'REPORT_OPEN' || code == 'BOX_NOT_FAULT') await _load();
    }
  }

  /// Mở luồng hoàn tất (nghiệm thu + ảnh) cho phiếu [reportId]: phiếu của mình
  /// ⇒ mở sheet nghiệm thu; phiếu OPEN chưa ai nhận ⇒ nhận phiếu rồi nghiệm thu;
  /// phiếu KTV khác đang giữ ⇒ báo rõ, không gọi API.
  Future<void> _resolveViaTicket(int reportId) async {
    Map<String, dynamic>? ticket = _findReport(reportId);
    try {
      ticket = await _service.getMaintenanceReport(reportId);
    } catch (_) {}
    if (!mounted) return;
    if (ticket == null || ticket.isEmpty) {
      _showInfo(context.l10n.techHomeTicketLoadFailed(reportId));
      return;
    }
    final status = ticket['status']?.toString();
    if (isReportClosed(status)) {
      _showInfo(context.l10n.techHomeTicketAlreadyClosed(reportId));
      await _load();
      return;
    }
    if (_isAssignedToMe(ticket)) {
      await _confirmResolveReport(ticket);
      return;
    }
    if (status != 'OPEN') {
      _showInfo(
        context.l10n.techHomeTicketHandledByOther(reportId, _assigneeLabel(ticket)),
      );
      return;
    }
    final claim = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(context.l10n.techHomeTicketUnassignedTitle(reportId)),
        content: Text(
          context.l10n.techHomeTicketUnassignedBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.techHomeClaimAndAccept),
          ),
        ],
      ),
    );
    if (claim != true || !mounted) return;
    try {
      final claimed = await _service.claimReport(reportId);
      if (!mounted) return;
      await _confirmResolveReport({...ticket, ...claimed});
    } catch (e) {
      _showError(e);
    }
    await _load();
  }

  /// Mở chi tiết phiếu theo id (badge "Chờ phiếu #id" của lịch định kỳ).
  Future<void> _openReportById(int reportId) async {
    Map<String, dynamic>? ticket = _findReport(reportId);
    if (ticket == null) {
      try {
        ticket = await _service.getMaintenanceReport(reportId);
      } catch (e) {
        _showError(e);
        return;
      }
    }
    if (mounted && ticket.isNotEmpty) _showReportDetailModal(ticket);
  }

  Future<void> _openDirections(Map<String, dynamic> item) async {
    var latitude = _asDouble(item['lockerLatitude'] ?? item['latitude']);
    var longitude = _asDouble(item['lockerLongitude'] ?? item['longitude']);
    final lockerId = _asInt(item['lockerId']);
    if ((latitude == null || longitude == null) && lockerId != null) {
      // Lịch kiểm tra chỉ kèm địa chỉ: lấy toạ độ từ bản ghi tủ để ghim đúng chỗ.
      try {
        final locker = await _service.locker(lockerId);
        latitude = _asDouble(locker['latitude']);
        longitude = _asDouble(locker['longitude']);
      } catch (_) {
        // Không tải được tủ ⇒ chỉ đường theo địa chỉ.
      }
    }
    if (!mounted) return;
    final opened = openLockerDirections(
      context,
      latitude: latitude,
      longitude: longitude,
      address: (item['lockerAddress'] ?? item['address'])?.toString(),
      title: (item['lockerName'] ?? item['name'])?.toString(),
    );
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.techHomeLockerNoLocation)),
      );
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.l10n.techHomeGreetingMorning;
    if (hour < 14) return context.l10n.techHomeGreetingNoon;
    if (hour < 18) return context.l10n.techHomeGreetingAfternoon;
    return context.l10n.techHomeGreetingEvening;
  }

  String _getResolvedTechnicianName(BuildContext context) {
    try {
      final profile = context.watch<ProfileProvider>().profile;
      final pName = profile?.fullName.trim();
      if (pName != null && !isPlaceholderName(pName)) {
        return pName;
      }
    } catch (_) {}
    if (_jwtUserName != null && _jwtUserName!.trim().isNotEmpty) {
      return _jwtUserName!.trim();
    }
    if (_jwtUserEmail != null && _jwtUserEmail!.trim().isNotEmpty) {
      return _jwtUserEmail!.trim();
    }
    return context.l10n.techHomeLockerTechnician;
  }

  Widget _avatarFallback(String name) {
    return Center(
      child: Text(
        AislBrand.initials(name),
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Color(0xFFF1F5F9),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _headerActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                    ),
                  )
                : Icon(
                    icon,
                    size: 19,
                    color: Colors.white.withValues(alpha: 0.95),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHudChip({
    required IconData icon,
    required String value,
    required String label,
    required Color accentColor,
    required VoidCallback onTap,
    bool isAlert = false,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isAlert
                  ? const Color(0xFFDC2626).withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: isAlert
                    ? const Color(0xFFEF4444).withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 13, color: accentColor),
                    const SizedBox(width: 4),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isAlert ? const Color(0xFFFCA5A5) : Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTechnicianHeader({
    required String displayName,
    required List<Map<String, dynamic>> openReports,
    required int openCount,
    required int mineInProgress,
    required int mineCount,
    required List<Map<String, dynamic>> kioskSchedules,
    required bool hasScheduleAlert,
  }) {
    String? avatarUrl;
    try {
      avatarUrl = context.watch<ProfileProvider>().profile?.avatarUrl;
    } catch (_) {}

    // Số phiếu trễ: ưu tiên số server tính; mức chế tài chỉ lấy từ server
    // (ngưỡng do admin cấu hình) — không tự suy theo ngưỡng cố định.
    final sla = _slaStatus;
    final overdueCount = sla.overdue ??
        _myReports
            .where((r) => r['status'] == 'IN_PROGRESS' && _isReportOverdue(r))
            .length;
    final inProgressCount =
        _myReports.where((r) => r['status'] == 'IN_PROGRESS').length;

    final IconData slaIcon;
    final Color slaColor;
    final String slaText;
    final Color slaTextColor;

    switch (sla.level) {
      case 'SUSPENDED':
        slaIcon = Icons.cancel;
        slaColor = const Color(0xFFEF4444);
        slaText = context.l10n.techHomeSlaSuspended(overdueCount);
        slaTextColor = const Color(0xFFFCA5A5);
      case 'RESTRICTED':
        slaIcon = Icons.block;
        slaColor = const Color(0xFFF87171);
        slaText = context.l10n.techHomeSlaRestricted(overdueCount);
        slaTextColor = const Color(0xFFFCA5A5);
      case 'WARNING':
        slaIcon = Icons.warning_amber_rounded;
        slaColor = const Color(0xFFFBBF24);
        slaText = context.l10n.techHomeSlaWarning(overdueCount);
        slaTextColor = const Color(0xFFFDE68A);
      case 'NORMAL':
        slaIcon = Icons.verified_rounded;
        slaColor = const Color(0xFF34D399);
        slaTextColor = const Color(0xFFA7F3D0);
        slaText = inProgressCount > 0
            ? context.l10n.techHomeSlaNormalWithCount(inProgressCount)
            : context.l10n.techHomeSlaNormal;
      default:
        // Chưa tải được trạng thái từ server ⇒ chỉ nêu số liệu thật đang có.
        slaIcon = Icons.help_outline;
        slaColor = const Color(0xFF94A3B8);
        slaTextColor = const Color(0xFFCBD5E1);
        slaText = overdueCount > 0
            ? context.l10n.techHomeSlaUnknownWithOverdue(overdueCount)
            : context.l10n.techHomeSlaUnknown;
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF061A30), // Deep Dark Navy
            Color(0xFF0A2544), // Brand Slate Navy
            Color(0xFF103A63), // High-Tech Deep Cyan/Blue
          ],
          stops: [0.0, 0.52, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x38061A30),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          children: [
            // Decorative background glowing ambient orbs
            Positioned(
              top: -45,
              right: -30,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00B4D8).withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              left: -30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0077B6).withValues(alpha: 0.12),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Hàng 1: Nhãn vai trò + Hướng dẫn ở trái, 5 nút thao tác ở phải (không chèn ép tên/lời chào trên 360dp)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7)
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF38BDF8)
                                  .withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            context.l10n.techHomeRoleBadge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFBAE6FD),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const TourGuideMiniButton(),
                        const Spacer(),
                        // Action buttons (Installations, Assistant, Notifications, Profile & Logout)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Lắp đặt tủ (F3-G12): hồ sơ admin giao, checklist nghiệm thu.
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: TourAnchor('tech-home-installations', child: _headerActionButton(
                                icon: Icons.construction_outlined,
                                tooltip: context.l10n.instHomeButton,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => const InstallationListPage()),
                                ),
                              )),
                            ),
                            // Trợ lý hỏi đáp — chỉ hiện khi trợ lý đang bật.
                            AssistantEntryGate(
                              builder: (context) => Padding(
                                padding: const EdgeInsets.only(right: 5),
                                child: TourAnchor('tech-home-assistant', child: _headerActionButton(
                                  icon: Icons.support_agent_rounded,
                                  tooltip: context.l10n.aiTitle,
                                  onTap: () =>
                                      context.push(AppRouter.assistant),
                                )),
                              ),
                            ),
                            // Thông báo với badge số lượng chưa đọc
                            Consumer<NotificationProvider>(
                              builder: (context, notiProvider, _) {
                                final unread = notiProvider.unreadCount;
                                return TourAnchor('tech-home-notifications', child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    _headerActionButton(
                                      icon: Icons.notifications_none_rounded,
                                      tooltip: context.l10n.commonNotifications,
                                      onTap: () =>
                                          context.push(AppRouter.notifications),
                                    ),
                                    if (unread > 0)
                                      Positioned(
                                        top: -3,
                                        right: -3,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4.5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEF4444),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.5,
                                            ),
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 17,
                                            minHeight: 17,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            unread > 99 ? '99+' : '$unread',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                              height: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ));
                              },
                            ),
                            const SizedBox(width: 5),
                            TourAnchor('tech-home-profile', child: _headerActionButton(
                              icon: Icons.person_outline_rounded,
                              tooltip: context.l10n.techHomeProfileAndEdit,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const TechnicianProfilePage(droneTechnician: false),
                                  ),
                                );
                              },
                            )),
                            const SizedBox(width: 5),
                            TourAnchor('tech-home-logout', child: _headerActionButton(
                              icon: Icons.logout_rounded,
                              tooltip: context.l10n.commonLogout,
                              onTap: _logout,
                            )),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Hàng 2: Avatar + Lời chào + Tên + SLA đủ chiều rộng
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TourAnchor('tech-home-avatar', child: GestureDetector(
                          onTap: () => _showKtvProfileSheet(displayName),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF38BDF8),
                                  Color(0xFF0284C7),
                                  Color(0xFF10B981),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(2),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF0A2342),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: (avatarUrl != null && avatarUrl.isNotEmpty)
                                  ? Image.network(
                                      avatarUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _avatarFallback(displayName),
                                    )
                                  : _avatarFallback(displayName),
                            ),
                          ),
                        )),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _greeting(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 1),
                              TourAnchor('tech-home-sla', child: InkWell(
                                onTap: () => _tabs.animateTo(2),
                                borderRadius: BorderRadius.circular(6),
                                child: Row(
                                  children: [
                                    Icon(
                                      slaIcon,
                                      size: 13,
                                      color: slaColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        slaText,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: overdueCount > 0
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: slaTextColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Quick Cockpit HUD Bar
                    TourAnchor('tech-home-hud', child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildHudChip(
                            icon: Icons.report_problem_outlined,
                            value: '${openReports.length}',
                            label: context.l10n.enumPending,
                            accentColor: openReports.isNotEmpty
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF10B981),
                            isAlert: openReports.isNotEmpty,
                            onTap: () => _tabs.animateTo(1),
                          ),
                          const SizedBox(width: 4),
                          _buildHudChip(
                            icon: Icons.handyman_outlined,
                            value: '$mineInProgress',
                            label: context.l10n.techHomeStatInProgress,
                            accentColor: const Color(0xFF38BDF8),
                            onTap: () => _tabs.animateTo(2),
                          ),
                          const SizedBox(width: 4),
                          _buildHudChip(
                            icon: Icons.event_repeat_outlined,
                            value: '${kioskSchedules.length}',
                            label: context.l10n.techHomeHudRoutine,
                            accentColor: const Color(0xFFA78BFA),
                            isAlert: hasScheduleAlert,
                            onTap: () => _tabs.animateTo(3),
                          ),
                          const SizedBox(width: 4),
                          _buildHudChip(
                            icon: Icons.meeting_room_outlined,
                            value: '${_lockers.length}',
                            label: context.l10n.techHomeHudStations,
                            accentColor: const Color(0xFF34D399),
                            onTap: () => _tabs.animateTo(0),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 10),
                    TourAnchor(
                      'tech-home-shift',
                      child: TechnicianShiftCard(
                        service: _service,
                        isDrone: false,
                        margin: EdgeInsets.zero,
                        onPresenceChanged: (data) {
                          final nextOnDuty = data['onDuty'] == true;
                          final changed = _onDuty != null && _onDuty != nextOnDuty;
                          _onDuty = nextOnDuty;
                          if (changed && mounted) {
                            _load(silent: true);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tab Sự cố: chỉ đếm phiếu còn mở (OPEN + IN_PROGRESS), không tính phiếu đã xong.
    final openReports = _reports.where((r) => r['status'] == 'OPEN').toList();
    final openCount = openReportCount(_reports);

    // Tab định kỳ của KTV Kiosk hiển thị lịch đang phụ trách + lịch sử các lịch đã làm nhưng bị chuyển KTV khác
    final kioskSchedules = _schedules
        .where((s) => !_isDroneSchedule(s))
        .toList();
    final myDueKioskSchedulesCount = kioskSchedules
        .where((s) => _isScheduleMine(s) && _isScheduleDueForMyWork(s))
        .length;

    // Tab Việc của tôi: Đếm các sự cố đang phụ trách + lịch định kỳ đã đến hạn
    final activeReportsCount =
        _myReports.where((r) => !isReportClosed(r['status'])).length;
    final mineInProgress = _myReports.where((r) => r['status'] == 'IN_PROGRESS').length;
    final mineCount = activeReportsCount + myDueKioskSchedulesCount;
    final resolvedTechName = _getResolvedTechnicianName(context);
    final hasKioskScheduleAlert = myDueKioskSchedulesCount > 0 ||
        kioskSchedules.any(
          (s) =>
              s['reassignedToOther'] != true &&
              (s['assignedTechnicianId'] == null || _isScheduleMine(s)) &&
              isRecentSchedule(s),
        );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: Column(
        children: [
          _buildTechnicianHeader(
            displayName: resolvedTechName,
            openReports: openReports,
            openCount: openCount,
            mineInProgress: mineInProgress,
            mineCount: mineCount,
            kioskSchedules: kioskSchedules,
            hasScheduleAlert: hasKioskScheduleAlert,
          ),
          TourAnchor('tech-home-tabs', child: Material(
            color: Colors.white,
            elevation: 1,
            shadowColor: Colors.black12,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              indicatorColor: const Color(0xFF0077B6),
              indicatorWeight: 3,
              labelColor: const Color(0xFF0F172A),
              labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              unselectedLabelColor: const Color(0xFF64748B),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              tabs: [
                TourAnchor('tech-tab-inspect', child: Tab(text: context.l10n.techHomeTabInspect)),
                TourAnchor('tech-tab-incidents', child: Tab(text: context.l10n.techHomeTabIncidents(openCount))),
                TourAnchor('tech-tab-mine', child: Tab(text: context.l10n.techHomeTabMyWork(mineCount))),
                TourAnchor('tech-tab-routine', child: Tab(text: context.l10n.techHomeTabRoutine(kioskSchedules.length))),
                TourAnchor('tech-tab-iot', child: Tab(text: context.l10n.techHomeTabIotDevices(_devices.length))),
                TourAnchor('tech-tab-recovery', child: Tab(text: context.l10n.techHomeTabParcelRecovery(_pendingRecoveryCount))),
              ],
            ),
          )),
          if (_loading && _loadedOnce)
            const LinearProgressIndicator(minHeight: 2, color: opsPrimary),
          Expanded(
            child: _loading && !_loadedOnce
                ? const Center(
                    child: CircularProgressIndicator(color: AislBrand.navy),
                  )
                : TabBarView(
                    controller: _tabs,
                    children: [
                      _buildInspect(),
                      _buildQueue(),
                      _buildMine(),
                      _buildSchedules(),
                      _buildIotDevices(),
                      DroneRecoveryQueue(
                        items: _droneRecoveries,
                        service: _service,
                        onRefresh: _load,
                        error: _errors[_Section.recoveries],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ---- Tab 1: inspect lockers (browse cabinet, see cell status, report/clear) ----
  /// Nhiệm vụ thu hồi còn việc phải làm (chưa gửi Admin / chưa đóng).
  /// Đếm theo trạng thái NHIỆM VỤ THU HỒI (`recoveryStatus`), không theo trạng thái sự cố: nhiệm vụ đã
  /// đóng nằm trong sự cố chưa xong vẫn bị đếm (test 2026-10-29). Đã xác minh mà kiện tìm thấy thì còn
  /// bước bàn giao về Hub; không tìm thấy thì không còn việc.
  int get _pendingRecoveryCount => _droneRecoveries.where((item) {
    final status = '${item['recoveryStatus'] ?? item['status'] ?? ''}'
        .toUpperCase();
    if (['SUBMITTED', 'CLOSED', 'CANCELED', 'CANCELLED'].contains(status)) {
      return false;
    }
    if (status == 'VERIFIED') {
      return '${item['recoveryOutcome'] ?? ''}'.toUpperCase() == 'FOUND';
    }
    return true;
  }).length;

  Widget _buildInspect() {
    final cells =
        (_layout?['cells'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final lockerOptions = _lockerOptions;
    final selectedLocker = _selectedLocker;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionErrorBanner(const [_Section.lockers, _Section.myLockers]),
          TourAnchor('tech-inspect-install-banner', child: const InstallationJobsBanner()),
          // Tab "Thu hồi kiện" nằm cuối thanh tab, dễ khuất: có việc thì báo ngay tab đầu.
          if (_pendingRecoveryCount > 0) ...[
            TourAnchor('tech-inspect-recovery-banner', child: InkWell(
              key: const ValueKey('technician-recovery-banner'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => _tabs.animateTo(5),
              child: OpsBanner(
                tone: OpsBannerTone.warning,
                icon: Icons.inventory_2_outlined,
                title: context.l10n.techHomeRecoveryBannerTitle(_pendingRecoveryCount),
                text: context.l10n.techHomeRecoveryBannerHint,
              ),
            )),
            const SizedBox(height: 12),
          ],
          // F1-G23 — drone đang bay về trạm mình phụ trách: KTV tủ ở trạm bấm "Drone đã về trạm" thay KTV drone.
          _sectionErrorBanner(const [_Section.droneReturns]),
          if (_droneReturns.isNotEmpty) ...[
            TourAnchor(
              'tech-inspect-drone-returns',
              child: StationDroneReturnsSection(
                items: _droneReturns,
                busyOrderIds: _droneReturnBusy,
                onConfirm: _confirmStationDroneReturn,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _myAssignedLockersSection(),
          OpsSectionLabel(context.l10n.techHomePickLockerToInspect, icon: Icons.warehouse_outlined),
          if (lockerOptions.isEmpty)
            OpsEmptyState(
              icon: Icons.warehouse_outlined,
              title: _hasError(const [_Section.lockers])
                  ? context.l10n.techHomeLockersLoadFailed
                  : context.l10n.techHomeNoLockers,
            )
          else
            TourAnchor(
              'tech-inspect-picker',
              child: LockerPickerField(
                lockers: lockerOptions,
                selectedId: _selectedLockerId,
                myLockerIds: _myLockerIds,
                showTechnicianBadge: true,
                onSelected: (l) {
                  final id = _asInt(l['id']);
                  if (id != null) _selectLocker(id);
                },
              ),
            ),
          const SizedBox(height: 12),
          if (selectedLocker != null) ...[
            TourAnchor('tech-inspect-locker', child: _selectedLockerCard(selectedLocker, cells)),
            const SizedBox(height: 12),
          ],
          if (_layoutLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator(color: opsPrimary)),
            )
          else if (_layoutError != null && _selectedLockerId != null)
            _RetryBanner(
              message: context.l10n.techHomeLayoutLoadFailed(_layoutError!),
              onRetry: () => _selectLocker(_selectedLockerId!),
            )
          else if (_layout != null) ...[
            TourAnchor('tech-inspect-summary', child: _layoutSummary()),
            const SizedBox(height: 8),
            TourAnchor('tech-inspect-legend', child: _statusLegend()),
            const SizedBox(height: 12),
            TourAnchor('tech-inspect-cabinet', child: OpsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.grid_view_rounded, size: 16, color: opsPrimary),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.techHomeKioskPhysicalLayout,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: opsDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildPhysicalCabinet(cells),
                  const SizedBox(height: 10),
                  OpsBanner(
                    tone: OpsBannerTone.info,
                    icon: Icons.touch_app_outlined,
                    text: context.l10n.techHomeTapBoxHint,
                  ),
                ],
              ),
            )),
            const SizedBox(height: 12),
            TourAnchor('tech-inspect-box-health', child: _boxHealthCard()),
            if (_layout?['landingPad'] == true && _selectedLockerId != null) ...[
              const SizedBox(height: 12),
              TourAnchor('tech-inspect-landing-pad', child: _landingPadCard(_selectedLockerId!)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _myAssignedLockersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OpsSectionLabel(
          context.l10n.techHomeYourLockersSection(_myLockers.length),
          icon: Icons.assignment_ind_outlined,
        ),
        if (_myLockers.isEmpty)
          OpsBanner(
            tone: OpsBannerTone.info,
            icon: Icons.info_outline,
            text: context.l10n.techHomeNoAssignedLockers,
          )
        else
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _myLockers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) {
                final l = _myLockers[i];
                final id = _asInt(l['id']);
                final selected = id != null && id == _selectedLockerId;
                final name =
                    '${l['name'] ?? l['code'] ?? context.l10n.commonLocker}';
                final address = l['address']?.toString().trim() ?? '';
                final status = '${l['status'] ?? 'ACTIVE'}';
                final online = l['online'] != false;
                final stColor =
                    !online ? const Color(0xFFDC2626) : statusColor(status);
                final stLabel = !online
                    ? context.l10n.commonDisconnected
                    : statusLabel(status);
                return InkWell(
                  onTap: id == null ? null : () => _selectLocker(id),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: selected
                          ? opsPrimary.withValues(alpha: 0.06)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? opsPrimary : opsBorder,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warehouse_outlined,
                              size: 15,
                              color: selected
                                  ? opsPrimary
                                  : const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: opsDark,
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle,
                                size: 15,
                                color: opsPrimary,
                              ),
                          ],
                        ),
                        if (address.isNotEmpty)
                          Text(
                            address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: opsMutedText,
                            ),
                          ),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: stColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                stLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: stColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  static const _landingPadStatuses = ['OK', 'FAULT', 'MAINTENANCE'];

  String _landingPadLabel(String status) => switch (status) {
    'OK' => context.l10n.techHomeWorkingWell,
    'FAULT' => context.l10n.commonBroken,
    'MAINTENANCE' => context.l10n.lockerStatusMaintenance,
    _ => status,
  };

  Color _landingPadColor(String status) => switch (status) {
    'OK' => const Color(0xFF16A34A),
    'FAULT' => const Color(0xFFDC2626),
    _ => const Color(0xFFD97706),
  };

  /// Phiếu LANDING_PAD còn mở của tủ (tối đa 1 phiếu mở mỗi bãi đáp).
  Map<String, dynamic>? _openLandingPadReport(int lockerId) {
    for (final r in [..._myReports, ..._reports]) {
      if (r['category'] == 'LANDING_PAD' &&
          _asInt(r['lockerId']) == lockerId &&
          !isReportClosed(r['status'])) {
        return r;
      }
    }
    return null;
  }

  /// Bãi đáp drone của tủ đang chọn (#6): KTV tủ đổi OK / FAULT / MAINTENANCE.
  Widget _landingPadCard(int lockerId) {
    final status = (_layout?['landingPadStatus'] ?? 'OK').toString();
    final markerId = _layout?['landingMarkerId']?.toString();
    final openTicket = _openLandingPadReport(lockerId);
    final color = _landingPadColor(status);
    return OpsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.drone, size: 18, color: opsPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.techHomeDroneLandingPad,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
              _MiniPill(
                icon: Icons.circle,
                text: _landingPadLabel(status),
                color: color,
              ),
            ],
          ),
          if (markerId != null && markerId.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Marker: $markerId',
              style: const TextStyle(fontSize: 12, color: opsMutedText),
            ),
          ],
          if (openTicket != null) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _showReportDetailModal(openTicket),
              borderRadius: BorderRadius.circular(999),
              child: _MiniPill(
                icon: Icons.pending_actions,
                text: context.l10n.techHomeTicketOpenPill('${openTicket['id']}'),
                color: const Color(0xFFEA580C),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final s in _landingPadStatuses)
                _buildScheduleChip(
                  label: _landingPadLabel(s),
                  selected: status == s,
                  activeColor: _landingPadColor(s),
                  onTap: () {
                    if (status != s) _changeLandingPad(lockerId, s, openTicket);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.techHomeLandingPadHint,
            style: const TextStyle(fontSize: 11.5, color: opsMutedText),
          ),
        ],
      ),
    );
  }

  /// Về OK khi còn phiếu bãi đáp ⇒ hoàn tất qua phiếu (luật ảnh nghiệm thu);
  /// FAULT/MAINTENANCE cần lý do — thành mô tả phiếu server mở.
  Future<void> _changeLandingPad(
    int lockerId,
    String status,
    Map<String, dynamic>? openTicket,
  ) async {
    final ticketId = _asInt(openTicket?['id']);
    if (status == 'OK' && ticketId != null) {
      await _resolveViaTicket(ticketId);
      return;
    }
    String? reason;
    if (status != 'OK') {
      reason = await _askLandingPadReason(status);
      if (reason == null) return;
    }
    try {
      await _service.updateLandingPadStatus(lockerId, status, reason: reason);
      _showInfo(
        status == 'OK'
            ? L10n.current.techHomeLandingPadBackOnline
            : ticketId == null
                ? L10n.current.techHomeLandingPadStatusTicketOpened(_landingPadLabel(status))
                : L10n.current.techHomeLandingPadStatus(_landingPadLabel(status)),
      );
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  Future<String?> _askLandingPadReason(String status) async {
    final ctrl = TextEditingController();
    String? error;
    final reason = await showDialog<String>(
      context: context,
      // ctrl được huỷ khi dialog gỡ khỏi cây (sau hiệu ứng đóng).
      builder: (ctx) => ControllerDisposer(
        controllers: [ctrl],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(context.l10n.techHomeLandingPadStatus(_landingPadLabel(status))),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: context.l10n.techHomeReasonLabel,
                hintText: status == 'FAULT'
                    ? context.l10n.techHomeLandingPadFaultHint
                    : context.l10n.techHomeLandingPadMaintenanceHint,
                errorText: error,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _landingPadColor(status),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  final text = ctrl.text.trim();
                  if (text.isEmpty) {
                    setLocal(() => error = context.l10n.techHomeReasonRequired);
                    return;
                  }
                  Navigator.pop(ctx, text);
                },
                child: Text(context.l10n.commonConfirm),
              ),
            ],
          ),
        ),
      ),
    );
    return reason;
  }

  /// Dựng sơ đồ vật lý Kiosk đồng bộ với Admin:
  /// Cột trái: khoang đứng XL (#10) cao suốt các hàng
  /// Cột phải: các hàng 1 (Drone), 2, 3...
  /// Bất cứ ô nào Admin thêm mới vào hàng/cột đều tự động render đúng vị trí!
  Widget _buildPhysicalCabinet(List<Map<String, dynamic>> cells) {
    if (cells.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            context.l10n.techHomeNoBoxesConfigured,
            style: const TextStyle(color: opsMutedText),
          ),
        ),
      );
    }

    // Cột vali đứng: chỉ ô server đánh dấu `cellType == 'XL'` (không đoán theo
    // cột/số ô).
    final xlCells = cells
        .where((c) => (c['cellType'] ?? '').toString().toUpperCase() == 'XL')
        .toList();

    // Các ô thường và Drone
    final standardCells = cells.where((c) => !xlCells.contains(c)).toList();

    // Gom các ô theo rowIndex
    final rowsMap = <int, List<Map<String, dynamic>>>{};
    for (final c in standardCells) {
      final r = _asInt(c['rowIndex']) ?? 1;
      rowsMap.putIfAbsent(r, () => []).add(c);
    }
    final sortedRowKeys = rowsMap.keys.toList()..sort();
    // Ô đầu tiên của hàng đầu — neo hướng dẫn (F3-G13) để mở bảng thao tác ô.
    final tourFirstCell = sortedRowKeys.isEmpty
        ? null
        : _sortCellsByColumn(rowsMap[sortedRowKeys.first]!).first;

    // Nếu không có ô XL thì render các hàng bình thường
    if (xlCells.isEmpty) {
      return Column(
        children: [
          for (final r in sortedRowKeys) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text(
                    context.l10n.techHomeRowLabel(r),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: opsMutedText,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (final c in _sortCellsByColumn(rowsMap[r]!))
                  Expanded(child: identical(c, tourFirstCell) ? TourAnchor('tech-inspect-first-cell', child: _cellTile(c)) : _cellTile(c)),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    // Khi có ô XL, mô phỏng đúng cấu trúc tủ vật lý Kiosk như bên Admin:
    // Cột trái: Ô XL cao
    // Cột phải: Các hàng 1, 2, 3...
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cột trái: Ô vali lớn XL
          SizedBox(
            width: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    context.l10n.techHomeXlColumn,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: opsMutedText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      for (final xl in xlCells)
                        Expanded(child: _cellTile(xl, isTall: true)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Cột phải: Các hàng ô thường / Drone
          Expanded(
            child: Column(
              children: [
                for (final r in sortedRowKeys) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          context.l10n.techHomeRowLabel(r),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: opsMutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      for (final c in _sortCellsByColumn(rowsMap[r]!)) ...[
                        Expanded(child: identical(c, tourFirstCell) ? TourAnchor('tech-inspect-first-cell', child: _cellTile(c)) : _cellTile(c)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Box-health (GAP 2): trạng thái phần cứng cửa (cabinet báo qua IoT) đặt cạnh
  /// trạng thái logic theo đơn; nổi bật ô "cần chú ý" (cửa mở trên ô không có đồ).
  Widget _boxHealthCard() {
    final health = _boxHealth;
    final attention =
        health.where((b) => b['needsAttention'] == true).toList();
    return OpsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sensor_door_outlined, size: 18, color: opsPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.techHomeBoxHardwareTitle,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
              if (attention.isNotEmpty)
                _MiniPill(
                  icon: Icons.warning_amber_rounded,
                  text: context.l10n.techHomeNeedsAttentionCount(attention.length),
                  color: const Color(0xFFDC2626),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (health.isEmpty)
            OpsBanner(
              tone: OpsBannerTone.info,
              icon: Icons.info_outline,
              text:
                  context.l10n.techHomeNoDoorSensorData,
            )
          else ...[
            if (attention.isNotEmpty) ...[
              OpsBanner(
                tone: OpsBannerTone.danger,
                icon: Icons.error_outline,
                text:
                    context.l10n.techHomeDoorOpenNotOccupied(attention.length),
              ),
              const SizedBox(height: 10),
            ],
            for (final b in health) _boxHealthRow(b),
          ],
        ],
      ),
    );
  }

  Widget _boxHealthRow(Map<String, dynamic> b) {
    final boxNumber = b['boxNumber'];
    final logical = b['logicalStatus']?.toString();
    final hw = b['hwState']?.toString();
    final doorOpen = b['doorOpen'] == true;
    final needsAttention = b['needsAttention'] == true;
    final reported = b['lastReportedAt'];
    final Color accent = needsAttention
        ? const Color(0xFFDC2626)
        : hw == null
            ? const Color(0xFF6B7280)
            : doorOpen
                ? const Color(0xFFD97706)
                : const Color(0xFF16A34A);
    final String doorText = hw == null
        ? context.l10n.techHomeNoDoorSignal
        : doorOpen
            ? context.l10n.techHomeDoorOpenCaps
            : context.l10n.lockerDoorClosed;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: needsAttention ? accent.withValues(alpha: 0.06) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: needsAttention
              ? accent.withValues(alpha: 0.35)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${boxNumber ?? '?'}',
              style: TextStyle(fontWeight: FontWeight.w800, color: accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      doorOpen ? Icons.sensor_door : Icons.meeting_room_outlined,
                      size: 15,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      doorText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                if (reported != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.l10n.techHomeReportedAt(fmtDateTime(reported)),
                      style: const TextStyle(fontSize: 11, color: opsMutedText),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip(logical),
        ],
      ),
    );
  }


  Widget _selectedLockerCard(
    Map<String, dynamic> locker,
    List<Map<String, dynamic>> cells,
  ) {
    final lockerId = _asInt(locker['id']);
    final assignedTechId = _asInt(locker['assignedTechnicianId']);
    final canManageWholeLocker =
        assignedTechId == null || '$assignedTechId' == _myUserId;
    final inst = _selectedLockerInstallation != null &&
            _selectedLockerInstallation!.lockerId == lockerId
        ? _selectedLockerInstallation
        : null;
    final status = locker['status']?.toString();
    final address = locker['address']?.toString();
    final reserved = _countCells(cells, 'RESERVED');
    final occupied = _countCells(cells, 'OCCUPIED');
    final hasLocation =
        _asDouble(locker['latitude']) != null ||
        (address != null && address.trim().isNotEmpty);
    // Cờ `online` của bộ điều khiển tủ (server tính); máy chủ cũ không trả ⇒ ẩn.
    final rawOnline = locker['online'] ?? _layout?['online'];
    final bool? online = rawOnline is bool ? rawOnline : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0A2342),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: opsPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warehouse_outlined, color: opsPrimary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      () {
                        final lName =
                            '${locker['name'] ?? context.l10n.commonLocker}'
                                .trim();
                        final lCode = '${locker['code'] ?? ''}'.trim();
                        if (lCode.isEmpty ||
                            lCode.toLowerCase() == lName.toLowerCase()) {
                          return lName;
                        }
                        return '$lName · $lCode';
                      }(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: opsDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (address != null && address.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13.5,
                            color: opsMutedText,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              address,
                              style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 7,
            children: [
              if (online != null)
                _MiniPill(
                  icon: online ? Icons.wifi : Icons.wifi_off,
                  text: online
                      ? context.l10n.techHomeControllerOnline
                      : context.l10n.techHomeControllerOffline,
                  color: online
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFDC2626),
                ),
              _MiniPill(
                icon: Icons.event_available_outlined,
                text: context.l10n.techHomeReservedCount(reserved),
                color: statusColor('RESERVED'),
              ),
              _MiniPill(
                icon: Icons.inventory_outlined,
                text: context.l10n.techHomeOccupiedCount(occupied),
                color: statusColor('OCCUPIED'),
              ),
              _MiniPill(
                icon: Icons.grid_view_outlined,
                text:
                    '${context.l10n.groupStandard} ${_countCells(cells, 'STANDARD', field: 'cellType')}',
              ),
              _MiniPill(
                icon: Icons.luggage_outlined,
                text:
                    '${context.l10n.techHomeCellTypeXl} ${_countCells(cells, 'XL', field: 'cellType')}',
              ),
              if (_myLockerIds.contains(_asInt(locker['id'])))
                _MiniPill(
                  icon: Icons.assignment_ind_outlined,
                  text: context.l10n.techHomeYourLocker,
                  color: const Color(0xFFD97706),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.techHomeVisualCheckHint,
                  style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                ),
              ),
              const SizedBox(width: 8),
              TourAnchor('tech-inspect-directions', child: OutlinedButton.icon(
                onPressed: hasLocation ? () => _openDirections(locker) : null,
                icon: const Icon(Icons.near_me_outlined, size: 14),
                label: Text(context.l10n.commonDirections),
                style: OutlinedButton.styleFrom(
                  foregroundColor: opsPrimary,
                  side: BorderSide(color: opsPrimary.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              )),
            ],
          ),
          const SizedBox(height: 10),
          if (inst != null) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => InstallationDetailPage(
                      installationId: inst.id,
                      lockerId: lockerId,
                      initialData: inst,
                      api: _installationApi,
                    ),
                  ),
                ),
                icon: const Icon(Icons.construction_outlined, size: 15),
                label: Text(
                  context.l10n.techHomeViewInstallationRecord(
                    switch (inst.status) {
                      InstallationStatus.approved => context.l10n.instStatusApproved,
                      InstallationStatus.submitted => context.l10n.instStatusSubmitted,
                      InstallationStatus.inProgress => context.l10n.instStatusInProgress,
                      InstallationStatus.cancelled => context.l10n.instStatusCancelled,
                      _ => context.l10n.instStatusScheduled,
                    },
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0369A1),
                  side: const BorderSide(color: Color(0xFFBAE6FD)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (!canManageWholeLocker) ...[
            Text(
              context.l10n.techHomeOtherTechLockerHint,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFFB45309)),
            ),
            const SizedBox(height: 6),
          ],
          TourAnchor('tech-inspect-report', child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: lockerId == null || !canManageWholeLocker
                      ? null
                      : () => _reportLockerFlow(locker, maintenanceMode: true),
                  icon: const Icon(Icons.build_outlined, size: 15),
                  label: Text(
                    context.l10n.techHomeMaintainWholeLocker,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD97706),
                    side: BorderSide(
                      color: canManageWholeLocker
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFFE2E8F0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: lockerId == null || !canManageWholeLocker
                      ? null
                      : () => _reportLockerFlow(locker),
                  icon: const Icon(Icons.report_gmailerrorred_outlined, size: 15),
                  label: Text(
                    context.l10n.techHomeReportWholeLocker,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: BorderSide(
                      color: canManageWholeLocker
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFE2E8F0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  /// "Bảo trì tủ" / "Báo sự cố cả tủ" (không gắn ô): tiêu đề, mô tả, ảnh và tuỳ
  /// chọn chặn cả tủ (MAINTENANCE — ngưng nhận đơn tới khi phiếu hoàn tất).
  Future<void> _reportLockerFlow(
    Map<String, dynamic> locker, {
    bool maintenanceMode = false,
  }) async {
    final lockerId = _asInt(locker['id']);
    if (lockerId == null) return;
    final lockerCode = '${locker['code'] ?? '#$lockerId'}';
    final titleCtrl = TextEditingController(
      text: maintenanceMode
          ? context.l10n.techHomeMaintainLockerDefaultTitle(lockerCode)
          : '',
    );
    final descCtrl = TextEditingController();
    final photos = PhotoPickerController(
      maxPhotos:
          BusinessConfigService.instance.current.reportPhotosPerRequestReporter,
    );
    var blocking = maintenanceMode;
    var submitting = false;
    String? dialogError;
    final lockerLabel = '${locker['name'] ?? context.l10n.commonLocker} · $lockerCode';

    final created = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      // Controller được huỷ khi dialog gỡ khỏi cây (sau hiệu ứng đóng).
      builder: (ctx) => ControllerDisposer(
        controllers: [photos, titleCtrl, descCtrl],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              maintenanceMode
                  ? context.l10n.techHomeMaintainWholeLocker
                  : context.l10n.techHomeReportWholeLocker,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lockerLabel,
                    style: const TextStyle(fontSize: 12.5, color: opsMutedText),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleCtrl,
                    enabled: !submitting,
                    decoration: InputDecoration(
                      labelText: context.l10n.crTitleField,
                      hintText: maintenanceMode
                          ? context.l10n.techHomeLockerMaintenanceTitleHint
                          : context.l10n.techHomeLockerIncidentTitleHint,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    enabled: !submitting,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(labelText: context.l10n.crDescriptionField),
                  ),
                  if (!maintenanceMode) ...[
                    const SizedBox(height: 12),
                    OptionalText(
                      context.l10n.techHomeScenePhotosOptional(photos.maxPhotos),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    PhotoPickerField(
                      controller: photos,
                      enabled: !submitting,
                      thumbSize: 64,
                      accentColor: opsPrimary,
                    ),
                  ],
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: blocking,
                    onChanged: submitting
                        ? null
                        : (v) => setLocal(() => blocking = v),
                    title: Text(
                      context.l10n.techHomeBlockWholeLocker,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeBlockWholeLockerHint,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      dialogError!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: submitting ? null : () => Navigator.pop(ctx),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: maintenanceMode
                      ? const Color(0xFFD97706)
                      : const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: submitting
                    ? null
                    : () async {
                        final title = titleCtrl.text.trim();
                        final desc = descCtrl.text.trim();
                        if (title.isEmpty || desc.isEmpty) {
                          setLocal(() => dialogError = context.l10n.techHomeTitleAndDescRequired);
                          return;
                        }
                        setLocal(() {
                          submitting = true;
                          dialogError = null;
                        });
                        try {
                          if (maintenanceMode) {
                            final schedule = await _service.createMaintenanceSchedule(
                              lockerId: lockerId,
                              title: title,
                              description: desc,
                              intervalDays: 0,
                              priority: 'HIGH',
                              firstDueDate: DateTime.now().toUtc(),
                              putInMaintenance: blocking,
                            );
                            if (ctx.mounted) Navigator.pop(ctx, schedule);
                          } else {
                            final attachments = await photos.uploadAll();
                            final report = await _service.reportLocker(
                              lockerId,
                              title,
                              desc,
                              blocking: blocking,
                              attachments: attachments,
                            );
                            if (ctx.mounted) Navigator.pop(ctx, report);
                          }
                        } catch (e) {
                          if (ctx.mounted) {
                            setLocal(() {
                              submitting = false;
                              dialogError = LockerOpsService.errorMessage(e);
                            });
                          }
                        }
                      },
                child: Text(submitting ? context.l10n.commonSending : context.l10n.crSubmit),
              ),
            ],
          ),
        ),
      ),
    );
    if (created == null || !mounted) return;
    final id = created['id'];
    if (maintenanceMode) {
      _showInfo(
        id != null
            ? (blocking
                ? context.l10n.techHomeScheduleCreatedBlocked('$id', lockerLabel)
                : context.l10n.techHomeScheduleCreated('$id', lockerLabel))
            : context.l10n.techHomeLockerIncidentSent(lockerLabel),
      );
      await _load();
      if (!mounted) return;
      _tabs.animateTo(3);
      _showScheduleDetailModal(created);
      return;
    }
    _showInfo(
      id != null
          ? (blocking
              ? context.l10n.techHomeLockerTicketCreatedBlocked('$id', lockerLabel)
              : context.l10n.techHomeLockerTicketCreated('$id', lockerLabel))
          : context.l10n.techHomeLockerIncidentSent(lockerLabel),
    );
    await _load();
  }

  Widget _layoutSummary() {
    final total = _layout?['totalCells'] ?? 0;
    final available = _layout?['availableCells'] ?? 0;
    final fault = _layout?['faultCells'] ?? 0;
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: context.l10n.techHomeTotalBoxes,
            value: '$total',
            icon: Icons.grid_view_rounded,
            color: const Color(0xFF2563EB),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            label: context.l10n.enumReady,
            value: '$available',
            icon: Icons.check_circle_outline,
            color: const Color(0xFF16A34A),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            label: context.l10n.techHomeFaultyBoxes,
            value: '$fault',
            icon: Icons.error_outline,
            color: const Color(0xFFDC2626),
            highlight: (fault is num ? fault : int.tryParse('$fault') ?? 0) > 0,
          ),
        ),
      ],
    );
  }

  Widget _statusLegend() {
    const items = <String>[
      'AVAILABLE',
      'RESERVED',
      'OCCUPIED',
      'FAULT',
      'PENDING_CHECK',
      'OUT_OF_SERVICE',
      'CLEANING',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          for (final s in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: statusColor(s),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  statusLabel(s),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF475569),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cellTile(Map<String, dynamic> cell, {bool isTall = false}) {
    final normalizedStatus = LockerLayoutHelper.status(cell);
    final isDrone = LockerLayoutHelper.isDrone(cell);
    final isDoorOpen = LockerLayoutHelper.isDoorOpen(cell);
    final color = (isDrone && normalizedStatus == 'AVAILABLE')
        ? const Color(0xFF4F46E5)
        : statusColor(normalizedStatus);
    final type = LockerLayoutHelper.cellType(cell);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _cellActions(cell),
          child: Container(
            height: isTall ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              vertical: isTall ? 16 : 10,
              horizontal: 6,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: isTall ? 0.6 : 0.4),
                width: isTall ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: isTall
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (isTall) ...[
                  Icon(Icons.luggage, size: 28, color: color),
                  const SizedBox(height: 8),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#${cell['boxNumber']}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: color,
                        fontSize: isTall ? 16 : 13.5,
                      ),
                    ),
                    if (!isTall && type == 'XL')
                      const Padding(
                        padding: EdgeInsets.only(left: 2),
                        child: Icon(Icons.luggage, size: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 3.5),
                    Flexible(
                      child: Text(
                        LockerLayoutHelper.statusLabel({
                          ...cell,
                          'status': normalizedStatus,
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTall ? 11 : 10,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  _cellTypeLabel(type),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isDoorOpen) ...[
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: const Color(0xFFF59E0B),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      context.l10n.techHomeDoorOpenShort,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
                if (isTall && type.toUpperCase() == 'XL') ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      context.l10n.techHomeXlTallBay,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: opsDark,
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

  /// Bottom sheet hành động cho 1 ô, tuỳ theo trạng thái hiện tại của ô.
  Future<void> _cellActions(Map<String, dynamic> cell) async {
    final boxId = _asInt(cell['id']);
    if (boxId == null) return;
    final status = LockerLayoutHelper.status(cell);
    final color = statusColor(status);
    final reason = cell['faultReason'] as String?;
    final openReportId = status == 'FAULT' || status == 'PENDING_CHECK'
        ? _openReportIdForBox(boxId)
        : null;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        Widget tile(IconData icon, String label, Color c, VoidCallback onTap) {
          return OpsSheetAction(
            icon: icon,
            label: label,
            color: c,
            onTap: () {
              Navigator.pop(sheetCtx);
              onTap();
            },
          );
        }

        final actions = <Widget>[];
        switch (status) {
          case 'FAULT':
            // Ô còn phiếu mở ⇒ đóng qua phiếu (nghiệm thu + ảnh), không clear thẳng.
            actions.add(tile(
              Icons.check_circle,
              openReportId != null
                  ? context.l10n.techHomeFixedAcceptTicket(openReportId)
                  : context.l10n.techHomeFixedReopenBox,
              const Color(0xFF16A34A),
              () => _markFaultFixed(boxId, openReportId: openReportId),
            ));
            break;
          case 'PENDING_CHECK':
            // Khách vừa báo: KTV xác nhận hỏng (khoá ô) hoặc mở phiếu để kiểm tra /
            // đóng phiếu nếu không đúng mô tả.
            actions.add(tile(
              Icons.report_problem,
              context.l10n.techHomeConfirmBoxFaulty,
              const Color(0xFFDC2626),
              () => _reportFaultFlow(cell),
            ));
            if (openReportId != null) {
              actions.add(tile(
                Icons.assignment_outlined,
                context.l10n.techHomeViewTicketToCheck(openReportId),
                const Color(0xFF0284C7),
                () => _openReportById(openReportId),
              ));
            }
            break;
          case 'OUT_OF_SERVICE':
          case 'CLEANING':
            actions.add(tile(
              Icons.restart_alt,
              status == 'CLEANING' ? context.l10n.techHomeFinishCleaning : context.l10n.techHomeRestoreBox,
              const Color(0xFF16A34A),
              () => _runCellAction(
                () => _service.returnToService(boxId),
                context.l10n.techHomeBoxBackOnline,
              ),
            ));
            break;
          case 'OCCUPIED':
          case 'RESERVED':
            actions.add(tile(
              Icons.report_problem,
              context.l10n.techHomeReportBoxFault,
              const Color(0xFFDC2626),
              () => _reportFaultFlow(cell),
            ));
            break;
          default: // AVAILABLE và các trạng thái khác
            actions.add(tile(
              Icons.report_problem,
              context.l10n.techHomeReportBoxFault,
              const Color(0xFFDC2626),
              () => _reportFaultFlow(cell),
            ));
            actions.add(tile(
              Icons.do_not_disturb_on,
              context.l10n.techHomeTakeBoxOutOfService,
              const Color(0xFF6B7280),
              () => _outOfServiceFlow(cell),
            ));
            actions.add(tile(
              Icons.cleaning_services,
              context.l10n.techHomeMarkCleaning,
              const Color(0xFF0891B2),
              () => _runCellAction(
                () => _service.cleaning(boxId),
                context.l10n.techHomeBoxCleaning,
              ),
            ));
        }

        // Luôn có sẵn bất kể trạng thái — override khẩn cấp, luôn ghi audit log.
        actions.add(TourAnchor('tech-cell-sheet-force-open', child: tile(
          Icons.lock_open,
          context.l10n.techHomeEmergencyOpen,
          const Color(0xFFEA580C),
          () => _forceOpenFlow(boxId, boxNumber: cell['boxNumber']),
        )));

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TourAnchor('tech-cell-sheet-head', child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '#${cell['boxNumber']}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.techHomeBoxNumberWithType('${cell['boxNumber']}', _cellTypeLabel(cell['cellType'] as String?)),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: opsDark,
                            ),
                          ),
                          Text(
                            '${context.l10n.techHomeStatusLine(statusLabel(status))}'
                            '${(reason != null && reason.isNotEmpty) ? ' · $reason' : ''}',
                            style: const TextStyle(fontSize: 12, color: opsMutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 16),
                TourAnchor('tech-cell-sheet-actions', child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: actions,
                )),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Mở tủ khẩn cấp không cần PIN khách — luôn hỏi lý do trước vì hành động
  /// được ghi vào audit log (credential MASTER) phía backend. Ô đang có phiếu
  /// giao cho mình ⇒ lý do + ghi chú + ảnh được ghi thêm vào nhật ký phiếu đó.
  Future<void> _forceOpenFlow(int boxId, {Object? boxNumber}) async {
    final openReportId = _openReportIdForBox(boxId);
    final openReport = openReportId == null ? null : _findReport(openReportId);
    final reportId =
        openReport != null && _isAssignedToMe(openReport) ? openReportId : null;
    final boxLabel = context.l10n.boxHash('${boxNumber ?? boxId}');
    final input = await _promptForceOpen(
      context,
      boxLabel: boxLabel,
      reportId: reportId,
    );
    if (input == null || !mounted) return;
    try {
      final result = await _service.forceOpenBox(
        boxId,
        reason: input.reason,
        note: input.note,
        attachments: input.attachments,
        reportId: reportId,
      );
      if (result.accepted) {
        _showInfo(_forceOpenSuccessText(result, boxLabel));
      } else {
        // Backend trả 200 cả khi tủ không mở được (TIMEOUT/FAILED/JAMMED) ⇒ báo lỗi.
        _showErrorText(result.failureMessage);
      }
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  /// Chạy 1 thao tác đổi trạng thái ô + báo kết quả + reload danh sách.
  Future<void> _runCellAction(
    Future<dynamic> Function() action,
    String successMsg,
  ) async {
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMsg)));
      }
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  /// Dialog nhập lý do (+ ảnh hiện trường tuỳ chọn) rồi báo hỏng ô.
  /// Ảnh được upload ngay trong dialog để thấy tiến độ từng ảnh.
  Future<void> _reportFaultFlow(Map<String, dynamic> cell) async {
    final boxId = _asInt(cell['id']);
    if (boxId == null) return;
    final reasonCtrl = TextEditingController(text: context.l10n.techHomeDefaultFaultReason);
    // Ảnh stage REPORT ⇒ giới hạn mỗi lần của người báo (admin cấu hình).
    final photos = PhotoPickerController(
      maxPhotos:
          BusinessConfigService.instance.current.reportPhotosPerRequestReporter,
    );
    var uploading = false;
    String? dialogError;
    List<Map<String, dynamic>> attachments = const [];
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      // photos + reasonCtrl được huỷ khi dialog gỡ khỏi cây (sau hiệu ứng đóng).
      builder: (ctx) => ControllerDisposer(
        controllers: [photos, reasonCtrl],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(context.l10n.techHomeReportBoxFaultTitle('${cell['boxNumber']}')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: reasonCtrl,
                    enabled: !uploading,
                    decoration: InputDecoration(labelText: context.l10n.techHomeFaultReasonLabel),
                    minLines: 1,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  OptionalText(
                    context.l10n.techHomeScenePhotosOptional(photos.maxPhotos),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PhotoPickerField(
                    controller: photos,
                    enabled: !uploading,
                    thumbSize: 64,
                    accentColor: opsPrimary,
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      dialogError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: uploading ? null : () => Navigator.pop(ctx, false),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: uploading
                    ? null
                    : () async {
                        if (reasonCtrl.text.trim().isEmpty) {
                          setLocal(
                            () => dialogError = context.l10n.techHomeFaultReasonRequired,
                          );
                          return;
                        }
                        setLocal(() {
                          uploading = true;
                          dialogError = null;
                        });
                        try {
                          attachments = await photos.uploadAll();
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          if (ctx.mounted) {
                            setLocal(() {
                              uploading = false;
                              dialogError = LockerOpsService.errorMessage(e);
                            });
                          }
                        }
                      },
                child: Text(uploading ? context.l10n.ordUploadingPhotos : context.l10n.techHomeReportFaultAction),
              ),
            ],
          ),
        ),
      ),
    );
    final reason = reasonCtrl.text.trim();
    if (ok != true || reason.isEmpty) return;
    await _runCellAction(
      () => _service.reportFault(boxId, reason, attachments: attachments),
      attachments.isEmpty
          ? L10n.current.techHomeBoxFaultReported
          : L10n.current.techHomeBoxFaultReportedWithPhotos(attachments.length),
    );
  }

  /// Dialog xác nhận (lý do tuỳ chọn) rồi ngưng dùng ô.
  Future<void> _outOfServiceFlow(Map<String, dynamic> cell) async {
    final boxId = _asInt(cell['id']);
    if (boxId == null) return;
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      // reasonCtrl được huỷ khi dialog gỡ khỏi cây (sau hiệu ứng đóng).
      builder: (ctx) => ControllerDisposer(
        controllers: [reasonCtrl],
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(context.l10n.techHomeOutOfServiceTitle('${cell['boxNumber']}')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.techHomeOutOfServiceHint,
                style: const TextStyle(fontSize: 12, color: opsMutedText),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                decoration: InputDecoration(
                  label: OptionalText(context.l10n.techHomeReasonOptionalLabel),
                ),
                minLines: 1,
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.commonCancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B7280),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.cellOutOfService),
            ),
          ],
        ),
      ),
    );
    final reason = reasonCtrl.text.trim();
    if (ok != true) return;
    await _runCellAction(
      () => _service.outOfService(boxId, reason: reason.isEmpty ? null : reason),
      L10n.current.techHomeBoxOutOfServiceDone,
    );
  }

  /// Cảnh báo phần cứng toàn cục (GAP 2): mọi ô cửa-mở-bất-thường trên tất cả
  /// tủ, để KTV thấy ngay ở đầu tab Sự cố mà không phải chọn từng tủ. Ẩn khi
  /// không có ô nào bất thường.
  Widget _boxAnomaliesSection() {
    final anomalies = _anomalies;
    if (anomalies.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OpsSectionLabel(
          context.l10n.techHomeHardwareAlertsTitle,
          icon: Icons.sensor_door_outlined,
        ),
        OpsBanner(
          tone: OpsBannerTone.danger,
          icon: Icons.error_outline,
          text:
              context.l10n.techHomeDoorOpenEmpty(anomalies.length),
        ),
        const SizedBox(height: 10),
        for (final a in anomalies)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OpsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.sensor_door, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.techHomeAnomalyBoxTitle('${a['lockerName'] ?? context.l10n.ordLockerNameUnknown}', '${a['boxNumber']}', '${a['cellType']}'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      StatusChip(a['logicalStatus']?.toString()),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 15, color: Color(0xFFD97706)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          // F3-G26: cửa mở quá thời gian cho phép (kể cả ô có đồ) ⇒ ghi rõ mở từ lúc nào.
                          a['leftOpen'] == true && a['openSince'] != null
                              ? context.l10n.techHomeDoorLeftOpenSince(fmtDateTime(a['openSince']))
                              : a['lastReportedAt'] != null
                              ? context.l10n.techHomeDoorOpenReportedAt(fmtDateTime(a['lastReportedAt']))
                              : context.l10n.techHomeDoorOpenShort,
                          style: const TextStyle(
                              fontSize: 12.5, color: opsMutedText),
                        ),
                      ),
                    ],
                  ),
                  if (a['lockerLatitude'] != null ||
                      a['lockerAddress'] != null) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _openDirections(a),
                        icon: const Icon(Icons.directions_outlined,
                            size: 16, color: opsPrimary),
                        label: Text(context.l10n.commonDirections,
                            style: const TextStyle(color: opsPrimary)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildQueue() {
    // Tab "Sự cố": Toàn bộ sự cố Kiosk để KTV duyệt — OPEN thì nhận việc, còn lại là tham khảo.
    // Dữ liệu từ /api/locker-technician/reports?all=true.
    // Bộ lọc trạng thái: khi chọn một trạng thái thì các nhóm còn lại rỗng nên
    // danh sách bên dưới chỉ còn đúng nhóm đó.
    bool statusShown(String status) =>
        _reportStatusFilter == 'ALL' || _reportStatusFilter == status;
    final openReports = statusShown('OPEN')
        ? _reports.where((r) => r['status'] == 'OPEN').toList()
        : <Map<String, dynamic>>[];
    openReports.sort(_compareReportsNewestFirst);
    final inProgressReports = statusShown('IN_PROGRESS')
        ? _reports.where((r) => r['status'] == 'IN_PROGRESS').toList()
        : <Map<String, dynamic>>[];
    inProgressReports.sort(_compareReportsAssignedOrClaimedFirst);
    final resolvedReports = statusShown('RESOLVED')
        ? _reports.where((r) => isReportClosed(r['status'])).toList()
        : <Map<String, dynamic>>[];
    resolvedReports.sort(_compareReportsResolvedFirst);
    // "Tủ tôi phụ trách": phiếu OPEN server định tuyến cho mình + ô lỗi của các tủ đó.
    final routedView = _queueView == 'ROUTED';
    final myLockerIds = _myLockerIds;
    final otherTechLockerIds = {
      for (final l in _lockers)
        if (_asInt(l['id']) != null &&
            l['assignedTechnicianId'] != null &&
            '${l['assignedTechnicianId']}' != _myUserId)
          _asInt(l['id'])!,
    };
    final faults = routedView
        ? _faults
            .where((f) => myLockerIds.contains(_asInt(f['lockerId'])))
            .toList()
        : _faults
            .where((f) => !otherTechLockerIds.contains(_asInt(f['lockerId'])))
            .toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionErrorBanner(const [
            _Section.reports,
            _Section.faults,
            _Section.routed,
            _Section.myLockers,
            _Section.anomalies,
          ]),
          // Sơ đồ xử lý phiếu sự cố tại tủ (F3-G24)
          Align(
            alignment: Alignment.centerRight,
            child: TourAnchor(
              'tech-incidents-process',
              child: ProcessLinkButton(process: 'ltech-incident-report', dense: true),
            ),
          ),
          TourAnchor('tech-incidents-scope', child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildScheduleChip(
                  label: context.l10n.techHomeAllWithCount(_reports.length),
                  selected: !routedView,
                  icon: Icons.public,
                  onTap: () => setState(() => _queueView = 'ALL'),
                ),
                const SizedBox(width: 8),
                _buildScheduleChip(
                  label: context.l10n.techHomeMyLockersWithCount(_routedReports.length),
                  selected: routedView,
                  icon: Icons.assignment_ind_outlined,
                  activeColor: const Color(0xFFD97706),
                  onTap: () => setState(() => _queueView = 'ROUTED'),
                ),
              ],
            ),
          )),
          if (!routedView) ...[
            const SizedBox(height: 8),
            TourAnchor('tech-incidents-status', child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final option in [
                    ('ALL', context.l10n.techHomeFilterAllStatuses, Icons.filter_list),
                    ('OPEN', context.l10n.techHomeFilterUnclaimed, Icons.fiber_new_rounded),
                    ('IN_PROGRESS', context.l10n.techHomeFilterInProgress, Icons.build_circle_outlined),
                    ('RESOLVED', context.l10n.commonDone, Icons.check_circle_outline),
                  ]) ...[
                    _buildScheduleChip(
                      label: option.$1 == 'ALL'
                          ? option.$2
                          : '${option.$2} '
                              '(${_reports.where((r) => r['status'] == option.$1).length})',
                      selected: _reportStatusFilter == option.$1,
                      icon: option.$3,
                      activeColor: switch (option.$1) {
                        'OPEN' => const Color(0xFFDC2626),
                        'IN_PROGRESS' => const Color(0xFFD97706),
                        'RESOLVED' => const Color(0xFF16A34A),
                        _ => opsPrimary,
                      },
                      onTap: () =>
                          setState(() => _reportStatusFilter = option.$1),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            )),
          ],
          const SizedBox(height: 12),
          if (!routedView) TourAnchor('tech-incidents-anomalies', child: _boxAnomaliesSection()),
          if (routedView) ...[
            OpsBanner(
              tone: OpsBannerTone.info,
              icon: Icons.assignment_ind_outlined,
              text: _myLockers.isEmpty
                  ? context.l10n.techHomeNoAssignedLockers
                  : context.l10n.techHomeAssignedLockersBanner(
                      _myLockers.length,
                      _myLockers.map((l) => l['name'] ?? l['code'] ?? '#${l['id']}').join(', '),
                    ),
            ),
            const SizedBox(height: 10),
          ],
          if (faults.isNotEmpty) ...[
            OpsSectionLabel(context.l10n.techHomePhysicalFaultsTitle, icon: Icons.warning_amber_rounded),
            for (final f in faults)
              _tourIf(identical(f, faults.first), (w) => TourAnchor('tech-incidents-first-fault', child: w), Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OpsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber,
                            color: Color(0xFFDC2626),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.techHomeLockerBoxTitle('${f['lockerName'] ?? context.l10n.ordLockerNameUnknown}', '${f['boxNumber']}'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: opsDark,
                              ),
                            ),
                          ),
                          const StatusChip('FAULT'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        f['faultReason'] as String? ?? context.l10n.techHomeUnknownReason,
                        style: const TextStyle(fontSize: 12, color: opsMutedText),
                      ),
                      if ((f['lockerAddress'] ?? '').toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: opsMutedText,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  f['lockerAddress'].toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: opsMutedText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () => _openDirections(f),
                            icon: const Icon(Icons.map_outlined, size: 16, color: opsPrimary),
                            label: Text(context.l10n.commonDirections, style: const TextStyle(color: opsPrimary)),
                          ),
                          // Ô còn phiếu mở ⇒ "Đã sửa" mở luồng nghiệm thu của phiếu.
                          TextButton(
                            onPressed: _asInt(f['boxId']) == null
                                ? null
                                : () => _markFaultFixed(
                                      _asInt(f['boxId'])!,
                                      openReportId: _asInt(f['openReportId']),
                                    ),
                            child: Text(
                              _asInt(f['openReportId']) != null
                                  ? context.l10n.techHomeFixedWithTicket('${f['openReportId']}')
                                  : context.l10n.techHomeFixed,
                              style: const TextStyle(color: Color(0xFF16A34A)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
            const SizedBox(height: 8),
          ],

          // --- Phiếu OPEN định tuyến cho mình (tủ mình phụ trách) ---
          if (routedView) ...[
            if (_routedReports.isNotEmpty) ...[
              OpsSectionLabel(
                context.l10n.techHomeRoutedTicketsTitle(_routedReports.length),
                icon: Icons.assignment_late_outlined,
              ),
              for (final r in _routedReports) _reportCard(r, isQueueView: true),
            ] else if (faults.isEmpty &&
                !_hasError(const [_Section.routed, _Section.faults]))
              OpsEmptyState(
                icon: Icons.check_circle_outline,
                title: context.l10n.techHomeNoRoutedTickets,
                subtitle: context.l10n.techHomeNoRoutedTicketsHint,
              ),
          ],

          // --- Banner tổng quan sự cố toàn hệ thống ---
          if (!routedView && _reports.isNotEmpty) ...[
            TourAnchor('tech-incidents-summary', child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.dashboard_outlined, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.techHomeSystemWideTickets(_reports.length),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (openReports.isNotEmpty)
                              _QueueStatChip(
                                label: context.l10n.techHomeCountUnclaimed(openReports.length),
                                color: const Color(0xFFF59E0B),
                                isSolid: true,
                              ),
                            if (inProgressReports.isNotEmpty)
                              _QueueStatChip(
                                label: context.l10n.techHomeCountInProgress(inProgressReports.length),
                                color: Colors.white,
                              ),
                            if (resolvedReports.isNotEmpty)
                              _QueueStatChip(
                                label: context.l10n.techHomeCountDone(resolvedReports.length),
                                color: const Color(0xFF16A34A),
                                isSolid: true,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],

          // --- Phiếu OPEN: chờ tiếp nhận ---
          if (!routedView && openReports.isNotEmpty) ...[
            if (openReports.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bolt_rounded, color: Color(0xFFD97706), size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.techHomeIncidentsAwaitingTech(openReports.length),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            OpsSectionLabel(context.l10n.techHomeIncidentsAwaitingTitle, icon: Icons.fiber_new_rounded),
            for (final r in openReports) _tourIf(identical(r, openReports.first), (w) => TourAnchor('tech-incidents-first-open', child: w), _reportCard(r, isQueueView: true)),
            const SizedBox(height: 8),
          ],

          // --- Phiếu IN_PROGRESS: KTV khác đang xử lý (tham khảo) ---
          if (!routedView && inProgressReports.isNotEmpty) ...[
            OpsSectionLabel(context.l10n.techHomeBeingHandledTitle, icon: Icons.engineering_outlined),
            for (final r in inProgressReports) _reportCard(r, isQueueView: false),
            const SizedBox(height: 8),
          ],

          // --- Phiếu RESOLVED: đã hoàn tất (lịch sử hệ thống) ---
          if (!routedView && resolvedReports.isNotEmpty) ...[
            OpsSectionLabel(context.l10n.techHomeRecentlyDoneTitle, icon: Icons.check_circle_outline),
            for (final r in resolvedReports) _reportCard(r, isQueueView: false),
            const SizedBox(height: 8),
          ],

          // Chỉ khẳng định "không có sự cố" khi đã tải được dữ liệu thật.
          if (!routedView &&
              _reports.isEmpty &&
              _faults.isEmpty &&
              !_hasError(const [_Section.reports, _Section.faults]))
            OpsEmptyState(
              icon: Icons.check_circle_outline,
              title: context.l10n.techHomeNoIncidents,
              subtitle: context.l10n.techHomeNoIncidentsHint,
            ),
        ],
      ),
    );
  }

  Widget _buildShiftSummary() {
    // Số liệu đếm từ danh sách phiếu thật của KTV (server trả).
    final totalAssigned = _myReports.length;
    final inProgress = _myReports.where((r) => r['status'] == 'IN_PROGRESS').length;
    final resolved = _myReports.where((r) => r['status'] == 'RESOLVED').length;
    final overdue = _myReports
        .where((r) => r['status'] == 'IN_PROGRESS' && _isReportOverdue(r))
        .length;
    final rating = ratingSummary(_ratingAverage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OpsSectionLabel(context.l10n.techHomeShiftOverview, icon: Icons.dashboard_outlined),
        TourAnchor('tech-mine-overview', child: Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: context.l10n.techHomeMetricReceived,
                value: '$totalAssigned',
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _MetricCard(
                label: context.l10n.techHomeMetricInProgress,
                value: '$inProgress',
                icon: Icons.access_time_rounded,
                color: const Color(0xFF2563EB),
                highlight: inProgress > 0,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _MetricCard(
                label: context.l10n.techHomeMetricDone,
                value: '$resolved',
                icon: Icons.check_circle_outline,
                color: const Color(0xFF059669),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _MetricCard(
                label: context.l10n.techHomeMetricSlaOverdue,
                value: '$overdue',
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFDC2626),
                highlight: overdue > 0,
              ),
            ),
          ],
        )),
        const SizedBox(height: 8),
        TourAnchor('tech-mine-rating', child: OpsBanner(
          text: rating != null
              ? context.l10n.techHomeYourRating(rating)
              : context.l10n.techHomeNoCustomerRatings,
          icon: Icons.star_rate_rounded,
          tone: rating != null ? OpsBannerTone.success : OpsBannerTone.info,
        )),
        const SizedBox(height: 10),
        TourAnchor('tech-mine-sla', child: _buildSlaPenaltyCard()),
        const SizedBox(height: 10),
        TourAnchor('tech-mine-procedure', child: OpsBanner(
          text:
              context.l10n.techHomeStandardProcedure,
          icon: Icons.engineering,
          tone: OpsBannerTone.info,
        )),
      ],
    );
  }

  /// Trạng thái chế tài SLA do server tính (`my-performance`): mức, lý do và
  /// số liệu. Không tự suy mức theo ngưỡng cố định ở máy.
  Widget _buildSlaPenaltyCard() {
    final sla = _slaStatus;
    final overdue = sla.overdue ??
        _myReports
            .where((r) => r['status'] == 'IN_PROGRESS' && _isReportOverdue(r))
            .length;
    final inProgress = sla.inProgress ??
        _myReports.where((r) => r['status'] == 'IN_PROGRESS').length;
    final resolved =
        sla.resolved ?? _myReports.where((r) => r['status'] == 'RESOLVED').length;

    Color bg;
    Color border;
    Color textColor;
    IconData icon;
    String title;

    switch (sla.level) {
      case 'RESTRICTED':
        bg = const Color(0xFFFEF2F2);
        border = const Color(0xFFFCA5A5);
        textColor = const Color(0xFF991B1B);
        icon = Icons.block;
        title = context.l10n.techHomeSlaCardRestricted;
      case 'WARNING':
        bg = const Color(0xFFFFFBEB);
        border = const Color(0xFFFDE68A);
        textColor = const Color(0xFF92400E);
        icon = Icons.warning_amber_rounded;
        title = context.l10n.techHomeSlaCardWarning;
      case 'SUSPENDED':
        bg = const Color(0xFF450A0A);
        border = const Color(0xFFDC2626);
        textColor = Colors.white;
        icon = Icons.cancel;
        title = context.l10n.techHomeSlaCardSuspended;
      case 'NORMAL':
        bg = const Color(0xFFF0FDF4);
        border = const Color(0xFFBBF7D0);
        textColor = const Color(0xFF166534);
        icon = Icons.verified_user_outlined;
        title = context.l10n.techHomeSlaCardNormal;
      default:
        bg = const Color(0xFFF8FAFC);
        border = const Color(0xFFE2E8F0);
        textColor = const Color(0xFF475569);
        icon = Icons.help_outline;
        title = context.l10n.techHomeSlaCardUnknown;
    }
    final reason = sla.reason ??
        (sla.known ? null : context.l10n.techHomeSlaPullToReload);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: border.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: textColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: textColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (sla.known)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: textColor.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    sla.label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
            ],
          ),
          if (reason != null) ...[
            const SizedBox(height: 8),
            Text(
              reason,
              style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.9), height: 1.3),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.l10n.techHomeCompletedCount(resolved),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.l10n.techHomeInProgressCount(inProgress),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: overdue > 0
                      ? const Color(0xFFDC2626).withValues(alpha: 0.15)
                      : textColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: overdue > 0 ? Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.4)) : null,
                ),
                child: Text(
                  context.l10n.techHomeSlaOverdueCount(overdue),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: overdue > 0 ? FontWeight.w800 : FontWeight.w600,
                    color: overdue > 0 ? const Color(0xFFDC2626) : textColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _scheduleLifecycleStatus(Map<String, dynamic> s) {
    final explicit = s['lifecycleStatus']?.toString().toUpperCase();
    if (explicit == 'ONGOING' || explicit == 'UPCOMING' || explicit == 'ENDED') {
      return explicit!;
    }
    if (s['active'] == false) return 'ENDED';
    return s['due'] == true ? 'ONGOING' : 'UPCOMING';
  }

  bool _isScheduleDueForMyWork(Map<String, dynamic> s) {
    final lifecycle = _scheduleLifecycleStatus(s);
    if (lifecycle == 'ENDED') return false;
    final awaitingReview = s['awaitingAdminReview'] == true;
    final pendingStatus = s['pendingReportStatus']?.toString().toUpperCase();
    final hasOpenPending = s['pendingReportId'] != null &&
        pendingStatus != 'RESOLVED' &&
        pendingStatus != 'REJECTED' &&
        pendingStatus != 'CLOSED';
    return (s['due'] == true && !awaitingReview) || hasOpenPending;
  }

  int _compareSchedulesNearestFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
    int rank(Map<String, dynamic> s) => switch (_scheduleLifecycleStatus(s)) {
          'ONGOING' => 0,
          'UPCOMING' => 1,
          _ => 2,
        };
    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    final da = parseServerDateTime(a['nextDueAt']);
    final db = parseServerDateTime(b['nextDueAt']);
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return da.compareTo(db);
  }

  Widget _buildMine() {
    final active = _myReports.where((r) => !isReportClosed(r['status'])).toList();
    active.sort(_compareReportsAssignedOrClaimedFirst);
    final myDueSchedules = _schedules
        .where((s) => !_isDroneSchedule(s) && _isScheduleMine(s) && _isScheduleDueForMyWork(s))
        .toList()
      ..sort(_compareSchedulesNearestFirst);
    final done = _myReports.where((r) => isReportClosed(r['status'])).toList();
    done.sort(_compareReportsResolvedFirst);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionErrorBanner(const [
            _Section.mine,
            _Section.schedules,
            _Section.performance,
            _Section.rating,
          ]),
          // 1. Toàn bộ tổng quan ca trực & thống kê KPI của KTV đưa về đây
          _buildShiftSummary(),
          const SizedBox(height: 14),

          if (active.isEmpty && myDueSchedules.isEmpty && done.isEmpty && !_hasError(const [_Section.mine]))
            OpsEmptyState(
              icon: Icons.engineering_outlined,
              title: context.l10n.techHomeNoWorkYet,
              subtitle: context.l10n.techHomeNoWorkYetHint,
            ),

          // 2. Lịch bảo trì định kỳ đến hạn cần làm của KTV
          if (myDueSchedules.isNotEmpty) ...[
            OpsSectionLabel(
              L10n.current.schedDueSchedules(myDueSchedules.length),
              icon: Icons.event_repeat_rounded,
            ),
            for (final s in myDueSchedules) _scheduleCard(s, due: s['due'] == true),
            const SizedBox(height: 12),
          ],

          // 3. Danh sách các phiếu sự cố KTV đang trực tiếp xử lý
          if (active.isNotEmpty) ...[
            OpsSectionLabel(context.l10n.techHomeActiveIncidentsTitle(active.length), icon: Icons.pending_actions_outlined),
            for (final r in active) _tourIf(identical(r, active.first), (w) => TourAnchor('tech-mine-first-report', child: w), _reportCard(r, isQueueView: false, tourMineFirst: identical(r, active.first))),
            const SizedBox(height: 12),
          ],

          // 4. Lịch sử các sự cố đã hoàn thành
          if (done.isNotEmpty) ...[
            OpsSectionLabel(context.l10n.techHomeCompletedHistoryTitle(done.length), icon: Icons.check_circle_outline),
            for (final r in done) _reportCard(r, isQueueView: false),
          ],
        ],
      ),
    );
  }

  // ---- Tab 4: bảo trì định kỳ (preventive) — Dành riêng cho KTV Kiosk ----
  /// Lịch mình phụ trách (KTV phụ trách tủ) hoặc kỳ Admin đang giao mình kiểm tra thay 1 lần.
  bool _isScheduleMine(Map<String, dynamic> s) {
    final me = _myUserId;
    return (me != null &&
            me.isNotEmpty &&
            s['assignedTechnicianId']?.toString() == me) ||
        scheduleIsActiveSubstitute(s);
  }

  Widget _buildSchedules() {
    // KTV Kiosk hiển thị lịch Kiosk đang được phân công + lịch sử các lịch đã từng kiểm tra nhưng nay đã chuyển KTV khác
    final myKioskList = _schedules
        .where((s) => !_isDroneSchedule(s))
        .toList()
      ..sort(_compareSchedulesNearestFirst);

    // Danh sách tủ Kiosk có trong lịch kèm số lượng lịch để lọc theo thiết bị
    final lockerFilterOptions = <String, String>{};
    final lockerFilterCounts = <String, int>{};
    for (final s in myKioskList) {
      final key = '${s['lockerId'] ?? s['lockerCode'] ?? ''}'.trim();
      if (key.isEmpty) continue;
      final name = '${s['lockerName'] ?? ''}'.trim();
      final code = '${s['lockerCode'] ?? ''}'.trim();
      final label = name.isNotEmpty
          ? (code.isNotEmpty ? '$name · $code' : name)
          : (code.isNotEmpty ? code : L10n.current.schedLockerNumber(key));
      lockerFilterOptions.putIfAbsent(key, () => label);
      lockerFilterCounts[key] = (lockerFilterCounts[key] ?? 0) + 1;
    }
    final effectiveLockerFilter =
        _scheduleLockerFilter == 'ALL' || lockerFilterOptions.containsKey(_scheduleLockerFilter)
            ? _scheduleLockerFilter
            : 'ALL';
    final deviceScopedAll = effectiveLockerFilter == 'ALL'
        ? myKioskList
        : myKioskList
            .where((s) => '${s['lockerId'] ?? s['lockerCode'] ?? ''}'.trim() == effectiveLockerFilter)
            .toList();
    // Kỳ được Admin giao kiểm tra thay 1 lần: phần hiển thị riêng, không tính vào lịch theo tủ của mình.
    final substituteList = deviceScopedAll.where(scheduleIsSubstituteView).toList();
    final deviceScopedList =
        deviceScopedAll.where((s) => !scheduleIsSubstituteView(s)).toList();

    final ongoingList = deviceScopedList
        .where((s) => _isScheduleMine(s) && _scheduleLifecycleStatus(s) == 'ONGOING')
        .toList();
    final upcomingList = deviceScopedList
        .where((s) => _isScheduleMine(s) && _scheduleLifecycleStatus(s) == 'UPCOMING')
        .toList();
    final endedList = deviceScopedList
        .where((s) => _isScheduleMine(s) && _scheduleLifecycleStatus(s) == 'ENDED')
        .toList();
    final reassignedList = deviceScopedList
        .where((s) => !_isScheduleMine(s))
        .toList();

    List<Map<String, dynamic>> displayed;
    switch (_scheduleFilter) {
      case 'ONGOING':
        displayed = ongoingList;
        break;
      case 'UPCOMING':
        displayed = upcomingList;
        break;
      case 'ENDED':
        displayed = endedList;
        break;
      case 'REASSIGNED':
        displayed = reassignedList;
        break;
      case 'SUBSTITUTE':
        displayed = substituteList;
        break;
      default:
        displayed = deviceScopedAll;
    }
    final displayedSubstitutes = displayed.where(scheduleIsSubstituteView).toList();
    final displayedGroups = groupSchedulesByDevice(
      displayed.where((s) => !scheduleIsSubstituteView(s)).toList(),
    );

    final tourFirstSchedule = displayedGroups.isNotEmpty
        ? displayedGroups.first.$3.first
        : (displayed.isNotEmpty ? displayed.first : null);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionErrorBanner(const [_Section.schedules]),
          TourAnchor('tech-routine-intro', child: OpsBanner(
            tone: OpsBannerTone.info,
            icon: Icons.event_repeat,
            text: context.l10n.techHomeScheduleIntro,
          )),
          const SizedBox(height: 10),

          // Nhãn phạm vi + bộ lọc theo thiết bị tủ Kiosk
          TourAnchor('tech-routine-scope', child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: opsPrimary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: opsPrimary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: opsPrimary),
                    const SizedBox(width: 6),
                    Text(
                      L10n.current.schedAssignedToYou(deviceScopedAll.length),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: opsPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (lockerFilterOptions.isNotEmpty)
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: effectiveLockerFilter == 'ALL'
                          ? const Color(0xFFCBD5E1)
                          : opsPrimary,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: effectiveLockerFilter,
                      isDense: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'ALL',
                          child: Text(L10n.current.schedAllKiosks(myKioskList.length)),
                        ),
                        for (final entry in lockerFilterOptions.entries)
                          DropdownMenuItem(
                            value: entry.key,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 200),
                              child: Text(
                                '${entry.value} (${lockerFilterCounts[entry.key] ?? 0})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _scheduleLockerFilter = value);
                        }
                      },
                    ),
                  ),
                ),
            ],
          )),
          const SizedBox(height: 8),

          // Bộ lọc theo trạng thái hiệu lực lịch: Tất cả / Đang hiệu lực / Chưa bắt đầu / Đã kết thúc
          TourAnchor('tech-routine-due-filter', child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildScheduleChip(
                  label: L10n.current.schedFilterAll(deviceScopedAll.length),
                  selected: _scheduleFilter == 'ALL',
                  onTap: () => setState(() => _scheduleFilter = 'ALL'),
                ),
                const SizedBox(width: 8),
                _buildScheduleChip(
                  label: L10n.current.schedFilterOngoing(ongoingList.length),
                  selected: _scheduleFilter == 'ONGOING',
                  icon: Icons.verified_outlined,
                  activeColor: const Color(0xFF059669),
                  onTap: () => setState(() => _scheduleFilter = 'ONGOING'),
                ),
                const SizedBox(width: 8),
                _buildScheduleChip(
                  label: L10n.current.schedFilterUpcoming(upcomingList.length),
                  selected: _scheduleFilter == 'UPCOMING',
                  icon: Icons.schedule_outlined,
                  activeColor: const Color(0xFF2563EB),
                  onTap: () => setState(() => _scheduleFilter = 'UPCOMING'),
                ),
                const SizedBox(width: 8),
                _buildScheduleChip(
                  label: L10n.current.schedFilterEnded(endedList.length),
                  selected: _scheduleFilter == 'ENDED',
                  icon: Icons.check_circle_outline,
                  activeColor: const Color(0xFF64748B),
                  onTap: () => setState(() => _scheduleFilter = 'ENDED'),
                ),
                if (substituteList.isNotEmpty || _scheduleFilter == 'SUBSTITUTE') ...[
                  const SizedBox(width: 8),
                  _buildScheduleChip(
                    label: L10n.current.schedFilterSubstitute(substituteList.length),
                    selected: _scheduleFilter == 'SUBSTITUTE',
                    icon: Icons.person_add_alt_1_outlined,
                    activeColor: const Color(0xFFBE123C),
                    onTap: () => setState(() => _scheduleFilter = 'SUBSTITUTE'),
                  ),
                ],
                if (reassignedList.isNotEmpty || _scheduleFilter == 'REASSIGNED') ...[
                  const SizedBox(width: 8),
                  _buildScheduleChip(
                    label: L10n.current.schedFilterReassigned(reassignedList.length),
                    selected: _scheduleFilter == 'REASSIGNED',
                    icon: Icons.swap_horiz_rounded,
                    activeColor: const Color(0xFFD97706),
                    onTap: () => setState(() => _scheduleFilter = 'REASSIGNED'),
                  ),
                ],
              ],
            ),
          )),
          const SizedBox(height: 12),

          if (displayed.isEmpty && !_hasError(const [_Section.schedules]))
            OpsEmptyState(
              icon: Icons.event_available_outlined,
              title: _scheduleFilter == 'ONGOING'
                  ? L10n.current.schedEmptyOngoing
                  : _scheduleFilter == 'UPCOMING'
                      ? L10n.current.schedEmptyUpcoming
                      : _scheduleFilter == 'ENDED'
                          ? L10n.current.schedEmptyEnded
                          : _scheduleFilter == 'REASSIGNED'
                              ? L10n.current.schedEmptyReassigned
                              : _scheduleFilter == 'SUBSTITUTE'
                                  ? L10n.current.schedEmptySubstitute
                                  : context.l10n.techHomeNoAssignedSchedules,
              subtitle: context.l10n.techHomeNoAssignedSchedulesHint,
            )
          else ...[
            // Phần riêng: các kỳ Admin giao kiểm tra thay 1 lần (kỳ quá hạn của KTV khác).
            if (displayedSubstitutes.isNotEmpty) ...[
              TourAnchor(
                'tech-routine-substitute',
                child: ScheduleSubstituteSectionHeader(count: displayedSubstitutes.length),
              ),
              for (final (i, s) in displayedSubstitutes.indexed)
                _scheduleCard(
                  s,
                  due: s['due'] == true,
                  tourFirst: identical(s, tourFirstSchedule),
                  altBg: i.isOdd,
                ),
              const SizedBox(height: 6),
            ],
            // Lịch của mình, nhóm theo từng tủ Kiosk.
            for (final (gi, group) in displayedGroups.indexed) ...[
              _tourIf(
                gi == 0,
                (w) => TourAnchor('tech-routine-device-group', child: w),
                ScheduleDeviceHeader(
                  label: group.$2,
                  count: group.$3.length,
                  icon: Icons.warehouse_outlined,
                ),
              ),
              for (final (i, s) in group.$3.indexed)
                _scheduleCard(
                  s,
                  due: s['due'] == true,
                  tourFirst: identical(s, tourFirstSchedule),
                  altBg: i.isOdd,
                ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    Color activeColor = opsPrimary,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? activeColor : const Color(0xFFE2E8F0),
            width: selected ? 1.2 : 1.0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : const Color(0xFF64748B),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF334155),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tính toán số ngày còn lại đến hạn hoặc quá hạn để KTV nắm bắt thời hạn
  (String, bool) _remainingDaysInfo(dynamic nextDueAtValue) {
    final nextDue = _parseDate(nextDueAtValue);
    if (nextDue == null) return ('', false);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(nextDue.year, nextDue.month, nextDue.day);
    final dayDiff = targetDate.difference(today).inDays;

    if (dayDiff < 0) {
      return (context.l10n.techHomeOverdueByDays(-dayDiff), true);
    } else if (dayDiff == 0) {
      return (context.l10n.techHomeDueToday, true);
    } else if (dayDiff == 1) {
      return (context.l10n.techHomeDueInDays(1), false);
    } else {
      return (context.l10n.techHomeDueInDays(dayDiff), false);
    }
  }

  Widget _scheduleCard(
    Map<String, dynamic> s, {
    required bool due,
    bool tourFirst = false,
    bool altBg = false,
  }) {
    final lockerCode = s['lockerCode'];
    final lockerName = s['lockerName'];
    final targetLabel =
        '${lockerName ?? context.l10n.urdKioskStation}${lockerCode != null ? " ($lockerCode)" : ""}';
    final nextDue = _fmtDate(s['nextDueAt']);
    final endDate = _fmtDate(s['endDate']);
    final id = _asInt(s['id']);
    final rem = _remainingDaysInfo(s['nextDueAt']);
    final lifecycle = _scheduleLifecycleStatus(s);
    final awaitingAdminReview = s['awaitingAdminReview'] == true;
    final pendingReportId = _asInt(s['pendingReportId']);
    final pendingReportStatus = s['pendingReportStatus']?.toString().toUpperCase();
    final pendingClosed = pendingReportStatus == 'RESOLVED' ||
        pendingReportStatus == 'REJECTED' ||
        pendingReportStatus == 'CLOSED';
    final hasOpenPending = pendingReportId != null && !pendingClosed;
    final assignedId = s['assignedTechnicianId']?.toString();
    final assignedToMe = _isScheduleMine(s);
    final isSubstitute = scheduleIsSubstituteView(s);
    final substituteDone = isSubstitute && !scheduleIsActiveSubstitute(s);
    final substitutedAway = scheduleCycleSubstitutedAway(s);
    final isReassigned =
        !isSubstitute && (s['reassignedToOther'] == true || !assignedToMe);
    final newTechName =
        (s['assignedTechnicianName']?.toString().trim().isNotEmpty == true)
            ? s['assignedTechnicianName'].toString().trim()
            : (assignedId != null ? 'KTV #$assignedId' : L10n.current.schedOtherTechnician);
    final lastDone = _fmtDate(s['lastDoneAt']);
    final isRecent = !isReassigned && isRecentSchedule(s);
    final canInspect = !isReassigned &&
        !substituteDone &&
        !substitutedAway &&
        id != null &&
        due &&
        lifecycle == 'ONGOING' &&
        !awaitingAdminReview &&
        !hasOpenPending &&
        (assignedId == null || assignedToMe);
    final deleted = scheduleIsDeleted(s);
    final (lifecycleLabel, lifecycleBg, lifecycleFg, lifecycleBorder) = deleted
        ? (L10n.current.schedDeletedBadge, scheduleDeletedBg, scheduleDeletedFg, scheduleDeletedBorder)
        : isReassigned
        ? (L10n.current.schedReassignedLabel, const Color(0xFFFFFBEB), const Color(0xFFB45309), const Color(0xFFFCD34D))
        : isSubstitute
            ? (
                substituteDone ? L10n.current.schedSubstituteDone : L10n.current.schedSubstituteOnce,
                const Color(0xFFFFF1F2),
                const Color(0xFFBE123C),
                const Color(0xFFFECDD3),
              )
        : substitutedAway
            ? (L10n.current.schedSubstitutedAway, const Color(0xFFFFFBEB), const Color(0xFFB45309), const Color(0xFFFCD34D))
        : switch (lifecycle) {
            'ONGOING' => (L10n.current.schedLifecycleOngoing, const Color(0xFFECFDF5), const Color(0xFF047857), const Color(0xFFA7F3D0)),
            'ENDED' => (L10n.current.schedLifecycleEnded, const Color(0xFFF1F5F9), const Color(0xFF475569), const Color(0xFFCBD5E1)),
            _ => (L10n.current.schedLifecycleUpcoming, const Color(0xFFEFF6FF), const Color(0xFF1D4ED8), const Color(0xFFBFDBFE)),
          };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _tourIf(tourFirst, (w) => TourAnchor('tech-routine-first-card', child: w), Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showScheduleDetailModal(s),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isRecent && !due
                  ? const Color(0xFFFFFDF5)
                  : (altBg ? const Color(0xFFFFF7ED) : Colors.white),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: due
                    ? const Color(0xFFFCA5A5)
                    : (isRecent
                        ? const Color(0xFFFDE68A)
                        : (pendingReportId != null
                            ? const Color(0xFFFED7AA)
                            : (altBg
                                ? const Color(0xFFFED7AA)
                                : const Color(0xFFE2E8F0)))),
                width: due || isRecent || pendingReportId != null ? 1.3 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: due
                      ? const Color(0xFFDC2626).withValues(alpha: 0.06)
                      : (isRecent
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.07)
                          : const Color(0xFF0F172A).withValues(alpha: 0.04)),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hàng 1: Mã phiếu + Tiêu đề + Badge trạng thái
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (id != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'SCH-$id',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: opsDark,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                    ],
                    Expanded(
                      child: Text(
                        '${s['title'] ?? context.l10n.techHomeRoutineScheduleDefault}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: opsDark,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isRecent) const OpsNewBadge(margin: EdgeInsets.only(left: 6)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: lifecycleBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: lifecycleBorder),
                      ),
                      child: Text(
                        lifecycleLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: lifecycleFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Hàng 2: Trạm Tủ Kiosk trong thanh pill trang nhã
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warehouse_outlined, size: 15, color: opsPrimary),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          targetLabel,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),

                // Hàng 3: 2 Thông tin vắn tắt (Hạn tới & Chu kỳ)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (!deleted && !isReassigned && !substituteDone && nextDue != null)
                      _MiniPill(
                        icon: Icons.event_outlined,
                        text: context.l10n.techHomeDueAt(nextDue),
                        color: due ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                      ),
                    if ((isReassigned || substituteDone) && lastDone != null)
                      _MiniPill(
                        icon: Icons.history,
                        text: substituteDone
                            ? L10n.current.schedSubstituteDoneAt(lastDone)
                            : L10n.current.schedLastInspectedByYou(lastDone),
                        color: const Color(0xFF475569),
                      ),
                    if (endDate != null)
                      _MiniPill(
                        icon: Icons.event_busy_outlined,
                        text: L10n.current.schedEndDate(endDate),
                        color: const Color(0xFF64748B),
                      ),
                    if (!isReassigned && !substituteDone && lifecycle != 'ENDED' && rem.$1.isNotEmpty)
                      _MiniPill(
                        icon: Icons.hourglass_bottom_rounded,
                        text: rem.$1,
                        color: (due || rem.$2) ? const Color(0xFFDC2626) : const Color(0xFF2563EB),
                      ),
                    _MiniPill(
                      icon: Icons.sync_rounded,
                      text: (_asInt(s['intervalDays']) ?? 0) <= 0
                          ? context.l10n.techHomeScheduleOneTime
                          : context.l10n.techHomeCycleEveryDays('${s['intervalDays']}'),
                      color: const Color(0xFF475569),
                    ),
                    if (!isReassigned && awaitingAdminReview)
                      _MiniPill(
                        icon: Icons.verified_user_outlined,
                        text: L10n.current.schedAwaitingAdminConfirm,
                        color: Color(0xFF059669),
                      ),
                  ],
                ),

                // Lịch đã bị Admin xoá: thời điểm + lý do (KTV chỉ xem lại lịch sử)
                ScheduleDeletedNotice(schedule: s),

                // Hàng 4: Thông báo đã chuyển KTV khác HOẶC cảnh báo phiếu sự cố
                if (isReassigned) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.swap_horiz_rounded, size: 15, color: Color(0xFFD97706)),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            L10n.current.schedReassignedTo(newTechName),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF92400E),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (isSubstitute || substitutedAway) ...[
                  ScheduleSubstitutionBanner(
                    schedule: s,
                    padding: const EdgeInsets.only(top: 10),
                  ),
                ] else if (pendingReportId != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.report_gmailerrorred_outlined, size: 15, color: Color(0xFFEA580C)),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            context.l10n.techHomeLastFailedBanner(pendingReportId),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFC2410C),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Hàng 5: Nút hành động
                Row(
                  children: [
                    _tourIf(tourFirst, (w) => TourAnchor('tech-routine-first-details', child: w), OutlinedButton.icon(
                      onPressed: () => _showScheduleDetailModal(s),
                      icon: Icon(isReassigned ? Icons.history : Icons.info_outline, size: 14),
                      label: Text(isReassigned ? L10n.current.schedViewHistory : context.l10n.commonDetails),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        visualDensity: VisualDensity.compact,
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    )),
                    const Spacer(),
                    if (isReassigned)
                      Text(
                        L10n.current.schedReassignedBadge,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB45309),
                        ),
                      )
                    else if (hasOpenPending)
                      _tourIf(tourFirst, (w) => TourAnchor('tech-routine-first-ticket', child: w), ElevatedButton.icon(
                        onPressed: () => _openReportById(pendingReportId),
                        icon: const Icon(Icons.assignment_turned_in_outlined, size: 15),
                        label: Text(context.l10n.techHomeHandleTicket(pendingReportId)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: const Color(0xFFEA580C).withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ))
                    else if (canInspect)
                      _tourIf(tourFirst, (w) => TourAnchor('tech-routine-first-inspect', child: w), ElevatedButton.icon(
                        onPressed: () => _showCompleteInspectionSheet(s),
                        icon: const Icon(Icons.fact_check_outlined, size: 15),
                        label: Text(context.l10n.techHomeInspectAction),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          elevation: 1,
                          shadowColor: const Color(0xFF16A34A).withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ))
                    else
                      _tourIf(
                        tourFirst,
                        (w) => TourAnchor('tech-routine-first-inspect', child: w),
                        Text(
                          substitutedAway
                              ? L10n.current.schedOtherTechThisPeriod
                              : substituteDone && !awaitingAdminReview
                                  ? L10n.current.schedSubstituteDone
                                  : awaitingAdminReview
                                      ? L10n.current.schedAwaitingAdminRecord
                                      : lifecycle == 'ENDED'
                                          ? L10n.current.schedLifecycleEnded
                                          : L10n.current.schedNotDue,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }

  /// Modal BottomSheet hiển thị 100% đầy đủ thông tin chi tiết của lịch kiểm tra định kỳ
  void _showScheduleDetailModal(Map<String, dynamic> s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ScheduleDetailModalSheet(
        schedule: s,
        service: _service,
        isMine: _isScheduleMine(s),
        onOpenDirections: _openDirections,
        onOpenReport: _openReportById,
        onStartInspection: _showCompleteInspectionSheet,
      ),
    );
  }

  // Compatibility stub to prevent Flutter Hot Reload lookup failure on in-memory instances
  // ignore: unused_element
  Widget _buildScheduleDetailRow() => const SizedBox.shrink();

  /// Mở sheet đánh giá checklist; xong thì báo kết quả server suy ra (ĐẠT dời
  /// hạn / KHÔNG ĐẠT kèm phiếu vừa mở) rồi tải lại.
  Future<void> _showCompleteInspectionSheet(Map<String, dynamic> s) async {
    final id = _asInt(s['id']);
    if (id == null) return;
    // Trang đang mở đúng tủ của lịch ⇒ dùng luôn danh sách ô để chọn ô hỏng.
    final cells = _selectedLockerId != null &&
            _selectedLockerId == _asInt(s['lockerId'])
        ? (_layout?['cells'] as List?)?.cast<Map<String, dynamic>>()
        : null;
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CompleteInspectionSheet(
        schedule: s,
        service: _service,
        lockerCells: cells,
      ),
    );
    if (result == null || !mounted) return;
    final pendingReportId = _asInt(result['pendingReportId']);
    final failed = result['lastResult'] == 'FAILED' || pendingReportId != null;
    final nextDue = _fmtDate(result['nextDueAt']);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            failed ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
        duration: Duration(seconds: pendingReportId != null ? 6 : 4),
        content: Text(
          pendingReportId != null
              ? context.l10n.techHomeInspectionFailedTicket(pendingReportId)
              : failed
                  ? context.l10n.techHomeInspectionFailedRecorded('${s['title'] ?? context.l10n.techHomeKioskLocker}')
                  : nextDue != null && result['active'] != false
                      ? context.l10n.techHomeInspectionPassedNextDue('${s['title'] ?? context.l10n.techHomeKioskLocker}', nextDue)
                      : context.l10n.techHomeInspectionPassedRecorded('${s['title'] ?? context.l10n.techHomeKioskLocker}'),
        ),
        action: pendingReportId == null
            ? null
            : SnackBarAction(
                label: context.l10n.techHomeViewWork,
                textColor: Colors.white,
                onPressed: () => _tabs.animateTo(2),
              ),
      ),
    );
    await _load();
  }

  String? _fmtDate(dynamic value) {
    final d = _parseDate(value);
    if (d == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  String? _fmtDateTime(dynamic value) {
    final d = _parseDate(value);
    if (d == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}:${two(d.second)} ${two(d.day)}/${two(d.month)}/${d.year}';
  }

  bool _isDroneSchedule(Map<String, dynamic> s) {
    if (s['droneUnitId'] != null || s['droneCode'] != null) return true;
    // Lịch gắn tủ (kể cả kiểm tra bãi đáp) là việc của KTV tủ.
    if (s['lockerId'] != null) return false;
    final t = (s['title'] ?? '').toString().toLowerCase();
    final lc = (s['lockerCode'] ?? '').toString().toLowerCase();
    final ln = (s['lockerName'] ?? '').toString().toLowerCase();
    final dc = (s['droneCode'] ?? '').toString().toLowerCase();
    if (dc.isNotEmpty) return true;
    return t.contains('drone') ||
        t.contains('cánh') ||
        t.contains('bãi đáp') ||
        t.contains('marker') ||
        t.contains('pin ') ||
        t.contains('pin drone') ||
        t.contains('hiệu chuẩn') ||
        t.contains('bay') ||
        lc.contains('drone') ||
        ln.contains('drone');
  }

  bool _isDroneReport(Map<String, dynamic> r) {
    if (r['droneUnitId'] != null) return true;
    // Server đã phân loại (BOX/DRONE/LANDING_PAD/LOCKER) ⇒ tin `category`;
    // phiếu bãi đáp là việc của KTV tủ. Đoán theo chữ chỉ cho response cũ.
    final category = r['category']?.toString();
    if (category != null && category.isNotEmpty) return category == 'DRONE';
    final t = (r['title'] ?? '').toString().toLowerCase();
    final d = (r['description'] ?? '').toString().toLowerCase();
    final ct = (r['cellType'] ?? '').toString().toUpperCase();
    final lc = (r['lockerCode'] ?? '').toString().toLowerCase();
    final ln = (r['lockerName'] ?? '').toString().toLowerCase();
    final boxNum = (r['boxNumber'] ?? '').toString().toLowerCase();

    if (ct == 'DRONE') return true;
    if (t.contains('drone') ||
        d.contains('drone') ||
        lc.contains('drone') ||
        ln.contains('drone') ||
        boxNum.contains('drone')) {
      return true;
    }
    if (t.contains('đội bay') ||
        d.contains('đội bay') ||
        t.contains('flight team') ||
        d.contains('flight team') ||
        t.contains('pin drone') ||
        d.contains('pin drone')) {
      return true;
    }
    if (t.contains('gãy càng') ||
        d.contains('gãy càng') ||
        t.contains('mất thăng bằng') ||
        d.contains('mất thăng bằng')) {
      return true;
    }
    if (t.contains('hạ cánh') ||
        d.contains('hạ cánh') ||
        t.contains('bãi đáp') ||
        d.contains('bãi đáp') ||
        t.contains('landing pad') ||
        d.contains('landing pad')) {
      return true;
    }
    return false;
  }

  bool _isDroneFault(Map<String, dynamic> f) {
    final ct = (f['cellType'] ?? '').toString().toUpperCase();
    final r = (f['faultReason'] ?? '').toString().toLowerCase();
    final ln = (f['lockerName'] ?? '').toString().toLowerCase();
    return ct == 'DRONE' ||
        r.contains('drone') ||
        r.contains('bãi đáp') ||
        r.contains('landing pad') ||
        ln.contains('drone');
  }

  bool _isDroneAnomaly(Map<String, dynamic> a) {
    final ct = (a['cellType'] ?? '').toString().toUpperCase();
    final ln = (a['lockerName'] ?? '').toString().toLowerCase();
    return ct == 'DRONE' || ln.contains('drone');
  }

  /// Hạn xử lý của phiếu: `slaDueAt` server tính (đã gồm gia hạn); thiếu thì
  /// `createdAt + slaHours` của server. Không đoán số giờ SLA ở máy.
  DateTime? _getEffectiveDueAt(Map<String, dynamic> r) {
    final dueAt = _parseDate(r['slaDueAt']);
    if (dueAt != null) return dueAt;
    final slaHours = (r['slaHours'] as num?)?.toInt();
    final created = _parseDate(r['createdAt']);
    if (created != null && slaHours != null) {
      return created.add(Duration(hours: slaHours));
    }
    return null;
  }

  bool _isReportOverdue(Map<String, dynamic> r) {
    if (isReportClosed(r['status'])) return false;
    final effectiveDue = _getEffectiveDueAt(r);
    if (effectiveDue != null) {
      return DateTime.now().isAfter(effectiveDue);
    }
    return r['overdue'] == true;
  }

  SlaExtensionPolicy _slaPolicy(Map<String, dynamic> r) =>
      SlaExtensionPolicy.fromReport(r, myUserId: _myUserId);

  /// Sheet gia hạn SLA (CONTRACTS §4): gửi `{hours, reason}`, lỗi hiện ngay
  /// trong sheet theo mã server; thành công ⇒ báo hạn mới và tải lại phiếu.
  Future<void> _openExtendSlaSheet(Map<String, dynamic> r) async {
    final reportId = _asInt(r['id']);
    if (reportId == null) return;
    final policy = _slaPolicy(r);
    if (!policy.visible) {
      _showInfo(context.l10n.techHomeSlaExtendAssigneeOnly);
      return;
    }
    if (policy.limitReached) {
      _showErrorText(
        context.l10n.techHomeSlaExtendLimitReached(reportId, '${policy.used}', '${policy.max}'),
      );
      return;
    }
    final updated = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ExtendSlaSheet(
        report: r,
        service: _service,
        currentDue: _getEffectiveDueAt(r),
        policy: policy,
      ),
    );
    if (updated == null || !mounted) return;
    final newDue = _parseDate(updated['slaDueAt']);
    final usage = SlaExtensionPolicy.fromReport(updated, myUserId: _myUserId)
        .usageLabel;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF059669),
        content: Text(
          '${newDue != null ? context.l10n.techHomeSlaExtendedNewDue(reportId, _formatFullDateTime(newDue)) : context.l10n.techHomeSlaExtended(reportId)}'
          '${usage != null ? ' ($usage)' : ''}.',
        ),
      ),
    );
    AppEventBus.instance.emit(ReportUpdatedEvent(reportId: reportId.toString()));
    await _load();
  }

  /// KTV đang giữ phiếu trả phiếu về hàng chờ (bắt buộc lý do).
  Future<void> _releaseReportFlow(Map<String, dynamic> r) async {
    final reportId = _asInt(r['id']);
    if (reportId == null) return;
    final reasonCtrl = TextEditingController();
    var sending = false;
    String? error;
    final released = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ControllerDisposer(
        controllers: [reasonCtrl],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(context.l10n.techHomeReleaseTicketTitle(reportId)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.techHomeReleaseTicketHint,
                  style: const TextStyle(fontSize: 12.5, color: opsMutedText),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  enabled: !sending,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: context.l10n.techHomeReleaseReasonLabel,
                    hintText: context.l10n.techHomeReleaseReasonHint,
                    errorText: error,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: sending ? null : () => Navigator.pop(ctx, false),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF64748B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: sending
                    ? null
                    : () async {
                        final reason = reasonCtrl.text.trim();
                        if (reason.isEmpty) {
                          setLocal(() => error = context.l10n.techHomeReleaseReasonRequired);
                          return;
                        }
                        setLocal(() {
                          sending = true;
                          error = null;
                        });
                        try {
                          await _service.releaseReport(reportId, reason: reason);
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          if (ctx.mounted) {
                            setLocal(() {
                              sending = false;
                              error = LockerOpsService.errorMessage(e);
                            });
                          }
                        }
                      },
                child: Text(sending ? context.l10n.commonSending : context.l10n.techHomeReleaseTicketAction),
              ),
            ],
          ),
        ),
      ),
    );
    if (released != true || !mounted) return;
    _showInfo(context.l10n.techHomeTicketReleased(reportId));
    AppEventBus.instance.emit(ReportUpdatedEvent(reportId: reportId.toString()));
    await _load();
  }

  /// KTV tới kiểm tra thấy không đúng như người báo mô tả: đóng phiếu (REJECTED)
  /// kèm phản hồi gửi người báo; ô trở lại hoạt động, khách lấy đồ được.
  Future<void> _rejectReportFlow(Map<String, dynamic> r) async {
    final reportId = _asInt(r['id']);
    if (reportId == null) return;
    final feedbackCtrl = TextEditingController();
    final photos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
    var sending = false;
    String? feedbackError;
    String? photoError;
    String? submitError;
    final rejected = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ControllerDisposer(
        controllers: [feedbackCtrl, photos],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(context.l10n.techHomeRejectIncidentTitle(reportId)),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.techHomeRejectIncidentHint,
                      style: const TextStyle(fontSize: 12.5, color: opsMutedText),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: feedbackCtrl,
                      enabled: !sending,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 1000,
                      onChanged: (_) {
                        if (feedbackError != null) {
                          setLocal(() => feedbackError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: context.l10n.techHomeReporterFeedbackLabel,
                        hintText: context.l10n.techHomeReporterFeedbackHint,
                        errorText: feedbackError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        text: '${context.l10n.techHomeRejectPhotosLabel} ',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: opsDark,
                        ),
                        children: [
                          TextSpan(
                            text: '(${context.l10n.techHomeRequiredBadge})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListenableBuilder(
                      listenable: photos,
                      builder: (_, __) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhotoPickerField(
                            controller: photos,
                            enabled: !sending,
                            thumbSize: 72,
                            accentColor: const Color(0xFF475569),
                            addLabel: context.l10n.rfTakePhoto,
                            helperText: context.l10n.photoMax(photos.maxPhotos),
                          ),
                          if (photoError != null && photos.isEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              photoError!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFDC2626),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (submitError != null) ...[
                      const SizedBox(height: 8),
                      OpsBanner(
                        tone: OpsBannerTone.danger,
                        icon: Icons.error_outline,
                        text: submitError!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: sending ? null : () => Navigator.pop(ctx, false),
                child: Text(context.l10n.commonCancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF475569),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: sending
                    ? null
                    : () async {
                        final feedback = feedbackCtrl.text.trim();
                        final missingFeedback = feedback.isEmpty;
                        final missingPhoto = photos.isEmpty;
                        if (missingFeedback || missingPhoto) {
                          setLocal(() {
                            feedbackError = missingFeedback
                                ? context.l10n.techHomeReporterFeedbackRequired
                                : null;
                            photoError = missingPhoto
                                ? context.l10n.techHomeScenePhotoRequired
                                : null;
                          });
                          return;
                        }
                        setLocal(() {
                          sending = true;
                          feedbackError = null;
                          photoError = null;
                          submitError = null;
                        });
                        try {
                          final attachments = await photos.uploadAll();
                          await _service.rejectReport(
                            reportId,
                            feedback: feedback,
                            attachments: attachments,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          if (ctx.mounted) {
                            setLocal(() {
                              sending = false;
                              submitError = LockerOpsService.errorMessage(e);
                            });
                          }
                        }
                      },
                child: ListenableBuilder(
                  listenable: photos,
                  builder: (_, __) => Text(
                    sending
                        ? (photos.isUploading
                            ? context.l10n.ordUploadingPhotos
                            : context.l10n.commonSending)
                        : context.l10n.techHomeCloseAndReply,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (rejected != true || !mounted) return;
    _showInfo(context.l10n.techHomeTicketRejectedDone(reportId));
    AppEventBus.instance.emit(ReportUpdatedEvent(reportId: reportId.toString()));
    final lockerId = _asInt(r['lockerId']);
    if (lockerId != null) {
      AppEventBus.instance.emit(LockerLayoutUpdatedEvent(lockerId: lockerId.toString()));
    }
    await _load();
  }

  // ---- Tab 5: thiết bị IoT (bộ điều khiển gắn trên tủ) ----
  Widget _buildIotDevices() {
    final error = _errors[_Section.devices];
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RetryBanner(
                message: context.l10n.techHomeDevicesLoadFailed(error),
                onRetry: _loading ? null : _load,
              ),
            ),
          OpsSectionLabel(
            context.l10n.techHomeIotDevices,
            icon: Icons.device_hub_outlined,
          ),
          if (_devices.isEmpty && error == null)
            OpsEmptyState(
              icon: Icons.device_hub_outlined,
              title: context.l10n.techHomeNoDevices,
              subtitle: context.l10n.techHomeNoDevicesHint,
            )
          else
            for (final device in _devices)
              _tourIf(identical(device, _devices.first), (w) => TourAnchor('tech-iot-first-device', child: w), Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OpsCard(
                  onTap: () => _deviceSheet(device),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _deviceStatusColor(device['status'] as String?)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.router_outlined,
                          color: _deviceStatusColor(device['status'] as String?),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${device['deviceId'] ?? device['name'] ?? context.l10n.techHomeDeviceNumber('${device['id']}')}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: opsDark,
                              ),
                            ),
                            if (deviceLockerLabel(device) != null)
                              Text(
                                deviceLockerLabel(device)!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: opsMutedText,
                                ),
                              ),
                            Text(
                              device['lastSeenAt'] != null
                                  ? context.l10n.techHomeLastSignal(fmtDateTime(device['lastSeenAt']))
                                  : context.l10n.techHomeNoSignalYet,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: opsMutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _DeviceStatusBadge(device['status'] as String?),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 8),
          TourAnchor('tech-iot-hint', child: OpsBanner(
            tone: OpsBannerTone.info,
            icon: Icons.touch_app_outlined,
            text:
                context.l10n.techHomeDevicesHint,
          )),
        ],
      ),
    );
  }

  /// Bottom sheet chi tiết + nhật ký + điều khiển (khởi động lại / đánh dấu
  /// mất kết nối) cho một thiết bị IoT.
  Future<void> _deviceSheet(Map<String, dynamic> device) async {
    final id = _asInt(device['id']);
    if (id == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => _IotDeviceSheet(deviceId: id, service: _service),
    );
    if (mounted) await _load();
  }

  Color _deviceStatusColor(String? status) => switch (status) {
        'ONLINE' => const Color(0xFF16A34A),
        'OFFLINE' => const Color(0xFF6B7280),
        'ERROR' => const Color(0xFFEA580C),
        _ => opsMutedText,
      };

  (String, List<String>) _extractUserPhotosAndClean(
    dynamic desc,
    dynamic photoField,
  ) {
    final rawDesc = (desc ?? '').toString();
    final urls = <String>[];

    if (photoField is List) {
      for (final item in photoField) {
        final s = item?.toString().trim() ?? '';
        if (s.startsWith('http') && !urls.contains(s)) urls.add(s);
      }
    } else if (photoField is String && photoField.trim().startsWith('http')) {
      urls.add(photoField.trim());
    }

    final urlRegex = RegExp(r'https?://[^\s)\]"]+');
    for (final m in urlRegex.allMatches(rawDesc)) {
      var u = m.group(0)!;
      u = u.replaceAll(RegExp(r'[,.;:]$'), '');
      if (!urls.contains(u)) urls.add(u);
    }

    var cleaned = rawDesc
        .replaceAll(
          RegExp(r'\n*Ảnh minh chứng.*$', multiLine: true, caseSensitive: false),
          '',
        )
        .replaceAll(urlRegex, '')
        .trim();

    return (cleaned, urls);
  }

  /// Nhãn phụ của phiếu: loại tài sản, chặn cả tủ, sinh từ lịch định kỳ,
  /// định tuyến cho tủ mình phụ trách.
  List<Widget> _ticketBadges(Map<String, dynamic> r) {
    final category = r['category']?.toString();
    final scheduleId = _asInt(r['scheduleId']);
    final routedToMe = r['status'] == 'OPEN' &&
        _myUserId != null &&
        r['routedToUserId']?.toString() == _myUserId;
    return [
      if (category == 'LANDING_PAD')
        _MiniPill(
          icon: LucideIcons.drone,
          text: context.l10n.techHomeLandingPadPill,
          color: const Color(0xFF7C3AED),
        ),
      if (category == 'LOCKER')
        _MiniPill(
          icon: Icons.warehouse_outlined,
          text: context.l10n.techHomeLockerLevelPill,
          color: const Color(0xFF0369A1),
        ),
      if (r['blocksLocker'] == true)
        _MiniPill(
          icon: Icons.block,
          text: context.l10n.techHomeBlocksLockerPill,
          color: const Color(0xFFDC2626),
        ),
      if (scheduleId != null)
        _MiniPill(
          icon: Icons.event_repeat,
          text: context.l10n.techHomeFromRoutineInspection(scheduleId),
          color: const Color(0xFF0284C7),
          onTap: () => _openScheduleById(scheduleId),
        ),
      if (routedToMe)
        _MiniPill(
          icon: Icons.assignment_ind_outlined,
          text: context.l10n.techHomeYourLocker,
          color: const Color(0xFFD97706),
        ),
    ];
  }

  Widget _reportCard(Map<String, dynamic> r, {bool isQueueView = false, bool tourMineFirst = false}) {
    final status = r['status'] as String? ?? '';
    // Kiểm tra phiếu có đang được assign cho chính KTV này không
    final isAssignedToMe = _isAssignedToMe(r);
    final lockerLabel = r['lockerName'] ?? context.l10n.ordLockerNameUnknown;
    final boxLabel = r['boxNumber'] ?? r['boxId'];
    final createdAt = _parseDate(r['createdAt']);
    final (_, userPhotos) = _extractUserPhotosAndClean(
      r['description'],
      r['photoUrls'] ?? r['photos'],
    );
    final isNew = status == 'OPEN';
    final attachments = [
      ...userPhotos.map((u) => ReportAttachment(
            url: u,
            stage: ReportStage.report,
            createdAt: createdAt,
          )),
      ...ReportAttachment.listFrom(r['attachments']),
    ];
    final hasInspection =
        attachments.any((a) => a.stage == ReportStage.inspection);

    final extHours = (r['slaExtendedHours'] as num? ?? 0).toInt();
    final isExtended = extHours > 0;
    final effectiveDue = _getEffectiveDueAt(r);
    final isOverdue = _isReportOverdue(r);
    final slaPolicy = _slaPolicy(r);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showReportDetailModal(r),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isNew
                  ? const Color(0xFFFFFDF5)
                  : isOverdue
                      ? const Color(0xFFFFFBFB)
                      : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isNew
                    ? const Color(0xFFFDE68A)
                    : isOverdue
                        ? const Color(0xFFFECACA)
                        : const Color(0xFFE2E8F0),
                width: isOverdue || isNew ? 1.3 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isOverdue
                      ? const Color(0xFFDC2626).withValues(alpha: 0.07)
                      : (isNew
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.07)
                          : const Color(0xFF0F172A).withValues(alpha: 0.04)),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Tiêu đề + SLA đếm ngược + Trạng thái
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFF0F172A).withValues(alpha: 0.12)),
                      ),
                      child: Text(
                        'RPT-${r['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: Color(0xFF1E293B),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (isNew) const OpsNewBadge(margin: EdgeInsets.only(left: 6)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${r['title'] ?? ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: opsDark,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    _SlaCountdownBadge(
                      dueAt: effectiveDue,
                      createdAt: createdAt,
                      slaHours: (r['slaHours'] as num?)?.toInt(),
                      status: status,
                      isExtended: isExtended,
                      extendedHours: extHours,
                    ),
                    const SizedBox(width: 6),
                    StatusChip(status),
                  ],
                ),
                const SizedBox(height: 10),

                // 2. Dòng thông tin cốt lõi (Vị trí tủ, thời gian, số ảnh, gia hạn)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.warehouse_outlined, size: 13.5, color: opsPrimary),
                          const SizedBox(width: 5),
                          Text(
                            boxLabel != null
                                ? context.l10n.techHomeLockerBoxShort('$lockerLabel', '$boxLabel')
                                : '$lockerLabel',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (createdAt != null) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF64748B)),
                          const SizedBox(width: 3.5),
                          Text(
                            _formatCompactDateTime(createdAt),
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                    if (attachments.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.photo_library_outlined, size: 12, color: Color(0xFF64748B)),
                            const SizedBox(width: 3.5),
                            Text(
                              context.l10n.crPhotoCount(attachments.length),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (isExtended) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          slaPolicy.max != null
                              ? '+$extHours h SLA · ${slaPolicy.used ?? 0}/${slaPolicy.max}'
                              : '+$extHours h SLA',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                    ..._ticketBadges(r),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // 3. Thanh thao tác nhanh và nút bấm chính
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    // Nút Chỉ đường
                    InkWell(
                      onTap: () => _openDirections(r),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: opsPrimary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.near_me_outlined, size: 13.5, color: opsPrimary),
                            const SizedBox(width: 4),
                            Text(
                              context.l10n.commonDirections,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: opsPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Nhóm hành động — dùng Wrap để tránh overflow khi card hẹp
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Nút nhận việc nếu OPEN
                        if ((isQueueView || status == 'OPEN') && status == 'OPEN')
                          ElevatedButton.icon(
                            onPressed: () async {
                              final success = await _run(
                                () => _service.claimReport(r['id'] as int),
                                context.l10n.techHomeClaimSuccess,
                              );
                              if (success && mounted) {
                                _tabs.animateTo(2);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shadowColor: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.pan_tool_alt_rounded, size: 13.5),
                            label: Text(
                              context.l10n.techHomeClaimAction,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
                            ),
                          ),
                        // Nút gia hạn, nghiệm thu & hoàn tất nếu IN_PROGRESS của KTV
                        if (!isQueueView && status == 'IN_PROGRESS' && isAssignedToMe) ...[
                          // Nút gia hạn SLA nhanh — chỉ người được giao, còn lượt.
                          if (slaPolicy.visible)
                            _tourIf(tourMineFirst, (w) => TourAnchor('tech-mine-first-extend', child: w), InkWell(
                              onTap: slaPolicy.canExtend
                                  ? () => _openExtendSlaSheet(r)
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: slaPolicy.canExtend
                                      ? const Color(0xFFFFFBEB)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: slaPolicy.canExtend
                                        ? const Color(0xFFFDE68A)
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.more_time_rounded,
                                      size: 13,
                                      color: slaPolicy.canExtend
                                          ? const Color(0xFFD97706)
                                          : opsMutedText,
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      slaPolicy.canExtend ? context.l10n.ordExtend : context.l10n.techHomeNoExtensionsLeft,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: slaPolicy.canExtend
                                            ? const Color(0xFFD97706)
                                            : opsMutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                          if (!isStorageRetrievalTicket(r))
                          _tourIf(tourMineFirst, (w) => TourAnchor('tech-mine-first-inspection', child: w), InkWell(
                            onTap: () => _inspectionFlow(r),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    hasInspection ? Icons.fact_check : Icons.add_a_photo_outlined,
                                    size: 13,
                                    color: const Color(0xFFB45309),
                                  ),
                                  const SizedBox(width: 3.5),
                                  Text(
                                    hasInspection ? context.l10n.techHomeAddPhotosShort : context.l10n.commonConfirm,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                          _tourIf(tourMineFirst, (w) => TourAnchor('tech-mine-first-done', child: w), ElevatedButton.icon(
                            onPressed: () => _confirmResolveReport(r),
                            icon: Icon(
                              isStorageRetrievalTicket(r) ? Icons.inventory_2_outlined : Icons.check,
                              size: 13.5,
                            ),
                            label: Text(
                              !isStorageRetrievalTicket(r)
                                  ? context.l10n.commonDone
                                  : r['retrievedAt'] == null
                                  ? context.l10n.storageActionRetrieve
                                  : context.l10n.storageActionDeliver,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shadowColor: const Color(0xFF16A34A).withValues(alpha: 0.3),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                          )),
                        ],
                        const Icon(Icons.chevron_right, size: 17, color: Color(0xFF94A3B8)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Modal BottomSheet hiển thị toàn bộ 100% thông tin chi tiết của phiếu sự cố
  /// Phiếu đang mở ở bảng chi tiết — để làm mới khi người khác đổi phiếu đó.
  int? _openReportSheetId;
  BuildContext? _openReportSheetContext;
  String? _openReportSheetSignature;
  int _reportSheetToken = 0;
  Timer? _reportSheetDebounce;

  /// Các trường quyết định thao tác được trên phiếu (trạng thái, người nhận,
  /// gia hạn, lần cập nhật).
  static String _reportSignature(Map<String, dynamic> r) => [
    r['status'],
    r['assignedToUserId'],
    r['slaExtendedHours'],
    r['updatedAt'],
    r['resolvedAt'],
  ].join('|');

  void _scheduleOpenReportRefresh() {
    _reportSheetDebounce?.cancel();
    _reportSheetDebounce = Timer(
      const Duration(milliseconds: 800),
      _refreshOpenReportSheet,
    );
  }

  /// Phiếu đang mở vừa bị đổi (KTV khác nhận, admin giao lại, khách thêm
  /// ảnh/huỷ…) ⇒ mở lại bảng chi tiết bằng dữ liệu mới. Đang mở hộp thoại con
  /// (xác nhận xử lý, gia hạn…) thì để yên — server vẫn kiểm khi gửi.
  Future<void> _refreshOpenReportSheet() async {
    final id = _openReportSheetId;
    if (id == null || !mounted) return;
    Map<String, dynamic> fresh;
    try {
      fresh = await _service.getMaintenanceReport(id);
    } catch (_) {
      return;
    }
    final sheetContext = _openReportSheetContext;
    if (!mounted ||
        fresh.isEmpty ||
        _openReportSheetId != id ||
        sheetContext == null ||
        !sheetContext.mounted ||
        _reportSignature(fresh) == _openReportSheetSignature) {
      return;
    }
    if (ModalRoute.of(sheetContext)?.isCurrent != true) return;
    Navigator.of(sheetContext).pop();
    _showReportDetailModal(fresh);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.techHomeTicketJustUpdated('$id'))),
      );
  }

  void _showReportDetailModal(Map<String, dynamic> r) {
    final status = r['status'] as String? ?? '';
    final assignedToMe = _isAssignedToMe(r);
    final lockerLabel = r['lockerName'] ?? context.l10n.ordLockerNameUnknown;
    final boxLabel = r['boxNumber'] ?? r['boxId'];
    final createdAt = _parseDate(r['createdAt']);
    final ageLabel = createdAt == null ? null : _ageLabel(createdAt);
    final (cleanedDesc, userPhotos) = _extractUserPhotosAndClean(
      r['description'],
      r['photoUrls'] ?? r['photos'],
    );
    final attachments = [
      ...userPhotos.map((u) => ReportAttachment(
            url: u,
            stage: ReportStage.report,
            createdAt: createdAt,
          )),
      ...ReportAttachment.listFrom(r['attachments']),
    ];
    final reporterName = (r['reporterName'] ?? '').toString().trim();
    final reporterPhone = (r['reporterPhone'] ?? '').toString().trim();
    final lockerAddress = (r['lockerAddress'] ?? '').toString().trim();
    final overdue = _isReportOverdue(r);
    final extHours = (r['slaExtendedHours'] as num? ?? 0).toInt();
    final isExtended = extHours > 0;
    final effectiveDue = _getEffectiveDueAt(r);
    final slaPolicy = _slaPolicy(r);
    final userReportPhotos = attachments
        .where((a) => a.stage == ReportStage.report)
        .toList();

    final sheetToken = ++_reportSheetToken;
    _openReportSheetId = _asInt(r['id']);
    _openReportSheetSignature = _reportSignature(r);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        _openReportSheetContext = ctx;
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.88,
          child: Column(
            children: [
                // Drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                TourAnchor('tech-report-sheet-head', child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'RPT-${r['id']} · ${r['title'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: opsDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusChip(status),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isStorageRetrievalTicket(r)
                                  ? context.l10n.storageRecordTitle
                                  : context.l10n.urdRecordTitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                )),
                const Divider(height: 1),
                // Scrollable body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badges row
                        TourAnchor('tech-report-sheet-badges', child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (_asInt(r['scheduleId']) != null)
                              _MiniPill(
                                icon: Icons.event_repeat,
                                text: context.l10n.techHomeFromRoutineInspection(
                                  _asInt(r['scheduleId'])!,
                                ),
                                color: const Color(0xFF0284C7),
                                onTap: () {
                                  final sid = _asInt(r['scheduleId'])!;
                                  Navigator.pop(ctx);
                                  _openScheduleById(sid);
                                },
                              ),
                            _SlaCountdownBadge(
                              dueAt: effectiveDue,
                              createdAt: createdAt,
                              slaHours: (r['slaHours'] as num?)?.toInt(),
                              status: status,
                              isExtended: isExtended,
                              extendedHours: extHours,
                            ),
                            if (isExtended && !overdue)
                              _MiniPill(
                                icon: Icons.more_time,
                                text: '${context.l10n.techHomeSlaExtendedHours(extHours)}'
                                    '${slaPolicy.usageLabel != null ? ' · ${slaPolicy.usageLabel}' : ''}',
                                color: const Color(0xFFD97706),
                              ),
                            if (isExtended && overdue)
                              _MiniPill(
                                icon: Icons.warning_amber_rounded,
                                text: context.l10n.techHomeOverdueAfterExtension(extHours),
                                color: const Color(0xFFDC2626),
                              ),
                            if (!isExtended && overdue)
                              _MiniPill(
                                icon: Icons.warning_amber_rounded,
                                text: context.l10n.techHomeSlaOverdueBadge,
                                color: const Color(0xFFDC2626),
                              ),
                            if (ageLabel != null)
                              _MiniPill(
                                icon: Icons.schedule,
                                text: ageLabel,
                                color: overdue
                                    ? const Color(0xFFDC2626)
                                    : _slaColor(effectiveDue),
                              ),
                            if (r['assignedToUserId'] != null)
                              _MiniPill(
                                icon: Icons.engineering_outlined,
                                text: assignedToMe
                                    ? context.l10n.techHomeAssigneeYou(_assigneeLabel(r))
                                    : _assigneeLabel(r),
                              ),
                            if (createdAt != null)
                              _MiniPill(
                                icon: Icons.access_time,
                                text: context.l10n.urdCreatedAt(_formatFullDateTime(createdAt)),
                              ),
                            if (effectiveDue != null)
                              _MiniPill(
                                icon: Icons.timelapse,
                                text: context.l10n.techHomeSlaDueAt(_formatFullDateTime(effectiveDue)),
                                color: overdue ? const Color(0xFFDC2626) : const Color(0xFF2563EB),
                              ),
                            if (isExtended && (r['slaExtensionReason'] ?? '').toString().trim().isNotEmpty)
                              _MiniPill(
                                icon: Icons.comment_outlined,
                                text: context.l10n.techHomeExtensionReason('${r['slaExtensionReason']}'),
                                color: const Color(0xFF92400E),
                              ),
                            ..._ticketBadges(r),
                          ],
                        )),
                        const SizedBox(height: 16),

                        // Location & Locker card
                        TourAnchor('tech-report-sheet-location', child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.inventory_2_outlined, size: 16, color: opsPrimary),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      boxLabel != null
                                          ? context.l10n.techHomeLockerBoxTitle('$lockerLabel', '$boxLabel')
                                          : '$lockerLabel',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: opsDark),
                                    ),
                                  ),
                                ],
                              ),
                            if (lockerAddress.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 15, color: opsMutedText),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      lockerAddress,
                                      style: const TextStyle(fontSize: 12, color: opsMutedText),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _openDirections(r);
                                },
                                icon: const Icon(Icons.near_me_outlined, size: 14, color: opsPrimary),
                                label: Text(
                                  context.l10n.ordDirectionsToLocker,
                                  style: const TextStyle(fontSize: 12, color: opsPrimary, fontWeight: FontWeight.w600),
                                ),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  side: BorderSide(color: opsPrimary.withValues(alpha: 0.35)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 14),

                      // Reporter info card
                      if (reporterName.isNotEmpty || reporterPhone.isNotEmpty) ...[
                        TourAnchor('tech-report-sheet-reporter', child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: opsPrimary.withValues(alpha: 0.1),
                                child: const Icon(Icons.person, size: 20, color: opsPrimary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reporterName.isNotEmpty ? reporterName : context.l10n.storeCustomer,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: opsDark),
                                    ),
                                    if (reporterPhone.isNotEmpty)
                                      Text(
                                        reporterPhone,
                                        style: const TextStyle(fontSize: 12, color: opsMutedText, fontFamily: 'monospace'),
                                      ),
                                  ],
                                ),
                              ),
                              if (reporterPhone.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.copy, size: 18, color: opsPrimary),
                                  tooltip: context.l10n.urdCopyPhone,
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: reporterPhone));
                                    if (PlatformInfo.systemShowsCopyConfirmation) return; // Android 13+ đã tự báo "Đã sao chép".
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(context.l10n.urdPhoneCopied)),
                                    );
                                  },
                                ),
                            ],
                          ),
                        )),
                        const SizedBox(height: 14),
                      ],

                      // Description & Ảnh người báo gửi
                      if (cleanedDesc.isNotEmpty || userReportPhotos.isNotEmpty) ...[
                        TourAnchor('tech-report-sheet-complaint', child: Text(
                          isStorageRetrievalTicket(r)
                              ? context.l10n.storageTaskContent
                              : r['scheduleId'] != null
                              ? context.l10n.techHomeMaintenanceNote
                              : context.l10n.techHomeCustomerComplaint,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: opsDark),
                        )),
                        const SizedBox(height: 6),
                        if (cleanedDesc.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              cleanedDesc,
                              style: const TextStyle(fontSize: 13, color: opsDark, height: 1.4),
                            ),
                          ),
                        if (userReportPhotos.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          AttachmentStrip(
                            attachments: userReportPhotos,
                            viewerTitle: context.l10n.techHomeCustomerScenePhotos,
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],

                      // Ảnh KTV đã gắn vào phiếu — xoá được ảnh tải nhầm.
                      if (status == 'IN_PROGRESS' && assignedToMe && _asInt(r['id']) != null) ...[
                        TourAnchor('tech-report-sheet-my-photos', child: _MyReportPhotosSection(
                          reportId: _asInt(r['id'])!,
                          service: _service,
                          myUserId: _myUserId,
                        )),
                        const SizedBox(height: 16),
                      ],

                      // F3-G19: KTV đang giữ phiếu dùng lệnh an toàn + xem nhật ký điều khiển / IoT của tủ.
                      if (status == 'IN_PROGRESS' &&
                          assignedToMe &&
                          '${r['category'] ?? ''}'.toUpperCase() != 'DRONE' &&
                          _asInt(r['lockerId']) != null) ...[
                        TourAnchor('tech-report-cabinet-tools', child: OpsSheetAction(
                          icon: Icons.tune,
                          label: context.l10n.techCabToolsOpen,
                          onTap: () => showLockerCabinetToolsSheet(
                            context,
                            service: _service,
                            lockerId: _asInt(r['lockerId'])!,
                            lockerName: '${r['lockerName'] ?? ''}',
                            boxId: _asInt(r['boxId']),
                            boxNumber: r['boxNumber'],
                          ),
                        )),
                        const SizedBox(height: 6),
                      ],

                      // Nhật ký & Lịch sử xử lý KTV (được chuyển từ hình 3 sang)
                      TourAnchor('tech-report-sheet-logs', child: _ReportLogsSection(
                        reportId: _asInt(r['id']) ?? 0,
                        service: _service,
                        report: r,
                        canAddNote: status == 'IN_PROGRESS' && assignedToMe,
                      )),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bottom action buttons in modal
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Hàng 1: Nút hành động nghiệp vụ chính (Primary Workflow)
                      if (status == 'OPEN') ...[
                        TourAnchor('tech-report-claim', child: SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              final success = await _run(
                                () => _service.claimReport(r['id'] as int),
                                context.l10n.techHomeClaimSuccess,
                              );
                              if (success && mounted) {
                                _tabs.animateTo(2);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.pan_tool_alt, size: 16),
                            label: Text(
                              context.l10n.techHomeClaimNow,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                          ),
                        )),
                        const SizedBox(height: 6),
                      ],
                      // Phiếu "mang đồ quá hạn về kho": không khoá ô / nghiệm thu / từ chối / trả phiếu như sự cố
                      // thường (server chặn) — một nút mở luồng lấy đồ → cho vào kho, xin chuyển giao nằm trong đó.
                      if (status == 'IN_PROGRESS' && assignedToMe && isStorageRetrievalTicket(r)) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton.icon(
                            key: const ValueKey('tech-report-storage-flow'),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _storageRetrievalFlow(r);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.inventory_2_outlined, size: 16),
                            label: Text(
                              context.l10n.storageOpenFlow,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      // Chỉ KTV đang được giao mới hoàn tất được (server trả 403 nếu không).
                      if (status == 'IN_PROGRESS' && assignedToMe && !isStorageRetrievalTicket(r)) ...[
                        TourAnchor('tech-report-box-incident', child: SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _boxIncidentFlow(r);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.handyman_outlined, size: 16),
                            label: Text(
                              context.l10n.techHomeInspectAndLockBox,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        )),
                        const SizedBox(height: 6),
                        TourAnchor('tech-report-resolve', child: SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _confirmResolveReport(r);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.check_circle_outline, size: 16),
                            label: Text(
                              context.l10n.techHomeAcceptAndComplete,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        )),
                        const SizedBox(height: 6),
                        TourAnchor('tech-report-reject', child: SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _rejectReportFlow(r);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF475569),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.block_outlined, size: 16),
                            label: Text(
                              context.l10n.techHomeNotAsDescribed,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                            ),
                          ),
                        )),
                        const SizedBox(height: 6),
                        TourAnchor('tech-report-release', child: SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _releaseReportFlow(r);
                            },
                            icon: const Icon(Icons.undo_rounded, size: 15),
                            label: Text(
                              context.l10n.techHomeReleaseToQueue,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            style: TextButton.styleFrom(foregroundColor: const Color(0xFF64748B)),
                          ),
                        )),
                        const SizedBox(height: 4),
                      ],
                      if (status == 'IN_PROGRESS' && !assignedToMe) ...[
                        TourAnchor('tech-report-handled-by', child: OpsBanner(
                          tone: OpsBannerTone.info,
                          icon: Icons.engineering_outlined,
                          text: r['assignedToUserId'] != null
                              ? context.l10n.techHomeTicketHandledByName(_assigneeLabel(r))
                              : context.l10n.techHomeTicketBeingHandled,
                        )),
                        const SizedBox(height: 6),
                      ],

                      // Hàng 2: Nút tiện ích phụ (Chỉ đường + Gia hạn SLA)
                      Row(
                        children: [
                          Expanded(
                            child: TourAnchor('tech-report-directions', child: SizedBox(
                              height: 36,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _openDirections(r);
                                },
                                icon: const Icon(Icons.near_me_outlined, size: 14),
                                label: Text(
                                  context.l10n.ordDirectionsToLocker,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: opsPrimary,
                                  side: BorderSide(color: opsPrimary.withValues(alpha: 0.35)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            )),
                          ),
                          // Chỉ KTV đang được giao phiếu mới gia hạn được (CONTRACTS §4).
                          if (slaPolicy.visible) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: TourAnchor('tech-report-extend', child: SizedBox(
                                height: 36,
                                child: OutlinedButton.icon(
                                  onPressed: slaPolicy.canExtend
                                      ? () {
                                          Navigator.pop(ctx);
                                          _openExtendSlaSheet(r);
                                        }
                                      : null,
                                  icon: const Icon(Icons.more_time, size: 14, color: Color(0xFFD97706)),
                                  label: Text(
                                    slaPolicy.buttonLabel,
                                    style: TextStyle(fontSize: 12, color: Color(0xFFD97706), fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFD97706),
                                    side: const BorderSide(color: Color(0xFFFDE68A)),
                                    backgroundColor: const Color(0xFFFFFBEB),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              )),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      if (_reportSheetToken != sheetToken) return;
      _openReportSheetId = null;
      _openReportSheetContext = null;
      _openReportSheetSignature = null;
    });
  }

  /// KTV tới nơi: kiểm tra trạm Kiosk, chọn ô sự cố, xử lý đồ và khóa ô.
  Future<void> _boxIncidentFlow(Map<String, dynamic> report) async {
    final reportId = _asInt(report['id']);
    final lockerId = _asInt(report['lockerId']);
    if (reportId == null || lockerId == null) {
      _showInfo(context.l10n.techHomeTicketNoKiosk);
      return;
    }

    Map<String, dynamic>? layout;
    try {
      layout = await _service.layout(lockerId);
    } catch (e) {
      _showError(e);
      return;
    }

    final cells = (layout['cells'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    if (!mounted) return;

    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BoxIncidentResolutionSheet(
        report: report,
        lockerId: lockerId,
        cells: cells,
        service: _service,
      ),
    );

    if (done == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.techHomeBoxIncidentResolved),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
      AppEventBus.instance.emit(ReportUpdatedEvent(reportId: reportId.toString()));
      await _load();
      await _selectLocker(lockerId);
    }
  }

  /// KTV tới nơi: chụp ảnh INSPECTION xác nhận hiện trạng (+ ghi chú tuỳ chọn).
  Future<void> _inspectionFlow(Map<String, dynamic> report) async {
    final reportId = _asInt(report['id']);
    if (reportId == null) return;
    if (isStorageRetrievalTicket(report)) {
      await _storageRetrievalFlow(report);
      return;
    }
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _InspectionSheet(
        reportId: reportId,
        title: 'RPT-${report['id']} · ${report['title'] ?? ''}',
        service: _service,
        report: report,
      ),
    );
    if (done == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.techHomeScenePhotosSaved)),
      );
      AppEventBus.instance.emit(ReportUpdatedEvent(reportId: '$reportId'));
      await _load();
    }
  }

  /// Phiếu "mang đồ quá hạn về kho": mở ô, chụp ảnh, "Đã lấy đồ ra" — không qua kiểm tra / nghiệm thu sửa ô.
  Future<void> _storageRetrievalFlow(Map<String, dynamic> report) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.45,
          maxChildSize: 0.96,
          builder: (_, scrollController) => StorageRetrievalSheet(
            report: report,
            service: _service,
            scrollController: scrollController,
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (done == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.storageRetrievalDoneSnack)),
      );
    }
    // Bước "Đã lấy hàng", xin chuyển giao, cấp mã mới đều đổi phiếu dù sheet đóng không kèm kết quả.
    AppEventBus.instance.emit(ReportUpdatedEvent(reportId: '${report['id']}'));
    await _load();
  }

  Future<void> _confirmResolveReport(Map<String, dynamic> report) async {
    if (isStorageRetrievalTicket(report)) {
      await _storageRetrievalFlow(report);
      return;
    }
    Map<String, dynamic> latestReport = report;
    final repId = _asInt(report['id']);
    if (repId != null) {
      try {
        final fresh = await _service.getMaintenanceReport(repId);
        if (fresh.isNotEmpty) latestReport = fresh;
      } catch (_) {}
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.45,
          maxChildSize: 0.96,
          builder: (_, scrollController) => _ResolveVerificationSheet(
            report: latestReport,
            service: _service,
            onResolved: _load,
            scrollController: scrollController,
          ),
        ),
      ),
    );
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return parseServerDateTime(value);
  }

  int _compareReportsNewestFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
    final da = _parseDate(a['createdAt']);
    final db = _parseDate(b['createdAt']);
    if (da != null && db != null) {
      final cmp = db.compareTo(da);
      if (cmp != 0) return cmp;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    final ida = _asInt(a['id']) ?? 0;
    final idb = _asInt(b['id']) ?? 0;
    return idb.compareTo(ida);
  }

  int _compareReportsAssignedOrClaimedFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
    // Ưu tiên mốc thời gian nhận việc / được phân công (assignedAt), fallback sang createdAt
    final da = _parseDate(a['assignedAt']) ?? _parseDate(a['createdAt']);
    final db = _parseDate(b['assignedAt']) ?? _parseDate(b['createdAt']);
    if (da != null && db != null) {
      final cmp = db.compareTo(da);
      if (cmp != 0) return cmp;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    final ida = _asInt(a['id']) ?? 0;
    final idb = _asInt(b['id']) ?? 0;
    return idb.compareTo(ida);
  }

  int _compareReportsResolvedFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
    final da = _parseDate(a['resolvedAt']) ?? _parseDate(a['createdAt']);
    final db = _parseDate(b['resolvedAt']) ?? _parseDate(b['createdAt']);
    if (da != null && db != null) {
      final cmp = db.compareTo(da);
      if (cmp != 0) return cmp;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    final ida = _asInt(a['id']) ?? 0;
    final idb = _asInt(b['id']) ?? 0;
    return idb.compareTo(ida);
  }

  String _formatFullDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString().padLeft(4, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss $d/$m/$y';
  }

  String _formatCompactDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm $d/$m';
  }

  String _ageLabel(DateTime createdAt) {
    final age = DateTime.now().difference(createdAt);
    if (age.inDays > 0) return context.l10n.techHomeOpenForDays(age.inDays);
    if (age.inHours > 0) return context.l10n.techHomeOpenForHours(age.inHours);
    if (age.inMinutes > 0) return context.l10n.techHomeOpenForMinutes(age.inMinutes);
    return context.l10n.techHomeJustOpened;
  }

  /// Màu theo thời gian còn lại tới hạn SLA server trả (không dùng ngưỡng cố định).
  Color _slaColor(DateTime? dueAt) {
    if (dueAt == null) return opsPrimary;
    final left = dueAt.difference(DateTime.now());
    if (left.isNegative) return const Color(0xFFDC2626);
    if (left.inHours < 1) return const Color(0xFFD97706);
    return opsPrimary;
  }

  @override
  void dispose() {
    _busDebounceTimer?.cancel();
    _busSub?.cancel();
    _boxDebounceTimer?.cancel();
    _availabilitySub?.cancel();
    _deviceDebounceTimer?.cancel();
    _droneReturnsDebounceTimer?.cancel();
    _inspectPollTimer?.cancel();
    _tabs.removeListener(_syncInspectPolling);
    _reportSheetDebounce?.cancel();
    _tabs.dispose();
    super.dispose();
  }
}

/// Bottom sheet chi tiết thiết bị IoT: thông tin (trạng thái do server tính),
/// nhật ký truy cập của tủ và điều khiển (khởi động lại bộ điều khiển, đánh dấu
/// mất kết nối / lỗi). ONLINE không đặt tay được.
class _IotDeviceSheet extends StatefulWidget {
  const _IotDeviceSheet({required this.deviceId, required this.service});

  final int deviceId;
  final LockerOpsService service;

  @override
  State<_IotDeviceSheet> createState() => _IotDeviceSheetState();
}

class _IotDeviceSheetState extends State<_IotDeviceSheet> {
  Map<String, dynamic>? _device;
  List<Map<String, dynamic>> _logs = const [];
  String? _logsError;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  /// Kết quả lần khởi động lại gần nhất (hiện ngay trong sheet).
  DeviceRestartResult? _restartResult;
  StreamSubscription<AppEvent>? _eventSub;
  Timer? _refreshDebounce;

  /// OFFLINE server tính lúc đọc (không có tin đẩy khi tủ rớt mạng) ⇒ sheet
  /// đang mở thì hỏi lại định kỳ.
  Timer? _pollTimer;
  static const _pollInterval = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (!mounted || _busy || _loading) return;
      final appState = WidgetsBinding.instance.lifecycleState;
      if (appState != null && appState != AppLifecycleState.resumed) return;
      _load(silent: true);
    });
    // Thiết bị này đổi trạng thái (heartbeat, mất kết nối, KTV khác thao tác)
    // ⇒ tải ngầm thông tin + nhật ký. Socket nối lại / app mở lại ⇒ cũng tải lại.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      if (event is RealtimeResyncEvent) {
        if (_busy) return;
        _refreshDebounce?.cancel();
        _refreshDebounce = Timer(
          const Duration(seconds: 2),
          () => _load(silent: true),
        );
        return;
      }
      if (event is! MaintenanceChangedEvent || !event.isDevice) {
        return;
      }
      final device = _device;
      final sameDevice =
          device == null ||
          event.id == '${device['deviceId']}' ||
          (event.lockerId != null && event.lockerId == '${device['lockerId']}');
      if (!sameDevice || _busy) return;
      _refreshDebounce?.cancel();
      _refreshDebounce = Timer(const Duration(seconds: 2), _load);
    });
  }

  @override
  void dispose() {
    _refreshDebounce?.cancel();
    _pollTimer?.cancel();
    _eventSub?.cancel();
    super.dispose();
  }

  /// [silent]: làm mới ngầm — lỗi thoáng qua giữ thông tin đang hiện.
  Future<void> _load({bool silent = false}) async {
    try {
      final detail = await widget.service.techDeviceDetail(widget.deviceId);
      List<Map<String, dynamic>> logs = const [];
      String? logsError;
      try {
        logs = await widget.service.techDeviceLogs(widget.deviceId);
      } catch (e) {
        logsError = LockerOpsService.errorMessage(e);
      }
      if (!mounted) return;
      setState(() {
        _device = detail;
        _logs = logs;
        _logsError = logsError;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (silent && _device != null) return;
      setState(() {
        _error = LockerOpsService.errorMessage(e);
        _loading = false;
      });
    }
  }

  String get _deviceLabel =>
      '${_device?['deviceId'] ?? _device?['name'] ?? '#${widget.deviceId}'}';

  Future<bool> _confirm(String title, String message, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  /// Đánh dấu tay OFFLINE / ERROR (vd. đã rút điện bộ điều khiển).
  Future<void> _markStatus(String status) async {
    final isError = status == 'ERROR';
    final ok = await _confirm(
      isError
          ? context.l10n.techHomeMarkDeviceErrorTitle
          : context.l10n.techHomeMarkDeviceOfflineTitle,
      isError
          ? context.l10n.techHomeMarkDeviceErrorBody(_deviceLabel)
          : context.l10n.techHomeMarkDeviceOfflineBody(_deviceLabel),
      context.l10n.techHomeMarkAction,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.service.techUpdateStatus(widget.deviceId, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isError
                  ? context.l10n.techHomeDeviceMarkedError
                  : context.l10n.techHomeDeviceMarkedOffline,
            ),
          ),
        );
      }
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(LockerOpsService.errorMessage(e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Khởi động lại bộ điều khiển tủ (CONTRACTS §3) và báo đúng kết quả
  /// ACCEPTED / TIMEOUT / FAILED.
  Future<void> _restart() async {
    final ok = await _confirm(
      context.l10n.techHomeRestartControllerTitle,
      context.l10n.techHomeRestartControllerBody(_deviceLabel),
      context.l10n.techHomeRestartAction,
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _restartResult = null;
    });
    try {
      final result = await widget.service.techRestartDevice(widget.deviceId);
      if (!mounted) return;
      setState(() => _restartResult = result);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(LockerOpsService.errorMessage(e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = _device;
    final lockerLabel = device == null ? null : deviceLockerLabel(device);
    final rows = <(String, String)>[
      if (device?['deviceId'] != null) (context.l10n.techHomeDeviceIdLabel, '${device!['deviceId']}'),
      if (lockerLabel != null) (context.l10n.commonLocker, lockerLabel),
      (
        context.l10n.techHomeLastSignalLabel,
        device?['lastSeenAt'] != null
            ? fmtDateTime(device!['lastSeenAt'])
            : context.l10n.techHomeNoSignalShort,
      ),
      if (device?['online'] is bool)
        (context.l10n.techHomeConnectionLabel, device!['online'] == true ? context.l10n.commonOnline : context.l10n.commonDisconnected),
    ];
    final restart = _restartResult;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(color: opsPrimary),
                ),
              )
            : _error != null
                ? _RetryBanner(
                    message: context.l10n.techHomeDeviceLoadFailed(_error!),
                    onRetry: () {
                      setState(() => _loading = true);
                      _load();
                    },
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TourAnchor('tech-device-head', child: Row(
                          children: [
                            const Icon(Icons.router_outlined, color: opsPrimary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _deviceLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: opsDark,
                                ),
                              ),
                            ),
                            _DeviceStatusBadge(device?['status'] as String?),
                          ],
                        )),
                        const SizedBox(height: 12),
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.$1,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: opsMutedText,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    row.$2,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: opsDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 6),
                        TourAnchor('tech-device-status-hint', child: Text(
                          context.l10n.techHomeDeviceStatusHint,
                          style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                        )),
                        const SizedBox(height: 12),
                        if (restart != null) ...[
                          OpsBanner(
                            tone: restart.isAccepted
                                ? OpsBannerTone.success
                                : restart.isUnconfirmed
                                    ? OpsBannerTone.warning
                                    : OpsBannerTone.danger,
                            icon: restart.isAccepted
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            text: restart.displayMessage,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TourAnchor('tech-device-restart', child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _busy ? null : _restart,
                            icon: _busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.restart_alt, size: 18),
                            label: Text(
                              _busy ? context.l10n.techHomeWaitingForLocker : context.l10n.techHomeRestartControllerTitle,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        )),
                        const SizedBox(height: 8),
                        TourAnchor('tech-device-mark', child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _busy || device?['status'] == 'OFFLINE'
                                    ? null
                                    : () => _markStatus('OFFLINE'),
                                child: Text(
                                  context.l10n.techHomeMarkOffline,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _busy || device?['status'] == 'ERROR'
                                    ? null
                                    : () => _markStatus('ERROR'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFEA580C),
                                ),
                                child: Text(
                                  context.l10n.techHomeMarkError,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        )),
                        const SizedBox(height: 12),
                        TourAnchor('tech-device-logs', child: OpsSectionLabel(
                          context.l10n.techHomeActivityLog,
                          icon: Icons.history_edu_outlined,
                        )),
                        if (_logsError != null)
                          Text(
                            context.l10n.techHomeLogLoadFailed(_logsError!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFDC2626),
                            ),
                          )
                        else if (_logs.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              context.l10n.techHomeNoLogsYet,
                              style: const TextStyle(
                                fontSize: 12,
                                color: opsMutedText,
                              ),
                            ),
                          )
                        else
                          for (final log in _logs.take(30))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: opsSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: opsBorder),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: opsPrimary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${log['message'] ?? log['result'] ?? log['event'] ?? log['action'] ?? ''}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: opsDark,
                                            ),
                                          ),
                                          if (log['createdAt'] != null)
                                            Text(
                                              fmtDateTime(log['createdAt']),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: opsMutedText,
                                              ),
                                            ),
                                        ],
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
    );
  }
}

/// Section nhật ký và tiến trình xử lý KTV hiển thị trực tiếp trong modal chi tiết phiếu (Hình 4)
class _ReportLogsSection extends StatefulWidget {
  const _ReportLogsSection({
    required this.reportId,
    required this.service,
    required this.report,
    this.canAddNote = false,
  });

  final int reportId;
  final LockerOpsService service;
  final Map<String, dynamic> report;
  final bool canAddNote;

  @override
  State<_ReportLogsSection> createState() => _ReportLogsSectionState();
}

/// Số ảnh tối đa mỗi lần KTV gửi (INSPECTION/PROGRESS/RESOLUTION) — admin
/// cấu hình qua `app.maintenance.report-photos-per-request-staff`.
int get _staffPhotosPerRequest =>
    BusinessConfigService.instance.current.reportPhotosPerRequestStaff;

class _ReportLogsSectionState extends State<_ReportLogsSection> {
  final _noteCtrl = TextEditingController();
  final _photos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
  List<Map<String, dynamic>> _logs = const [];
  bool _loading = true;
  String? _loadError;
  bool _sending = false;
  bool _showInput = false;
  StreamSubscription<AppEvent>? _eventSub;

  List<String> get _quickChips => [
    context.l10n.techHomeQuickChipInspectScene,
    context.l10n.techHomeQuickChipReplacePart,
    context.l10n.techHomeQuickChipCheckPowerBoard,
    context.l10n.techHomeQuickChipCleanBox,
    context.l10n.techHomeQuickChipAdjustLatch,
  ];

  @override
  void initState() {
    super.initState();
    _photos.addListener(_onPhotosChanged);
    _load();
    // KTV khác/admin ghi nhật ký hay thêm ảnh vào phiếu này ⇒ tải ngầm.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (mounted &&
          !_sending &&
          event is MaintenanceChangedEvent &&
          event.isReport &&
          event.id == '${widget.reportId}') {
        _load(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _photos
      ..removeListener(_onPhotosChanged)
      ..dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onPhotosChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted && !_loading) setState(() => _loading = true);
    try {
      final logs = await widget.service.reportLogs(widget.reportId);
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _loadError = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || silent) return;
      // Lỗi tải ≠ "chưa có nhật ký": giữ dữ liệu cũ (nếu có) và báo lỗi.
      setState(() {
        _loadError = LockerOpsService.errorMessage(e);
        _loading = false;
      });
    }
  }

  void _showImagePickerOptions() => PhotoPickerField.pickWithSourceSheet(
    context,
    _photos,
    accentColor: opsPrimary,
  );

  Future<void> _add() async {
    final note = _noteCtrl.text.trim();
    if (note.isEmpty && _photos.isEmpty) return;
    setState(() => _sending = true);
    try {
      final attachments = await _photos.uploadAll();
      await widget.service.addReportLog(
        widget.reportId,
        note.isNotEmpty ? note : 'Cập nhật ảnh tiến độ sửa chữa',
        attachments: attachments,
      );
      _noteCtrl.clear();
      _photos.clear();
      setState(() => _showInput = false);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(LockerOpsService.errorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _fmt(dynamic value) {
    final d = parseServerDateTime(value);
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)} ${two(d.day)}/${two(d.month)}/${d.year}';
  }

  Widget _buildHighlightedNote(String noteText, {List<ReportAttachment>? photos}) {
    String text = noteText.trim();
    if (!text.startsWith('[') && photos != null && photos.any((a) => a.stage == ReportStage.resolution)) {
      text = '[NGHIỆM THU THÀNH CÔNG] $text';
    }
    final match = RegExp(r'^(\[[^\]]+\])\s*(.*)$', dotAll: true).firstMatch(text);
    if (match != null) {
      var tag = match.group(1)!;
      final rest = match.group(2) ?? '';
      final upperTag = serverNoteKeys(tag);

      // [SỬA TẠI CHỖ THÀNH CÔNG] hoặc [XỬ LÝ TẠI CHỖ] -> hiển thị là [GHI CHÚ HIỆN TRƯỜNG]
      if (upperTag.contains('SỬA TẠI CHỖ') || upperTag.contains('XỬ LÝ TẠI CHỖ')) {
        tag = L10n.isEnglish ? '[ON-SITE NOTE]' : '[GHI CHÚ HIỆN TRƯỜNG]';
      } else if (upperTag.contains('BÁO LẠI') ||
          upperTag.contains('BỔ SUNG') ||
          upperTag.contains('REPORTED AGAIN') ||
          upperTag.contains('ADDITIONAL INFO')) {
        tag = context.l10n.tagAdditionalInfo;
      }

      Color tagBg = const Color(0xFFE2E8F0);
      Color tagFg = const Color(0xFF334155);
      final currentUpper = serverNoteKeys(tag);
      if (currentUpper.contains('BÁO LẠI') || currentUpper.contains('BỔ SUNG')) {
        tagBg = const Color(0xFFFFE4E6);
        tagFg = const Color(0xFFBE123C);
      } else if (currentUpper.contains('NGHIỆM THU') || currentUpper.contains('THÀNH CÔNG')) {
        tagBg = const Color(0xFFDCFCE7);
        tagFg = const Color(0xFF15803D);
      } else if (currentUpper.contains('HIỆN TRƯỜNG') || currentUpper.contains('KIỂM TRA')) {
        tagBg = const Color(0xFFE0F2FE);
        tagFg = const Color(0xFF0369A1);
      } else if (currentUpper.contains('MỞ KHẨN CẤP Ô MỚI')) {
        tag = context.l10n.tagEmergencyOpenNewBox;
        tagBg = const Color(0xFFCCFBF1);
        tagFg = const Color(0xFF0F766E);
      } else if (currentUpper.contains('MỞ KHẨN CẤP')) {
        tag = context.l10n.tagEmergencyOpen;
        tagBg = const Color(0xFFFFEDD5);
        tagFg = const Color(0xFFC2410C);
      } else if (currentUpper.contains('ĐIỀU CHUYỂN')) {
        tagBg = const Color(0xFFE0F2FE);
        tagFg = const Color(0xFF0369A1);
      } else if (currentUpper.contains('BÀN GIAO')) {
        tagBg = const Color(0xFFF3E8FF);
        tagFg = const Color(0xFF7E22CE);
      } else if (currentUpper.contains('LƯU KHO') || currentUpper.contains('HUB')) {
        tagBg = const Color(0xFFFEF3C7);
        tagFg = const Color(0xFFB45309);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: tagBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tag,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: tagFg),
            ),
          ),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              rest,
              style: const TextStyle(fontSize: 13, color: opsDark, height: 1.35),
            ),
          ],
        ],
      );
    }
    return Text(
      text,
      style: const TextStyle(fontSize: 13, color: opsDark, height: 1.35),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history_edu_outlined, size: 16, color: opsPrimary),
            const SizedBox(width: 6),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      context.l10n.techHomeTechLogTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: opsDark),
                    ),
                  ),
                  if (_logs.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: opsPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_logs.length}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: opsPrimary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!_loading)
              InkWell(
                onTap: _load,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.refresh, size: 16, color: opsMutedText),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
          )
        else if (_loadError != null && _logs.isEmpty)
          _RetryBanner(
            message: context.l10n.techHomeTechLogLoadFailed(_loadError!),
            onRetry: _load,
          )
        else if (_logs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: opsMutedText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.techHomeNoTechLogsHint,
                    style: const TextStyle(fontSize: 12, color: opsMutedText),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (final log in _logs) ...[
                Builder(
                  builder: (context) {
                    final noteText = '${log['note'] ?? ''}';
                    final logPhotos = ReportAttachment.listFrom(log['attachments']);
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  (log['actorName'] ?? '').toString().trim().isNotEmpty
                                      ? '${log['actorName']}'
                                      : log['actorUserId'] != null
                                          ? context.l10n.techHomeTechNumber('${log['actorUserId']}')
                                          : context.l10n.ddTechnician,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0369A1)),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _fmt(log['createdAt']),
                                style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildHighlightedNote(noteText, photos: logPhotos),
                          if (logPhotos.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            AttachmentStrip(
                              attachments: logPhotos,
                              size: 58,
                              viewerTitle: context.l10n.techHomeLogViewerTitle(_fmt(log['createdAt'])),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        if (widget.canAddNote) ...[
          const SizedBox(height: 6),
          if (!_showInput)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _showInput = true),
                icon: const Icon(Icons.add_comment_outlined, size: 14),
                label: Text(context.l10n.techHomeAddLogStep, style: const TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: opsPrimary,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: opsPrimary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final tag in _quickChips)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              label: Text(tag, style: const TextStyle(fontSize: 11)),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                final cur = _noteCtrl.text.trim();
                                _noteCtrl.text = cur.isEmpty ? tag : '$cur, $tag';
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_photos.isNotEmpty) ...[
                    PhotoPickerField(
                      controller: _photos,
                      enabled: !_sending,
                      thumbSize: 56,
                      accentColor: opsPrimary,
                    ),
                    const SizedBox(height: 6),
                  ],
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.camera_alt_outlined, size: 20, color: opsPrimary),
                        onPressed: _showImagePickerOptions,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _noteCtrl,
                          minLines: 1,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 12.5),
                          decoration: InputDecoration(
                            hintText: context.l10n.techHomeLogNoteHint,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        onPressed: _sending ? null : _add,
                        style: IconButton.styleFrom(backgroundColor: opsPrimary),
                        icon: _sending
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send, size: 16),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18, color: opsMutedText),
                        onPressed: () => setState(() => _showInput = false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Trích xuất danh sách URL ảnh từ mô tả và các trường photo/photos.
(String, List<String>) _extractUserPhotosAndCleanHelper(
  dynamic desc,
  dynamic photoField,
) {
  final rawDesc = (desc ?? '').toString();
  final urls = <String>[];

  if (photoField is List) {
    for (final item in photoField) {
      final s = item?.toString().trim() ?? '';
      if (s.startsWith('http') && !urls.contains(s)) urls.add(s);
    }
  } else if (photoField is String && photoField.trim().startsWith('http')) {
    urls.add(photoField.trim());
  }

  final urlRegex = RegExp(r'https?://[^\s)\]"]+');
  for (final m in urlRegex.allMatches(rawDesc)) {
    var u = m.group(0)!;
    u = u.replaceAll(RegExp(r'[,.;:]$'), '');
    if (!urls.contains(u)) urls.add(u);
  }

  var cleaned = rawDesc
      .replaceAll(
        RegExp(r'\n*Ảnh minh chứng.*$', multiLine: true, caseSensitive: false),
        '',
      )
      .replaceAll(urlRegex, '')
      .trim();

  return (cleaned, urls);
}

/// Trích xuất toàn bộ ảnh minh chứng giai đoạn trước khi sửa (REPORT + INSPECTION)
/// bao gồm: ảnh do người báo tải lên lúc tạo phiếu (photoUrls/description/attachments),
/// ảnh do KTV xác nhận hiện trường (INSPECTION) và bộ nhớ cache tạm thời.
List<ReportAttachment> _extractReportBeforeAttachments(Map<String, dynamic> r) {
  final repId = _asInt(r['id']);
  final createdAt = parseServerDateTime(r['createdAt']);
  final (_, userPhotos) = _extractUserPhotosAndCleanHelper(
    r['description'],
    r['photoUrls'] ?? r['photos'],
  );
  final List<ReportAttachment> result = [
    ...userPhotos.map((u) => ReportAttachment(
          url: u,
          stage: ReportStage.report,
          createdAt: createdAt,
        )),
    ...ReportAttachment.listFrom(r['attachments']),
  ];

  if (repId != null && technicianInspectionCache.containsKey(repId)) {
    result.addAll(technicianInspectionCache[repId]!);
  }

  final beforeList = result.where((a) {
    final st = a.stage.toLowerCase().trim();
    return st == 'report' || st == 'inspection';
  }).toList();

  return {for (final a in beforeList) a.url: a}.values.toList();
}


/// Modal nghiệm thu hoàn tất sự cố kèm chụp ảnh trước/sau và ghi chú kỹ thuật.
class _ResolveVerificationSheet extends StatefulWidget {
  const _ResolveVerificationSheet({
    required this.report,
    required this.service,
    required this.onResolved,
    this.scrollController,
  });

  final Map<String, dynamic> report;
  final LockerOpsService service;
  final Future<void> Function() onResolved;
  final ScrollController? scrollController;

  @override
  State<_ResolveVerificationSheet> createState() =>
      _ResolveVerificationSheetState();
}

class _ResolveVerificationSheetState extends State<_ResolveVerificationSheet> {
  final _noteCtrl = TextEditingController();
  // "Trước khi sửa" = ảnh INSPECTION/REPORT (bỏ qua nếu phiếu đã có),
  // "Trong quá trình sửa" = ảnh PROGRESS thao tác kỹ thuật,
  // "Sau khi xong" = ảnh RESOLUTION gửi cùng lệnh Hoàn tất.
  final _beforePhotos = PhotoPickerController(
    maxPhotos: _staffPhotosPerRequest,
  );
  final _progressPhotos = PhotoPickerController(
    maxPhotos: _staffPhotosPerRequest,
  );
  final _afterPhotos = PhotoPickerController(
    maxPhotos: _staffPhotosPerRequest,
  );
  List<ReportAttachment> _existingInspection = [];
  List<ReportAttachment> _existingProgress = [];
  List<ReportAttachment> _existingResolution = [];
  bool _submitting = false;
  // Ảnh INSPECTION đã gắn nhưng resolve lỗi ⇒ lần thử lại không gắn lần 2.
  bool _inspectionSaved = false;
  // "Mở thử ô sau sửa": mặc định TẮT; chỉ cho bật khi đã xác nhận ô không giữ
  // đơn nào (không OCCUPIED/RESERVED, không có đơn đang hoạt động).
  bool _quickFixAndUnlock = false;
  bool _testOpenAllowed = false;
  bool _checkingTestOpen = false;
  String? _testOpenBlockedReason;
  String? _error;

  List<String> get _quickNotes => [
    context.l10n.techHomeQuickNoteReplacedLock,
    context.l10n.techHomeQuickNoteAdjustedHinge,
    context.l10n.techHomeQuickNoteCheckedBoard,
    context.l10n.techHomeQuickNoteCleanedTested,
  ];

  @override
  void initState() {
    super.initState();
    _initAttachments();
    _fetchAttachmentsFromServer();
    _checkTestOpenSafety();
    _beforePhotos.addListener(_onPhotosChanged);
    _progressPhotos.addListener(_onPhotosChanged);
    _afterPhotos.addListener(_onPhotosChanged);
  }

  /// Chỉ đề nghị "Mở thử ô" khi chắc chắn ô không có đồ/đơn của khách. Không
  /// tra được ⇒ không đề nghị (an toàn hơn mở nhầm ô có đồ).
  Future<void> _checkTestOpenSafety() async {
    final boxId = _asInt(widget.report['boxId']);
    final lockerId = _asInt(widget.report['lockerId']);
    final category = widget.report['category']?.toString();
    if (boxId == null || lockerId == null || (category != null && category != 'BOX')) {
      return;
    }
    setState(() => _checkingTestOpen = true);
    String? blocked;
    try {
      final layout = await widget.service.layout(lockerId);
      String? cellStatus;
      for (final c in (layout['cells'] as List?) ?? const []) {
        if (c is Map && _asInt(c['id']) == boxId) {
          cellStatus = c['status']?.toString();
          break;
        }
      }
      if (cellStatus == null) {
        blocked = L10n.current.techHomeBoxNotInLayout;
      } else {
        final order = await widget.service.getActiveOrderByBox(boxId);
        if (cellHoldsOrder(cellStatus: cellStatus, hasActiveOrder: order != null)) {
          blocked = L10n.current.techHomeBoxHoldsOrderNoTest;
        }
      }
    } catch (e) {
      blocked = L10n.current.techHomeBoxCheckFailed(LockerOpsService.errorMessage(e));
    }
    if (!mounted) return;
    setState(() {
      _checkingTestOpen = false;
      _testOpenAllowed = blocked == null;
      _testOpenBlockedReason = blocked;
      if (!_testOpenAllowed) _quickFixAndUnlock = false;
    });
  }

  void _initAttachments() {
    _existingInspection = _extractReportBeforeAttachments(widget.report);
    final allAttachments =
        ReportAttachment.listFrom(widget.report['attachments']);
    _existingProgress =
        allAttachments.where((a) => a.stage == ReportStage.progress).toList();
    _existingResolution =
        allAttachments.where((a) => a.stage == ReportStage.resolution).toList();
  }

  Future<void> _fetchAttachmentsFromServer() async {
    final repId = _asInt(widget.report['id']);
    if (repId == null) return;
    try {
      final list = await widget.service.reportAttachments(repId);
      if (mounted && list.isNotEmpty) {
        final parsed = ReportAttachment.listFrom(list);
        final (_, userPhotos) = _extractUserPhotosAndCleanHelper(
          widget.report['description'],
          widget.report['photoUrls'] ?? widget.report['photos'],
        );
        final createdAt = parseServerDateTime(widget.report['createdAt']);
        final userAtts = userPhotos.map((u) => ReportAttachment(
              url: u,
              stage: ReportStage.report,
              createdAt: createdAt,
            ));
        final beforeFromServer = parsed.where((a) {
          final st = a.stage.toLowerCase().trim();
          return st == 'report' || st == 'inspection';
        }).toList();
        final progressFromServer = parsed
            .where((a) => a.stage == ReportStage.progress)
            .toList();
        final cached = technicianInspectionCache[repId] ?? [];

        setState(() {
          _existingInspection = {
            for (final a in [...userAtts, ...beforeFromServer, ...cached])
              a.url: a
          }.values.toList();
          _existingProgress = progressFromServer;
          _existingResolution =
              parsed.where((a) => a.stage == ReportStage.resolution).toList();
        });
        technicianInspectionCache[repId] = _existingInspection;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _beforePhotos
      ..removeListener(_onPhotosChanged)
      ..dispose();
    _progressPhotos
      ..removeListener(_onPhotosChanged)
      ..dispose();
    _afterPhotos
      ..removeListener(_onPhotosChanged)
      ..dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onPhotosChanged() {
    if (mounted) setState(() {});
  }

  bool get _hasAfterPhoto =>
      _afterPhotos.isNotEmpty || _existingResolution.isNotEmpty;

  // Phiếu "Cửa ô quên đóng" (F3-G27) chỉ cần đóng cửa và kiểm tra ô — ảnh nghiệm thu không bắt buộc.
  bool get _requirePhoto =>
      BusinessConfigService.instance.current.requireResolutionPhoto &&
      '${widget.report['ticketType'] ?? ''}'.toUpperCase() != 'DOOR_LEFT_OPEN';

  Future<void> _submit() async {
    final reportId = _asInt(widget.report['id']);
    if (reportId == null) return;
    final requirePhoto = _requirePhoto;
    if (requirePhoto && !_hasAfterPhoto) {
      setState(
        () => _error =
            context.l10n.techHomeAfterPhotoRequired,
      );
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      // Upload ảnh hiện trường bổ sung nếu KTV có chụp thêm ở modal này
      final inspection = _beforePhotos.isNotEmpty && !_inspectionSaved
          ? await _beforePhotos.uploadAll()
          : const <Map<String, dynamic>>[];
      final progress = _progressPhotos.isNotEmpty
          ? await _progressPhotos.uploadAll()
          : const <Map<String, dynamic>>[];
      final resolution = await _afterPhotos.uploadAll();

      if (inspection.isNotEmpty) {
        await widget.service.addReportAttachments(
          reportId,
          ReportStage.inspection,
          inspection,
        );
        _inspectionSaved = true;
      }

      if (progress.isNotEmpty) {
        await widget.service.addReportAttachments(
          reportId,
          ReportStage.progress,
          progress,
        );
      }

      // Ảnh RESOLUTION + ghi chú đi cùng lệnh Hoàn tất (1 request).
      // Chuẩn hóa tag [NGHIỆM THU THÀNH CÔNG] đồng bộ hệ thống.
      final rawNote = _noteCtrl.text.trim();
      final formattedNote = rawNote.isNotEmpty
          ? (rawNote.startsWith('[') ? rawNote : '[NGHIỆM THU THÀNH CÔNG] $rawNote')
          : '[NGHIỆM THU THÀNH CÔNG] Đã khắc phục và nghiệm thu thành công.';
      await widget.service.resolveReport(
        reportId,
        note: formattedNote,
        attachments: resolution,
      );

      // "Mở thử ô sau sửa" (KTV bật, ô không giữ đơn). Phiếu đã đóng ở bước
      // trên — server tự trả ô về hoạt động, không cần clear-fault thêm.
      final boxId = _asInt(widget.report['boxId']);
      final lockerId = _asInt(widget.report['lockerId']);
      final boxLabel = L10n.current.techHomeBoxLabelLower('${widget.report['boxNumber'] ?? boxId}');
      // Lý do ô chưa mở được (null = đã mở / không yêu cầu mở): vẫn hoàn tất
      // phiếu nhưng không được báo là đã mở ô.
      String? openError;
      var opened = false;
      if (_quickFixAndUnlock && _testOpenAllowed && boxId != null) {
        try {
          final result = await widget.service.forceOpenBox(
            boxId,
            reason: 'Mở thử ô sau khi sửa xong phiếu RPT-$reportId',
          );
          if (result.accepted) {
            opened = true;
          } else {
            openError = result.failureMessage;
          }
        } catch (e) {
          openError = LockerOpsService.errorMessage(e);
        }
      }
      if (boxId != null) {
        AppEventBus.instance.emit(
          LockerLayoutUpdatedEvent(
            lockerId: lockerId?.toString(),
            boxId: boxId.toString(),
          ),
        );
      }

      if (mounted) {
        // Đóng phiếu ⇒ server trả tài sản của phiếu về hoạt động.
        final restored = switch (widget.report['category']) {
          'LANDING_PAD' => context.l10n.techHomeLandingPadRestored,
          'LOCKER' => context.l10n.techHomeLockerRestored,
          _ => opened
              ? context.l10n.techHomeBoxRestoredTestOpened(boxLabel)
              : context.l10n.techHomeBoxRestored,
        };
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          openError == null
              ? SnackBar(
                  backgroundColor: const Color(0xFF16A34A),
                  content: Text(context.l10n.techHomeResolvedWithRestored(restored)),
                )
              : SnackBar(
                  backgroundColor: const Color(0xFFDC2626),
                  duration: const Duration(seconds: 6),
                  content: Text(
                    context.l10n.techHomeResolvedTestOpenFailed(boxLabel, openError),
                  ),
                ),
        );
      }
      await widget.onResolved();
    } catch (e) {
      if (mounted) {
        setState(() => _error = LockerOpsService.errorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildPhotoSection({
    required String title,
    required String subtitle,
    required bool satisfied,
    required Widget child,
    bool required = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: opsSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: satisfied ? const Color(0xFF16A34A) : opsBorder,
          width: satisfied ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                satisfied ? Icons.check_circle : Icons.camera_alt_outlined,
                size: 16,
                color: satisfied ? const Color(0xFF16A34A) : opsMutedText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: satisfied ? const Color(0xFF16A34A) : opsDark,
                  ),
                ),
              ),
              if (required && !satisfied)
                Text(
                  context.l10n.techHomeRequiredBadge,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          OptionalText(
            subtitle,
            style: const TextStyle(fontSize: 11, color: opsMutedText),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportTitle =
        widget.report['title'] ?? context.l10n.techHomeIncidentRpt('${widget.report['id']}');
    final lockerLabel =
        widget.report['lockerName'] ?? context.l10n.lockerHash('${widget.report['lockerId']}');
    final boxLabel = widget.report['boxNumber'] ?? widget.report['boxId'];
    final uploading = _beforePhotos.isUploading || _afterPhotos.isUploading;
    final hasBefore = _existingInspection.isNotEmpty ||
        _beforePhotos.isNotEmpty ||
        _inspectionSaved;

    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TourAnchor('tech-resolve-head', child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.verified_outlined,
                      color: Color(0xFF16A34A), size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.techHomeResolveSheetTitle,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        boxLabel != null
                            ? context.l10n.techHomeResolveSheetSubtitleWithBox('$lockerLabel', '$boxLabel', '${widget.report['id']}', '$reportTitle')
                            : '$lockerLabel · RPT-${widget.report['id']} · $reportTitle',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: opsMutedText),
                      ),
                    ],
                  ),
                ),
              ],
            )),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(
                context.l10n.techHomeScenePhotosBeforeAfter,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              TourAnchor('tech-resolve-before', child: _buildPhotoSection(
                title: context.l10n.techHomeBeforeRepair,
                subtitle: _existingInspection.isNotEmpty
                    ? context.l10n.techHomeExistingScenePhotos(_existingInspection.length)
                    : context.l10n.techHomeBeforeRepairOptional,
                satisfied: hasBefore,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_existingInspection.isNotEmpty) ...[
                      AttachmentStrip(
                        attachments: _existingInspection,
                        viewerTitle: context.l10n.techHomeScenePhotosBeforeRepair,
                      ),
                      const SizedBox(height: 8),
                    ],
                    PhotoPickerField(
                      controller: _beforePhotos,
                      enabled: !_submitting && !_inspectionSaved,
                      accentColor: opsPrimary,
                      addLabel: _existingInspection.isNotEmpty
                          ? context.l10n.techHomeTakeMorePhotos
                          : context.l10n.rfTakePhoto,
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 10),
              TourAnchor('tech-resolve-during', child: _buildPhotoSection(
                title: context.l10n.techHomeDuringRepair,
                subtitle: context.l10n.techHomeDuringRepairHint,
                satisfied: _existingProgress.isNotEmpty || _progressPhotos.isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_existingProgress.isNotEmpty) ...[
                      AttachmentStrip(
                        attachments: _existingProgress,
                        viewerTitle: ReportStage.label(ReportStage.progress),
                      ),
                      const SizedBox(height: 8),
                    ],
                    PhotoPickerField(
                      controller: _progressPhotos,
                      enabled: !_submitting,
                      accentColor: const Color(0xFF2563EB),
                      addLabel: _existingProgress.isNotEmpty
                          ? context.l10n.techHomeTakeMorePhotos
                          : context.l10n.techHomeTakeRepairPhotos,
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 10),
              TourAnchor('tech-resolve-after', child: _buildPhotoSection(
                title: context.l10n.techHomeAfterRepair,
                subtitle: _requirePhoto
                    ? context.l10n.techHomeAcceptancePhotoRequired
                    : context.l10n.techHomeAcceptancePhotoOptional,
                satisfied: _hasAfterPhoto,
                required: _requirePhoto,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_existingResolution.isNotEmpty) ...[
                      AttachmentStrip(
                        attachments: _existingResolution,
                        viewerTitle: ReportStage.label(ReportStage.resolution),
                      ),
                      const SizedBox(height: 8),
                    ],
                    PhotoPickerField(
                      controller: _afterPhotos,
                      enabled: !_submitting,
                      accentColor: const Color(0xFF16A34A),
                      addLabel: context.l10n.rfTakePhoto,
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                context.l10n.techHomeTechNotesTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TourAnchor('tech-resolve-notes', child: TextField(
                controller: _noteCtrl,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText:
                      context.l10n.techHomeTechNotesHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: opsBorder),
                  ),
                ),
              )),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final qn in _quickNotes)
                    ActionChip(
                      label: Text(qn, style: const TextStyle(fontSize: 11)),
                      onPressed: () {
                        final current = _noteCtrl.text.trim();
                        if (current.isEmpty) {
                          _noteCtrl.text = qn;
                        } else {
                          _noteCtrl.text = '$current, $qn';
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // "Mở thử ô sau sửa": chỉ hiện khi ô không giữ đơn; mặc định TẮT.
              if (_checkingTestOpen)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    context.l10n.techHomeCheckingTestOpen,
                    style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                  ),
                )
              else if (_testOpenAllowed)
                TourAnchor('tech-resolve-test-open', child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _quickFixAndUnlock ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _quickFixAndUnlock ? const Color(0xFF86EFAC) : opsBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _quickFixAndUnlock
                              ? const Color(0xFF16A34A).withValues(alpha: 0.12)
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _quickFixAndUnlock ? Icons.lock_open_rounded : Icons.lock_outline,
                          color: _quickFixAndUnlock ? const Color(0xFF16A34A) : opsMutedText,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.techHomeTestOpenAfterRepair,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF166534),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              boxLabel != null
                                  ? context.l10n.techHomeTestOpenHintWithBox('$boxLabel')
                                  : context.l10n.techHomeTestOpenHint,
                              style: TextStyle(
                                fontSize: 11,
                                color: _quickFixAndUnlock ? const Color(0xFF15803D) : opsMutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _quickFixAndUnlock,
                        activeThumbColor: const Color(0xFF16A34A),
                        onChanged: _submitting
                            ? null
                            : (val) => setState(() => _quickFixAndUnlock = val),
                      ),
                    ],
                  ),
                ))
              else if (_testOpenBlockedReason != null)
                Text(
                  context.l10n.techHomeTestOpenNotSuggested(_testOpenBlockedReason!),
                  style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: opsBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_error != null) ...[
                    OpsBanner(
                      tone: OpsBannerTone.danger,
                      icon: Icons.error_outline,
                      text: _error!,
                    ),
                    const SizedBox(height: 10),
                  ],
                  TourAnchor('tech-resolve-submit', child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        _submitting
                            ? (uploading
                                ? context.l10n.ordUploadingPhotos
                                : context.l10n.techHomeSavingAcceptance)
                            : context.l10n.techHomeConfirmAndCompleteRepair,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      );
  }
}

/// Sheet "Xác nhận hiện trường": KTV tới nơi chụp ảnh INSPECTION (+ ghi chú)
/// trước khi bắt tay vào sửa. Hiển thị luôn các ảnh INSPECTION KTV đã chụp trước đó.
class _InspectionSheet extends StatefulWidget {
  const _InspectionSheet({
    required this.reportId,
    required this.title,
    required this.service,
    this.report,
  });

  final int reportId;
  final String title;
  final LockerOpsService service;
  final Map<String, dynamic>? report;

  @override
  State<_InspectionSheet> createState() => _InspectionSheetState();
}

class _InspectionSheetState extends State<_InspectionSheet> {
  static const _accent = Color(0xFFD97706);

  final _noteCtrl = TextEditingController();
  final _photos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
  List<ReportAttachment> _existingInspectionPhotos = [];
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _existingInspectionPhotos = _dedupInspectionPhotos([
      ...ReportAttachment.listFrom(widget.report?['attachments']),
      ...?technicianInspectionCache[widget.reportId],
    ]);
    _loadExistingFromServer();
  }

  static List<ReportAttachment> _dedupInspectionPhotos(Iterable<ReportAttachment> items) {
    final map = <String, ReportAttachment>{};
    for (final a in items) {
      if (a.stage.toUpperCase().trim() == ReportStage.inspection && a.url.isNotEmpty) {
        map[a.url] = a;
      }
    }
    return map.values.toList();
  }

  Future<void> _loadExistingFromServer() async {
    try {
      final raw = await widget.service.reportAttachments(widget.reportId);
      if (!mounted || raw.isEmpty) return;
      final serverInspection = _dedupInspectionPhotos(ReportAttachment.listFrom(raw));
      if (serverInspection.isEmpty) return;
      final existingCache = technicianInspectionCache[widget.reportId] ?? const [];
      technicianInspectionCache[widget.reportId] = {
        for (final a in [...existingCache, ...serverInspection]) a.url: a,
      }.values.toList();
      setState(() {
        _existingInspectionPhotos = _dedupInspectionPhotos([
          ..._existingInspectionPhotos,
          ...serverInspection,
        ]);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _photos.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_photos.isEmpty) {
      setState(() => _error = context.l10n.techHomeScenePhotoRequired);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final attachments = await _photos.uploadAll();
      final savedRaw = await widget.service.addReportAttachments(
        widget.reportId,
        ReportStage.inspection,
        attachments,
        note: _noteCtrl.text,
      );
      final savedInspection = _dedupInspectionPhotos(ReportAttachment.listFrom(savedRaw));
      if (savedInspection.isNotEmpty) {
        final existingCache = technicianInspectionCache[widget.reportId] ?? const [];
        technicianInspectionCache[widget.reportId] = {
          for (final a in [...existingCache, ...savedInspection]) a.url: a,
        }.values.toList();
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.fact_check_outlined,
                        color: _accent, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.techHomeSceneConfirmTitle,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: opsMutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.techHomeSceneConfirmHint,
                style: const TextStyle(fontSize: 12, color: opsMutedText),
              ),
              if (_existingInspectionPhotos.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.fact_check, size: 15, color: _accent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.l10n.techHomeCapturedScenePhotos(_existingInspectionPhotos.length),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AttachmentStrip(
                        attachments: _existingInspectionPhotos,
                        size: 76,
                        borderColor: const Color(0xFFFCD34D),
                        viewerTitle: context.l10n.techHomeSceneConfirmTitle,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: '${_existingInspectionPhotos.isNotEmpty ? context.l10n.techHomeTakeMoreScenePhotos : context.l10n.techHomeScenePhotosBeforeRepair} ',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: opsDark,
                  ),
                  children: [
                    TextSpan(
                      text: '(${context.l10n.techHomeRequiredBadge})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TourAnchor('tech-scene-photos', child: PhotoPickerField(
                controller: _photos,
                enabled: !_submitting,
                thumbSize: 80,
                accentColor: _accent,
                addLabel: context.l10n.rfTakePhoto,
                helperText: context.l10n.photoMax(_photos.maxPhotos),
              )),
              const SizedBox(height: 14),
              TourAnchor('tech-scene-note', child: TextField(
                controller: _noteCtrl,
                enabled: !_submitting,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hint: OptionalText(
                    context.l10n.techHomeSceneNoteHint,
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: opsBorder),
                  ),
                ),
              )),
              if (_error != null) ...[
                const SizedBox(height: 12),
                OpsBanner(
                  tone: OpsBannerTone.danger,
                  icon: Icons.error_outline,
                  text: _error!,
                ),
              ],
              const SizedBox(height: 18),
              TourAnchor('tech-scene-submit', child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    _submitting ? context.l10n.ordUploadingPhotos : context.l10n.techHomeSaveScenePhotos,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sheet "Kiểm tra hiện trường & Khóa ô sự cố": KTV chọn ô, nhận diện ô có đồ/trống,
/// và xử lý liên hoàn theo 4 kịch bản (RELOCATE / HANDOVER / HUB_ESCROW / QUICK_FIX / LOCK_ONLY).
class _BoxIncidentResolutionSheet extends StatefulWidget {
  const _BoxIncidentResolutionSheet({
    required this.report,
    required this.lockerId,
    required this.cells,
    required this.service,
  });

  final Map<String, dynamic> report;
  final int lockerId;
  final List<Map<String, dynamic>> cells;
  final LockerOpsService service;

  @override
  State<_BoxIncidentResolutionSheet> createState() =>
      _BoxIncidentResolutionSheetState();
}

class _BoxIncidentResolutionSheetState
    extends State<_BoxIncidentResolutionSheet> {
  static const _brandColor = Color(0xFF0284C7);

  int? _selectedBoxId;
  // F3-G29: phiếu báo đúng một ô ⇒ popup chỉ kiểm tra / mở ô đó (nhật ký
  // phiếu hiện cho người báo). Ô khác KTV thử ở tab Kiểm tra tủ. Phiếu báo
  // chung cả tủ (không có ô) ⇒ null, chọn ô nào cũng được như trước.
  int? _reportedBoxId;
  String _action = 'LOCK_ONLY'; // RELOCATE, HANDOVER, HUB_ESCROW, QUICK_FIX, LOCK_ONLY
  int? _targetBoxId;
  Map<String, dynamic>? _activeOrder;
  bool _loadingOrder = false;
  // Không tra được đơn trong ô (mạng/5xx) — KHÔNG coi như ô trống.
  String? _orderLookupError;
  bool _lockBox = false; // Toggle khóa ô tủ hay giữ hoạt động
  bool _openingBox = false; // Loading mở khẩn cấp ô sự cố
  bool _openingTargetBox = false; // Loading mở khẩn cấp ô mới (điều chuyển)
  final Set<int> _openedTargetBoxIds = {};

  final _ktvNotesCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _sealCtrl = TextEditingController();
  final _photos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
  final _progressPhotos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
  List<ReportAttachment> _existingInspection = [];
  List<ReportAttachment> _existingProgress = [];
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final repBoxId = _asInt(widget.report['boxId']);
    final hasRepBox = repBoxId != null &&
        widget.cells.any((c) => _asInt(c['id']) == repBoxId);
    _reportedBoxId = hasRepBox ? repBoxId : null;
    _selectedBoxId = hasRepBox
        ? repBoxId
        : (widget.cells.isNotEmpty ? _asInt(widget.cells.first['id']) : null);
    // Mã Seal để trống: KTV nhập đúng mã in trên túi niêm phong (bắt buộc với HUB_ESCROW).
    if (_selectedBoxId != null) {
      _checkActiveOrder(_selectedBoxId!);
    }

    final repId = _asInt(widget.report['id']);
    _existingInspection = _extractReportBeforeAttachments(widget.report);
    final allAtts = ReportAttachment.listFrom(widget.report['attachments']);
    _existingProgress = allAtts.where((a) => a.stage == ReportStage.progress).toList();
    if (repId != null) {
      _loadExistingInspectionFromServer(repId);
    }
  }

  Future<void> _loadExistingInspectionFromServer(int reportId) async {
    try {
      final serverList = await widget.service.reportAttachments(reportId);
      if (serverList.isNotEmpty && mounted) {
        final parsed = ReportAttachment.listFrom(serverList);
        final beforeFromServer = parsed
            .where((a) {
              final st = a.stage.toLowerCase().trim();
              return st == 'report' || st == 'inspection';
            })
            .toList();
        final progressFromServer = parsed
            .where((a) => a.stage == ReportStage.progress)
            .toList();
        final (_, userPhotos) = _extractUserPhotosAndCleanHelper(
          widget.report['description'],
          widget.report['photoUrls'] ?? widget.report['photos'],
        );
        final createdAt = parseServerDateTime(widget.report['createdAt']);
        final userAtts = userPhotos.map((u) => ReportAttachment(
              url: u,
              stage: ReportStage.report,
              createdAt: createdAt,
            ));
        final cached = technicianInspectionCache[reportId] ?? [];
        setState(() {
          _existingInspection = {
            for (final a in [...userAtts, ...beforeFromServer, ...cached]) a.url: a
          }.values.toList();
          _existingProgress = progressFromServer;
        });
        technicianInspectionCache[reportId] = _existingInspection;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _photos.dispose();
    _progressPhotos.dispose();
    _ktvNotesCtrl.dispose();
    _otpCtrl.dispose();
    _sealCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic>? get _currentCell {
    if (_selectedBoxId == null) return null;
    for (final c in widget.cells) {
      if (_asInt(c['id']) == _selectedBoxId) return c;
    }
    return null;
  }

  Map<String, dynamic>? get _targetCell {
    if (_targetBoxId == null) return null;
    for (final c in widget.cells) {
      if (_asInt(c['id']) == _targetBoxId) return c;
    }
    return null;
  }

  /// Ô trống nhận được đồ của ô đang xử lý: bỏ ô drone (chỉ nhận kiện drone,
  /// server từ chối) trừ khi chính ô hỏng là ô drone; ô cùng loại lên đầu để
  /// mặc định là ô thường/XL tương ứng, không phải "Ô #1 (DRONE)".
  List<Map<String, dynamic>> get _availableTargetBoxes {
    final current = _currentCell;
    final fromDrone = current != null && LockerLayoutHelper.isDrone(current);
    final currentType =
        current == null ? null : LockerLayoutHelper.cellType(current);
    final targets = widget.cells
        .where((c) =>
            _asInt(c['id']) != _selectedBoxId &&
            (c['status'] as String? ?? '').toUpperCase() == 'AVAILABLE' &&
            (fromDrone || !LockerLayoutHelper.isDrone(c)))
        .toList();
    int rank(Map<String, dynamic> c) =>
        LockerLayoutHelper.cellType(c) == currentType ? 0 : 1;
    targets.sort((a, b) => rank(a).compareTo(rank(b)));
    return targets;
  }

  /// Tên + SĐT người lấy đồ: server trả theo đơn (chủ đơn với đơn thuê); bản
  /// server cũ chưa trả thì lấy người báo phiếu.
  String get _activeOrderCustomerLabel {
    String pick(String key, String reportKey) {
      final fromOrder = (_activeOrder?[key] ?? '').toString().trim();
      if (fromOrder.isNotEmpty && fromOrder != 'null') return fromOrder;
      return (widget.report[reportKey] ?? '').toString().trim();
    }

    final name = pick('receiverName', 'reporterName');
    final phone = pick('receiverPhone', 'reporterPhone');
    final who = name.isNotEmpty ? name : context.l10n.techHomeCustomerShort;
    return phone.isNotEmpty ? '$who ($phone)' : who;
  }

  Future<void> _checkActiveOrder(int boxId) async {
    setState(() {
      _loadingOrder = true;
      _orderLookupError = null;
    });
    try {
      final order = await widget.service.getActiveOrderByBox(boxId);
      final hasOrder = order != null &&
          order.isNotEmpty &&
          order['orderCode'] != null &&
          order['orderCode'].toString().trim().isNotEmpty &&
          order['orderCode'].toString().toLowerCase() != 'null';
      if (mounted) {
        setState(() {
          _activeOrder = hasOrder ? order : null;
          if (hasOrder) {
            _action = 'RELOCATE';
            final av = _availableTargetBoxes;
            _targetBoxId = av.isNotEmpty ? _asInt(av.first['id']) : null;
            _lockBox = true;
          } else {
            _action = 'QUICK_FIX';
            _targetBoxId = null;
            _lockBox = false; // Mặc định không khóa để KTV kiểm tra thực tế
          }
        });
      }
    } catch (e) {
      // Không tra được ⇒ báo rõ, chọn phương án an toàn (khoá ô) thay vì coi như ô trống.
      if (mounted) {
        setState(() {
          _activeOrder = null;
          _orderLookupError = LockerOpsService.errorMessage(e);
          _action = 'LOCK_ONLY';
          _targetBoxId = null;
          _lockBox = true;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingOrder = false);
    }
  }

  Future<void> _forceOpenBox() async {
    if (_selectedBoxId == null || _openingBox) return;
    final boxNum = _currentCell?['boxNumber'] ?? _selectedBoxId;
    final reportId = _asInt(widget.report['id']);
    final input = await _promptForceOpen(
      context,
      boxLabel: context.l10n.boxHash('$boxNum'),
      reportId: reportId,
    );
    if (input == null || !mounted) return;
    setState(() => _openingBox = true);
    try {
      final result = await widget.service.forceOpenBox(
        _selectedBoxId!,
        reason: input.reason,
        note: input.note,
        attachments: input.attachments,
        reportId: reportId,
      );
      if (!mounted) return;
      // Backend trả 200 cả khi tủ không mở được (TIMEOUT/FAILED/JAMMED) ⇒ báo lỗi.
      _showForceOpenSnack(
        success: result.accepted,
        message: result.accepted
            ? _forceOpenSuccessText(result, context.l10n.techHomeBoxLabelLower('$boxNum'))
            : context.l10n.techHomeOpenBoxError(result.failureMessage),
      );
    } catch (e) {
      if (mounted) {
        _showForceOpenSnack(
          success: false,
          message: context.l10n.techHomeOpenBoxError(LockerOpsService.errorMessage(e)),
        );
      }
    } finally {
      if (mounted) setState(() => _openingBox = false);
    }
  }

  Future<void> _forceOpenTargetBox() async {
    final targetBoxId = _targetBoxId;
    if (targetBoxId == null || _openingTargetBox) return;
    final boxNum = _targetCell?['boxNumber'] ?? targetBoxId;
    final reportId = _asInt(widget.report['id']);
    final input = await _promptForceOpen(
      context,
      boxLabel: context.l10n.boxHash('$boxNum'),
      reportId: reportId,
      isRelocateTarget: true,
    );
    if (input == null || !mounted) return;
    setState(() => _openingTargetBox = true);
    try {
      final result = await widget.service.forceOpenBox(
        targetBoxId,
        reason: input.reason,
        note: input.note,
        attachments: input.attachments,
        reportId: reportId,
        relocateTarget: true,
      );
      if (!mounted) return;
      if (result.accepted) {
        setState(() => _openedTargetBoxIds.add(targetBoxId));
      }
      _showForceOpenSnack(
        success: result.accepted,
        message: result.accepted
            ? _forceOpenSuccessText(result, context.l10n.techHomeBoxLabelLower('$boxNum'))
            : context.l10n.techHomeOpenBoxError(result.failureMessage),
      );
    } catch (e) {
      if (mounted) {
        _showForceOpenSnack(
          success: false,
          message: context.l10n.techHomeOpenBoxError(LockerOpsService.errorMessage(e)),
        );
      }
    } finally {
      if (mounted) setState(() => _openingTargetBox = false);
    }
  }

  void _showForceOpenSnack({required bool success, required String message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor:
            success ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
        duration: Duration(seconds: success ? 4 : 6),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submit() async {
    final repId = _asInt(widget.report['id']);
    final invalid = repId == null
        ? context.l10n.techHomeInvalidTicket
        : validateBoxIncidentInput(
            action: _action,
            selectedBoxId: _selectedBoxId,
            targetBoxId: _targetBoxId,
            customerOtp: _otpCtrl.text,
            sealNumber: _sealCtrl.text,
          );
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final attachments = _photos.isNotEmpty ? await _photos.uploadAll() : <Map<String, dynamic>>[];
      final progressAttachments = _progressPhotos.isNotEmpty
          ? await _progressPhotos.uploadAll()
          : <Map<String, dynamic>>[];

      final rawDesc = (widget.report['description'] as String?)?.trim();
      final rawTitle = (widget.report['title'] as String?)?.trim();
      final reportedReason = (rawDesc != null && rawDesc.isNotEmpty)
          ? rawDesc
          : ((rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : 'Sự cố ô tủ');
      final ktvNote = _ktvNotesCtrl.text.trim();
      final reasonPrefix = _action == 'QUICK_FIX' ? '[GHI CHÚ HIỆN TRƯỜNG]' : '';
      final fullReason = ktvNote.isNotEmpty
          ? (reasonPrefix.isNotEmpty ? '$reasonPrefix $ktvNote (Lý do sự cố: $reportedReason)' : '$ktvNote (Lý do sự cố: $reportedReason)')
          : (reasonPrefix.isNotEmpty ? '$reasonPrefix $reportedReason' : reportedReason);

      // Lỗi server (ô đích không trống, bàn giao thất bại, thiếu Seal…) được
      // ném nguyên vẹn và hiện bên dưới — không có đường dự phòng giả thành công.
      await widget.service.resolveBoxIncident(
        reportId: repId!,
        boxId: _selectedBoxId!,
        action: _action,
        targetBoxId: _action == 'RELOCATE' ? _targetBoxId : null,
        lockBox: _action == 'LOCK_ONLY' ? true : _lockBox,
        reason: fullReason,
        customerOtp: _action == 'HANDOVER' ? _otpCtrl.text.trim() : null,
        sealNumber: _action == 'HUB_ESCROW' ? _sealCtrl.text.trim() : null,
        attachments: attachments,
        progressAttachments: progressAttachments,
      );

      // Server đã nhận ảnh ⇒ cập nhật bộ nhớ tạm để sheet nghiệm thu thấy ngay.
      if (attachments.isNotEmpty) {
        final newAtts = attachments
            .map((att) => ReportAttachment(
                  stage: ReportStage.inspection,
                  url: (att['url'] ?? att['secureUrl'] ?? '').toString(),
                  thumbnailUrl:
                      (att['thumbnailUrl'] ?? att['url'] ?? '').toString(),
                  publicId: att['publicId']?.toString(),
                ))
            .where((a) => a.url.isNotEmpty)
            .toList();
        _existingInspection = {
          for (final a in [..._existingInspection, ...newAtts]) a.url: a
        }.values.toList();
        technicianInspectionCache[repId] = _existingInspection;

        final currentRaw = (widget.report['attachments'] as List?) ?? [];
        widget.report['attachments'] = [
          ...currentRaw,
          ...attachments.map((a) => {...a, 'stage': 'INSPECTION'}),
        ];
      }

      if (progressAttachments.isNotEmpty) {
        final newAtts = progressAttachments
            .map((att) => ReportAttachment(
                  stage: ReportStage.progress,
                  url: (att['url'] ?? att['secureUrl'] ?? '').toString(),
                  thumbnailUrl:
                      (att['thumbnailUrl'] ?? att['url'] ?? '').toString(),
                  publicId: att['publicId']?.toString(),
                ))
            .where((a) => a.url.isNotEmpty)
            .toList();
        _existingProgress = {
          for (final a in [..._existingProgress, ...newAtts]) a.url: a
        }.values.toList();

        final currentRaw = (widget.report['attachments'] as List?) ?? [];
        widget.report['attachments'] = [
          ...currentRaw,
          ...progressAttachments.map((a) => {...a, 'stage': 'PROGRESS'}),
        ];
      }

      // Đồng bộ EventBus cho toàn hệ thống mobile
      AppEventBus.instance.emit(
        LockerLayoutUpdatedEvent(
          boxId: _selectedBoxId!.toString(),
          lockerId: widget.lockerId.toString(),
        ),
      );
      AppEventBus.instance.emit(
        ReportUpdatedEvent(reportId: widget.report['id'].toString()),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cell = _currentCell;
    final avTargets = _availableTargetBoxes;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _brandColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.handyman_outlined,
                        color: _brandColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.techHomeBoxIncidentSheetTitle,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          'RPT-${widget.report['id']} · ${widget.report['title'] ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: opsMutedText),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 24),

              // BƯỚC 1: CHỌN Ô TẠI KIOSK
              Text(
                context.l10n.techHomeStep1PickBox,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              if (widget.cells.isEmpty)
                Text(context.l10n.techHomeKioskNoBoxes)
              else
                TourAnchor('tech-box-incident-pick', child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.cells
                      .where((c) =>
                          _reportedBoxId == null ||
                          _asInt(c['id']) == _reportedBoxId)
                      .map((c) {
                    final cId = _asInt(c['id']);
                    final isSel = cId == _selectedBoxId;
                    final st = c['status'] as String? ?? '';
                    final col = statusColor(st);
                    final isXl = LockerLayoutHelper.isXl(c);
                    final isDrone = LockerLayoutHelper.isDrone(c);
                    final isDoorOpen = LockerLayoutHelper.isDoorOpen(c);
                    final tag = isDrone ? ' (Drone)' : (isXl ? ' (XL)' : '');
                    return ChoiceChip(
                      selected: isSel,
                      onSelected: (val) {
                        if (val && cId != null) {
                          setState(() => _selectedBoxId = cId);
                          _checkActiveOrder(cId);
                        }
                      },
                      selectedColor: _brandColor.withValues(alpha: 0.18),
                      backgroundColor: Colors.grey.shade100,
                      side: BorderSide(
                        color: isSel
                            ? _brandColor
                            : (isDoorOpen ? const Color(0xFFF59E0B) : Colors.grey.shade300),
                        width: isSel ? 2 : (isDoorOpen ? 1.5 : 1),
                      ),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: col,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '#${c['boxNumber']}$tag',
                            style: TextStyle(
                              fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                              color: isSel ? _brandColor : Colors.black87,
                            ),
                          ),
                          if (isDoorOpen) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 0.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF08A),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                context.l10n.crOpen,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF854D0E),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                )),
              if (_reportedBoxId != null) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: opsMutedText),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        context.l10n.techHomeBoxIncidentOnlyReportedBox(
                          '${_currentCell?['boxNumber'] ?? _reportedBoxId}',
                        ),
                        style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // BƯỚC 2: HIỆN TRẠNG Ô & PHƯƠNG ÁN XỬ LÝ
              if (_loadingOrder) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ] else ...[
                // Banner trạng thái ô & Nút mở khẩn cấp
                if (_orderLookupError != null) ...[
                  _RetryBanner(
                    message:
                        context.l10n.techHomeOrderLookupFailed(_orderLookupError!),
                    onRetry: _selectedBoxId == null
                        ? null
                        : () => _checkActiveOrder(_selectedBoxId!),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: _openingBox ? null : _forceOpenBox,
                      icon: const Icon(Icons.lock_open, size: 14),
                      label: Text(_openingBox ? context.l10n.enumOpening : context.l10n.techHomeEmergencyOpenShort),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEA580C),
                        side: const BorderSide(color: Color(0xFFEA580C)),
                      ),
                    ),
                  ),
                ] else if (_activeOrder != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: Color(0xFFD97706), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.l10n.techHomeBoxHasCustomerItems,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF92400E),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openingBox ? null : _forceOpenBox,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFEA580C),
                                side: const BorderSide(color: Color(0xFFEA580C)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              icon: _openingBox
                                  ? const SizedBox(
                                      width: 13,
                                      height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFEA580C),
                                      ),
                                    )
                                  : const Icon(Icons.lock_open, size: 14),
                              label: Text(
                                _openingBox ? context.l10n.enumOpening : context.l10n.techHomeEmergencyOpenShort,
                                style: const TextStyle(
                                    fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.l10n.techHomeActiveOrderLine('${_activeOrder!['orderCode']}', _activeOrderCustomerLabel),
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF78350F),
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ] else if ((cell?['status'] as String? ?? '').toUpperCase() == 'OCCUPIED') ...[
                  // Ô hiển thị OCCUPIED nhưng không có đơn hàng nào trong hệ thống
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: Color(0xFF2563EB), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.l10n.techHomeBoxNoActiveOrder,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E40AF),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openingBox ? null : _forceOpenBox,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF2563EB),
                                side: const BorderSide(color: Color(0xFF2563EB)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              icon: _openingBox
                                  ? const SizedBox(
                                      width: 13,
                                      height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF2563EB),
                                      ),
                                    )
                                  : const Icon(Icons.lock_open, size: 14),
                              label: Text(
                                _openingBox ? context.l10n.enumOpening : context.l10n.techHomeEmergencyOpenShort,
                                style: const TextStyle(
                                    fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.l10n.techHomeBoxNoActiveOrderHint,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Ô trống bình thường
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            color: Color(0xFF16A34A), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.l10n.techHomeBoxCurrentlyEmpty,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF166534),
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _openingBox ? null : _forceOpenBox,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF16A34A),
                            side: const BorderSide(color: Color(0xFF16A34A)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            minimumSize: const Size(0, 32),
                          ),
                          icon: _openingBox
                              ? const SizedBox(
                                  width: 13,
                                  height: 13,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF16A34A),
                                  ),
                                )
                              : const Icon(Icons.lock_open, size: 14),
                          label: Text(
                            _openingBox ? context.l10n.enumOpening : context.l10n.techHomeEmergencyOpenShort,
                            style: const TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                TourAnchor('tech-box-incident-options', child: Text(
                  _activeOrder != null
                      ? context.l10n.techHomeStep2PickGoodsOption
                      : context.l10n.techHomeStep2PickOption,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                )),
                const SizedBox(height: 6),

                if (_activeOrder != null) ...[
                  // KỊCH BẢN 1: Điều chuyển
                  RadioListTile<String>(
                    value: 'RELOCATE',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = true;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionRelocateTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionRelocateHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_action == 'RELOCATE') ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 36, bottom: 8),
                      child: avTargets.isEmpty
                          ? Text(
                              context.l10n.techHomeNoFreeBoxes,
                              style: const TextStyle(
                                  color: Color(0xFFDC2626), fontSize: 12),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DropdownButtonFormField<int>(
                                  value: _targetBoxId,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.techHomePickTargetBox,
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  items: avTargets.map((t) {
                                    return DropdownMenuItem<int>(
                                      value: _asInt(t['id']),
                                      child: Text(
                                          context.l10n.techHomeTargetBoxOption('${t['boxNumber']}', '${t['cellType'] ?? 'STANDARD'}')),
                                    );
                                  }).toList(),
                                  onChanged: (val) =>
                                      setState(() => _targetBoxId = val),
                                ),
                                if (_targetBoxId != null) ...[
                                  const SizedBox(height: 8),
                                  Builder(
                                    builder: (context) {
                                      final boxNum = _targetCell?['boxNumber'] ?? _targetBoxId;
                                      final boxHash = context.l10n.boxHash('$boxNum');
                                      final isOpened = _openedTargetBoxIds.contains(_targetBoxId);
                                      return Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: isOpened
                                              ? const Color(0xFFF0FDF4)
                                              : const Color(0xFFF0F9FF),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isOpened
                                                ? const Color(0xFFBBF7D0)
                                                : const Color(0xFFBAE6FD),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  isOpened
                                                      ? Icons.check_circle_outline
                                                      : Icons.lock_open_outlined,
                                                  size: 18,
                                                  color: isOpened
                                                      ? const Color(0xFF16A34A)
                                                      : const Color(0xFF0284C7),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    isOpened
                                                        ? context.l10n.techHomeForceOpenNewBoxOpened(boxHash)
                                                        : context.l10n.techHomeForceOpenNewBoxCardTitle(boxHash),
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.bold,
                                                      color: isOpened
                                                          ? const Color(0xFF166534)
                                                          : const Color(0xFF0369A1),
                                                    ),
                                                  ),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed: _openingTargetBox ? null : _forceOpenTargetBox,
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor: const Color(0xFFEA580C),
                                                    side: const BorderSide(color: Color(0xFFEA580C)),
                                                    padding: const EdgeInsets.symmetric(
                                                        horizontal: 10, vertical: 6),
                                                    minimumSize: const Size(0, 32),
                                                  ),
                                                  icon: _openingTargetBox
                                                      ? const SizedBox(
                                                          width: 13,
                                                          height: 13,
                                                          child: CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: Color(0xFFEA580C),
                                                          ),
                                                        )
                                                      : const Icon(Icons.lock_open, size: 14),
                                                  label: Text(
                                                    _openingTargetBox
                                                        ? context.l10n.enumOpening
                                                        : context.l10n.techHomeForceOpenNewBoxBtn,
                                                    style: const TextStyle(
                                                        fontSize: 11.5, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              context.l10n.techHomeForceOpenNewBoxCardHint,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: isOpened
                                                    ? const Color(0xFF15803D)
                                                    : const Color(0xFF075985),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ],

                  // KỊCH BẢN 2: Bàn giao trực tiếp
                  RadioListTile<String>(
                    value: 'HANDOVER',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = true;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionHandoverTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionHandoverHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_action == 'HANDOVER') ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 36, bottom: 8),
                      child: TextField(
                        controller: _otpCtrl,
                        decoration: InputDecoration(
                          labelText: context.l10n.techHomeHandoverCodeLabel,
                          hintText: context.l10n.techHomeHandoverCodeHint,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // KỊCH BẢN 3: Niêm phong về Hub
                  RadioListTile<String>(
                    value: 'HUB_ESCROW',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = true;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionHubTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionHubHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_action == 'HUB_ESCROW') ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 36, bottom: 8),
                      child: TextField(
                        controller: _sealCtrl,
                        decoration: InputDecoration(
                          labelText: context.l10n.techHomeSealCodeLabel,
                          hintText: context.l10n.techHomeSealCodeHint,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // KỊCH BẢN 4: Xử lý tại chỗ (khi có hàng nhưng xử lý được ngay)
                  RadioListTile<String>(
                    value: 'QUICK_FIX',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = false;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionQuickFixKeepTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionQuickFixKeepHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                ] else ...[
                  // KHÔNG CÓ ĐƠN HÀNG HOẠT ĐỘNG
                  RadioListTile<String>(
                    value: 'QUICK_FIX',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = false;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionQuickFixTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionQuickFixHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                  RadioListTile<String>(
                    value: 'LOCK_ONLY',
                    groupValue: _action,
                    onChanged: (v) => setState(() {
                      _action = v!;
                      _lockBox = true;
                    }),
                    title: Text(
                      context.l10n.techHomeOptionLockFaultTitle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      context.l10n.techHomeOptionLockFaultHint,
                      style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                    ),
                    activeColor: _brandColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],

                // NÚT CHỌN KHÓA Ô TỦ HAY KHÔNG (Switch)
                TourAnchor('tech-box-incident-lock', child: Builder(
                  builder: (context) {
                    final bool isLockOnly = _action == 'LOCK_ONLY';
                    final bool effectiveLockBox = isLockOnly ? true : _lockBox;
                    final bool hasGoods = cellHoldsOrder(
                      cellStatus: _currentCell?['status']?.toString(),
                      hasActiveOrder: _activeOrder != null,
                    );

                    return Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: effectiveLockBox ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: effectiveLockBox ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            effectiveLockBox ? Icons.lock_outline : Icons.lock_open_outlined,
                            color: effectiveLockBox ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  effectiveLockBox
                                      ? context.l10n.techHomeLockForMaintenance
                                      : (hasGoods
                                          ? context.l10n.techHomeKeepActiveWithGoods
                                          : context.l10n.techHomeKeepActiveNormal),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: effectiveLockBox
                                        ? const Color(0xFF991B1B)
                                        : const Color(0xFF166534),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isLockOnly
                                      ? context.l10n.techHomeLockOnlyHint
                                      : (effectiveLockBox
                                          ? context.l10n.techHomeLockedHint
                                          : (hasGoods
                                              ? context.l10n.techHomeNotLockedWithGoodsHint
                                              : context.l10n.techHomeNotLockedHint)),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: effectiveLockBox
                                        ? const Color(0xFFB91C1C)
                                        : const Color(0xFF15803D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch(
                            value: effectiveLockBox,
                            onChanged: isLockOnly
                                ? null
                                : (val) => setState(() => _lockBox = val),
                            activeColor: const Color(0xFFDC2626),
                            activeTrackColor: const Color(0xFFFCA5A5),
                            inactiveThumbColor: const Color(0xFF16A34A),
                            inactiveTrackColor: const Color(0xFFBBF7D0),
                          ),
                        ],
                      ),
                    );
                  },
                )),
              ],
              const SizedBox(height: 14),

              // BƯỚC 3: LÝ DO & GHI CHÚ
              TourAnchor('tech-box-incident-notes', child: Text(
                context.l10n.techHomeStep3ReasonNotes,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              )),
              const SizedBox(height: 8),

              // 3.1: Hiển thị lý do sự cố từ User / Kiểm tra định kỳ (Read-only)
              Builder(
                builder: (context) {
                  final rawDesc = (widget.report['description'] as String?)?.trim();
                  final rawTitle = (widget.report['title'] as String?)?.trim();
                  final reportedReason = (rawDesc != null && rawDesc.isNotEmpty)
                      ? rawDesc
                      : ((rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : context.l10n.techHomeSystemRecordedIncident);
                  final isFromInspection = widget.report['periodicInspectionId'] != null ||
                      RegExp('định kỳ|routine', caseSensitive: false)
                          .hasMatch(widget.report['title'] as String? ?? '');

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isFromInspection ? Icons.checklist_outlined : Icons.report_problem_outlined,
                              size: 15,
                              color: const Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isFromInspection
                                    ? context.l10n.techHomeFailedInspectionContent
                                    : context.l10n.techHomeCustomerReportedReason,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          reportedReason,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              // 3.2: Ghi chú xử lý KTV ghi riêng
              Text(
                context.l10n.techHomeTechFieldNotesLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _ktvNotesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: context.l10n.techHomeTechFieldNotesHint,
                  hintStyle: const TextStyle(fontSize: 12.5, color: opsMutedText),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: opsBorder),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // BƯỚC 4: ẢNH HIỆN TRƯỜNG
              TourAnchor('tech-box-incident-photos', child: Text(
                context.l10n.techHomeStep4ScenePhotos,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              )),
              const SizedBox(height: 6),
              if (_existingInspection.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Color(0xFF16A34A)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.l10n.techHomeExistingScenePhotosColon(_existingInspection.length),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AttachmentStrip(
                        attachments: _existingInspection,
                        viewerTitle: context.l10n.techHomeComparisonScenePhotos,
                      ),
                    ],
                  ),
                ),
                OptionalText(
                  context.l10n.techHomeTakeMoreScenePhotos,
                  style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                ),
                const SizedBox(height: 4),
              ],
              PhotoPickerField(
                controller: _photos,
                accentColor: _brandColor,
              ),
              const SizedBox(height: 14),

              // BƯỚC 5: ẢNH TRONG QUÁ TRÌNH SỬA
              Text(
                context.l10n.techHomeStep5RepairPhotos,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.techHomeStep5RepairPhotosHint,
                style: const TextStyle(fontSize: 12, color: opsMutedText),
              ),
              const SizedBox(height: 6),
              if (_existingProgress.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Color(0xFF16A34A)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.l10n.techHomeExistingRepairPhotos(_existingProgress.length),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AttachmentStrip(
                        attachments: _existingProgress,
                        viewerTitle: context.l10n.attachmentProgress,
                      ),
                    ],
                  ),
                ),
                OptionalText(
                  context.l10n.techHomeTakeMoreRepairPhotos,
                  style: const TextStyle(fontSize: 11.5, color: opsMutedText),
                ),
                const SizedBox(height: 4),
              ],
              PhotoPickerField(
                controller: _progressPhotos,
                accentColor: const Color(0xFF2563EB),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                OpsBanner(
                  tone: OpsBannerTone.danger,
                  icon: Icons.error_outline,
                  text: _error!,
                ),
              ],
              const SizedBox(height: 18),

              TourAnchor('tech-box-incident-submit', child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle),
                  label: Text(
                    _submitting
                        ? context.l10n.techHomeUpdating
                        : context.l10n.techHomeConfirmAndUpdate,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact status badge for IoT devices (ONLINE/OFFLINE/ERROR).
class _DeviceStatusBadge extends StatelessWidget {
  const _DeviceStatusBadge(this.status);
  final String? status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'ONLINE' => const Color(0xFF16A34A),
      'OFFLINE' => const Color(0xFF6B7280),
      'ERROR' => const Color(0xFFEA580C),
      _ => opsMutedText,
    };
    final label = switch (status) {
      'ONLINE' => 'Online',
      'OFFLINE' => 'Offline',
      'ERROR' => context.l10n.commonError,
      _ => status ?? '',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('$value');
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}

List<Map<String, dynamic>> _sortCellsByColumn(
  List<Map<String, dynamic>> cells,
) {
  final sorted = [...cells];
  sorted.sort(
    (a, b) =>
        (_asInt(a['colIndex']) ?? 0).compareTo(_asInt(b['colIndex']) ?? 0),
  );
  return sorted;
}

int _countCells(
  List<Map<String, dynamic>> cells,
  String expected, {
  String field = 'status',
}) => cells
    .where((cell) => cell[field]?.toString().toUpperCase() == expected)
    .length;

String _cellTypeLabel(String? type) => switch (type) {
  'DRONE' => L10n.current.groupDrone,
  'XL' => 'XL',
  'STANDARD' => L10n.current.techHomeCellTypeStandard,
  null => L10n.current.techHomeCellTypeStandard,
  _ => type,
};

/// Lý do mở khẩn cấp hay gặp; mục cuối cho phép nhập lý do khác.
List<String> get _forceOpenReasons => [
  L10n.current.techHomeForceOpenReasonForgotPin,
  L10n.current.techHomeForceOpenReasonJammed,
  L10n.current.techHomeForceOpenReasonTicketCheck,
  L10n.current.techHomeForceOpenReasonManagement,
  L10n.current.techHomeForceOpenReasonEmergency,
];
String get _forceOpenOtherReason => L10n.current.techHomeForceOpenReasonOther;

/// Dữ liệu KTV nhập trước khi mở ô khẩn cấp (CONTRACTS §2).
class _ForceOpenInput {
  const _ForceOpenInput({
    required this.reason,
    this.note,
    this.attachments = const [],
  });

  final String reason;
  final String? note;

  /// ReportAttachmentRequest đã tải lên — chỉ có khi mở gắn với một phiếu.
  final List<Map<String, dynamic>> attachments;
}

/// Câu báo khi tủ nhận lệnh mở. Máy chủ cũ không trả `status` ⇒ chỉ nói "đã gửi lệnh".
String _forceOpenSuccessText(ForceOpenResult result, String boxLabel) {
  if (result.status == null) return L10n.current.techHomeForceOpenSent(boxLabel);
  return result.message ?? L10n.current.techHomeForceOpenConfirmed(boxLabel);
}

/// Dialog nhập lý do mở khẩn cấp (bắt buộc), ghi chú và — khi gắn với phiếu
/// [reportId] — ảnh hiện trường (tải lên ngay trong dialog để thấy tiến độ).
/// `null` = KTV huỷ.
Future<_ForceOpenInput?> _promptForceOpen(
  BuildContext context, {
  required String boxLabel,
  int? reportId,
  bool isRelocateTarget = false,
}) {
  final reasons = isRelocateTarget
      ? [L10n.current.techHomeForceOpenReasonRelocate, ..._forceOpenReasons]
      : _forceOpenReasons;
  var selected = reasons.first;
  final otherCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final photos = PhotoPickerController(maxPhotos: _staffPhotosPerRequest);
  var uploading = false;
  String? error;

  return showDialog<_ForceOpenInput>(
    context: context,
    barrierDismissible: false,
    // Controller được huỷ khi dialog gỡ khỏi cây (sau hiệu ứng đóng).
    builder: (ctx) => ControllerDisposer(
      controllers: [otherCtrl, noteCtrl, photos],
      child: StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.lock_open, color: Color(0xFFEA580C), size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isRelocateTarget
                      ? context.l10n.techHomeForceOpenNewBoxTitle(boxLabel)
                      : context.l10n.techHomeForceOpenTitle(boxLabel),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRelocateTarget
                      ? (reportId != null
                          ? context.l10n.techHomeForceOpenNewBoxHintWithTicket(reportId)
                          : context.l10n.techHomeForceOpenNewBoxHint)
                      : (reportId != null
                          ? context.l10n.techHomeForceOpenHintWithTicket(reportId)
                          : context.l10n.techHomeForceOpenHint),
                  style: const TextStyle(fontSize: 12.5, color: opsMutedText),
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.techHomeForceOpenReasonLabel,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: selected,
                  isExpanded: true,
                  decoration: InputDecoration(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: [
                    for (final r in [...reasons, _forceOpenOtherReason])
                      DropdownMenuItem(
                        value: r,
                        child: Text(r, style: const TextStyle(fontSize: 12)),
                      ),
                  ],
                  onChanged: uploading
                      ? null
                      : (val) {
                          if (val != null) setLocal(() => selected = val);
                        },
                ),
                if (selected == _forceOpenOtherReason) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: otherCtrl,
                    enabled: !uploading,
                    maxLength: 255,
                    decoration: InputDecoration(
                      labelText: context.l10n.techHomeEnterReason,
                      isDense: true,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  enabled: !uploading,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    label: OptionalText(context.l10n.techHomeNoteOptional),
                    isDense: true,
                  ),
                ),
                if (reportId != null) ...[
                  const SizedBox(height: 4),
                  OptionalText(
                    context.l10n.techHomeScenePhotosOptional(photos.maxPhotos),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  PhotoPickerField(
                    controller: photos,
                    enabled: !uploading,
                    thumbSize: 64,
                    accentColor: const Color(0xFFEA580C),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error!,
                    style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: uploading ? null : () => Navigator.pop(ctx),
              child: Text(context.l10n.commonCancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: uploading
                  ? null
                  : () async {
                      final reason = selected == _forceOpenOtherReason
                          ? otherCtrl.text.trim()
                          : selected;
                      if (reason.isEmpty) {
                        setLocal(() => error = context.l10n.techHomeForceOpenReasonRequired);
                        return;
                      }
                      setLocal(() {
                        uploading = true;
                        error = null;
                      });
                      try {
                        final attachments = reportId != null
                            ? await photos.uploadAll()
                            : const <Map<String, dynamic>>[];
                        if (ctx.mounted) {
                          final note = noteCtrl.text.trim();
                          Navigator.pop(
                            ctx,
                            _ForceOpenInput(
                              reason: reason,
                              note: note.isEmpty ? null : note,
                              attachments: attachments,
                            ),
                          );
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          setLocal(() {
                            uploading = false;
                            error = LockerOpsService.errorMessage(e);
                          });
                        }
                      }
                    },
              child: Text(uploading ? context.l10n.ordUploadingPhotos : context.l10n.techHomeConfirmOpen),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Sheet gia hạn SLA: chọn số giờ (lọc theo trần admin cấu hình), lý do bắt
/// buộc; gửi `{hours, reason}` và chỉ đóng khi server chấp nhận — trả về phiếu
/// sau gia hạn. Lỗi (SLA_EXTENSION_*) hiện ngay trong sheet.
class _ExtendSlaSheet extends StatefulWidget {
  const _ExtendSlaSheet({
    required this.report,
    required this.service,
    required this.currentDue,
    required this.policy,
  });

  final Map<String, dynamic> report;
  final LockerOpsService service;
  final DateTime? currentDue;
  final SlaExtensionPolicy policy;

  @override
  State<_ExtendSlaSheet> createState() => _ExtendSlaSheetState();
}

class _ExtendSlaSheetState extends State<_ExtendSlaSheet> {
  List<String> get _presetReasons => [
    context.l10n.techHomeSlaReasonWaitingParts,
    context.l10n.techHomeSlaReasonDeepCircuitCheck,
    context.l10n.techHomeSlaReasonHardToReach,
    context.l10n.techHomeSlaReasonBuildingOps,
  ];

  final _reasonCtrl = TextEditingController();
  SlaExtensionLimits _limits = const SlaExtensionLimits();
  int _hours = 4;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLimits();
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  /// Đọc trần giờ/lần để chỉ cho chọn mức hợp lệ. Không đọc được thì server
  /// vẫn kiểm và trả lỗi rõ (SLA_EXTENSION_HOURS_EXCEEDED).
  Future<void> _loadLimits() async {
    try {
      final settings = await widget.service.lockerPublicSettings();
      if (!mounted) return;
      final limits = SlaExtensionLimits.fromSettings(settings);
      final options = limits.hourOptions();
      setState(() {
        _limits = limits;
        if (!options.contains(_hours)) {
          _hours = options.where((h) => h <= _hours).fold(options.first, (a, b) => b);
        }
      });
    } catch (_) {
      // Giữ lựa chọn mặc định; server là nơi quyết định giới hạn.
    }
  }

  Future<void> _submit() async {
    final reportId = _asInt(widget.report['id']);
    if (reportId == null) return;
    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = context.l10n.techHomeSlaReasonRequired);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final updated = await widget.service.extendReportSla(
        reportId,
        hours: _hours,
        reason: reason,
      );
      if (mounted) Navigator.pop(context, updated);
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = LockerOpsService.errorMessage(e);
        });
      }
    }
  }

  String _fmt(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)} ${two(dt.day)}/${two(dt.month)}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final current = widget.currentDue;
    final base = current != null && current.isAfter(now) ? current : now;
    final preview = base.add(Duration(hours: _hours));
    final options = _limits.hourOptions();
    final usage = widget.policy.usageLabel ??
        (_limits.maxExtensions != null
            ? context.l10n.techHomeMaxExtensionsPerTicket('${_limits.maxExtensions}')
            : null);
    final maxHoursPerExtension = _limits.maxHoursPerExtension;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.more_time_rounded,
                        color: Color(0xFFD97706), size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.techHomeExtendSlaTitle('${widget.report['id']}'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: opsDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.report['title'] ?? ''}',
                          style: const TextStyle(fontSize: 12, color: opsMutedText),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (usage != null) ...[
                const SizedBox(height: 10),
                _MiniPill(
                  icon: Icons.repeat,
                  text: usage,
                  color: const Color(0xFFB45309),
                ),
              ],
              const SizedBox(height: 12),
              TourAnchor('tech-extend-due', child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.techHomeCurrentDueLabel,
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF92400E))),
                        Text(
                          current != null ? _fmt(current) : context.l10n.commonUndetermined,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 12, color: Color(0xFFFDE68A)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.techHomeNewDueLabel,
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB45309))),
                        Text(
                          _fmt(preview),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 14),
              Text(
                maxHoursPerExtension != null
                    ? context.l10n.techHomePickExtensionHoursCapped('$maxHoursPerExtension')
                    : context.l10n.techHomePickExtensionHours,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.bold, color: opsDark),
              ),
              const SizedBox(height: 8),
              TourAnchor('tech-extend-hours', child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final h in options)
                    ChoiceChip(
                      label: Text(context.l10n.techHomePlusHours(h)),
                      selected: _hours == h,
                      selectedColor: const Color(0xFFFDE68A),
                      onSelected: _submitting
                          ? null
                          : (_) => setState(() => _hours = h),
                    ),
                ],
              )),
              const SizedBox(height: 14),
              Text(context.l10n.techHomeExtensionReasonLabel,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold, color: opsDark)),
              const SizedBox(height: 6),
              TourAnchor('tech-extend-reason', child: TextField(
                controller: _reasonCtrl,
                enabled: !_submitting,
                maxLines: 2,
                maxLength: 1000,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: context.l10n.techHomeExtensionReasonHint,
                  hintStyle: const TextStyle(fontSize: 12.5, color: opsMutedText),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              )),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in _presetReasons)
                    ActionChip(
                      label: Text(preset, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      onPressed: _submitting
                          ? null
                          : () => setState(() => _reasonCtrl.text = preset),
                    ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                OpsBanner(
                  tone: OpsBannerTone.danger,
                  icon: Icons.error_outline,
                  text: _error!,
                ),
              ],
              const SizedBox(height: 16),
              TourAnchor('tech-extend-submit', child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    _submitting ? context.l10n.commonSending : context.l10n.techHomeConfirmExtendSla,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ảnh KTV đã gắn vào phiếu (INSPECTION / PROGRESS / RESOLUTION) kèm nút xoá
/// ảnh tải nhầm. Server chỉ cho xoá ảnh của chính mình (ATTACHMENT_DELETE_FORBIDDEN).
class _MyReportPhotosSection extends StatefulWidget {
  const _MyReportPhotosSection({
    required this.reportId,
    required this.service,
    required this.myUserId,
  });

  final int reportId;
  final LockerOpsService service;
  final String? myUserId;

  @override
  State<_MyReportPhotosSection> createState() => _MyReportPhotosSectionState();
}

class _MyReportPhotosSectionState extends State<_MyReportPhotosSection> {
  List<ReportAttachment> _photos = const [];
  bool _loading = true;
  String? _error;
  int? _deletingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await widget.service.reportAttachments(widget.reportId);
      if (!mounted) return;
      final me = int.tryParse(widget.myUserId ?? '');
      setState(() {
        _photos = ReportAttachment.listFrom(raw)
            .where((a) =>
                a.id != null &&
                a.stage != ReportStage.report &&
                (a.uploadedByUserId == null || a.uploadedByUserId == me))
            .toList();
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = LockerOpsService.errorMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _delete(ReportAttachment photo) async {
    final id = photo.id;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(context.l10n.techHomeDeletePhotoTitle),
        content: Text(
          context.l10n.techHomeDeletePhotoBody(ReportStage.label(photo.stage), widget.reportId),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _deletingId = id);
    try {
      await widget.service.deleteReportAttachment(widget.reportId, id);
      technicianInspectionCache[widget.reportId]
          ?.removeWhere((a) => a.id == id || a.url == photo.url);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.techHomePhotoDeleted)),
        );
      }
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(LockerOpsService.errorMessage(e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();
    if (_error != null) {
      return _RetryBanner(
        message: context.l10n.techHomeTicketPhotosLoadFailed(_error!),
        onRetry: () {
          setState(() => _loading = true);
          _load();
        },
      );
    }
    if (_photos.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.photo_library_outlined, size: 16, color: opsPrimary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.l10n.techHomeYourAttachedPhotos(_photos.length),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  color: opsDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in _photos)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      p.previewUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 72,
                        height: 72,
                        color: const Color(0xFFF1F5F9),
                        child: const Icon(Icons.broken_image_outlined,
                            color: opsMutedText),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        switch (p.stage) {
                          ReportStage.inspection => context.l10n.techHomeStageOnSite,
                          ReportStage.progress => context.l10n.techHomeStageRepairing,
                          ReportStage.resolution => context.l10n.techHomeAcceptanceAction,
                          _ => context.l10n.attachmentPhoto,
                        },
                        style: const TextStyle(fontSize: 9, color: Colors.white),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    top: -6,
                    child: _deletingId == p.id
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : InkWell(
                            onTap: _deletingId != null ? null : () => _delete(p),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Color(0xFFDC2626),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Banner lỗi tải kèm nút "Thử lại" (không thay dữ liệu bằng trạng thái rỗng).
class _RetryBanner extends StatelessWidget {
  const _RetryBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: Color(0xFFDC2626)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF991B1B)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(context.l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}

/// Pill nhỏ trong banner tổng quan sự cố của tab "Sự cố" (Queue).
class _QueueStatChip extends StatelessWidget {
  const _QueueStatChip({
    required this.label,
    required this.color,
    this.isSolid = false,
  });

  final String label;
  final Color color;
  final bool isSolid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isSolid ? color : Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: isSolid ? null : Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    this.icon,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? color.withValues(alpha: 0.12)
            : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? color : color.withValues(alpha: 0.22),
          width: highlight ? 1.5 : 1.0,
        ),
        boxShadow: highlight
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.18),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(4.5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            value,
            style: TextStyle(
              fontSize: 18.5,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: highlight ? color : const Color(0xFF475569),
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.icon,
    required this.text,
    this.color = opsPrimary,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: onTap != null ? 0.35 : 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.open_in_new, size: 11, color: color),
          ],
        ],
      ),
    );
    if (onTap == null) return pill;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: pill,
      ),
    );
  }
}

class _SlaCountdownBadge extends StatefulWidget {
  final DateTime? dueAt;
  final DateTime? createdAt;

  /// Số giờ SLA server trả; `null` ⇒ chỉ dựa vào [dueAt].
  final int? slaHours;
  final String status;
  final bool isExtended;
  final int? extendedHours;

  const _SlaCountdownBadge({
    required this.dueAt,
    this.createdAt,
    this.slaHours,
    required this.status,
    this.isExtended = false,
    this.extendedHours,
  });

  @override
  State<_SlaCountdownBadge> createState() => _SlaCountdownBadgeState();
}

class _SlaCountdownBadgeState extends State<_SlaCountdownBadge> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!isReportClosed(widget.status)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isReportClosed(widget.status)) return const SizedBox.shrink();

    DateTime? targetTime = widget.dueAt;
    if (targetTime == null &&
        widget.createdAt != null &&
        widget.slaHours != null) {
      targetTime = widget.createdAt!.add(Duration(hours: widget.slaHours!));
    }
    if (targetTime == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final diff = targetTime.difference(now);

    String pad(int n) => n.toString().padLeft(2, '0');

    if (!diff.isNegative) {
      final h = diff.inHours;
      final m = diff.inMinutes.remainder(60);
      final s = diff.inSeconds.remainder(60);
      final isExt = widget.isExtended && (widget.extendedHours ?? 0) > 0;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: isExt ? const Color(0xFFFFFBEB) : const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isExt ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isExt ? Icons.update : Icons.timer_outlined,
              size: 12,
              color: isExt ? const Color(0xFFB45309) : const Color(0xFF059669),
            ),
            const SizedBox(width: 3.5),
            Text(
              isExt
                  ? context.l10n.techHomeSlaRemainingExtended('${pad(h)}:${pad(m)}:${pad(s)}', '${widget.extendedHours}')
                  : context.l10n.techHomeSlaRemaining('${pad(h)}:${pad(m)}:${pad(s)}'),
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isExt ? const Color(0xFFB45309) : const Color(0xFF059669),
              ),
            ),
          ],
        ),
      );
    } else {
      final absDiff = diff.abs();
      final h = absDiff.inHours;
      final m = absDiff.inMinutes.remainder(60);
      final s = absDiff.inSeconds.remainder(60);
      final isExt = widget.isExtended && (widget.extendedHours ?? 0) > 0;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFFCA5A5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 12, color: Color(0xFFDC2626)),
            const SizedBox(width: 3.5),
            Text(
              isExt
                  ? context.l10n.techHomeSlaOverdueByExtended('${pad(h)}:${pad(m)}:${pad(s)}', '${widget.extendedHours}')
                  : context.l10n.techHomeSlaOverdueBy('${pad(h)}:${pad(m)}:${pad(s)}'),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      );
    }
  }
}
