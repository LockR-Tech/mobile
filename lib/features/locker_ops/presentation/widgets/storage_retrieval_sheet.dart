import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/core/media/widgets/photo_picker_field.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Phiếu "mang đồ quá hạn về kho" (`ticketType = STORAGE_RETRIEVAL`).
bool isStorageRetrievalTicket(Map<String, dynamic> report) =>
    '${report['ticketType'] ?? ''}'.toUpperCase() == 'STORAGE_RETRIEVAL';

/// Bảng thao tác của phiếu "mang đồ quá hạn về kho":
/// 1. Nhập mã OTP của phiếu trên màn hình tủ để mở ô (mã hết hạn thì xin mã mới), lấy hàng, chụp ảnh và bấm
///    "Đã lấy hàng" — ô trống lại.
/// 2. Mang về kho tại quầy, chụp ảnh và bấm "Đã cho vào kho" — phiếu hoàn tất, admin xác nhận đã lưu kho.
/// Nghỉ / bận thì "Xin chuyển giao" (trước khi lấy hàng) để admin giao KTV khác. Trả `true` khi có thay đổi.
class StorageRetrievalSheet extends StatefulWidget {
  const StorageRetrievalSheet({
    required this.report,
    required this.service,
    this.scrollController,
    super.key,
  });

  final Map<String, dynamic> report;
  final LockerOpsService service;
  final ScrollController? scrollController;

  @override
  State<StorageRetrievalSheet> createState() => _StorageRetrievalSheetState();
}

class _StorageRetrievalSheetState extends State<StorageRetrievalSheet> {
  final _photos = PhotoPickerController(maxPhotos: 5);
  final _noteCtrl = TextEditingController();
  late Map<String, dynamic> _report = Map<String, dynamic>.from(widget.report);
  bool _busy = false;
  String? _error;

  int? get _reportId => _asInt(_report['id']);
  bool get _retrieved => _report['retrievedAt'] != null;
  String? get _code {
    final code = '${_report['retrievalCode'] ?? ''}'.trim();
    return code.isEmpty ? null : code;
  }

  DateTime? get _codeExpiresAt => parseServerDateTime(_report['retrievalCodeExpiresAt']);
  bool get _codeExpired {
    final at = _codeExpiresAt;
    return at == null || DateTime.now().isAfter(at);
  }

  static int? _asInt(Object? v) => v is int ? v : int.tryParse('${v ?? ''}');

  @override
  void dispose() {
    _photos.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<Map<String, dynamic>> Function() action, {bool clearPhotos = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final updated = await action();
      if (!mounted) return;
      setState(() {
        if (updated.isNotEmpty) _report = {..._report, ...updated};
        if (clearPhotos) {
          _photos.clear();
          _noteCtrl.clear();
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renewCode() async {
    final id = _reportId;
    if (id == null) return;
    await _run(() => widget.service.renewRetrievalCode(id));
  }

  Future<void> _confirmStep() async {
    final id = _reportId;
    if (id == null) return;
    if (_photos.isEmpty) {
      setState(() => _error = _retrieved
          ? context.l10n.storageDeliveryPhotoRequired
          : context.l10n.storageRetrievalPhotoRequired);
      return;
    }
    final delivering = _retrieved;
    await _run(() async {
      final attachments = await _photos.uploadAll();
      return delivering
          ? widget.service.storageDelivered(id, note: _noteCtrl.text, attachments: attachments)
          : widget.service.storageRetrieved(id, note: _noteCtrl.text, attachments: attachments);
    }, clearPhotos: true);
    if (!mounted || _error != null) return;
    if (delivering) Navigator.of(context).pop(true);
  }

  Future<void> _requestTransfer() async {
    final id = _reportId;
    if (id == null) return;
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.storageTransferTitle),
        content: TextField(
          controller: reasonCtrl,
          autofocus: true,
          maxLength: 500,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: ctx.l10n.storageTransferReason,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l10n.commonCancel)),
          FilledButton(
            onPressed: () {
              final text = reasonCtrl.text.trim();
              if (text.isNotEmpty) Navigator.pop(ctx, text);
            },
            child: Text(ctx.l10n.storageTransferSend),
          ),
        ],
      ),
    );
    reasonCtrl.dispose();
    if (reason == null || !mounted) return;
    await _run(() => widget.service.requestStorageTransfer(id, reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = _code;
    final transferPending = _report['transferRequestedAt'] != null;
    return ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'RPT-${_report['id']} · ${_report['title'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if ('${_report['description'] ?? ''}'.trim().isNotEmpty)
            Text(
              '${_report['description']}',
              style: const TextStyle(fontSize: 13.5, height: 1.4, color: Color(0xFF374151)),
            ),
          const SizedBox(height: 16),
          _StepHeader(
            number: 1,
            title: l10n.storageStepRetrieve,
            done: _retrieved,
          ),
          if (!_retrieved) ...[
            const SizedBox(height: 10),
            TourAnchor(
              'tech-storage-retrieval-code',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.storageCodeLabel, style: const TextStyle(fontSize: 12, color: Color(0xFF1E40AF))),
                    const SizedBox(height: 4),
                    if (code != null && !_codeExpired)
                      Row(
                        children: [
                          SelectableText(
                            code,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 6,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.storageCodeCopy,
                            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
                            icon: const Icon(LucideIcons.copy, size: 18),
                          ),
                        ],
                      )
                    else
                      Text(
                        l10n.storageCodeExpired,
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFB91C1C)),
                      ),
                    if (_codeExpiresAt != null && !_codeExpired)
                      Text(
                        l10n.storageCodeExpiresAt(formatDateTimeVn(_codeExpiresAt)),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
                      ),
                    const SizedBox(height: 6),
                    Text(l10n.storageCodeHint, style: const TextStyle(fontSize: 12.5, height: 1.35)),
                    if (code == null || _codeExpired) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _renewCode,
                        icon: const Icon(LucideIcons.refreshCw, size: 16),
                        label: Text(l10n.storageCodeRenew),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _StepHeader(number: 2, title: l10n.storageStepDeliver, done: false),
          const SizedBox(height: 10),
          TourAnchor(
            'tech-storage-retrieval-photos',
            child: PhotoPickerField(
              controller: _photos,
              enabled: !_busy,
              addLabel: _retrieved ? l10n.storageDeliveryAddPhoto : l10n.storageRetrievalAddPhoto,
              helperText: _retrieved ? l10n.storageDeliveryPhotoHint : l10n.storageRetrievalPhotoHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            enabled: !_busy,
            maxLength: 500,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.storageRetrievalNote,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
          ],
          const SizedBox(height: 12),
          TourAnchor(
            'tech-storage-retrieval-done',
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _busy ? null : _confirmStep,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(_retrieved ? LucideIcons.warehouse : LucideIcons.packageCheck, size: 18),
              label: Text(_retrieved ? l10n.storageDeliveryDone : l10n.storageRetrievalDone),
            ),
          ),
          if (!_retrieved) ...[
            const SizedBox(height: 10),
            TourAnchor(
              'tech-storage-retrieval-transfer',
              child: transferPending
                  ? Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.storageTransferPending('${_report['transferReason'] ?? ''}'),
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF92400E)),
                      ),
                    )
                  : TextButton.icon(
                      onPressed: _busy ? null : _requestTransfer,
                      icon: const Icon(LucideIcons.userRoundCog, size: 18),
                      label: Text(l10n.storageTransferButton),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.storageRetrievalMissingHint,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), height: 1.4),
            ),
          ],
        ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.number, required this.title, required this.done});

  final int number;
  final String title;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final color = done ? const Color(0xFF059669) : const Color(0xFF1F2937);
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: color,
          child: done
              ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
              : Text('$number', style: const TextStyle(fontSize: 12, color: Colors.white)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: color)),
        ),
      ],
    );
  }
}
