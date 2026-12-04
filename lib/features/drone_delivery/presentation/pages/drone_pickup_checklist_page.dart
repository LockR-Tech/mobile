import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/media/media_upload.dart';
import 'package:smart_laundry_locker/core/media/media_upload_service.dart';
import 'package:smart_laundry_locker/core/media/photo_picker_controller.dart';
import 'package:smart_laundry_locker/core/widgets/signature_pad.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_labels.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_parcel.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// Mã điểm bất thường KTV ghi lúc nhận kiện — khớp `DronePickupAnomalies` của order-service.
const dronePickupAnomalyCodes = [
  'BOX_DENTED',
  'BOX_TORN',
  'WET',
  'POOR_PACKAGING',
  'NOT_INSPECTED',
  'OTHER',
];

/// Nhãn của một mã điểm bất thường; mã lạ (server mới hơn app) hiện nguyên mã.
String dronePickupAnomalyLabel(String code) => switch (code) {
  'BOX_DENTED' => L10n.current.pcAnomalyBoxDented,
  'BOX_TORN' => L10n.current.pcAnomalyBoxTorn,
  'WET' => L10n.current.pcAnomalyWet,
  'POOR_PACKAGING' => L10n.current.pcAnomalyPoorPackaging,
  'NOT_INSPECTED' => L10n.current.pcAnomalyNotInspected,
  'OTHER' => L10n.current.pcAnomalyOther,
  _ => code,
};

/// Tải một ảnh lên Cloudinary và trả body `MediaUpload` để gửi kèm lệnh.
typedef DronePickupMediaUploader =
    Future<Map<String, dynamic>> Function(XFile file, {bool compress});

Future<Map<String, dynamic>> uploadDronePickupMedia(
  XFile file, {
  bool compress = true,
}) async {
  final uploads = await MediaUploadService().uploadImages(
    [file],
    MediaPurpose.dronePickup,
    compress: compress,
  );
  return uploads.first.toJson();
}

/// Checklist KTV drone làm tại nhà người gửi (F1-G15), thay cho hộp thoại "Đã lấy hàng" cũ:
/// 1. cân kiện + ảnh kiện trên cân — nặng hơn khai báo thì người gửi trả phụ phí bằng QR trên app
///    (màn này tự hỏi lại server), bớt hàng thì cân lại, không đồng ý thì đóng đơn và hoàn đủ;
/// 2. kiểm hàng: đánh dấu điểm bất thường; 3. người giao kiện ký + họ tên; 4. mã lấy hàng.
///
/// Trả `true` khi đơn đã đổi ở server (đã nhận kiện hoặc đã đóng) để danh sách nạp lại.
class DronePickupChecklistPage extends StatefulWidget {
  const DronePickupChecklistPage({
    super.key,
    required this.order,
    required this.service,
    required this.refreshLocation,
    this.pollInterval = const Duration(seconds: 5),
    this.upload = uploadDronePickupMedia,
    this.photoController,
  });

  /// Đơn như danh sách của KTV trả (`/api/drone-technician/drone-orders`).
  final Map<String, dynamic> order;
  final LockerOpsService service;

  /// Lấy GPS ngay và gửi lên server (server chỉ cho cân / nhận kiện khi KTV đứng ở điểm lấy hàng).
  /// Ném chuỗi lỗi khi không lấy được vị trí.
  final Future<void> Function() refreshLocation;

  /// Chờ người gửi trả phụ phí: hỏi lại server sau mỗi khoảng này.
  final Duration pollInterval;
  final DronePickupMediaUploader upload;

  /// Thay bộ chọn ảnh kiện trên cân (widget test).
  final PhotoPickerController? photoController;

  @override
  State<DronePickupChecklistPage> createState() =>
      _DronePickupChecklistPageState();
}

class _DronePickupChecklistPageState extends State<DronePickupChecklistPage> {
  late Map<String, dynamic> _order = widget.order;
  late final PhotoPickerController _scalePhotos =
      widget.photoController ??
      PhotoPickerController(
        maxPhotos: 1,
        purpose: MediaPurpose.dronePickup,
        captureLocation: false,
      );
  final _weightCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _signerCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _signature = SignaturePadController();
  final _anomalies = <String>{};
  var _matched = false;
  var _busy = false;
  Timer? _poll;

  /// Ảnh kiện trên cân đã tải lên cho lần cân đang nhập (giữ khi server từ chối để thử lại
  /// không phải tải lại).
  Map<String, dynamic>? _uploadedScalePhoto;

  String? _weightProblem;
  String? _photoProblem;
  String? _noteProblem;
  String? _signerProblem;
  String? _signatureProblem;
  String? _codeProblem;
  String? _matchProblem;
  String? _problem;

  int? get _orderId => _asInt(_order['orderId']);

  Map<String, dynamic> get _pickup {
    final pickup = _order['pickup'];
    return pickup is Map ? Map<String, dynamic>.from(pickup) : const {};
  }

  int? get _weighedGrams => _asInt(_pickup['weighedGrams']);
  int get _weighCount => _asInt(_pickup['weighCount']) ?? 0;
  num get _surcharge => _asNum(_pickup['weightSurcharge']) ?? 0;
  bool get _paid => '${_order['paymentStatus'] ?? ''}'.toUpperCase() == 'PAID';
  bool get _weighed => _weighedGrams != null;

  /// Đã cân và không còn nợ phụ phí ⇒ được nhận kiện.
  bool get _readyToTake => _weighed && _paid;
  bool get _waitingForPayment => _weighed && !_paid && _surcharge > 0;

  static int? _asInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}');
  static num? _asNum(dynamic value) =>
      value is num ? value : num.tryParse('${value ?? ''}');

  @override
  void initState() {
    super.initState();
    _scalePhotos.addListener(_onPhotosChanged);
    _syncPolling();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _scalePhotos.removeListener(_onPhotosChanged);
    if (widget.photoController == null) _scalePhotos.dispose();
    _weightCtrl.dispose();
    _noteCtrl.dispose();
    _signerCtrl.dispose();
    _codeCtrl.dispose();
    _signature.dispose();
    super.dispose();
  }

  void _onPhotosChanged() {
    if (!mounted) return;
    setState(() {
      // Chụp lại ⇒ ảnh mới cần tải lên lại.
      if (_scalePhotos.isEmpty) _uploadedScalePhoto = null;
    });
  }

  /// Đang chờ người gửi trả phụ phí thì hỏi lại server định kỳ; trả xong / đơn đóng thì thôi.
  void _syncPolling() {
    if (_waitingForPayment) {
      _poll ??= Timer.periodic(widget.pollInterval, (_) => _reload());
    } else {
      _poll?.cancel();
      _poll = null;
    }
  }

  Future<void> _reload() async {
    final orderId = _orderId;
    if (orderId == null) return;
    try {
      _apply(await widget.service.droneOrderDetail(orderId));
    } catch (_) {
      // Lượt sau hỏi lại.
    }
  }

  void _apply(Map<String, dynamic> order) {
    if (!mounted || order.isEmpty) return;
    setState(() => _order = order);
    _syncPolling();
    final status = '${_pickup['status'] ?? ''}'.toUpperCase();
    // Người gửi bấm "không đồng ý" trên app, hoặc admin đã đổi người lấy hàng ⇒ việc này đã xong.
    if (status.isNotEmpty && status != 'ACCEPTED') {
      SmartDialog.showToast(
        status == 'PICKED_UP'
            ? L10n.current.dtPqPickedUpDone
            : L10n.current.pcDeclineDone,
      );
      Navigator.of(context).pop(true);
    }
  }

  /// Gọi server; vị trí ca trực đã cũ thì lấy GPS ngay rồi thử lại một lần (giữ nguyên mọi thứ
  /// đã nhập).
  Future<T> _withFreshLocation<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (error) {
      if (LockerOpsService.errorCode(error) != 'DRONE_PICKUP_LOCATION_STALE') {
        rethrow;
      }
      await widget.refreshLocation();
      return call();
    }
  }

  String _messageOf(Object error) =>
      error is String ? error : LockerOpsService.errorMessage(error);

  // ------------------------------------------------------------------ cân

  Future<void> _weigh() async {
    final orderId = _orderId;
    if (orderId == null || _busy) return;
    final grams = int.tryParse(_weightCtrl.text.trim());
    setState(() {
      _weightProblem = grams == null || grams <= 0
          ? context.l10n.pcWeightInvalid
          : null;
      _photoProblem = _scalePhotos.isEmpty
          ? context.l10n.pcNeedScalePhoto
          : null;
      _problem = null;
    });
    if (_weightProblem != null || _photoProblem != null) return;
    setState(() => _busy = true);
    try {
      try {
        _uploadedScalePhoto ??= await widget.upload(
          _scalePhotos.photos.first.file,
        );
      } catch (error) {
        setState(
          () => _photoProblem = error is MediaUploadException
              ? error.message
              : context.l10n.pcScaleUploadFailed,
        );
        return;
      }
      final result = await _withFreshLocation(
        () => widget.service.weighDronePickup(
          orderId,
          weightGrams: grams!,
          scalePhoto: _uploadedScalePhoto!,
        ),
      );
      // Lần cân đã lưu: lần sau (người gửi bớt hàng) chụp và nhập lại từ đầu.
      _scalePhotos.clear();
      _uploadedScalePhoto = null;
      _weightCtrl.clear();
      SmartDialog.showToast(L10n.current.pcWeighedDone);
      _apply(result);
    } catch (error) {
      if (!mounted) return;
      final code = error is String ? null : LockerOpsService.errorCode(error);
      setState(() {
        if (code == 'DRONE_PAYLOAD_TOO_HEAVY' ||
            code == 'DRONE_PICKUP_WEIGHT_INVALID') {
          _weightProblem = _messageOf(error);
        } else {
          _problem = _messageOf(error);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline() async {
    final orderId = _orderId;
    if (orderId == null || _busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.pcDeclineTitle),
        content: Text(
          context.l10n.pcDeclineBody('${_order['orderCode'] ?? '#$orderId'}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonBack),
          ),
          FilledButton(
            key: const ValueKey('pc-decline-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.service.failDronePickup(
        orderId,
        reason: 'PICKUP_SURCHARGE_DECLINED',
      );
      _poll?.cancel();
      SmartDialog.showToast(L10n.current.pcDeclineDone);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _problem = _messageOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------------ nhận kiện

  Future<void> _confirm() async {
    final orderId = _orderId;
    if (orderId == null || _busy) return;
    final code = _codeCtrl.text.trim();
    final note = _noteCtrl.text.trim();
    setState(() {
      _problem = _readyToTake ? null : context.l10n.pcFinishWeighFirst;
      _noteProblem = _anomalies.contains('OTHER') && note.isEmpty
          ? context.l10n.pcNeedNoteForOther
          : null;
      _matchProblem = _matched ? null : context.l10n.dtPqConfirmMatchOrFail;
      _signerProblem = _signerCtrl.text.trim().isEmpty
          ? context.l10n.pcNeedSignerName
          : null;
      _signatureProblem = _signature.isEmpty
          ? context.l10n.pcNeedSignature
          : null;
      _codeProblem = RegExp(r'^\d{6}$').hasMatch(code)
          ? null
          : context.l10n.dtPqEnterSixDigits;
    });
    if (_problem != null ||
        _noteProblem != null ||
        _matchProblem != null ||
        _signerProblem != null ||
        _signatureProblem != null ||
        _codeProblem != null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final Map<String, dynamic> signature;
      try {
        final png = await _signature.toPng();
        if (png == null) throw StateError('empty signature');
        signature = await widget.upload(
          XFile.fromData(
            png,
            name: 'signature.png',
            path: 'signature.png',
            mimeType: 'image/png',
          ),
          compress: false,
        );
      } catch (error) {
        setState(
          () => _signatureProblem = error is MediaUploadException
              ? error.message
              : context.l10n.pcSignatureUploadFailed,
        );
        return;
      }
      await _withFreshLocation(
        () => widget.service.confirmDronePickup(
          orderId,
          pickupCode: code,
          note: note,
          signerName: _signerCtrl.text,
          signature: signature,
          anomalies: [
            for (final anomaly in dronePickupAnomalyCodes)
              if (_anomalies.contains(anomaly)) anomaly,
          ],
        ),
      );
      _poll?.cancel();
      SmartDialog.showToast(L10n.current.dtPqPickedUpDone);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final errorCode = error is String
          ? null
          : LockerOpsService.errorCode(error);
      setState(() {
        if (errorCode == 'DRONE_PICKUP_CODE_INVALID') {
          _codeProblem = _messageOf(error);
        } else if (errorCode == 'DRONE_PICKUP_ANOMALY_NOTE_REQUIRED') {
          _noteProblem = _messageOf(error);
        } else {
          _problem = _messageOf(error);
        }
      });
      // Hạ bàn phím để thấy lỗi.
      FocusScope.of(context).unfocus();
      // Phụ phí / trạng thái đơn có thể vừa đổi ở server.
      unawaited(_reload());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final orderCode = '${_order['orderCode'] ?? '#${_orderId ?? ''}'}';
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.pcTitle),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(18),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                orderCode,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: ListView(
            key: const ValueKey('pc-scroll'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text(
                context.l10n.pcIntro,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.dtPqDeclaredParcel(_parcelSummary()),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TourAnchor('drone-pickup-checklist-weigh', child: _weighCard()),
              const SizedBox(height: 12),
              TourAnchor(
                'drone-pickup-checklist-inspect',
                child: _inspectCard(),
              ),
              const SizedBox(height: 12),
              TourAnchor('drone-pickup-checklist-sign', child: _signCard()),
              const SizedBox(height: 12),
              _codeCard(),
            ],
          ),
        ),
        bottomNavigationBar: _bottomBar(),
      ),
    );
  }

  String _parcelSummary() {
    final size = droneParcelSizeLabel(
      _asInt(_order['parcelLengthCm']),
      _asInt(_order['parcelWidthCm']),
      _asInt(_order['parcelHeightCm']),
    );
    return [
      if ('${_order['parcelCategory'] ?? ''}'.isNotEmpty)
        droneParcelCategoryLabel('${_order['parcelCategory']}'),
      droneWeightLabel(_asInt(_order['parcelWeightGrams'])),
      ?size,
      if (_order['fragile'] == true) L10n.current.dtFragileUpper,
    ].join(' · ');
  }

  Widget _section({
    required String title,
    required List<Widget> children,
    Color? border,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border ?? const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: opsDark,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _error(String text, {Key? key}) => Padding(
    key: key,
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Color(0xFFB91C1C),
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _weighCard() {
    final weighed = _weighedGrams;
    final declared = _asInt(_order['parcelWeightGrams']);
    return _section(
      title: context.l10n.pcStepWeigh,
      border: _readyToTake ? const Color(0xFF86EFAC) : null,
      children: [
        if (weighed != null) ...[
          Text(
            context.l10n.pcWeighed(
              droneWeightLabel(weighed),
              droneWeightLabel(declared),
              '$_weighCount',
            ),
            key: const ValueKey('pc-weighed'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          _weighOutcome(),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
        ],
        // Lần cân đầu, hoặc người gửi bớt hàng rồi cân lại: nhập số cân mới.
        ...[
          Text(
            context.l10n.pcWeighHint,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('pc-weight-input'),
            controller: _weightCtrl,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() => _weightProblem = null),
            decoration: InputDecoration(
              labelText: context.l10n.pcWeightGrams,
              errorText: _weightProblem,
              errorMaxLines: 3,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          _scalePhotoPicker(),
          if (_photoProblem != null) _error(_photoProblem!),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('pc-weigh'),
            onPressed: _busy ? null : _weigh,
            icon: const Icon(Icons.scale_outlined, size: 18),
            label: Text(
              _waitingForPayment
                  ? context.l10n.pcSenderRemovesItems
                  : context.l10n.pcWeigh,
            ),
          ),
        ],
      ],
    );
  }

  Widget _weighOutcome() {
    if (_surcharge <= 0) {
      return _MiniNote(
        icon: Icons.check_circle_outline,
        color: const Color(0xFF15803D),
        text: context.l10n.pcWithinTolerance,
      );
    }
    if (_paid) {
      return _MiniNote(
        key: const ValueKey('pc-surcharge-paid'),
        icon: Icons.check_circle_outline,
        color: const Color(0xFF15803D),
        text: context.l10n.pcSurchargePaid(fmtPrice(_surcharge)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MiniNote(
          key: const ValueKey('pc-surcharge-due'),
          icon: Icons.payments_outlined,
          color: const Color(0xFFB45309),
          text: context.l10n.pcSurchargeDue(fmtPrice(_surcharge)),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.pcWaitingPayment,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('pc-decline'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFDC2626)),
          ),
          onPressed: _busy ? null : _decline,
          icon: const Icon(Icons.block, size: 18),
          label: Text(context.l10n.pcSenderDeclines),
        ),
      ],
    );
  }

  Widget _scalePhotoPicker() {
    final photo = _scalePhotos.isEmpty ? null : _scalePhotos.photos.first;
    if (photo == null) {
      return OutlinedButton.icon(
        key: const ValueKey('pc-scale-photo-camera'),
        onPressed: _busy
            ? null
            : () async {
                try {
                  await _scalePhotos.pick(ImageSource.camera);
                  setState(() => _photoProblem = null);
                } catch (_) {
                  setState(
                    () => _photoProblem = L10n.current.dtPqCameraFailed,
                  );
                }
              },
        icon: const Icon(Icons.camera_alt_outlined),
        label: Text(context.l10n.pcScalePhoto),
      );
    }
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
            dimension: 72,
            child: kIsWeb
                ? Image.network(
                    photo.file.path,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
                  )
                : Image.file(
                    File(photo.file.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
                  ),
          ),
        ),
        const SizedBox(width: 10),
        TextButton.icon(
          key: const ValueKey('pc-scale-photo-retake'),
          onPressed: _busy ? null : () => _scalePhotos.clear(),
          icon: const Icon(Icons.refresh, size: 18),
          label: Text(context.l10n.pcRetakePhoto),
        ),
      ],
    );
  }

  Widget _inspectCard() {
    return _section(
      title: context.l10n.pcStepInspect,
      children: [
        Text(
          context.l10n.pcAnomaliesHint,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final code in dronePickupAnomalyCodes)
              FilterChip(
                key: ValueKey('pc-anomaly-$code'),
                label: Text(dronePickupAnomalyLabel(code)),
                selected: _anomalies.contains(code),
                onSelected: _busy
                    ? null
                    : (selected) => setState(() {
                        selected ? _anomalies.add(code) : _anomalies.remove(code);
                        _noteProblem = null;
                      }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('pc-note'),
          controller: _noteCtrl,
          enabled: !_busy,
          minLines: 1,
          maxLines: 3,
          maxLength: 500,
          onChanged: (_) => setState(() => _noteProblem = null),
          decoration: InputDecoration(
            label: OptionalText(
              _anomalies.contains('OTHER')
                  ? context.l10n.pcNote
                  : context.l10n.dtNoteOptional,
            ),
            errorText: _noteProblem,
            isDense: true,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              key: const ValueKey('pc-matched'),
              value: _matched,
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _matched = value ?? false;
                      _matchProblem = null;
                    }),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _busy
                    ? null
                    : () => setState(() {
                        _matched = !_matched;
                        _matchProblem = null;
                      }),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    context.l10n.dtPqParcelMatches,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_matchProblem != null) _error(_matchProblem!),
      ],
    );
  }

  Widget _signCard() {
    return _section(
      title: context.l10n.pcStepSign,
      children: [
        TextField(
          key: const ValueKey('pc-signer-name'),
          controller: _signerCtrl,
          enabled: !_busy,
          textCapitalization: TextCapitalization.words,
          maxLength: 120,
          onChanged: (_) => setState(() => _signerProblem = null),
          decoration: InputDecoration(
            labelText: context.l10n.pcSignerName,
            errorText: _signerProblem,
            isDense: true,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.pcSignHere,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
            TextButton(
              key: const ValueKey('pc-signature-clear'),
              onPressed: _busy ? null : _signature.clear,
              child: Text(context.l10n.pcClearSignature),
            ),
          ],
        ),
        Listener(
          onPointerDown: (_) {
            if (_signatureProblem != null) {
              setState(() => _signatureProblem = null);
            }
          },
          child: SignaturePad(
            key: const ValueKey('pc-signature-pad'),
            controller: _signature,
            enabled: !_busy,
          ),
        ),
        if (_signatureProblem != null) _error(_signatureProblem!),
      ],
    );
  }

  Widget _codeCard() {
    return _section(
      title: context.l10n.pcStepCode,
      children: [
        Text(
          context.l10n.dtPqDeclaredParcelAsk(_parcelSummary()),
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('pc-code-input'),
          controller: _codeCtrl,
          enabled: !_busy,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() => _codeProblem = null),
          decoration: InputDecoration(
            labelText: context.l10n.dtPqPickupCode,
            errorText: _codeProblem,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Lỗi máy chủ đặt ngay trên nút, không bị bàn phím che.
            if (_problem != null) ...[
              _error(_problem!, key: const ValueKey('pc-problem')),
              const SizedBox(height: 6),
            ] else if (!_readyToTake) ...[
              Text(
                context.l10n.pcFinishWeighFirst,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 6),
            ],
            TourAnchor(
              'drone-pickup-checklist-confirm',
              child: FilledButton.icon(
                key: const ValueKey('pc-confirm'),
                onPressed: _busy || !_readyToTake ? null : _confirm,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.inventory_2_outlined),
                label: Text(context.l10n.dtPqPickedUp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ảnh đã chụp nhưng không xem trước được: vẫn hiện ô để biết đã có ảnh.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFFE2E8F0),
    child: Center(child: Icon(Icons.photo_outlined)),
  );
}

class _MiniNote extends StatelessWidget {
  const _MiniNote({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: color,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
