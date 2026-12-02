import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Mở bảng "Điều khiển & nhật ký tủ" cho KTV đang giữ phiếu sự cố của tủ (F3-G19).
Future<void> showLockerCabinetToolsSheet(
  BuildContext context, {
  required LockerOpsService service,
  required int lockerId,
  String? lockerName,
  int? boxId,
  Object? boxNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xFFF6F8FB),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .88,
      maxChildSize: .96,
      builder: (ctx, controller) => LockerCabinetToolsSheet(
        service: service,
        lockerId: lockerId,
        lockerName: lockerName,
        boxId: boxId,
        boxNumber: boxNumber,
        scrollController: controller,
      ),
    ),
  );
}

/// Lệnh an toàn (nắp về gốc, dừng nắp, mở thử ô) và nhật ký điều khiển / IoT của một tủ.
///
/// Chỉ những lệnh không làm hỏng cấu hình: chạy nắp theo số vòng, chỉnh thông số và cấu hình phần
/// cứng vẫn là việc của quản trị viên trên web. Server từ chối mở thử ô đang giữ hàng của đơn.
class LockerCabinetToolsSheet extends StatefulWidget {
  const LockerCabinetToolsSheet({
    super.key,
    required this.service,
    required this.lockerId,
    this.lockerName,
    this.boxId,
    this.boxNumber,
    this.scrollController,
  });

  final LockerOpsService service;
  final int lockerId;
  final String? lockerName;

  /// Ô của phiếu (phiếu cấp ô) — nút mở thử đi thẳng tới ô này.
  final int? boxId;
  final Object? boxNumber;
  final ScrollController? scrollController;

  @override
  State<LockerCabinetToolsSheet> createState() => _LockerCabinetToolsSheetState();
}

class _CommandResult {
  const _CommandResult(this.tone, this.text);

  final OpsBannerTone tone;
  final String text;
}

class _LockerCabinetToolsSheetState extends State<LockerCabinetToolsSheet> {
  String? _running;
  _CommandResult? _result;
  int _tab = 0;
  bool _logsLoading = true;
  String? _logsError;
  List<Map<String, dynamic>> _controlLogs = const [];
  List<Map<String, dynamic>> _accessLogs = const [];
  List<Map<String, dynamic>> _cells = const [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _loadLayout();
  }

  Future<void> _loadLayout() async {
    try {
      final layout = await widget.service.layout(widget.lockerId);
      final cells = (layout['cells'] as List?)
              ?.whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          const <Map<String, dynamic>>[];
      if (mounted) setState(() => _cells = cells);
    } catch (_) {
      // Không có sơ đồ thì vẫn mở thử được ô của phiếu; nhật ký hiện mã ô.
    }
  }

  Future<void> _loadLogs({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _logsLoading = true;
        _logsError = null;
      });
    }
    try {
      final results = await Future.wait([
        widget.service.cabinetControlLogs(widget.lockerId),
        widget.service.cabinetAccessLogs(widget.lockerId),
      ]);
      if (!mounted) return;
      setState(() {
        _controlLogs = results[0];
        _accessLogs = results[1];
        _logsError = null;
        _logsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (!silent || (_controlLogs.isEmpty && _accessLogs.isEmpty)) {
          _logsError = LockerOpsService.errorMessage(error);
        }
        _logsLoading = false;
      });
    }
  }

  Future<void> _send(String key, Future<Map<String, dynamic>> Function() call) async {
    if (_running != null) return;
    final l10n = context.l10n;
    setState(() {
      _running = key;
      _result = null;
    });
    _CommandResult result;
    try {
      final response = await call();
      final status = '${response['status'] ?? ''}'.toUpperCase();
      final message = '${response['message'] ?? ''}'.trim();
      if (response['accepted'] == true || const {'SUCCESS', 'OPEN', 'ACCEPTED'}.contains(status)) {
        result = _CommandResult(OpsBannerTone.success, l10n.techCabResultOk);
      } else if (status == 'TIMEOUT') {
        result = _CommandResult(OpsBannerTone.warning, l10n.techCabResultTimeout);
      } else {
        result = _CommandResult(OpsBannerTone.danger, l10n.techCabResultFailed(message.isEmpty ? status : message));
      }
    } catch (error) {
      result = _CommandResult(OpsBannerTone.danger, LockerOpsService.errorMessage(error));
    }
    if (!mounted) return;
    setState(() {
      _running = null;
      _result = result;
    });
    _loadLogs(silent: true);
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _lidHome() async {
    final l10n = context.l10n;
    if (!await _confirm(l10n.techCabLidHome, l10n.techCabLidHomeConfirm, l10n.techCabLidHome)) return;
    await _send('home', () => widget.service.cabinetLid(widget.lockerId, 'home'));
  }

  /// Dừng nắp là lệnh an toàn: gửi ngay, không hỏi lại.
  Future<void> _lidStop() => _send('stop', () => widget.service.cabinetLid(widget.lockerId, 'stop'));

  String _boxName(Object? boxId, [Object? number]) {
    if (number != null && '$number'.isNotEmpty) return '$number';
    for (final cell in _cells) {
      if ('${cell['id']}' == '$boxId' && cell['boxNumber'] != null) return '${cell['boxNumber']}';
    }
    return '#$boxId';
  }

  /// Ô còn hàng của đơn: OCCUPIED, hoặc bị báo sự cố khi đang chứa hàng (`preFaultStatus` = OCCUPIED).
  static bool _holdsParcel(Map<String, dynamic> cell) =>
      '${cell['status']}'.toUpperCase() == 'OCCUPIED' || '${cell['preFaultStatus']}'.toUpperCase() == 'OCCUPIED';

  Future<void> _testOpen() async {
    final l10n = context.l10n;
    int? boxId = widget.boxId;
    Object? number = widget.boxNumber;
    if (boxId == null) {
      final free = _cells
          .where((c) => !_holdsParcel(c) && c['id'] is num)
          .toList()
        ..sort((a, b) => ((a['boxNumber'] as num?) ?? 0).compareTo((b['boxNumber'] as num?) ?? 0));
      if (free.isEmpty) {
        setState(() => _result = _CommandResult(OpsBannerTone.warning, l10n.techCabNoFreeBox));
        return;
      }
      final picked = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(l10n.techCabPickBox, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              for (final cell in free)
                ListTile(
                  key: ValueKey('cabinet-pick-box-${cell['id']}'),
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(l10n.techCabBoxLabel('${cell['boxNumber'] ?? cell['id']}')),
                  subtitle: Text('${cell['status'] ?? ''}'),
                  onTap: () => Navigator.pop(ctx, cell),
                ),
            ],
          ),
        ),
      );
      if (picked == null) return;
      boxId = (picked['id'] as num).toInt();
      number = picked['boxNumber'];
    }
    if (!mounted) return;
    final label = _boxName(boxId, number);
    if (!await _confirm(l10n.techCabTestOpenBox(label), l10n.techCabTestOpenConfirm(label), l10n.techCabTestOpen)) {
      return;
    }
    final target = boxId;
    await _send('open', () => widget.service.cabinetOpenBox(widget.lockerId, target));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final testOpenLabel = widget.boxId == null
        ? l10n.techCabTestOpen
        : l10n.techCabTestOpenBox(_boxName(widget.boxId, widget.boxNumber));
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        Text(l10n.techCabToolsOpen, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        if ((widget.lockerName ?? '').isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(widget.lockerName!, style: const TextStyle(fontSize: 13, color: opsMutedText)),
        ],
        const SizedBox(height: 12),
        OpsBanner(tone: OpsBannerTone.info, icon: Icons.shield_outlined, text: l10n.techCabToolsHint),
        const SizedBox(height: 14),
        OpsSectionLabel(l10n.techCabSafeCommands, icon: Icons.tune),
        TourAnchor(
          'tech-cabinet-commands',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _commandButton(
                key: 'home',
                icon: Icons.first_page,
                label: l10n.techCabLidHome,
                color: opsPrimary,
                onPressed: _lidHome,
              ),
              _commandButton(
                key: 'stop',
                icon: Icons.stop_circle_outlined,
                label: l10n.techCabLidStop,
                color: const Color(0xFFDC2626),
                onPressed: _lidStop,
              ),
              _commandButton(
                key: 'open',
                icon: Icons.lock_open_outlined,
                label: testOpenLabel,
                color: const Color(0xFF0F766E),
                onPressed: _testOpen,
              ),
            ],
          ),
        ),
        if (_result case final result?) ...[
          const SizedBox(height: 10),
          OpsBanner(
            key: const ValueKey('cabinet-command-result'),
            tone: result.tone,
            icon: switch (result.tone) {
              OpsBannerTone.success => Icons.check_circle_outline,
              OpsBannerTone.warning => Icons.wifi_off_outlined,
              _ => Icons.error_outline,
            },
            text: result.text,
          ),
        ],
        const SizedBox(height: 18),
        TourAnchor(
          'tech-cabinet-logs',
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 0, label: Text(l10n.techCabControlLogs), icon: const Icon(Icons.history)),
                    ButtonSegment(value: 1, label: Text(l10n.techCabAccessLogs), icon: const Icon(Icons.sensors)),
                  ],
                  selected: {_tab},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) => setState(() => _tab = value.first),
                ),
              ),
              IconButton(
                tooltip: l10n.commonRetry,
                onPressed: _logsLoading ? null : _loadLogs,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ..._logRows(),
      ],
    );
  }

  Widget _commandButton({
    required String key,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final running = _running == key;
    return OutlinedButton.icon(
      key: ValueKey('cabinet-cmd-$key'),
      onPressed: _running == null ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: running
          ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: color))
          : Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }

  List<Widget> _logRows() {
    final l10n = context.l10n;
    if (_logsLoading && _controlLogs.isEmpty && _accessLogs.isEmpty) {
      return const [Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))];
    }
    if (_logsError != null) {
      return [OpsBanner(tone: OpsBannerTone.danger, icon: Icons.cloud_off_outlined, text: _logsError!)];
    }
    final rows = _tab == 0 ? _controlLogs : _accessLogs;
    if (rows.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text(l10n.techCabLogsEmpty, style: const TextStyle(color: opsMutedText))),
        ),
      ];
    }
    return [for (final row in rows) _tab == 0 ? _controlRow(row) : _accessRow(row)];
  }

  String _actionLabel(Map<String, dynamic> row) {
    final l10n = context.l10n;
    final box = _boxName(row['boxId'], row['boxNumber']);
    return switch ('${row['action'] ?? ''}'.toUpperCase()) {
      'BOX_OPEN' => l10n.techCabActBoxOpen(box),
      'BOX_OPEN_TEST' => l10n.techCabActBoxTest(box),
      'LID_OPEN' => l10n.techCabActLidOpen,
      'LID_CLOSE' => l10n.techCabActLidClose,
      'LID_HOME' => l10n.techCabLidHome,
      'LID_STOP' => l10n.techCabLidStop,
      'LID_JOG' => l10n.techCabActLidJog('${row['revolutions'] ?? ''}'),
      'LID_TUNE' => l10n.techCabActLidTune,
      final other => other,
    };
  }

  Widget _controlRow(Map<String, dynamic> row) {
    final l10n = context.l10n;
    final at = parseServerDateTime(row['occurredAt'] ?? row['createdAt']);
    final source = '${row['source'] ?? ''}'.toUpperCase() == 'CABINET'
        ? l10n.techCabSourceCabinet
        : l10n.techCabSourceRemote;
    final message = '${row['message'] ?? ''}'.trim();
    return _logTile(
      icon: '${row['action']}'.startsWith('BOX') ? Icons.inventory_2_outlined : Icons.swap_horiz,
      title: _actionLabel(row),
      subtitle: [formatDateTimeVn(at), source].join(' · '),
      detail: message.isEmpty || message == 'null' ? null : message,
      status: '${row['status'] ?? ''}',
    );
  }

  Widget _accessRow(Map<String, dynamic> row) {
    final l10n = context.l10n;
    final at = parseServerDateTime(row['createdAt']);
    final credential = '${row['credentialType'] ?? ''}'.toUpperCase();
    final boxId = row['boxId'];
    final parts = [
      if (boxId != null && '$boxId' != '0') l10n.techCabBoxLabel(_boxName(boxId)),
      credential == 'HARDWARE' ? l10n.techCabCredHardware : credential,
    ].where((p) => p.isNotEmpty).toList();
    final message = '${row['message'] ?? ''}'.trim();
    return _logTile(
      icon: credential == 'HARDWARE' ? Icons.warning_amber_rounded : Icons.sensors,
      title: parts.join(' · '),
      subtitle: formatDateTimeVn(at),
      detail: message.isEmpty || message == 'null' ? null : message,
      status: '${row['result'] ?? ''}',
    );
  }

  Widget _logTile({
    required IconData icon,
    required String title,
    required String subtitle,
    String? detail,
    required String status,
  }) {
    final l10n = context.l10n;
    final upper = status.toUpperCase();
    final (Color color, String label) = switch (upper) {
      'SUCCESS' || 'ACCEPTED' || 'OPEN' || 'OK' || 'GRANTED' => (const Color(0xFF15803D), l10n.techCabStatusOk),
      'TIMEOUT' => (const Color(0xFFB45309), l10n.techCabStatusTimeout),
      '' => (opsMutedText, '—'),
      'FAILED' || 'ERROR' => (const Color(0xFFB91C1C), l10n.techCabStatusFailed),
      _ => (const Color(0xFFB91C1C), status),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: opsBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: opsMutedText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: opsMutedText)),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(detail, style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155))),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }
}
