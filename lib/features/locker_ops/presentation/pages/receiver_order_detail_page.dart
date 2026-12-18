import 'dart:async';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:smart_laundry_locker/core/config/business_config_service.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/order_milestone.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order_detail.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/counter_pickup_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/receiver_status.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_detail_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/receiver_order_card.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_payment_sheet.dart';
import 'package:smart_laundry_locker/shared/widgets/app_payment_status_view.dart';
import 'package:smart_laundry_locker/shared/widgets/app_lottie.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/services/platform_info.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/customer_drone_incident_card.dart';

/// Chu kỳ tải lại ngầm của chi tiết đơn nhận: drone đang bay ⇒ 5 giây; đơn còn mở ⇒ 15 giây;
/// đơn đã kết thúc (lấy xong, huỷ, hết hạn) ⇒ null (không tải lại).
@visibleForTesting
Duration? receiverDetailPollInterval(ReceiverOrder order) {
  if (order.isExpiredOrClosed) return null;
  final stage = DroneDeliveryStage.fromRaw(order.deliveryStage ?? '');
  if ((order.type ?? '').toUpperCase() == 'DRONE_DELIVERY' &&
      (stage.isInFlight || stage == DroneDeliveryStage.arrived)) {
    return _ReceiverOrderDetailPageState.inFlightPollInterval;
  }
  return _ReceiverOrderDetailPageState.activePollInterval;
}

/// Chi tiết một đơn phía người nhận ("Hàng chờ nhận") hoặc người lấy hộ ("Đơn
/// ủy quyền"): mã lấy hàng, người gửi, người nhận/ủy quyền, tủ & ô, kiện hàng,
/// thời gian, hành trình drone và sự cố.
///
/// Mở ngay bằng bản ghi của danh sách rồi tải bản đầy đủ từ
/// `GET /api/orders/incoming/{id}`. Tải lỗi thì
/// vẫn hiện phần đã có, kèm thông báo và nút thử lại; kéo xuống để tải lại.
class ReceiverOrderDetailPage extends StatefulWidget {
  const ReceiverOrderDetailPage({
    super.key,
    required this.order,
    this.service,
  });

  final ReceiverOrder order;
  final LockerOpsService? service;

  static Future<void> open(
    BuildContext context, {
    required ReceiverOrder order,
    LockerOpsService? service,
  }) => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ReceiverOrderDetailPage(
        order: order,
        service: service,
      ),
    ),
  );

  @override
  State<ReceiverOrderDetailPage> createState() =>
      _ReceiverOrderDetailPageState();
}

class _ReceiverOrderDetailPageState extends State<ReceiverOrderDetailPage>
    with WidgetsBindingObserver {
  late final LockerOpsService _service = widget.service ?? LockerOpsService();
  late ReceiverOrderDetail _detail = ReceiverOrderDetail.fromOrder(
    widget.order,
  );
  bool _loading = true;
  String? _error;

  /// F1-G21 — cập nhật tức thì, không cần kéo xuống: nghe thông báo đơn (STOMP/FCM ⇒
  /// [OrderChangedEvent]) và tải lại ngầm định kỳ khi đơn còn đang chạy (phòng mất kết nối realtime
  /// và các chặng bay không gửi thông báo cho người nhận).
  StreamSubscription<AppEvent>? _events;
  Timer? _poll;
  bool _silentBusy = false;

  /// F1-G22 — có thông báo đơn tới đúng lúc đang tải: tải thêm một lượt sau khi xong, để bản vừa
  /// tải (có thể lấy trước khi đơn đổi) không che mất thay đổi mới nhất.
  bool _reloadAgain = false;

  /// Drone đang bay tới: tải lại nhanh để chặng/ETA theo kịp.
  static const Duration inFlightPollInterval = Duration(seconds: 5);

  /// Đơn còn mở nhưng không bay: tải lại thưa hơn.
  static const Duration activePollInterval = Duration(seconds: 15);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _events = AppEventBus.instance.events.listen((event) {
      if (!mounted || event is! OrderChangedEvent) return;
      final id = event.orderId;
      if (id == null || id == '${widget.order.id}') _reloadSilently();
    });
    _schedulePoll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _events?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  /// F1-G22 — app quay lại từ nền: kết nối realtime có thể đã rớt trong lúc ẩn ⇒ tải lại ngay.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) _reloadSilently();
  }

  /// Chu kỳ tải lại theo tình trạng đơn hiện tại; đơn đã kết thúc thì thôi.
  void _schedulePoll() {
    _poll?.cancel();
    final interval = receiverDetailPollInterval(_detail.order);
    if (interval == null) return;
    _poll = Timer(interval, () async {
      if (!mounted) return;
      // Có màn khác đè lên (mở ô, theo dõi drone…) thì chưa cần tải, chỉ hẹn lại.
      if (ModalRoute.of(context)?.isCurrent ?? true) await _reloadSilently();
      if (mounted) _schedulePoll();
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await _service.receiverOrderDetail(widget.order.id);
      final parsed = ReceiverOrderDetail.tryParse(raw);
      if (!mounted) return;
      setState(() {
        if (parsed == null) {
          _error = context.l10n.recvLoadFailed;
        } else {
          _detail = parsed;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (mounted) _schedulePoll();
    _drainPendingReload();
  }

  void _drainPendingReload() {
    if (!_reloadAgain || !mounted) return;
    _reloadAgain = false;
    _reloadSilently();
  }

  /// Tải lại không hiện thanh tải và không đè thông báo lỗi: lỗi mạng thoáng qua giữ nguyên màn cũ.
  Future<void> _reloadSilently() async {
    if (_loading || _silentBusy) {
      _reloadAgain = true;
      return;
    }
    _silentBusy = true;
    try {
      final raw = await _service.receiverOrderDetail(widget.order.id);
      final parsed = ReceiverOrderDetail.tryParse(raw);
      if (!mounted || parsed == null) return;
      setState(() {
        _detail = parsed;
        _error = null;
      });
    } catch (_) {
      // Giữ dữ liệu đang hiện; kéo xuống hoặc nút tải lại vẫn báo lỗi đầy đủ.
    } finally {
      _silentBusy = false;
      _drainPendingReload();
    }
  }

  static String _errorText(Object e) {
    if (e is DioException &&
        e.response?.statusCode == 404 &&
        LockerOpsService.errorCode(e) == 'NOT_FOUND') {
      return L10n.current.recvNotInList;
    }
    if (LockerOpsService.isEndpointUnavailable(e)) {
      return L10n.current.recvSummaryOnly;
    }
    return LockerOpsService.errorMessage(e);
  }

  Future<void> _unlock() async {
    final opened = await openReceiverOrderBox(
      context,
      service: _service,
      order: _detail.order,
    );
    if (!opened || !mounted) return;
    await _load();
    // Mở qua Bluetooth: server chuyển trạng thái đơn khi tủ báo về ⇒ tải lại thêm một lần.
    await Future<void>.delayed(OrderBleOpen.lateRefreshDelay);
    if (mounted) await _load();
  }

  /// Số hiện trên nút trả phí: phần còn nợ nếu đã chốt, chưa chốt thì phí quá hạn tạm tính.
  static num _overtimeDueOf(ReceiverOrderDetail d) {
    final due = d.amountDue ?? 0;
    return due > 0 ? due : (d.overtimeFee ?? 0);
  }

  /// F2-G19 — đơn quá hạn lấy, mã bị từ chối vì phí quá hạn chưa trả: người nhận chốt phí, xem số tiền,
  /// trả bằng VietQR rồi mở ô ngay. Chỉ mở khi server đã ghi nhận PAID.
  Future<void> _payOvertimeAndOpen() async {
    final orderId = _detail.order.id;
    ReceiverOrderDetail? assessed;
    try {
      assessed = ReceiverOrderDetail.tryParse(
        await _service.receiverAssessOvertime(orderId),
      );
    } catch (e) {
      if (!mounted) return;
      SmartDialog.showToast(LockerOpsService.errorMessage(e));
      return;
    }
    if (!mounted) return;
    if (assessed != null) setState(() => _detail = assessed!);
    final due = (assessed ?? _detail).amountDue ?? 0;
    if (due <= 0) {
      // Phí vừa được trả (vd người gửi trả thay) — mở ô luôn.
      await _unlock();
      return;
    }
    final grace =
        BusinessConfigService.instance.current.overtimeGracePeriodMinutes;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.l10n.recvPayOvertimeTitle),
        content: Text(
          context.l10n.recvPayOvertimeBody(fmtPrice(due), grace),
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.commonContinue),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final OrderPaymentOutcome outcome;
    try {
      outcome = await payOrderAndAwaitPaid(
        context,
        service: _service,
        orderId: orderId,
        total: due.toDouble(),
        orderCode: _detail.order.orderCode,
        description: context.l10n.ordOverdueFee,
      );
    } catch (e) {
      if (!mounted) return;
      SmartDialog.showToast(LockerOpsService.errorMessage(e));
      return;
    }
    if (!mounted) return;
    if (outcome == OrderPaymentOutcome.cancelled) {
      await _load();
      return;
    }
    if (outcome == OrderPaymentOutcome.failed) {
      showPaymentResultDialog<void>(
        context,
        type: PaymentStatusType.failure,
        title: context.l10n.paymentFailed,
        amountText: fmtPrice(due),
        message: context.l10n.ordPaymentNotCompleted,
      );
      await _load();
      return;
    }
    if (outcome == OrderPaymentOutcome.pending) {
      SmartDialog.showToast(context.l10n.ordAwaitingPaymentOpenBox);
      await _load();
      return;
    }
    SmartDialog.showToast(context.l10n.recvOvertimePaidOpening);
    await _load();
    if (!mounted) return;
    await _unlock();
  }

  /// 4 số cuối SĐT người nhận trên đơn — nhân viên quầy hỏi đúng số này khi trao hàng.
  String? get _receiverPhoneLast4 {
    final digits = (_detail.order.receiverPhone ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length >= 4 ? digits.substring(digits.length - 4) : null;
  }

  String get _storageBringNote {
    final last4 = _receiverPhoneLast4;
    return last4 == null
        ? context.l10n.recvStorageBringNoPhone
        : context.l10n.recvStorageBring(last4);
  }

  /// F2-G20 — trang "Nhận đồ tại quầy" (dùng chung với chủ đơn): tình trạng mang hàng về quầy, bản đồ,
  /// chỉ đường, gọi quầy. Bấm thanh toán ở đó ⇒ trả phí lưu kho luôn (không hỏi lại).
  Future<void> _openCounter() async {
    final d = _detail;
    final due = d.storageAmountDue;
    final pay = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CounterPickupPage(
          order: d.counterPickupData,
          amountDueLabel: fmtPrice(due),
          needsPayment: due > 0,
          bringNote: context.l10n.recvStorageCounterBring,
        ),
      ),
    );
    if (!mounted) return;
    if (pay == true && due > 0) {
      await _payStorageFee(confirm: false);
    } else {
      await _load();
    }
  }

  /// F2-G20 — hàng quá hạn đã chuyển về quầy mà phí lưu kho chưa trả (người gửi chưa trả kịp): người nhận tự
  /// trả bằng VietQR ngay trên app, khỏi chờ người gửi. Server báo người gửi là phí đã trả; tới quầy chỉ còn
  /// đối chiếu 4 số cuối SĐT. Trả ở quầy (tiền mặt / chuyển khoản) vẫn được.
  Future<void> _payStorageFee({bool confirm = true}) async {
    final orderId = _detail.order.id;
    final due = _detail.storageAmountDue;
    if (due <= 0) {
      await _load();
      return;
    }
    if (confirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(context.l10n.recvPayStorageTitle),
          content: Text(
            context.l10n.recvPayStorageBody(fmtPrice(due)),
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.commonContinue),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    final OrderPaymentOutcome outcome;
    try {
      outcome = await payOrderAndAwaitPaid(
        context,
        service: _service,
        orderId: orderId,
        total: due.toDouble(),
        orderCode: _detail.order.orderCode,
        description: context.l10n.recvStorageFeeDesc,
      );
    } catch (e) {
      if (!mounted) return;
      SmartDialog.showToast(LockerOpsService.errorMessage(e));
      await _load();
      return;
    }
    if (!mounted) return;
    if (outcome == OrderPaymentOutcome.failed) {
      showPaymentResultDialog<void>(
        context,
        type: PaymentStatusType.failure,
        title: context.l10n.paymentFailed,
        amountText: fmtPrice(due),
        message: context.l10n.ordPaymentNotCompleted,
      );
    } else if (outcome == OrderPaymentOutcome.paid) {
      SmartDialog.showToast(context.l10n.recvStoragePaidToast);
    }
    await _load();
  }

  /// Khối "Nhận đồ tại quầy" thay cho mã lấy hàng khi hàng đã chuyển về quầy: hàng đang ở đâu, phí lưu kho,
  /// cần mang gì tới quầy.
  Widget _storageBlock() {
    final d = _detail;
    final o = d.order;
    final stage = CounterPickupStage.parse(o.storageStage);
    final due = d.storageAmountDue;
    final place = CounterPlace.fromOrder(d.counterPickupData);
    final (tone, icon, title, body) = switch (stage) {
      CounterPickupStage.awaitingRetrieval => (
        OpsBannerTone.warning,
        LucideIcons.hourglass,
        context.l10n.counterPickupAwaitingTitle,
        context.l10n.recvStorageCardAwaiting,
      ),
      CounterPickupStage.inTransit => (
        OpsBannerTone.info,
        LucideIcons.truck,
        context.l10n.counterPickupInTransitTitle,
        context.l10n.recvStorageCardInTransit,
      ),
      CounterPickupStage.atCounter => (
        OpsBannerTone.success,
        LucideIcons.store,
        context.l10n.counterPickupReadyTitle,
        context.l10n.recvStorageCardAtCounter,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpsBanner(tone: tone, icon: icon, text: '$title\n$body'),
        if (place?.name != null || place?.address != null) ...[
          const SizedBox(height: 10),
          OpsInfoRow(
            icon: LucideIcons.store,
            label: context.l10n.counterPickupPlaceLabel,
            value: [place?.name, place?.address].whereType<String>().join(' — '),
          ),
        ],
        const SizedBox(height: 10),
        OpsBanner(
          tone: due > 0 ? OpsBannerTone.danger : OpsBannerTone.success,
          icon: due > 0 ? LucideIcons.wallet : LucideIcons.circleCheck,
          text: due > 0
              ? context.l10n.recvStorageFeeDue(fmtPrice(due))
              : context.l10n.recvStorageFeePaid,
        ),
        const SizedBox(height: 10),
        Text(
          _storageBringNote,
          style: const TextStyle(fontSize: 13, height: 1.4, color: opsMutedText),
        ),
      ],
    );
  }

  Future<void> _resetPin() async {
    final orderId = _detail.order.id;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.l10n.ordChangePinQuestion),
        content: Text(
          context.l10n.ordChangePinNow,
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.ordChangeCode),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      final res = await _service.resetPin(orderId);
      final pin = res['pinCode']?.toString();
      if (!mounted) return;
      SmartDialog.showToast(
        pin == null || pin.isEmpty
            ? L10n.current.ordPinChangedSeeDetail
            : L10n.current.ordPinChangedNew(pin),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      SmartDialog.showToast(
        LockerOpsService.isEndpointUnavailable(e)
            ? L10n.current.ordPinChangeNotSupported
            : LockerOpsService.errorMessage(e),
      );
    }
  }

  void _trackDrone() {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    Navigator.of(context).pop();
    router.go(AppRouter.droneDeliveryTracking, extra: '${_detail.order.id}');
  }

  @override
  Widget build(BuildContext context) {
    // Đơn đã ủy quyền trước khi gỡ tính năng (F3-G15): server vẫn báo người xem là người lấy hộ.
    final delegate = _detail.loaded && _detail.isDelegateView;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: opsDark,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          delegate ? context.l10n.recvDelegateDetail : context.l10n.recvDetail,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: [
          TourAnchor(
            'recv-detail-refresh',
            child: IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(LucideIcons.refreshCw, size: 18),
            tooltip: context.l10n.commonReload,
            ),
          ),
        ],
        bottom: _loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: RefreshIndicator(
        color: opsDark,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            if (_error != null) ...[
              _ErrorBanner(text: _error!, onRetry: _load),
              const SizedBox(height: 14),
            ],
            TourAnchor(
              'recv-detail-header',
              child: _Header(detail: _detail, delegate: delegate),
            ),
            const SizedBox(height: 18),
            // F1-G31 — người nhận cũng thấy phiếu sự cố drone (INC-…) của đơn: đơn gặp sự cố hiện thẻ phiếu
            // (tình trạng, phương án chờ người gửi, "Xem phiếu sự cố đầy đủ"); đơn giao lại hiện dải nối về phiếu.
            if (_detail.isDrone)
              CustomerDroneIncidentCard(
                key: ValueKey('recv-drone-incident-${_detail.order.id}'),
                orderId: _detail.order.id,
                service: _service,
                refreshKey: '${_detail.order.status}/${_detail.order.deliveryStage}',
                expectIncident: (_detail.order.deliveryStage ?? '').toUpperCase() == 'DROP_REPORTED',
              ),
            ..._sections(delegate),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(bool delegate) {
    final d = _detail;
    final o = d.order;
    final finished = o.isFinished || o.status == 'EXPIRED';
    final hasLocation =
        (o.lockerLatitude != null && o.lockerLongitude != null) ||
        (o.lockerAddress ?? '').isNotEmpty;
    final ownerTitle = delegate ? context.l10n.recvDelegator : context.l10n.recvSender;
    final inStorage = o.isInStorage;

    return [
      // 2. Mã lấy hàng + thao tác của thẻ. Hàng đã chuyển về quầy (F2-G20) ⇒ "Nhận đồ tại quầy".
      OrderDetailSection(
        title: inStorage ? context.l10n.ordPickupAtCounter : context.l10n.recvPickupCode,
        icon: inStorage ? LucideIcons.store : LucideIcons.keyRound,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (inStorage)
              TourAnchor('recv-detail-counter', child: _storageBlock())
            else
              TourAnchor('recv-detail-code', child: _pickupCodeBlock(delegate)),
            const SizedBox(height: 12),
            if (inStorage) ...[
              if (d.storageAmountDue > 0)
                TourAnchor(
                  'recv-detail-pay-storage',
                  child: OpsSheetAction(
                    label: context.l10n.recvPayStorageFee(fmtPrice(d.storageAmountDue)),
                    icon: LucideIcons.creditCard,
                    primary: true,
                    onTap: _payStorageFee,
                  ),
                ),
              OpsSheetAction(
                label: context.l10n.recvStorageViewCounter,
                icon: LucideIcons.map,
                primary: d.storageAmountDue <= 0,
                onTap: _openCounter,
              ),
            ],
            if (o.canUnlockWithCode) ...[
              // F2-G19: mã đang bị từ chối vì phí quá hạn ⇒ trả phí rồi mở ô thay cho nút mở ô.
              if (d.overtimeUnpaid)
                TourAnchor(
                  'recv-detail-pay-overtime',
                  child: OpsSheetAction(
                    label: context.l10n.recvPayOvertimeAndOpen(
                      fmtPrice(_overtimeDueOf(d)),
                    ),
                    icon: LucideIcons.creditCard,
                    primary: true,
                    onTap: _payOvertimeAndOpen,
                  ),
                )
              else
                TourAnchor(
                  'recv-detail-unlock',
                  child: OpsSheetAction(
                  label: context.l10n.recvOpenBoxPickup(o.boxLabel),
                  icon: LucideIcons.doorOpen,
                  primary: true,
                  onTap: _unlock,
                  ),
                ),
              OpsSheetAction(
                label: context.l10n.ordChangePin,
                icon: LucideIcons.keyRound,
                onTap: _resetPin,
              ),
            ],
            if (hasLocation && !finished)
              TourAnchor(
                'recv-detail-directions',
                child: OpsSheetAction(
                label: context.l10n.ordDirectionsToLocker,
                icon: LucideIcons.map,
                onTap: () => openReceiverOrderDirections(context, o),
                ),
              ),
            if (d.droneTrackingAvailable)
              TourAnchor(
                'recv-detail-track',
                child: OpsSheetAction(
                label: finished ? context.l10n.ordReviewDroneJourney : context.l10n.recvTrackDrone,
                icon: LucideIcons.navigation,
                onTap: _trackDrone,
                ),
              ),
          ],
        ),
      ),

      // 3. Người gửi / người ủy quyền.
      TourAnchor(
        'recv-detail-sender',
        child: OrderDetailSection(
        title: ownerTitle,
        icon: LucideIcons.user,
        rows: [
          if ((o.senderName ?? '').isNotEmpty)
            OpsInfoRow(
              icon: LucideIcons.user,
              label: context.l10n.commonFullNameShort,
              value: o.senderName!,
            ),
          if (d.senderPhone != null)
            OrderContactRow(
              icon: LucideIcons.phone,
              label: context.l10n.recvSenderPhone,
              value: d.senderPhone!,
              phone: true,
            ),
          if (d.senderEmail != null)
            OrderContactRow(
              icon: LucideIcons.mail,
              label: context.l10n.recvSenderEmail,
              value: d.senderEmail!,
            ),
        ],
        ),
      ),

      // 4. Người nhận & ủy quyền.
      OrderDetailSection(
        title: context.l10n.ordRecipient,
        icon: LucideIcons.userCheck,
        rows: [
          if ((o.receiverName ?? '').isNotEmpty)
            OpsInfoRow(
              icon: LucideIcons.userCheck,
              label: context.l10n.recvRecipientName,
              value: o.receiverName!,
            ),
          if ((o.receiverPhone ?? '').isNotEmpty)
            OrderContactRow(
              icon: LucideIcons.phone,
              label: context.l10n.recvRecipientPhone,
              value: o.receiverPhone!,
              phone: true,
            ),
          if (d.receiverEmail != null)
            OrderContactRow(
              icon: LucideIcons.mail,
              label: context.l10n.ordRecipientEmail,
              value: d.receiverEmail!,
            ),
          if (d.deliveryAddress != null)
            OpsInfoRow(
              icon: LucideIcons.truck,
              label: context.l10n.ordDeliveryAddress,
              value: d.deliveryAddress!,
            ),
          if (delegate) ...[
            OpsInfoRow(
              icon: LucideIcons.userPlus,
              label: context.l10n.recvDelegatePerson,
              value: (o.delegateName ?? '').isNotEmpty
                  ? context.l10n.recvYouSuffix('${o.delegateName}')
                  : context.l10n.recvYou,
            ),
            if (d.delegatePhone != null)
              OpsInfoRow(
                icon: LucideIcons.smartphone,
                label: context.l10n.recvDelegatePhone,
                value: d.delegatePhone!,
              ),
            if ((o.delegateNote ?? '').isNotEmpty)
              OpsInfoRow(
                icon: LucideIcons.stickyNote,
                label: context.l10n.commonMessage,
                value: o.delegateNote!,
              ),
          ] else if (o.delegated)
            OpsInfoRow(
              icon: LucideIcons.userPlus,
              label: context.l10n.recvDelegation,
              value: context.l10n.recvOwnerDelegated,
              valueColor: Color(0xFF7C3AED),
            ),
          if (o.delegatedAt != null)
            OpsInfoRow(
              icon: LucideIcons.clock,
              label: context.l10n.ordDelegatedAt,
              value: fmtDateTime(o.delegatedAt),
            ),
        ],
      ),

      // 5. Tủ & ô.
      OrderDetailSection(
        title: context.l10n.recvLockerAndBox,
        icon: LucideIcons.warehouse,
        rows: [
          OpsInfoRow(
            icon: LucideIcons.warehouse,
            label: d.isDrone ? context.l10n.recvReceivingLocker : context.l10n.commonLocker,
            value: o.lockerName ?? context.l10n.ordLockrLocker,
          ),
          if ((o.lockerCode ?? '').isNotEmpty)
            OpsInfoRow(
              icon: LucideIcons.hash,
              label: context.l10n.recvLockerCode,
              value: o.lockerCode!,
            ),
          if ((o.lockerAddress ?? '').isNotEmpty)
            OpsInfoRow(
              icon: LucideIcons.mapPin,
              label: context.l10n.ordPlace,
              value: o.lockerAddress!,
            ),
          if (o.boxNumber != null)
            OpsInfoRow(
              icon: LucideIcons.grid3x3,
              label: context.l10n.commonBox,
              value: context.l10n.boxNumberLabel('${o.boxNumber}'),
            ),
          if (d.boxSize != null)
            OpsInfoRow(
              icon: LucideIcons.box,
              label: context.l10n.recvBoxSize,
              value: boxSizeLabel(d.boxSize),
            ),
          if (d.boxType != null)
            OpsInfoRow(
              icon: LucideIcons.layoutGrid,
              label: context.l10n.commonBoxType,
              value: boxTypeLabel(d.boxType),
            ),
          if (d.sourceLockerName != null || d.sourceLockerCode != null)
            OpsInfoRow(
              icon: LucideIcons.drone,
              label: context.l10n.ordFromLocker,
              value: [
                d.sourceLockerName ?? context.l10n.ordLockrLocker,
                if (d.sourceLockerCode != null) '(${d.sourceLockerCode})',
              ].join(' '),
            ),
          if (d.sourceLockerAddress != null)
            OpsInfoRow(
              icon: LucideIcons.mapPinned,
              label: context.l10n.recvSourceAddress,
              value: d.sourceLockerAddress!,
            ),
          if (d.routeDistanceMeters != null)
            OpsInfoRow(
              icon: LucideIcons.route,
              label: context.l10n.ordFlightDistance,
              value: fmtDistanceMeters(d.routeDistanceMeters!),
            ),
        ],
      ),

      // 6. Kiện hàng.
      OrderDetailSection(
        title: context.l10n.ordParcel,
        icon: LucideIcons.package,
        rows: [
          ...orderParcelRows(d.parcel),
          if (d.customerNote != null)
            OpsInfoRow(
              icon: LucideIcons.stickyNote,
              label: context.l10n.recvSenderNote,
              value: d.customerNote!,
            ),
        ],
      ),

      // 7. Thời gian.
      OrderDetailSection(
        title: context.l10n.commonTime,
        icon: LucideIcons.clock,
        rows: [
          if (o.pickupDeadline != null)
            OpsInfoRow(
              icon: LucideIcons.clock,
              label: context.l10n.recvPickupDeadline,
              value: fmtDateTime(o.pickupDeadline),
              valueColor: o.overdue && !finished
                  ? const Color(0xFFDC2626)
                  : null,
            ),
          if (o.pickupDeadline != null && !finished)
            OpsInfoRow(
              icon: LucideIcons.hourglass,
              label: o.overdue ? context.l10n.ordOverdue : context.l10n.recvTimeLeft,
              value: fmtDeadlineDistance(o.pickupDeadline),
              valueColor: o.overdue
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF15803D),
            ),
          if (d.intendedReceiveAt != null)
            OpsInfoRow(
              icon: LucideIcons.calendarClock,
              label: context.l10n.recvExpectedPickup,
              value: fmtDateTime(d.intendedReceiveAt),
            ),
          ...orderDurationRows(
            context,
            isRental: (o.type ?? '').toUpperCase() == 'RENTAL',
            totalHours: d.rentalDurationHours,
            extendedHours: d.extendedHours,
            initialHours: d.initialDurationHours,
          ),
          if (o.createdAt != null)
            OpsInfoRow(
              icon: LucideIcons.calendar,
              label: context.l10n.recvCreatedAt,
              value: fmtDateTime(o.createdAt),
            ),
          if (o.paymentStatus != null)
            OpsInfoRow(
              icon: LucideIcons.wallet,
              label: context.l10n.commonPayment,
              value: _paymentLabel(o.paymentStatus!),
            ),
          if (d.paidAt != null)
            OpsInfoRow(
              icon: LucideIcons.receiptText,
              label: context.l10n.ordPaidAt,
              value: fmtDateTime(d.paidAt),
            ),
          if (o.completedAt != null)
            OpsInfoRow(
              icon: LucideIcons.circleCheck,
              label: context.l10n.recvCompletedAt,
              value: fmtDateTime(o.completedAt),
              valueColor: const Color(0xFF15803D),
            ),
          if (d.updatedAt != null)
            OpsInfoRow(
              icon: LucideIcons.refreshCw,
              label: context.l10n.recvUpdatedAt,
              value: fmtDateTime(d.updatedAt),
            ),
        ],
      ),
      OrderDetailSection(
        title: context.l10n.recvTimeline,
        icon: LucideIcons.history,
        footer: d.timeline.isEmpty
            ? null
            : OrderMilestoneTimeline(milestones: d.timeline),
      ),

      // 8. Drone.
      if (d.isDrone)
        OrderDetailSection(
          title: context.l10n.recvDroneJourney,
          icon: LucideIcons.drone,
          rows: [
            if ((o.deliveryStage ?? '').isNotEmpty)
              OpsInfoRow(
                icon: DroneDeliveryStage.fromRaw(o.deliveryStage).icon,
                label: context.l10n.recvCurrentStage,
                value: DroneDeliveryStage.fromRaw(o.deliveryStage).title,
              ),
            if (d.etaMinutes != null)
              OpsInfoRow(
                icon: LucideIcons.timer,
                label: context.l10n.recvEta,
                value: d.etaMinutes == 0
                    ? context.l10n.recvArrived
                    : context.l10n.recvAboutMinutes('${d.etaMinutes}'),
              ),
          ],
          footer: d.journey.isEmpty
              ? null
              : OrderMilestoneTimeline(
                  milestones: [
                    for (final step in d.journey)
                      OrderMilestone(
                        code: step.toStage,
                        label: DroneDeliveryStage.fromRaw(step.toStage).title,
                        occurredAt: step.at,
                        latitude: step.latitude,
                        longitude: step.longitude,
                        locationSource: step.locationSource,
                      ),
                  ],
                  colorOf: (code) => DroneDeliveryStage.fromRaw(code).color,
                ),
        ),

      // 9. Sự cố / giao không hoàn tất.
      OrderDetailSection(
        title: context.l10n.recvIncident,
        icon: LucideIcons.triangleAlert,
        rows: [
          if (d.deliveryBlockReasonLabel != null)
            OpsInfoRow(
              icon: LucideIcons.circlePause,
              label: context.l10n.ordPaused,
              value: d.deliveryBlockReasonLabel!,
              valueColor: const Color(0xFFEA580C),
            ),
          if (d.deliveryBlockedAt != null)
            OpsInfoRow(
              icon: LucideIcons.clock,
              label: context.l10n.ordPausedAt,
              value: fmtDateTime(d.deliveryBlockedAt),
            ),
          if (d.failureReasonLabel != null)
            OpsInfoRow(
              icon: LucideIcons.circleX,
              label: context.l10n.ordDeliveryIncomplete,
              value: d.failureReasonLabel!,
              valueColor: const Color(0xFFDC2626),
            ),
          if (d.failedAt != null)
            OpsInfoRow(
              icon: LucideIcons.clock,
              label: context.l10n.ordRecordedAt,
              value: fmtDateTime(d.failedAt),
            ),
          if (d.parcelReturnedAt != null)
            OpsInfoRow(
              icon: LucideIcons.undo2,
              label: context.l10n.recvParcelReturnedToSender,
              value: fmtDateTime(d.parcelReturnedAt),
            ),
        ],
      ),
    ];
  }

  Widget _pickupCodeBlock(bool delegate) {
    final o = _detail.order;
    if (!delegate && o.delegated && !o.isFinished) {
      return OpsBanner(
        tone: OpsBannerTone.info,
        icon: LucideIcons.userCheck,
        text:
            context.l10n.recvCodeMovedToDelegate,
      );
    }
    if (o.isActive && (o.pickupPin ?? '').isNotEmpty) {
      return Column(
        children: [
          AccessCredentials(
            pin: o.pickupPin,
            qrToken: o.qrToken,
            showQr: (o.qrToken ?? '').isNotEmpty,
            caption: context.l10n.recvCredCaption,
          ),
          if (o.overdue) ...[
            const SizedBox(height: 10),
            OpsBanner(
              tone: OpsBannerTone.danger,
              icon: LucideIcons.triangleAlert,
              text: _detail.overtimeUnpaid
                  ? context.l10n.recvOverdueFeeDue(
                      fmtPrice(_overtimeDueOf(_detail)),
                    )
                  : context.l10n.recvOverdueMayCharge,
            ),
          ],
        ],
      );
    }
    return switch (o.status) {
      'COMPLETED' => OpsBanner(
        tone: OpsBannerTone.success,
        icon: LucideIcons.circleCheck,
        text: o.completedAt == null
            ? context.l10n.recvCompleted
            : context.l10n.recvCompletedAtTime(fmtDateTime(o.completedAt)),
      ),
      'CANCELED' || 'CANCELLED' => OpsBanner(
        tone: OpsBannerTone.warning,
        icon: LucideIcons.circleX,
        text: L10n.current.recvCancelled,
      ),
      'EXPIRED' => OpsBanner(
        tone: OpsBannerTone.danger,
        icon: LucideIcons.triangleAlert,
        text: L10n.current.recvExpired,
      ),
      _ => OpsBanner(
        tone: OpsBannerTone.info,
        icon: LucideIcons.hourglass,
        text: _notReadyText(),
      ),
    };
  }

  String _notReadyText() {
    final o = _detail.order;
    if (_detail.isDrone) {
      final stage = DroneDeliveryStage.fromRaw(o.deliveryStage);
      return context.l10n.recvDroneNotReady(stage.title);
    }
    if (o.status == 'INITIALIZED') {
      return context.l10n.recvSenderNotDropped;
    }
    return context.l10n.recvNotReady;
  }

  static String _paymentLabel(String status) => switch (status) {
    'PAID' => L10n.current.recvSenderPaid,
    'REFUND_PENDING' => L10n.current.recvRefundingSender,
    'REFUNDED' => L10n.current.recvSenderRefunded,
    _ => L10n.current.recvSenderUnpaid,
  };
}

class _Header extends StatelessWidget {
  const _Header({required this.detail, required this.delegate});

  final ReceiverOrderDetail detail;
  final bool delegate;

  @override
  Widget build(BuildContext context) {
    final o = detail.order;
    final status = detail.isDrone && (o.deliveryStage ?? '').isNotEmpty
        ? o.deliveryStage
        : o.status;
    final code = (o.orderCode ?? '').isEmpty ? '#${o.id}' : o.orderCode!;
    final finished = o.isFinished || o.status == 'EXPIRED';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor(status).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: statusColor(status).withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: AppLottie(
                detail.isDrone
                    ? AppLottieAssets.airplaneBox
                    : AppLottieAssets.box,
                fallback: (context) => Icon(
                  detail.isDrone ? LucideIcons.drone : typeIcon(o.type),
                  color: statusColor(status),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    typeLabel(o.type).isEmpty ? context.l10n.commonOrder : typeLabel(o.type),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: opsDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: code));
                      if (PlatformInfo.systemShowsCopyConfirmation) return; // Android 13+ đã tự báo "Đã sao chép".
                      SmartDialog.showToast(context.l10n.recvOrderCodeCopied);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            o.displayCode,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: opsMutedText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          LucideIcons.copy,
                          size: 13,
                          color: opsMutedText,
                          semanticLabel: context.l10n.recvCopyOrderCode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // F2-G20 — đơn đã chuyển về quầy: nhãn theo giai đoạn, màu hổ phách (không phải "Quá hạn" đỏ).
            StatusChip(
              status,
              label: receiverStorageLabel(o),
              color: o.isInStorage ? receiverStorageColor : null,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          delegate
              ? context.l10n.recvYouAreDelegate
              : context.l10n.recvYouAreRecipient,
          style: const TextStyle(fontSize: 12.5, color: opsMutedText),
        ),
        if (o.overdue && !finished) ...[
          const SizedBox(height: 10),
          OpsBanner(
            tone: OpsBannerTone.danger,
            icon: LucideIcons.clockAlert,
            text:
                context.l10n.recvOverdueBy(fmtOverdueDuration(o.pickupDeadline)),
          ),
        ],
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.text, required this.onRetry});

  final String text;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpsBanner(
          tone: OpsBannerTone.warning,
          icon: LucideIcons.cloudOff,
          text: text,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(LucideIcons.refreshCw, size: 15),
            label: Text(context.l10n.commonRetry),
          ),
        ),
      ],
    );
  }
}
