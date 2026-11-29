import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/config/business_config_service.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/media/media.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Kết quả 1 mục checklist kiểm tra định kỳ (giá trị `result` gửi server).
enum InspectionResult {
  pass('PASS', Color(0xFF16A34A)),
  fail('FAIL', Color(0xFFDC2626)),
  na('NA', Color(0xFF64748B));

  const InspectionResult(this.code, this.color);

  final String code;
  final Color color;

  String get label => switch (this) {
    InspectionResult.pass => L10n.current.ddPass,
    InspectionResult.fail => L10n.current.ddFail,
    InspectionResult.na => L10n.current.techUiNotApplicable,
  };
}

/// Các mục checklist của lịch: ưu tiên `checklistItems` server đã tách; response
/// cũ chỉ có `checklist` ⇒ tách theo dòng hoặc ';' giống server (trim, bỏ trùng).
List<String> inspectionChecklistItems(Map<String, dynamic> schedule) {
  final raw = schedule['checklistItems'];
  final Iterable<String> source = raw is List && raw.isNotEmpty
      ? raw.map((e) => '$e')
      : '${schedule['checklist'] ?? ''}'.split(RegExp(r'\r?\n|;'));
  final items = <String>[];
  for (final item in source) {
    final label = item.trim();
    if (label.isNotEmpty && !items.contains(label)) items.add(label);
  }
  return items;
}

/// Sheet hoàn tất 1 lần kiểm tra định kỳ của KTV tủ: đánh giá từng mục checklist
/// (Đạt / Không đạt / Không áp dụng + ghi chú), server tự suy kết quả. Có mục
/// Không đạt ⇒ chọn thêm ô hỏng (tuỳ chọn) + mô tả; server mở phiếu giao cho KTV.
/// Lịch chưa có checklist ⇒ chọn kết quả chung (PASSED/FAILED, hợp đồng cũ).
/// Đóng sheet trả về lịch sau khi cập nhật (`lastResult`, `pendingReportId`).
class CompleteInspectionSheet extends StatefulWidget {
  const CompleteInspectionSheet({
    required this.schedule,
    required this.service,
    this.lockerCells,
    super.key,
  });

  final Map<String, dynamic> schedule;
  final LockerOpsService service;

  /// Ô của tủ nếu trang đã tải sẵn layout đúng tủ này; `null` ⇒ sheet tự tải
  /// khi cần chọn ô hỏng.
  final List<Map<String, dynamic>>? lockerCells;

  @override
  State<CompleteInspectionSheet> createState() =>
      _CompleteInspectionSheetState();
}

class _CompleteInspectionSheetState extends State<CompleteInspectionSheet> {
  static const _accent = Color(0xFF16A34A);

  late final List<String> _items = inspectionChecklistItems(widget.schedule);
  late final List<InspectionResult?> _results = List<InspectionResult?>.filled(
    _items.length,
    null,
  );
  late final List<TextEditingController> _itemNotes = [
    for (var i = 0; i < _items.length; i++) TextEditingController(),
  ];
  late final List<PhotoPickerController> _itemPhotos = [
    for (var i = 0; i < _items.length; i++)
      PhotoPickerController(maxPhotos: 4),
  ];
  final Set<int> _openNotes = {};
  final Set<int> _openItemPhotos = {};

  // Lịch chưa có checklist: kết quả chung (chỉ Đạt / Không đạt).
  InspectionResult? _overall;

  final _noteCtrl = TextEditingController();
  final _faultReasonCtrl = TextEditingController();
  final _photos = PhotoPickerController(
    maxPhotos: BusinessConfigService.instance.current.reportPhotosPerRequestStaff,
  );

  List<Map<String, dynamic>>? _cells;
  bool _cellsLoading = false;
  String? _cellsError;
  int? _faultBoxId;

  bool _submitting = false;
  String? _error;

  bool get _hasChecklist => _items.isNotEmpty;

  int get _answered => _results.whereType<InspectionResult>().length;

  bool get _complete =>
      _hasChecklist ? _answered == _items.length : _overall != null;

  bool get _failed => _hasChecklist
      ? _results.contains(InspectionResult.fail)
      : _overall == InspectionResult.fail;

  bool get _isDrone => widget.schedule['droneUnitId'] != null;

  int? get _lockerId => _asInt(widget.schedule['lockerId']);

  @override
  void dispose() {
    for (final c in _itemNotes) {
      c.dispose();
    }
    for (final p in _itemPhotos) {
      p.dispose();
    }
    _noteCtrl.dispose();
    _faultReasonCtrl.dispose();
    _photos.dispose();
    super.dispose();
  }

  void _setResult(int index, InspectionResult result) {
    setState(() {
      _results[index] = result;
      if (result == InspectionResult.fail) _openNotes.add(index);
    });
    _ensureCells();
  }

  void _setOverall(InspectionResult result) {
    setState(() => _overall = result);
    _ensureCells();
  }

  /// Danh sách ô để chọn ô hỏng — chỉ tải khi lần kiểm tra có mục Không đạt.
  Future<void> _ensureCells() async {
    final lockerId = _lockerId;
    if (_isDrone ||
        !_failed ||
        lockerId == null ||
        _cells != null ||
        _cellsLoading) {
      return;
    }
    final preloaded = widget.lockerCells;
    if (preloaded != null) {
      setState(() => _cells = _sortedCells(preloaded));
      return;
    }
    setState(() {
      _cellsLoading = true;
      _cellsError = null;
    });
    try {
      final layout = await widget.service.layout(lockerId);
      final cells =
          (layout['cells'] as List?)
              ?.whereType<Map>()
              .map((c) => Map<String, dynamic>.from(c))
              .toList() ??
          const <Map<String, dynamic>>[];
      if (mounted) setState(() => _cells = _sortedCells(cells));
    } catch (e) {
      if (mounted) {
        setState(() => _cellsError = LockerOpsService.errorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _cellsLoading = false);
    }
  }

  List<Map<String, dynamic>> _sortedCells(List<Map<String, dynamic>> cells) =>
      cells.where((c) => _asInt(c['id']) != null).toList()..sort(
        (a, b) => (_asInt(a['boxNumber']) ?? 0).compareTo(
          _asInt(b['boxNumber']) ?? 0,
        ),
      );

  Future<void> _submit() async {
    final id = _asInt(widget.schedule['id']);
    if (id == null) {
      setState(() => _error = context.l10n.techUiInvalidScheduleId);
      return;
    }
    if (!_complete) return;
    final failed = _failed;

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      // Ảnh minh chứng chung (tuỳ chọn)
      var photoUrls = const <String>[];
      if (_photos.isNotEmpty) {
        await _photos.uploadAll(caption: 'Ảnh kiểm tra định kỳ');
        photoUrls = _photos.photos
            .map((p) => p.upload?.secureUrl)
            .whereType<String>()
            .toList();
      }

      // Ảnh minh chứng từng tiêu chí (tuỳ chọn)
      final perItemPhotoUrls = <int, List<String>>{};
      for (var i = 0; i < _items.length; i++) {
        if (_itemPhotos[i].isNotEmpty) {
          await _itemPhotos[i].uploadAll(caption: _items[i]);
          final urls = _itemPhotos[i].photos
              .map((p) => p.upload?.secureUrl)
              .whereType<String>()
              .toList();
          if (urls.isNotEmpty) perItemPhotoUrls[i] = urls;
        }
      }

      final result = await widget.service.completeInspection(
        id,
        [
          for (var i = 0; i < _items.length; i++)
            {
              'label': _items[i],
              'result': _results[i]!.code,
              if (_itemNotes[i].text.trim().isNotEmpty)
                'note': _itemNotes[i].text.trim(),
              if (perItemPhotoUrls[i] != null)
                'photoUrls': perItemPhotoUrls[i],
            },
        ],
        status: _hasChecklist ? null : (failed ? 'FAILED' : 'PASSED'),
        note: _noteCtrl.text,
        faultBoxId: failed ? _faultBoxId : null,
        faultReason: failed ? _faultReasonCtrl.text : null,
        photoUrls: photoUrls,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      if (mounted) setState(() => _error = LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;
    final isDrone = s['droneUnitId'] != null;
    final title =
        s['title'] ??
        (isDrone
            ? context.l10n.techUiDroneRoutineMaintenance
            : context.l10n.techUiKioskRoutineInspection);
    final lockerCode = s['lockerCode'];
    final lockerName = s['lockerName'];
    final targetLabel = isDrone
        ? 'Drone ${s['droneCode'] ?? s['droneUnitId'] ?? '—'}'
        : '${lockerName ?? context.l10n.techUiKioskLocker}${lockerCode != null ? " ($lockerCode)" : ""}';
    final intervalDays = _asInt(s['intervalDays']) ?? 30;
    final address = s['address']?.toString() ?? '';
    final locationNote = s['locationNote']?.toString() ?? '';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.fact_check_rounded,
                      color: _accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.techUiConfirmRoutineInspection,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: opsDark,
                          ),
                        ),
                        Text(
                          '$title · $targetLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: opsMutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Thẻ thông tin tủ và chu kỳ
              TourAnchor('inspection-sheet-info', child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 16,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        targetLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: opsDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Text(
                        intervalDays <= 0
                            ? context.l10n.techHomeScheduleOneTime
                            : context.l10n.techUiCycleDays(intervalDays),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
              if (address.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 15,
                        color: Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$address${locationNote.isNotEmpty ? " · $locationNote" : ""}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              if (_hasChecklist) ...[
                Text(
                  context.l10n.techUiChecklistProgress(
                    _answered,
                    _items.length,
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: opsDark,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _items.length; i++)
                  i == 0 ? TourAnchor('inspection-sheet-items', child: _itemTile(i)) : _itemTile(i),
              ] else ...[
                Text(
                  context.l10n.techUiNoChecklistPickOverall,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: opsDark,
                  ),
                ),
                const SizedBox(height: 8),
                TourAnchor('inspection-sheet-items', child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in const [
                      InspectionResult.pass,
                      InspectionResult.fail,
                    ])
                      _resultChip(
                        key: ValueKey('inspection-overall-${r.code}'),
                        result: r,
                        selected: _overall == r,
                        onTap: () => _setOverall(r),
                      ),
                  ],
                )),
              ],
              const SizedBox(height: 10),
              TourAnchor('inspection-sheet-verdict', child: _verdictBanner(intervalDays)),
              if (_failed && !isDrone && _lockerId != null) ...[
                const SizedBox(height: 12),
                TourAnchor('inspection-sheet-fault', child: _faultSection()),
              ],
              const SizedBox(height: 14),

              // Ghi chú biên bản
              TourAnchor('inspection-sheet-note', child: TextField(
                controller: _noteCtrl,
                enabled: !_submitting,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.l10n.techUiInspectionNoteLabel,
                  hintText: isDrone
                      ? context.l10n.techUiInspectionNoteHintDrone
                      : context.l10n.techUiInspectionNoteHintKiosk,
                  isDense: true,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: opsBorder),
                  ),
                ),
              )),
              const SizedBox(height: 14),

              // Ảnh minh chứng (tuỳ chọn)
              Text(
                context.l10n.techUiFieldPhotosOptional,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: opsDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isDrone
                    ? context.l10n.techUiFieldPhotosHintDrone
                    : context.l10n.techUiFieldPhotosHintKiosk,
                style: const TextStyle(fontSize: 11.5, color: opsMutedText),
              ),
              const SizedBox(height: 8),
              TourAnchor('inspection-sheet-photos', child: PhotoPickerField(
                controller: _photos,
                enabled: !_submitting,
                thumbSize: 76,
                accentColor: _accent,
                addLabel: context.l10n.rfTakePhoto,
                helperText: context.l10n.photoMax(_photos.maxPhotos),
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

              TourAnchor('inspection-sheet-actions', child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        context.l10n.commonClose,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: opsDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      key: const ValueKey('inspection-submit'),
                      // Chỉ bật khi mọi mục đã có kết quả.
                      onPressed: _submitting || !_complete ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _failed
                            ? const Color(0xFFDC2626)
                            : _accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                      label: Text(
                        _submitting
                            ? context.l10n.techUiUpdating
                            : context.l10n.techUiConfirmComplete,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemTile(int index) {
    final selected = _results[index];
    final tone = selected?.color;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: tone == null ? Colors.white : tone.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tone == null ? opsBorder : tone.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${index + 1}. ${_items[index]}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: opsDark,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final r in InspectionResult.values)
                _resultChip(
                  key: ValueKey('inspection-item-$index-${r.code}'),
                  result: r,
                  selected: selected == r,
                  onTap: () => _setResult(index, r),
                ),
            ],
          ),
          if (_openNotes.contains(index)) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _itemNotes[index],
              enabled: !_submitting,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: selected == InspectionResult.fail
                    ? context.l10n.techUiFaultDescOptional
                    : context.l10n.techUiNoteOptional,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: opsBorder),
                ),
              ),
            ),
          ],
          ListenableBuilder(
            listenable: _itemPhotos[index],
            builder: (context, _) {
              final hasItemPhotos = _itemPhotos[index].isNotEmpty;
              final showPicker = _openItemPhotos.contains(index) || hasItemPhotos;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (!_openNotes.contains(index))
                        TextButton.icon(
                          onPressed: _submitting
                              ? null
                              : () => setState(() => _openNotes.add(index)),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(Icons.edit_note, size: 16),
                          label: Text(
                            context.l10n.commonNote,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                      TextButton.icon(
                        onPressed: _submitting
                            ? null
                            : () => setState(() {
                                  if (_openItemPhotos.contains(index)) {
                                    _openItemPhotos.remove(index);
                                  } else {
                                    _openItemPhotos.add(index);
                                  }
                                }),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          foregroundColor: hasItemPhotos
                              ? _accent
                              : const Color(0xFF475569),
                        ),
                        icon: const Icon(Icons.add_a_photo_outlined, size: 15),
                        label: Text(
                          hasItemPhotos
                              ? 'Ảnh mục (${_itemPhotos[index].photos.length})'
                              : 'Thêm ảnh (tuỳ chọn)',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                  if (showPicker) ...[
                    const SizedBox(height: 6),
                    PhotoPickerField(
                      controller: _itemPhotos[index],
                      enabled: !_submitting,
                      thumbSize: 60,
                      accentColor: _accent,
                      addLabel: context.l10n.rfTakePhoto,
                      helperText: 'Tối đa 4 ảnh cho tiêu chí này (tuỳ chọn)',
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _resultChip({
    required Key key,
    required InspectionResult result,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = result.color;
    return InkWell(
      key: key,
      onTap: _submitting ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: 13, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              result.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? color : opsDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kết quả suy ra từ các mục (server suy lại y hệt khi nhận `items`).
  Widget _verdictBanner(int intervalDays) {
    if (!_complete) {
      return OpsBanner(
        tone: OpsBannerTone.info,
        icon: Icons.pending_actions_outlined,
        text: _hasChecklist
            ? context.l10n.techUiItemsRemaining(
                _items.length - _answered,
                _items.length,
              )
            : context.l10n.techUiPickPassOrFail,
      );
    }
    if (_failed) {
      return OpsBanner(
        tone: OpsBannerTone.danger,
        icon: Icons.report_gmailerrorred_outlined,
        text: _lockerId != null
            ? context.l10n.techUiResultFailWithTicket
            : context.l10n.techUiResultFail,
      );
    }
    return OpsBanner(
      tone: OpsBannerTone.success,
      icon: Icons.verified_outlined,
      text: intervalDays <= 0
          ? context.l10n.techHomeInspectionPassedRecorded(
              '${widget.schedule['title'] ?? context.l10n.techUiKioskLocker}',
            )
          : context.l10n.techUiResultPass(intervalDays),
    );
  }

  /// Chọn ô hỏng (tuỳ chọn) + mô tả cho phiếu server sẽ mở.
  Widget _faultSection() {
    final cells = _cells;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.techUiFaultyBoxOptional,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF991B1B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.techUiFaultyBoxHint,
            style: const TextStyle(fontSize: 11, color: opsMutedText),
          ),
          const SizedBox(height: 8),
          if (_cellsLoading)
            const LinearProgressIndicator(minHeight: 2, color: opsPrimary)
          else if (_cellsError != null)
            Text(
              _cellsError!,
              style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
            )
          else if (cells != null)
            DropdownButtonFormField<int?>(
              key: const ValueKey('inspection-fault-box'),
              initialValue: _faultBoxId,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(
                    context.l10n.techUiNoBoxLockerLevel,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
                for (final c in cells)
                  DropdownMenuItem<int?>(
                    value: _asInt(c['id']),
                    child: Text(
                      context.l10n.techUiBoxWithStatus(
                        '${c['boxNumber']}',
                        statusLabel(c['status']?.toString()),
                      ),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
              ],
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _faultBoxId = value),
            ),
          const SizedBox(height: 10),
          TextField(
            controller: _faultReasonCtrl,
            enabled: !_submitting,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.l10n.techUiIncidentDescOptional,
              hintText: context.l10n.techUiIncidentDescHint,
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}
