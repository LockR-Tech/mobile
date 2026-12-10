import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/config/business_config_service.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_viewer.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/drone_error_messages.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/drone_live_map.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/providers/drone_delivery_providers.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_approaching_sheet.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_delivery_detail.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_order_cancel.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_order_payment.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_pickup_sheet.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_weather_panel.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/counter_pickup_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart'
    show fmtPrice, orderAmountDue;
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_payment_sheet.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/customer_drone_incident_card.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/widgets/drone_journey_camera_panel.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Màn theo dõi đơn giao bằng drone cho khách (người đặt hoặc người nhận):
/// timeline tự làm mới, bản đồ hành trình, thao tác theo vai trò người xem.
class DroneDeliveryTrackingPage extends ConsumerStatefulWidget {
  final String orderId;

  const DroneDeliveryTrackingPage({super.key, required this.orderId});

  @override
  ConsumerState<DroneDeliveryTrackingPage> createState() =>
      _DroneDeliveryTrackingPageState();
}

class _DroneDeliveryTrackingPageState
    extends ConsumerState<DroneDeliveryTrackingPage> {
  DroneDeliveryStage? _lastApproachingShown;
  bool _paying = false;
  bool _openingCounter = false;
  bool _canceling = false;
  bool _confirming = false;

  /// Id tài khoản đang xem (từ JWT) — phân biệt người đặt / người nhận.
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final id = int.tryParse(await TokenService.getUserId() ?? '');
    if (mounted && id != _currentUserId) setState(() => _currentUserId = id);
  }

  @override
  Widget build(BuildContext context) {
    final asyncStatus = ref.watch(droneDeliveryStatusProvider(widget.orderId));

    // Khi drone chuyển sang `approaching` → nhắc người nhận ra nhận (một lần).
    // F1-G21 — chỉ người nhận (hoặc người đặt tự nhận hàng) thấy lời nhắc; người
    // gửi cho người khác không phải ra tủ.
    ref.listen<AsyncValue<DroneDeliveryStatus>>(
      droneDeliveryStatusProvider(widget.orderId),
      (previous, next) {
        final status = next.value;
        if (status == null) return;
        if (status.stage == DroneDeliveryStage.approaching &&
            _lastApproachingShown != DroneDeliveryStage.approaching &&
            droneViewerPicksUp(status, _currentUserId)) {
          _lastApproachingShown = DroneDeliveryStage.approaching;
          DroneApproachingSheet.show(
            context,
            etaText: _etaText(status.etaMinutes),
            droneCode: status.droneCode,
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: AISLShadcnTheme.navySurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            LucideIcons.arrowLeft,
            color: AISLShadcnTheme.navyPrimary,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRouter.orders);
            }
          },
        ),
        title: Text(
          context.l10n.dtTitle,
          style: TextStyle(
            color: AISLShadcnTheme.navyPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AISLShadcnTheme.navyPrimary,
        onRefresh: () async {
          ref.invalidate(droneDeliveryStatusProvider(widget.orderId));
          try {
            await ref.read(droneDeliveryStatusProvider(widget.orderId).future);
          } catch (_) {
            // Lỗi đã hiện trên màn (đang thử lại); không ném ra khỏi kéo làm mới.
          }
        },
        // Lỗi một lần poll mà đã có dữ liệu: giữ màn cũ, chỉ báo "đang thử lại".
        child: asyncStatus.when(
          skipError: true,
          loading: () =>
              const _CenteredScroll(child: CircularProgressIndicator()),
          error: (err, _) => _CenteredScroll(
            child: _ErrorState(
              message: err is DroneStatusLoadException
                  ? err.message
                  : context.l10n.dtCheckConnection,
              onRetry: () =>
                  ref.invalidate(droneDeliveryStatusProvider(widget.orderId)),
            ),
          ),
          data: (status) {
            final role = droneViewerRole(status, _currentUserId);
            final actions = DroneCustomerActions.of(status, role);
            final bar = _stickyActions(status, role, actions);
            return _TrackingBody(
              status: status,
              orderId: widget.orderId,
              reconnecting: asyncStatus.hasError,
              viewerIsBooker: role == DroneViewerRole.booker,
              viewerPicksUp: droneViewerPicksUp(status, _currentUserId),
              pickup: actions.pickup,
              counter: actions.counter,
              onCounter: _openCounter,
              // Nút thanh toán / huỷ nằm ở thanh cố định dưới đáy, không lặp lại trong thẻ.
              onPay: actions.canPay && !bar.pay ? () => _pay(status) : null,
              onCancel: actions.canCancel && !bar.cancel
                  ? () => _cancel(status)
                  : null,
              onConfirmDrop: actions.canConfirmDrop
                  ? () => _confirmDrop(status)
                  : null,
              onDeclineSurcharge: actions.canDeclineSurcharge
                  ? () => _declineSurcharge(status)
                  : null,
              onPickup: () => _pickup(actions.pickup),
            );
          },
        ),
      ),
      bottomNavigationBar: _bottomBar(asyncStatus.value),
    );
  }

  /// Thao tác chính của khách luôn ở đáy màn: thanh toán (hoặc trả phí chênh) và huỷ đơn.
  ({bool pay, bool cancel}) _stickyActions(
    DroneDeliveryStatus status,
    DroneViewerRole role,
    DroneCustomerActions actions,
  ) {
    final booker = role == DroneViewerRole.booker;
    return (
      pay:
          booker &&
          actions.canPay &&
          (status.needsPaymentBeforeDispatch || status.needsSurchargePayment),
      cancel: booker && actions.canCancel && status.canCustomerCancel,
    );
  }

  Widget? _bottomBar(DroneDeliveryStatus? status) {
    if (status == null) return null;
    final role = droneViewerRole(status, _currentUserId);
    final actions = DroneCustomerActions.of(status, role);
    final bar = _stickyActions(status, role, actions);
    if (!bar.pay && !bar.cancel) return null;
    return TourAnchor(
      'drone-track-actions',
      child: DecoratedBox(
      key: const ValueKey('drone-tracking-actions'),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              if (bar.cancel)
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('drone-sticky-cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB91C1C),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _canceling ? null : () => _cancel(status),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(context.l10n.ddCancelOrder),
                  ),
                ),
              if (bar.cancel && bar.pay) const SizedBox(width: 10),
              if (bar.pay)
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    key: const ValueKey('drone-sticky-pay'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AISLShadcnTheme.navyPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => _pay(status),
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                    ),
                    label: Text(
                      status.needsSurchargePayment
                          ? context.l10n.ddPaySurcharge
                          : context.l10n.ddPayNow,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Người đặt huỷ đơn khi đội bay chưa tiếp nhận; server ghi yêu cầu hoàn tiền
  /// (admin chuyển khoản) nếu đơn đã thanh toán.
  Future<void> _cancel(DroneDeliveryStatus status) async {
    final orderId = int.tryParse(widget.orderId);
    if (_canceling || orderId == null) return;
    _canceling = true;
    final String? message;
    try {
      message = await confirmAndCancelDroneOrder(
        context,
        orderId: orderId,
        orderCode: status.orderCode,
        isPaid: status.isPaid,
        totalPrice: status.totalPrice,
      );
    } finally {
      _canceling = false;
    }
    if (message == null || !mounted) return;
    ref.invalidate(droneDeliveryStatusProvider(widget.orderId));
    SmartDialog.showToast(message);
  }

  /// Người gửi xác nhận đã bỏ kiện vào ô gửi — điều kiện để đội bay tiếp nhận.
  Future<void> _confirmDrop(DroneDeliveryStatus status) async {
    final box = status.sourceBoxNumber;
    await _confirmThen(
      title: context.l10n.dtConfirmDroppedTitle,
      body:
          context.l10n.dtConfirmDroppedBody(
        box == null
            ? context.l10n.ddDroneBoxAtSource
            : context.l10n.ddDroneBoxNumberAtSource(box),
      ),
      confirmLabel: context.l10n.dtDropped,
      action: (orderId) => LockerOpsService().confirmDroneParcelDrop(orderId),
      done: context.l10n.dtDroppedDone,
    );
  }

  /// Khách không đồng ý phụ thu cân lệch: huỷ đơn, hoàn phần đã trả, đội bay trả kiện.
  Future<void> _declineSurcharge(DroneDeliveryStatus status) async {
    // F1-G15: phụ phí cân tại nhà — kỹ thuật viên chưa nhận kiện nên không có kiện phải trả lại.
    if (status.needsPickupSurchargePayment) {
      await _confirmThen(
        title: context.l10n.dtDeclinePickupSurchargeTitle,
        body: context.l10n.dtDeclinePickupSurchargeBody(status.orderCode ?? ''),
        confirmLabel: context.l10n.dtDeclinePickupSurchargeConfirm,
        action: (orderId) => LockerOpsService().declineDroneSurcharge(orderId),
        done: context.l10n.dtDeclinePickupSurchargeDone,
      );
      return;
    }
    await _confirmThen(
      title: context.l10n.dtCancelSurchargeTitle,
      body:
          context.l10n.dtCancelSurchargeBody(status.orderCode ?? ''),
      confirmLabel: context.l10n.ddCancelOrder,
      action: (orderId) => LockerOpsService().declineDroneSurcharge(orderId),
      done: context.l10n.dtCancelledReturn,
    );
  }

  Future<void> _confirmThen({
    required String title,
    required String body,
    required String confirmLabel,
    required Future<Object?> Function(int orderId) action,
    required String done,
  }) async {
    final orderId = int.tryParse(widget.orderId);
    if (_confirming || orderId == null) return;
    _confirming = true;
    String? message;
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.commonNotYet),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await action(orderId);
      message = done;
    } catch (error) {
      message = droneCustomerErrorMessage(error);
    } finally {
      _confirming = false;
    }
    if (!mounted) return;
    ref.invalidate(droneDeliveryStatusProvider(widget.orderId));
    SmartDialog.showToast(message);
  }

  /// Thanh toán ngay trên màn theo dõi, không bắt khách sang danh sách đơn.
  Future<void> _pay(DroneDeliveryStatus status) async {
    final orderId = int.tryParse(widget.orderId);
    if (_paying || orderId == null) return;
    _paying = true;
    String message;
    try {
      final outcome = await payDroneOrder(
        context,
        orderId: orderId,
        total:
            status.payableAmount ??
            BusinessConfigService.instance.current.droneDeliveryFee.toDouble(),
      );
      message = droneOrderPaymentMessage(outcome);
    } catch (error) {
      message = droneCustomerErrorMessage(error);
    } finally {
      _paying = false;
    }
    if (!mounted) return;
    ref.invalidate(droneDeliveryStatusProvider(widget.orderId));
    SmartDialog.showToast(message);
  }

  /// F1-G23 — người đặt mở "Nhận đồ tại quầy" của đơn đã chuyển về quầy, như ở "Đơn hàng" của đơn gửi tủ: tình
  /// trạng mang đồ về quầy, bản đồ, chỉ đường, gọi quầy; còn nợ thì thanh toán VietQR ngay tại đây.
  Future<void> _openCounter() async {
    final orderId = int.tryParse(widget.orderId);
    if (_openingCounter || orderId == null) return;
    _openingCounter = true;
    final service = LockerOpsService();
    try {
      final Map<String, dynamic> order;
      try {
        order = await service.order(orderId);
      } catch (error) {
        SmartDialog.showToast(LockerOpsService.errorMessage(error));
        return;
      }
      if (!mounted) return;
      final due = orderAmountDue(order);
      final paid = '${order['paymentStatus'] ?? ''}'.toUpperCase() == 'PAID';
      final needsPayment = !paid && due > 0;
      final pay = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => CounterPickupPage(
            order: order,
            amountDueLabel: fmtPrice(due),
            needsPayment: needsPayment,
          ),
        ),
      );
      if (!mounted || pay != true || !needsPayment) return;
      final outcome = await payOrderAndAwaitPaid(
        context,
        service: service,
        orderId: orderId,
        total: due,
      );
      if (!mounted) return;
      ref.invalidate(droneDeliveryStatusProvider(widget.orderId));
      if (outcome == OrderPaymentOutcome.paid) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(ctx.l10n.ordPickupAtCounter),
            content: Text(ctx.l10n.ordStoragePaidGoToCounter(fmtPrice(due))),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.l10n.commonGotIt),
              ),
            ],
          ),
        );
      } else {
        SmartDialog.showToast(droneOrderPaymentMessage(outcome));
      }
    } finally {
      _openingCounter = false;
    }
  }

  /// "Nhận hàng" ở chặng sẵn sàng nhận: người đặt ⇒ chi tiết đơn trong "Đơn
  /// hàng" (mã PIN, mở ô); người nhận ⇒ mã PIN trong hàng chờ nhận.
  void _pickup(DronePickupAction action) {
    final orderId = int.tryParse(widget.orderId);
    switch (action) {
      case DronePickupAction.bookerOrder:
      case DronePickupAction.bookerOrderForOther:
        context.push(
          Uri(
            path: AppRouter.myLockerOrders,
            queryParameters: {'orderId': widget.orderId},
          ).toString(),
        );
      case DronePickupAction.receiverPin:
        if (orderId != null) showDronePickupSheet(context, orderId: orderId);
      case DronePickupAction.none:
        break;
    }
  }

  static String? _etaText(int? minutes) =>
      (minutes == null) ? null : L10n.current.minutesShort(minutes);
}

class _TrackingBody extends StatelessWidget {
  final DroneDeliveryStatus status;
  final String orderId;
  final bool reconnecting;
  final bool viewerIsBooker;
  final bool viewerPicksUp;
  final DronePickupAction pickup;
  final DroneCounterView counter;
  final VoidCallback onCounter;
  final VoidCallback? onPay;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirmDrop;
  final VoidCallback? onDeclineSurcharge;
  final VoidCallback onPickup;

  const _TrackingBody({
    required this.status,
    required this.orderId,
    required this.reconnecting,
    required this.viewerIsBooker,
    required this.viewerPicksUp,
    required this.pickup,
    required this.counter,
    required this.onCounter,
    required this.onPay,
    required this.onCancel,
    required this.onConfirmDrop,
    required this.onDeclineSurcharge,
    required this.onPickup,
  });

  @override
  Widget build(BuildContext context) {
    final canTrackOnMap = droneLiveMapAvailable(status);
    final simulated = droneIsSimulated(status);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        TourAnchor(
          'drone-track-live',
          child: _LiveIndicator(reconnecting: reconnecting),
        ),
        const SizedBox(height: 12),
        if (int.tryParse(orderId) case final parsed?)
          TourAnchor(
            'drone-track-incident',
            child: CustomerDroneIncidentCard(
            orderId: parsed,
            // Chặng đổi (vd. vừa báo rơi kiện) ⇒ tải lại thẻ sự cố.
            refreshKey: status.status,
            expectIncident: status.stage.isIncident,
            ),
          ),
        // Đơn còn chạy: người gửi / người nhận thấy cùng dự báo mà hệ thống dùng để cho bay.
        if (status.stage.needsRouteWeather)
          if (int.tryParse(orderId) case final parsed?) ...[
            TourAnchor(
              'drone-track-weather',
              child: DroneRouteWeatherCard(orderId: parsed, refreshKey: status.status),
            ),
            const SizedBox(height: 12),
          ],
        DroneDeliveryDetail(
          status: status,
          viewerIsBooker: viewerIsBooker,
          onPay: onPay,
          onCancel: onCancel,
          onConfirmDrop: onConfirmDrop,
          onDeclineSurcharge: onDeclineSurcharge,
          isSender: viewerIsBooker,
          viewerPicksUp: viewerPicksUp,
          beforeRoute: [
            // F1-G16: camera drone trong lúc bay (link ký có hạn, xem được ở mọi mạng).
            if (status.stage.isInFlight && int.tryParse(orderId) != null) ...[
              const SizedBox(height: 16),
              TourAnchor(
                'drone-track-camera',
                child: DroneJourneyCameraPanel(
                  key: ValueKey('drone-track-camera-$orderId'),
                  orderId: int.parse(orderId),
                  service: LockerOpsService(),
                  onIncidentReported: () async {},
                  loadCamera: () =>
                      LockerOpsService().customerDroneCamera(int.parse(orderId)),
                  allowReport: false,
                  hideWhenUnavailable: true,
                ),
              ),
            ],
            if (pickup != DronePickupAction.none) ...[
              const SizedBox(height: 16),
              TourAnchor(
                'drone-track-ready',
                child: _PickupCard(action: pickup, onPickup: onPickup),
              ),
            ],
            if (counter != DroneCounterView.none) ...[
              const SizedBox(height: 16),
              TourAnchor(
                'drone-track-counter',
                child: _CounterCard(
                  view: counter,
                  needsPayment: !status.isPaid && (status.amountDue ?? 0) > 0,
                  onOpen: onCounter,
                ),
              ),
            ],
            if (canTrackOnMap) ...[
              const SizedBox(height: 16),
              TourAnchor(
                'drone-track-map-btn',
                child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AISLShadcnTheme.navyPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () =>
                      context.push(AppRouter.droneLiveMap, extra: orderId),
                  icon: const Icon(LucideIcons.map, size: 18),
                  label: Text(
                    simulated
                        ? context.l10n.dtMapSimulated
                        : context.l10n.dtMap,
                  ),
                ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Thẻ "Nhận hàng" ở chặng sẵn sàng nhận.
class _PickupCard extends StatelessWidget {
  const _PickupCard({required this.action, required this.onPickup});

  final DronePickupAction action;
  final VoidCallback onPickup;

  @override
  Widget build(BuildContext context) {
    final forOther = action == DronePickupAction.bookerOrderForOther;
    const color = Color(0xFF15803D);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            forOther
                ? context.l10n.dtInLockerShare
                : context.l10n.dtInLockerPickup,
            style: const TextStyle(
              color: color,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const ValueKey('drone-pickup'),
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: onPickup,
            icon: const Icon(LucideIcons.packageCheck, size: 18),
            label: Text(forOther ? context.l10n.dtViewDetail : context.l10n.dtPickup),
          ),
        ],
      ),
    );
  }
}

/// F1-G23 — đơn quá hạn lấy tại tủ, đồ đã chuyển về quầy: như đơn gửi tủ. Người đặt có nút "Nhận đồ tại quầy",
/// người nhận được dẫn tới quầy (Lock.R báo khi đồ tới, mang theo điện thoại để nhân viên đối chiếu).
class _CounterCard extends StatelessWidget {
  const _CounterCard({
    required this.view,
    required this.needsPayment,
    required this.onOpen,
  });

  final DroneCounterView view;
  final bool needsPayment;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFB45309);
    final hours = BusinessConfigService.instance.current.overdueReleaseHoursLabel;
    final booker = view == DroneCounterView.booker;
    return Container(
      key: const ValueKey('drone-counter-card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.store, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.ddCounterTitle,
                  style: const TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            !booker
                ? context.l10n.ddCounterReceiver
                : needsPayment
                    ? context.l10n.ordStorageExpiredPay(hours)
                    : context.l10n.ordStorageExpiredCheck(hours),
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          if (booker) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('drone-counter-pickup'),
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: onOpen,
              icon: const Icon(LucideIcons.store, size: 18),
              label: Text(context.l10n.ordPickupAtCounter),
            ),
          ],
        ],
      ),
    );
  }
}

/// Báo cho người xem biết màn hình tự cập nhật — không cần kéo để tải lại. Một
/// lần tải lỗi thì báo đang thử lại (dữ liệu trên màn là lần tải gần nhất).
class _LiveIndicator extends StatelessWidget {
  const _LiveIndicator({this.reconnecting = false});

  final bool reconnecting;

  @override
  Widget build(BuildContext context) {
    final color = reconnecting
        ? const Color(0xFFD97706)
        : const Color(0xFF16A34A);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            reconnecting
                ? context.l10n.dtOffline
                : context.l10n.dtLive,
            style: TextStyle(
              fontSize: 12,
              color: reconnecting ? color : const Color(0xFF64748B),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(LucideIcons.circleAlert, color: Color(0xFFDC2626), size: 56),
        const SizedBox(height: 16),
        Text(
          context.l10n.dtLoadFailed,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AISLShadcnTheme.navyPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(LucideIcons.refreshCw, size: 16),
          label: Text(context.l10n.commonRetry),
        ),
      ],
    );
  }
}

/// Bọc nội dung vào scroll để `RefreshIndicator` kéo được cả khi loading/error.
class _CenteredScroll extends StatelessWidget {
  final Widget child;

  const _CenteredScroll({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 80),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
