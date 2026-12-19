import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:smart_laundry_locker/core/media/media.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/user_report_detail_sheet.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/pages/create_report_page.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_incident_customer_view.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/process_link_button.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// View of the customer's own locker fault reports
/// (`GET /api/lockers/my-reports`), so they can see claim/resolve progress
/// without having to ask maintenance directly. Shows the report photos by
/// stage and lets the owner add more REPORT photos while not RESOLVED.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key, this.initialReportId, this.service});

  /// Deep link `/locker/my-reports?reportId=<id>`: mở chi tiết phiếu sau khi tải.
  final int? initialReportId;
  final LockerOpsService? service;

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  late final LockerOpsService _service;

  /// Phiếu sự cố ô tủ (RPT-…).
  List<Map<String, dynamic>> _lockerReports = [];

  /// Phiếu sự cố giao hàng drone (INC-…) của các đơn mình gửi / nhận — chung danh sách với
  /// phiếu tủ, mỗi phần tử mang cờ [_droneKey].
  List<Map<String, dynamic>> _droneIncidents = [];
  int? _myUserId;

  static const _droneKey = '__droneIncident';

  static bool _isDrone(Map<String, dynamic> r) => r[_droneKey] == true;

  /// Danh sách chung: phiếu tủ + phiếu drone.
  List<Map<String, dynamic>> _reports = [];
  bool _loading = true;
  bool _openedInitial = false;
  StreamSubscription<AppEvent>? _eventSub;

  int _selectedTab = 0;
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LockerOpsService();
    TokenService.getUserId().then((id) {
      if (mounted) setState(() => _myUserId = int.tryParse(id ?? ''));
    }).catchError((Object _) {});
    _load();
    // KTV nhận/xử lý/từ chối phiếu (thông báo `locker.report.*`) ⇒ cập nhật
    // tiến trình ngay, không cần kéo làm mới.
    // Socket nối lại / app mở lại từ nền ⇒ tin lúc đó đã mất, tải lại ngầm.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      if (event is ReportUpdatedEvent ||
          event is DroneIncidentChangedEvent ||
          event is RealtimeResyncEvent) {
        _load(silent: true);
      }
    });
    // Server không báo chủ phiếu khi KTV ghi nhật ký / trả phiếu ⇒ còn phiếu
    // chưa đóng thì làm mới ngầm theo chu kỳ khi đang xem danh sách.
    _pollTimer = Timer.periodic(_pollInterval, (_) => _poll());
  }

  static const Duration _pollInterval = Duration(seconds: 20);
  Timer? _pollTimer;
  bool _polling = false;

  Future<void> _poll() async {
    if (!mounted || _loading || _polling) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (!_reports.any((r) => _isDrone(r) ? !droneIncidentClosed(r) : !isReportClosed(r['status']))) {
      return;
    }
    _polling = true;
    try {
      await _load(silent: true);
    } finally {
      _polling = false;
    }
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  void _openInitialReportOnce() {
    final id = widget.initialReportId;
    if (id == null || _openedInitial || !mounted) return;
    _openedInitial = true;
    final report = _lockerReports
        .where((r) => '${r['id']}' == '$id')
        .firstOrNull;
    // Phiếu chưa có trong danh sách (vừa tạo / danh sách lỗi) vẫn mở được: sheet
    // tự tải chi tiết bằng id.
    UserReportDetailSheet.show(
      context,
      report: report ?? {'id': id},
      onChanged: _load,
    );
  }

  /// [silent]: tải lại ngầm khi có tin realtime — giữ danh sách đang hiện, lỗi
  /// thì im lặng (lần kéo làm mới sau sẽ báo).
  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      // Phiếu drone tải song song; lỗi phiếu drone không làm mất danh sách phiếu tủ.
      final droneFuture = _service
          .myDroneIncidents()
          .then<List<Map<String, dynamic>>?>((v) => v)
          .catchError((Object _) => null);
      final reports = await _service.myReports();
      final drone = await droneFuture;
      if (!mounted) return;
      setState(() {
        _lockerReports = reports;
        if (drone != null) {
          _droneIncidents = [
            for (final i in drone) {...i, _droneKey: true},
          ];
        }
        _reports = [..._lockerReports, ..._droneIncidents];
      });
    } catch (e) {
      if (!mounted || silent) return;
      SmartDialog.showToast(LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    _openInitialReportOnce();
  }

  static DateTime? _parseReportDate(Map<String, dynamic> r) {
    final raw = r['createdAt'] ?? r['updatedAt'] ?? r['resolvedAt'];
    if (raw == null) return null;
    return parseServerDateTime(raw);
  }

  static String _dateGroupLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return L10n.current.commonToday;
    if (diff == 1) return L10n.current.commonYesterday;
    return L10n.current.dateDayMonthYear(d.day, d.month, d.year);
  }

  static bool _isRecent(DateTime? d) {
    if (d == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays.abs();
    return diff <= 7;
  }

  int get _countRecent =>
      _reports.where((r) => _isRecent(_parseReportDate(r))).length;

  /// Người gửi của đơn mới quyết định phương án (chưa biết user thì coi như người gửi).
  bool _isSenderOf(Map<String, dynamic> incident) =>
      _myUserId == null || '${incident['customerUserId']}' == '$_myUserId';

  /// Nhóm cho bộ lọc: OPEN / IN_PROGRESS / RESOLVED — phiếu drone "chờ bạn phản hồi" tính là
  /// đang xử lý (Lock.R đã xử lý tới bước đề xuất).
  String _bucketOf(Map<String, dynamic> r) {
    if (_isDrone(r)) {
      final bucket = droneIncidentCustomerSummary(r, isSender: _isSenderOf(r)).bucket;
      return switch (bucket) {
        DroneIncidentBucket.resolved => 'RESOLVED',
        DroneIncidentBucket.open => 'OPEN',
        _ => 'IN_PROGRESS',
      };
    }
    final s = (r['status'] as String? ?? 'OPEN').toUpperCase();
    if (isReportClosed(s)) return 'RESOLVED';
    return s == 'IN_PROGRESS' ? 'IN_PROGRESS' : 'OPEN';
  }

  static int _droneRecoveryPhotoCount(Map<String, dynamic> incident) =>
      ((incident['evidence'] as List?) ?? const [])
          .whereType<Map>()
          .where((e) => '${e['stage']}'.toUpperCase() == 'RECOVERY')
          .length;

  bool _hasPhotos(Map<String, dynamic> r) => _isDrone(r)
      ? _droneRecoveryPhotoCount(r) > 0
      : ReportAttachment.listFrom(r['attachments']).isNotEmpty;

  int get _countOpen => _reports.where((r) => _bucketOf(r) == 'OPEN').length;

  int get _countInProgress =>
      _reports.where((r) => _bucketOf(r) == 'IN_PROGRESS').length;

  int get _countResolved =>
      _reports.where((r) => _bucketOf(r) == 'RESOLVED').length;

  int get _countWithPhotos => _reports.where(_hasPhotos).length;

  int get _countDrone => _droneIncidents.length;

  void _setFilter(String key) {
    setState(() {
      _filter = (_filter == key && key != 'ALL') ? 'ALL' : key;
    });
  }

  String _filterLabel(String filter) {
    return switch (filter) {
      'RECENT' => context.l10n.ordTabRecent,
      'OPEN' => context.l10n.mrAwaiting,
      'IN_PROGRESS' => context.l10n.stProcessing,
      'RESOLVED' => context.l10n.stDone,
      'PHOTOS' => context.l10n.rfHasPhoto,
      'DRONE' => context.l10n.mrFilterDrone,
      _ => context.l10n.commonAll,
    };
  }

  List<Map<String, dynamic>> get _visibleReports {
    return _reports.where((r) {
      return switch (_filter) {
        'OPEN' || 'IN_PROGRESS' || 'RESOLVED' => _bucketOf(r) == _filter,
        'RECENT' => _isRecent(_parseReportDate(r)),
        'PHOTOS' => _hasPhotos(r),
        'DRONE' => _isDrone(r),
        'ALL' => true,
        _ => true,
      };
    }).toList();
  }

  List<MapEntry<String, List<Map<String, dynamic>>>> get _groupedReports {
    final visible = _visibleReports;
    if (visible.isEmpty) return const [];

    final withDates = visible
        .map((r) => (report: r, date: _parseReportDate(r)))
        .toList()
      ..sort((a, b) {
        if (a.date == null && b.date == null) {
          final idA = int.tryParse('${a.report['id']}') ?? 0;
          final idB = int.tryParse('${b.report['id']}') ?? 0;
          return idB.compareTo(idA);
        }
        if (a.date == null) return 1;
        if (b.date == null) return -1;
        return b.date!.compareTo(a.date!);
      });

    final map = <String, List<Map<String, dynamic>>>{};
    for (final item in withDates) {
      final key =
          item.date == null ? context.l10n.mrUnknownTime : _dateGroupLabel(item.date!);
      (map[key] ??= []).add(item.report);
    }
    return map.entries.toList();
  }

  Widget _buildTabButton({
    required int index,
    required String title,
    required IconData icon,
    int? count,
  }) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            if (count != null && count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReportsList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AislBrand.navy),
      );
    }
    if (_reports.isEmpty) {
      return RefreshIndicator(
        color: AislBrand.navy,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            OpsEmptyState(
              icon: LucideIcons.clipboardCheck,
              title: context.l10n.mrNone,
              subtitle:
                  context.l10n.mrNoneHint,
            ),
            const SizedBox(height: 16),
            Center(
              child: TourAnchor('my-reports-empty', child: ElevatedButton.icon(
                onPressed: () => setState(() => _selectedTab = 1),
                icon: const Icon(LucideIcons.plusCircle, size: 16),
                label: Text(context.l10n.mrReportNow),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              )),
            ),
          ],
        ),
      );
    }

    final visible = _visibleReports;
    if (visible.isEmpty) {
      return RefreshIndicator(
        color: AislBrand.navy,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 32),
          children: [
            OpsEmptyState(
              icon: LucideIcons.clipboardList,
              title: context.l10n.mrNoMatch,
              subtitle:
                  context.l10n.mrNoMatchFilter(_filterLabel(_filter)),
            ),
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton.icon(
                onPressed: () => _setFilter('ALL'),
                icon: const Icon(LucideIcons.rotateCcw, size: 15),
                label: Text(context.l10n.mrViewAll),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final groups = _groupedReports;
    final items = <_ReportListItem>[];
    for (final entry in groups) {
      items.add(_ReportListItem.header(entry.key));
      for (final r in entry.value) {
        items.add(_ReportListItem.report(r));
      }
    }
    final firstReport = items.indexWhere((e) => !e.isHeader);

    return RefreshIndicator(
      color: AislBrand.navy,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final item = items[i];
          if (item.isHeader) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                item.header!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ctx.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
            );
          }
          final report = item.report!;
          final Widget card = _isDrone(report)
              ? _DroneIncidentReportCard(
                  incident: report,
                  isSender: _isSenderOf(report),
                  onTap: () => DroneIncidentDetailSheet.show(
                    context,
                    incident: report,
                    service: _service,
                    onChanged: () => _load(silent: true),
                  ),
                )
              : _ReportCard(report: report, onChanged: _load);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: i == firstReport
                ? TourAnchor('my-reports-first', child: card)
                : card,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pageBg,
      body: Column(
        children: [
          BrandHeroHeader(
            art: HeroArt.report,
            eyebrow: context.l10n.mrEyebrow,
            title: context.l10n.profileMyReports,
            subtitle: context.l10n.mrSubtitle,
            onBack: () => Navigator.of(context).maybePop(),
            trailing: TourAnchor('my-reports-refresh', child: BrandCircleIconButton(
              icon: LucideIcons.refreshCw,
              iconSize: 18,
              onTap: _load,
            )),
          ),
          TourAnchor('my-reports-tabs', child: Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    index: 0,
                    title: context.l10n.profileMyReports,
                    count: _reports.length,
                    icon: LucideIcons.history,
                  ),
                ),
                Expanded(
                  child: TourAnchor('my-reports-tab-new', child: _buildTabButton(
                    index: 1,
                    title: context.l10n.mrNewReport,
                    icon: LucideIcons.plusCircle,
                  )),
                ),
              ],
            ),
          )),
          // Sơ đồ: ô hỏng khi gửi hoặc nhận đồ — báo ở đâu, đồ được chuyển thế nào (F3-G24)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: TourAnchor(
                'my-reports-process',
                child: ProcessLinkButton(process: 'customer-box-fault', dense: true),
              ),
            ),
          ),
          if (_selectedTab == 0 && _reports.isNotEmpty)
            TourAnchor('my-reports-filters', child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: [
                  _ReportTypeChip(
                    label: context.l10n.commonAll,
                    count: _reports.length,
                    selected: _filter == 'ALL',
                    onTap: () => _setFilter('ALL'),
                  ),
                  const SizedBox(width: 8),
                  _ReportTypeChip(
                    label: context.l10n.ordTabRecent,
                    count: _countRecent,
                    selected: _filter == 'RECENT',
                    onTap: () => _setFilter('RECENT'),
                  ),
                  const SizedBox(width: 8),
                  _ReportTypeChip(
                    label: context.l10n.mrAwaiting,
                    count: _countOpen,
                    selected: _filter == 'OPEN',
                    onTap: () => _setFilter('OPEN'),
                  ),
                  const SizedBox(width: 8),
                  _ReportTypeChip(
                    label: context.l10n.stProcessing,
                    count: _countInProgress,
                    selected: _filter == 'IN_PROGRESS',
                    onTap: () => _setFilter('IN_PROGRESS'),
                  ),
                  const SizedBox(width: 8),
                  _ReportTypeChip(
                    label: context.l10n.stDone,
                    count: _countResolved,
                    selected: _filter == 'RESOLVED',
                    onTap: () => _setFilter('RESOLVED'),
                  ),
                  if (_countDrone > 0) ...[
                    const SizedBox(width: 8),
                    _ReportTypeChip(
                      key: const ValueKey('my-reports-filter-drone'),
                      label: context.l10n.mrFilterDrone,
                      count: _countDrone,
                      selected: _filter == 'DRONE',
                      onTap: () => _setFilter('DRONE'),
                    ),
                  ],
                  if (_countWithPhotos > 0) ...[
                    const SizedBox(width: 8),
                    _ReportTypeChip(
                      label: context.l10n.rfHasPhoto,
                      count: _countWithPhotos,
                      selected: _filter == 'PHOTOS',
                      onTap: () => _setFilter('PHOTOS'),
                    ),
                  ],
                ],
              ),
            )),
          Expanded(
            child: _selectedTab == 0
                ? _buildReportsList()
                : CreateReportPage(
                    lockerId: '',
                    cabinetId: '',
                    isEmbedded: true,
                    onSuccess: () {
                      _load();
                      setState(() => _selectedTab = 0);
                    },
                    onCancel: () {
                      setState(() => _selectedTab = 0);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReportListItem {
  const _ReportListItem._({this.header, this.report});
  factory _ReportListItem.header(String h) => _ReportListItem._(header: h);
  factory _ReportListItem.report(Map<String, dynamic> r) =>
      _ReportListItem._(report: r);

  final String? header;
  final Map<String, dynamic>? report;

  bool get isHeader => header != null;
}

class _ReportTypeChip extends StatelessWidget {
  const _ReportTypeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeBg = isDark ? Colors.white : const Color(0xFF0F172A);
    final activeFg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final inactiveBg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF1F5F9);
    final inactiveBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE2E8F0);
    final inactiveFg = context.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : const Color(0xFF0F172A).withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
          decoration: BoxDecoration(
            color: selected ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? activeBg : inactiveBorder,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? activeFg : inactiveFg,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 5),
                Text(
                  '($count)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? activeFg.withValues(alpha: 0.75)
                        : context.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.onChanged});
  final Map<String, dynamic> report;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final status = (report['status'] as String? ?? 'OPEN').toUpperCase();
    final isResolved = isReportClosed(status);
    final isInProgress = status == 'IN_PROGRESS';
    // KTV kiểm tra không đúng mô tả: phiếu đóng, xem phản hồi trong chi tiết.
    final isRejected = status == 'REJECTED';

    final statusText = isRejected
        ? context.l10n.stNotConfirmed
        : isResolved
            ? context.l10n.stDone
            : (isInProgress ? context.l10n.stProcessing : context.l10n.mrAwaiting);
    final statusColor = isRejected
        ? const Color(0xFF475569)
        : isResolved
            ? const Color(0xFF15803D)
            : (isInProgress ? const Color(0xFFD97706) : const Color(0xFF0284C7));
    final statusBg = isRejected
        ? const Color(0xFFF1F5F9)
        : isResolved
            ? const Color(0xFFDCFCE7)
            : (isInProgress ? const Color(0xFFFEF3C7) : const Color(0xFFE0F2FE));

    final title = report['title']?.toString().trim();
    final description = report['description']?.toString().trim();
    final lockerLabel =
        report['lockerName'] ?? report['lockerCode'] ?? report['lockerId'];
    final attachments = ReportAttachment.listFrom(report['attachments']);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => UserReportDetailSheet.show(
          context,
          report: report,
          onChanged: onChanged,
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Mã phiếu & Trạng thái
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isResolved
                                ? LucideIcons.circleCheck
                                : (isInProgress ? LucideIcons.wrench : LucideIcons.alertTriangle),
                            size: 14,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.mrTicketHash(report['id'] ?? ''),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Tiêu đề sự cố & Mô tả ngắn
              if (title != null && title.isNotEmpty) ...[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
              ] else if (description != null && description.isNotEmpty) ...[
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
              ],

              // Điểm tủ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.warehouse, size: 13, color: Color(0xFF64748B)),
                      SizedBox(width: 6),
                      Text(
                        context.l10n.mrLockerPoint,
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  Flexible(
                    child: Text(
                      '${lockerLabel ?? '-'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),

              // Ô tủ (nếu có)
              if (report['boxNumber'] != null) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.grid3x3, size: 13, color: Color(0xFF64748B)),
                        SizedBox(width: 6),
                        Text(
                          context.l10n.mrBox,
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    Text(
                      context.l10n.boxNumberLabel('${report['boxNumber']}'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ],

              // Thời gian gửi
              if (report['createdAt'] != null) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.clock, size: 13, color: Color(0xFF64748B)),
                        SizedBox(width: 6),
                        Text(
                          context.l10n.rfSentAt,
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    Flexible(
                      child: Text(
                        fmtDateTime(report['createdAt']),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 8),

              // Footer: Badges đính kèm + Xem chi tiết >
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (attachments.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(LucideIcons.image, size: 11, color: Color(0xFF0284C7)),
                                const SizedBox(width: 3.5),
                                Text(
                                  context.l10n.crPhotoCount(attachments.length),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0284C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (isResolved)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.circleCheck, size: 11, color: Color(0xFF15803D)),
                                SizedBox(width: 3.5),
                                Text(
                                  context.l10n.enumCompleted,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.rfViewDetail,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(LucideIcons.chevronRight, size: 13, color: Color(0xFF0284C7)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Phiếu sự cố giao hàng drone (INC-…) trong "Báo cáo sự cố" — cùng khung thẻ phiếu ô tủ, thay
/// "Điểm tủ / Ô" bằng đơn gặp sự cố và đơn giao lại; dòng mô tả là câu tình trạng cho khách
/// ("Đơn của bạn đang được giao lại ORD-…").
class _DroneIncidentReportCard extends StatelessWidget {
  const _DroneIncidentReportCard({
    required this.incident,
    required this.isSender,
    required this.onTap,
  });

  final Map<String, dynamic> incident;
  final bool isSender;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final summary = droneIncidentCustomerSummary(incident, isSender: isSender);
    final bucket = droneIncidentBucketColors(summary.bucket);
    final tone = summary.colors;
    final resolved = summary.bucket == DroneIncidentBucket.resolved;
    final orderCode = '${incident['orderCode'] ?? ''}'.trim().isNotEmpty
        ? '${incident['orderCode']}'.trim()
        : '#${incident['orderId'] ?? ''}';
    final redeliveryCode = droneIncidentRedeliveryCode(incident);
    final photos = _MyReportsPageState._droneRecoveryPhotoCount(incident);

    Widget infoRow(IconData icon, String label, String value, {Key? key}) => Padding(
          key: key,
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 13, color: const Color(0xFF64748B)),
                  const SizedBox(width: 6),
                  Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        );

    Widget badge(IconData icon, String text, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: fg),
              const SizedBox(width: 3.5),
              Text(
                text,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: fg),
              ),
            ],
          ),
        );

    return Material(
      key: ValueKey('my-reports-drone-incident-${incident['id']}'),
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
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
                      color: bucket.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(LucideIcons.drone, size: 14, color: bucket.fg),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      droneIncidentCode(incident),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: bucket.bg,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      droneIncidentBucketLabel(summary.bucket),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: bucket.fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                droneIncidentKindLabel(incident),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                summary.title,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: tone.fg),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              infoRow(LucideIcons.packageX, l.dicOriginalOrder, orderCode),
              if (redeliveryCode != null)
                infoRow(
                  LucideIcons.repeat,
                  l.dicRedeliveryOrder,
                  redeliveryCode,
                  key: const ValueKey('my-reports-drone-redelivery-row'),
                ),
              if (incident['createdAt'] != null)
                infoRow(LucideIcons.clock, l.rfSentAt, fmtDateTime(incident['createdAt'])),
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        badge(
                          LucideIcons.drone,
                          l.mrFilterDrone,
                          const Color(0xFFF1F5F9),
                          const Color(0xFF334155),
                        ),
                        if (photos > 0)
                          badge(
                            LucideIcons.image,
                            l.crPhotoCount(photos),
                            const Color(0xFFE0F2FE),
                            const Color(0xFF0284C7),
                          ),
                        if (resolved)
                          badge(
                            LucideIcons.circleCheck,
                            l.enumCompleted,
                            const Color(0xFFDCFCE7),
                            const Color(0xFF15803D),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l.rfViewDetail,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(LucideIcons.chevronRight, size: 13, color: Color(0xFF0284C7)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
