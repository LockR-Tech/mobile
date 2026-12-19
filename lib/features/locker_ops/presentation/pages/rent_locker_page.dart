import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/config/business_config_provider.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/business_rules_text.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/live_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_picker.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/loyalty_redeem_toggle.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_form.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_extras.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_payment_sheet.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/sepay_payment.dart';
import 'package:smart_laundry_locker/features/locker/domain/utils/locker_layout_helper.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/services/realtime_notification_service.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/shared/shared.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// RENTAL flow: chọn tủ + loại ô + thời lượng, trả tiền theo giờ, PIN dùng
/// nhiều lần tới hết hạn thuê (khớp `order-service` createRental/extend/end).
class RentLockerPage extends StatefulWidget {
  RentLockerPage({
    super.key,
    this.initialLockerId,
    this.initialLockerName,
    this.locationName,
    this.initialCellType,
    this.initialBoxId,
    this.initialBoxNumber,
    LockerOpsService? service,
  }) : service = service ?? LockerOpsService();

  /// Pre-selected locker (cabinet) id — set when opened from the cell grid.
  /// When non-null the locker picker is hidden and the API load is skipped.
  final int? initialLockerId;

  /// Display name of the cabinet (e.g. "Tu demo capstone 3x3 + vali").
  /// Shown in the read-only locker card when [initialLockerId] is set.
  final String? initialLockerName;

  /// Display name of the store/location (shown as a location hint row).
  final String? locationName;

  /// Pre-selected cell type ('STANDARD' or 'XL') when opened from a specific
  /// cell in the locker grid. When set, the "Loại ô" selector is hidden.
  final String? initialCellType;

  /// Pre-selected box id when opened from a specific cell.
  final int? initialBoxId;

  /// Human box number for the selected cell.
  final int? initialBoxNumber;

  final LockerOpsService service;

  @override
  State<RentLockerPage> createState() => _RentLockerPageState();
}

class _RentLockerPageState extends State<RentLockerPage>
    with BusinessConfigStateMixin, WidgetsBindingObserver, LiveOrderRefresh {
  final _noteCtrl = TextEditingController();

  List<Map<String, dynamic>> _lockers = [];
  int? _lockerId;
  String _cellType = 'STANDARD';
  late double _hours;

  /// Người dùng đã tự chọn số giờ — khi cấu hình đổi thì chỉ kéo về trong
  /// giới hạn mới, không ghi đè bằng số giờ mặc định.
  bool _hoursTouched = false;

  /// Đang chọn theo ngày (số giờ luôn là bội của 24) thay vì theo giờ.
  bool _byDay = false;
  bool _loadingLockers = true;
  bool _loading = false;
  Map<String, dynamic>? _order;
  int _discount = 0;
  String? _promoCode;

  /// Điểm thưởng khách bật dùng (gửi `pointsToUse`) và số tiền giảm ước tính.
  int _pointsToUse = 0;
  int _pointsDiscount = 0;
  Map<String, int>? _availableCounts;
  StreamSubscription<int>? _availabilitySub;
  StreamSubscription<AppEvent>? _eventSub;

  /// Thanh toán SePay của đơn vừa tạo (mã VietQR hiện ngay trên màn).
  SepayPaymentController? _payment;

  static bool _isBookableLocker(Map<String, dynamic> l) =>
      l['online'] != false &&
      '${l['status'] ?? 'ACTIVE'}'.trim().toUpperCase() == 'ACTIVE';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hours = businessConfig.rentalDefaultHours.toDouble();
    if (widget.initialCellType != null) _cellType = widget.initialCellType!;
    if (widget.initialLockerId != null) {
      // Đến từ lưới ô — tủ đã xác định, bỏ qua gọi API load danh sách tủ.
      _lockerId = widget.initialLockerId;
      _loadingLockers = false;
      _loadLayout(_lockerId!);
    } else {
      _loadLockers();
    }
    _watchRealtime();
    // Đơn đã tạo: cập nhật ngay khi server báo đơn đổi (cất đồ / kết thúc thuê ở kiosk, gia hạn, huỷ…).
    startLiveOrder();
  }

  /// Người khác thuê/trả ô, KTV khoá/mở ô ⇒ số ô trống của tủ đang chọn đổi;
  /// admin sửa/tắt tủ ⇒ danh sách tủ đổi. Chỉ cập nhật khi chưa tạo đơn.
  void _watchRealtime() {
    _availabilitySub = RealtimeNotificationService.instance.lockerAvailability
        .listen((lockerId) {
      if (mounted && _order == null && lockerId == _lockerId) {
        _loadLayout(lockerId);
      }
    });
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted || _order != null) return;
      if (event is CatalogChangedEvent &&
          event.isLocker &&
          widget.initialLockerId == null) {
        _loadLockers();
      }
    });
  }

  @override
  void onBusinessConfigChanged(BusinessConfig config) {
    if (_byDay && _maxDays(config) < 1) _byDay = false;
    if (_byDay) {
      _hours = (_days.clamp(1, _maxDays(config)) * 24).toDouble();
      return;
    }
    _hours = _clampHourMode(
      config,
      _hoursTouched ? _hours : config.rentalDefaultHours,
    ).toDouble();
  }

  void _setHours(num hours) {
    setState(() {
      _hoursTouched = true;
      _hours = businessConfig.clampRentalHours(hours).toDouble();
    });
  }

  /// Số ngày thuê tối đa admin cho (theo số giờ thuê tối đa).
  static int _maxDays(BusinessConfig config) => config.rentalMaxHours ~/ 24;

  /// Giờ tối đa ở chế độ theo giờ: dưới 1 ngày; admin không cho thuê tới
  /// 24 giờ thì là số giờ tối đa.
  static int _maxHourModeHours(BusinessConfig config) => _maxDays(config) >= 1
      ? 23.clamp(config.rentalMinHours, 23)
      : config.rentalMaxHours;

  static int _clampHourMode(BusinessConfig config, num hours) => config
      .clampRentalHours(hours)
      .clamp(config.rentalMinHours, _maxHourModeHours(config));

  int get _days => (_hours.round() / 24).ceil().clamp(1, 1 << 20);

  void _setDays(int days) =>
      _setHours(days.clamp(1, _maxDays(businessConfig)) * 24);

  void _setMode(bool byDay) {
    if (byDay == _byDay) return;
    setState(() {
      _byDay = byDay;
      _hoursTouched = true;
      _hours = byDay
          ? 24
          : _clampHourMode(businessConfig, businessConfig.rentalDefaultHours)
              .toDouble();
    });
  }

  /// "2 ngày" hoặc "5 giờ" cho dòng tạm tính.
  String get _durationLabel {
    final hours = _hours.round();
    return _byDay && hours % 24 == 0
        ? context.l10n.daysValue(hours ~/ 24)
        : context.l10n.hoursValue(hours);
  }

  // Khách có thể thanh toán qua cổng ngoài hoặc xác nhận bỏ đồ ngay tại kiosk —
  // quay lại app thì tải lại đơn để thấy trạng thái mới.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _order != null) {
      _refreshOrder();
    }
  }

  @override
  void dispose() {
    stopLiveOrder();
    _availabilitySub?.cancel();
    _eventSub?.cancel();
    _disposePayment();
    WidgetsBinding.instance.removeObserver(this);
    _noteCtrl.dispose();
    super.dispose();
  }

  /// Đơn có phí mà chưa thanh toán.
  bool _isUnpaid(Map<String, dynamic> order) {
    final total = order['totalPrice'];
    final hasFee = total is num ? total > 0 : _netPrice > 0;
    return hasFee && (order['paymentStatus'] as String?) != 'PAID';
  }

  /// Vừa tạo đơn (chưa bắt đầu kỳ thuê) mà chưa trả ⇒ hiện mã VietQR ngay trên
  /// màn: tạo checkout SePay MỘT lần cho đơn này, tự hỏi trạng thái ~3 s/lần và
  /// khi app quay lại. Đơn đã trả / đã bắt đầu thuê ⇒ dừng.
  void _syncPayment() {
    final order = _order;
    final id = order?['id'] as int?;
    final needsPayment = order != null &&
        id != null &&
        lockerOrderPhase(order) == LockerOrderPhase.awaitingDrop &&
        _isUnpaid(order);
    if (!needsPayment) {
      _disposePayment();
      return;
    }
    if (_payment?.orderId == id) return;
    _disposePayment();
    final payment = SepayPaymentController(
      service: _service,
      orderId: id,
      orderCode: order['orderCode'] as String?,
      amount: orderAmountDue(order),
    )..addListener(_onPaymentChanged);
    _payment = payment;
    unawaited(payment.start());
  }

  void _disposePayment() {
    final payment = _payment;
    _payment = null;
    payment
      ?..removeListener(_onPaymentChanged)
      ..dispose();
  }

  void _onPaymentChanged() {
    final payment = _payment;
    if (payment == null || !payment.paid || !mounted) return;
    // Đang trong notifyListeners của controller ⇒ huỷ nó ở microtask sau.
    _payment = null;
    payment.removeListener(_onPaymentChanged);
    scheduleMicrotask(payment.dispose);
    setState(() => _order = {...?_order, 'paymentStatus': 'PAID'});
    _refreshOrder();
    _snack(context.l10n.commonPaySuccessPinReady);
  }

  Future<void> _loadLockers() async {
    try {
      final lockers = await _service.lockers();
      if (!mounted) return;
      setState(() {
        _lockers = lockers.where((l) => l['id'] is num).toList();
        final preset = widget.initialLockerId;
        // Tải lại (admin sửa tủ): giữ tủ khách đang chọn nếu vẫn dùng được.
        final current = _lockerId;
        final keepCurrent =
            current != null &&
            _lockers.any((l) => l['id'] == current && _isBookableLocker(l));
        if (keepCurrent) {
          _lockerId = current;
        } else if (preset != null &&
            _lockers.any((l) => l['id'] == preset && _isBookableLocker(l))) {
          _lockerId = preset;
        } else {
          final firstBookable = _lockers
              .where(_isBookableLocker)
              .firstOrNull;
          _lockerId = firstBookable?['id'] as int?;
        }
        _loadingLockers = false;
      });
      if (_lockerId != null) _loadLayout(_lockerId!);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingLockers = false);
      _snack(LockerOpsService.errorMessage(e));
    }
  }

  Future<void> _loadLayout(int id) async {
    try {
      final res = await _service.layout(id);
      if (!mounted) return;
      final cells = res['cells'] as List?;
      if (cells != null) {
        int std = 0, xl = 0;
        for (final c in cells) {
          if (c['status'] == 'AVAILABLE' && c['active'] != false) {
            final type = (c['cellType'] as String?)?.toUpperCase();
            final boxNum = (c['boxNumber'] as num?)?.toInt();
            final map = c is Map<String, dynamic> ? c : Map<String, dynamic>.from(c as Map);
            if (LockerLayoutHelper.isXl(map)) {
              xl++;
            } else if (type == 'STANDARD' || (type != 'DRONE' && boxNum != 2 && boxNum != 3)) {
              std++;
            }
          }
        }
        setState(() {
          _availableCounts = {'STANDARD': std, 'XL': xl};
          // Tự động chuyển loại ô nếu ô đang chọn đã hết
          if (widget.initialBoxId == null && (_availableCounts?[_cellType] ?? 0) == 0) {
            if (std > 0) {
              _cellType = 'STANDARD';
            } else if (xl > 0) {
              _cellType = 'XL';
            }
          }
        });
      }
    } catch (e) {
      // ignore
    }
  }

  /// Tạm tính hiển thị theo giá admin cấu hình — server tự tính tiền thật.
  int get _price => businessConfig.rentalPriceFor(_cellType, _hours.round());

  /// Tạm tính sau mã giảm giá — số tiền dùng để hỏi được dùng bao nhiêu điểm.
  int get _priceAfterVoucher => (_price - _discount).clamp(0, _price);

  /// Tạm tính sau mã giảm giá và điểm thưởng.
  int get _netPrice =>
      (_priceAfterVoucher - _pointsDiscount).clamp(0, _priceAfterVoucher);

  Future<void> _create() async {
    if (_lockerId == null) return;
    setState(() => _loading = true);
    try {
      final order = await _service.createRental(
        lockerId: _lockerId!,
        boxId: widget.initialBoxId,
        cellType: _cellType,
        hours: _hours.round(),
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        promotionCode: _promoCode,
        pointsToUse: _pointsToUse > 0 ? _pointsToUse : null,
      );
      if (!mounted) return;
      setState(() => _order = order);
      // Chưa trả ⇒ hiện mã VietQR SePay ngay (một checkout cho đơn này).
      // Voucher + điểm trừ hết ⇒ server đã ghi PAID, đi thẳng bước mở ô.
      _syncPayment();
      scheduleLiveOrderPoll();
      final notice = loyaltyRedeemSkippedNotice(_pointsToUse, order);
      if (notice != null) _snack(notice);
    } catch (e) {
      _snack(LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Map<String, dynamic>? get liveOrder => _order;

  Future<void> _refreshOrder() => refreshLiveOrder();

  @override
  Future<void> loadLiveOrder() async {
    final id = _order?['id'] as int?;
    if (id == null) return;
    try {
      final fresh = await _service.order(id);
      if (!mounted || fresh.isEmpty || _order?['id'] != id) return;
      setState(() {
        // Vừa thấy PAID qua /status mà bản đơn chưa kịp cập nhật ⇒ giữ PAID.
        final wasPaid = (_order?['paymentStatus'] as String?) == 'PAID';
        final freshPaid = (fresh['paymentStatus'] as String?) == 'PAID';
        _order = {
          ...fresh,
          if (wasPaid && !freshPaid && fresh['status'] != 'STORING')
            'paymentStatus': 'PAID',
        };
      });
      _syncPayment();
    } catch (_) {
      // Giữ bản đang hiển thị; lượt tải ngầm sau (hoặc khi quay lại app) sẽ thử lại.
    }
  }

  Future<void> _pay() async {
    final id = _order?['id'] as int?;
    if (id == null) return;
    setState(() => _loading = true);
    try {
      // Thu phần còn thiếu: đơn thuê đã trả rồi mà gia hạn thì chỉ trả thêm giờ mới.
      final order = _order;
      final due = order == null ? null : orderAmountDue(order);
      final rawPaid = order?['paidAmount'];
      final paidAmount =
          rawPaid is num ? rawPaid.toDouble() : (double.tryParse('$rawPaid') ?? 0.0);
      final isRentalExtension = paidAmount > 0;
      final description = isRentalExtension
          ? context.l10n.ordExtensionPaymentFor(id)
          : null;
      final outcome = await payOrderAndAwaitPaid(
        context,
        service: _service,
        orderId: id,
        orderCode: order?['orderCode'] as String?,
        total: due ?? _netPrice.toDouble(),
        description: description,
      );
      if (!mounted || outcome == OrderPaymentOutcome.cancelled) return;
      if (outcome == OrderPaymentOutcome.paid) {
        // Ở lại màn này: đơn đã PAID thì hiện mã mở ô để khách bỏ đồ tiếp.
        await _refreshOrder();
        _snack(L10n.current.commonPaySuccessPinReady);
      } else if (outcome == OrderPaymentOutcome.failed) {
        showPaymentResultDialog<void>(
          context,
          type: PaymentStatusType.failure,
          title: context.l10n.paymentFailed,
          message: context.l10n.ordPaymentNotCompleted,
        );
      } else {
        // pending — webhook chưa về: quay lại app / mở lại màn sẽ tự cập nhật.
        await _refreshOrder();
        _snack(L10n.current.rentPaymentWaiting);
      }
    } catch (e) {
      _snack(LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _navigateToOrders() {
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
      Future.microtask(() {
        router.go(AppRouter.orders);
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _openBox() async {
    final order = _order;
    final lockerId = order?['lockerId'] as int?;
    final boxId = order?['sendBoxId'] as int?;
    final pin = order?['pinCode'] as String?;
    final orderId = order?['id'] as int?;
    if (orderId == null) return;

    if (lockerId == null || boxId == null || pin == null || pin.isEmpty) {
      _snack(context.l10n.ordNoBoxPinInfo);
      return;
    }
    // Thử Bluetooth thật ngay (mã theo đơn ghi thẳng cho Pi); không được thì khách chọn quét
    // tem QR trên tủ (⇒ mở từ xa như trước) hoặc dùng mã OTP ở kiosk.
    Map<String, dynamic>? listed;
    for (final l in _lockers) {
      if (l['id'] == lockerId) listed = l;
    }
    final listedName = listed?['name']?.toString().trim();
    final action = await OrderOpenSheet.show(
      context,
      orderId: orderId,
      qrToken: order?['qrToken'] as String?,
      service: _service,
      lockerName: (listedName == null || listedName.isEmpty)
          ? (widget.initialLockerName ?? context.l10n.ordLockrLocker)
          : listedName,
      lockerCode: listed?['code']?.toString() ?? '',
      lockerId: lockerId,
      boxLabel: _resultBoxLabel(order!),
      pin: pin,
      isRental: true,
    );
    if (action == null || !mounted) return;
    final viaBle = action.method == OrderOpenMethod.bluetooth;

    setState(() => _loading = true);
    bool unlockedSuccessfully = viaBle;
    if (!viaBle) {
      try {
        final res = await _service.unlock(lockerId, boxId, pin);
        unlockedSuccessfully = res['accepted'] == true;
      } catch (_) {
        unlockedSuccessfully = false;
      }
    }

    try {
      final updated = await _service.confirmDrop(orderId);
      if (!mounted) return;
      setState(() {
        final wasPaid = (_order?['paymentStatus'] as String?) == 'PAID';
        _order = {
          ...updated,
          if (wasPaid) 'paymentStatus': 'PAID',
          if (wasPaid && _order?['paidAt'] != null) 'paidAt': _order?['paidAt'],
        };
      });
      _syncPayment();
      scheduleLiveOrderPoll();

      if (unlockedSuccessfully) {
        _snack(context.l10n.rentOpenedStart);
      } else {
        _snack(context.l10n.rentOpenSimulated);
      }

      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      _navigateToOrders();
    } catch (e) {
      _snack(LockerOpsService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleBack() async {
    final order = _order;
    if (order == null) {
      Navigator.of(context).pop();
      return;
    }

    final paymentStatus =
        (order['paymentStatus'] as String? ?? 'UNPAID').toUpperCase();
    final total = order['totalPrice'];
    final hasFee = total is num ? total > 0 : _netPrice > 0;
    final isPaid = paymentStatus == 'PAID' || !hasFee;

    // Đã bắt đầu thuê / đơn đã kết thúc (huỷ, hết thuê…) ⇒ không còn gì để huỷ khi thoát.
    if (isPaid || lockerOrderPhase(order) != LockerOrderPhase.awaitingDrop) {
      Navigator.of(context).pop();
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(LucideIcons.triangleAlert, color: Color(0xFFEA580C)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.rentBackToEditQuestion,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
              ),
            ),
          ],
        ),
        content: Text(
          context.l10n.rentBackToEditBody(businessConfig.autoCancelUnpaidMinutes),
          style: const TextStyle(fontSize: 14, color: opsDark, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonStayToPay),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.commonBackToEditForm),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final orderId = order['id'] as int?;
    if (orderId != null) {
      try {
        await _service.cancelOrder(orderId);
        _snack(L10n.current.rentCancelledReleased);
        AppEventBus.instance.emit(LockerLayoutUpdatedEvent(
          lockerId: _lockerId?.toString(),
        ));
        AppEventBus.instance.emit(OrderChangedEvent(orderId: orderId.toString()));
        AppEventBus.instance.emit(LoyaltyUpdatedEvent());
      } catch (_) {}
    }
    if (!mounted) return;
    // Quay lại màn hình đang điền thông tin (giữ nguyên toàn bộ lựa chọn đã nhập).
    _disposePayment();
    setState(() => _order = null);
    if (_lockerId != null) {
      unawaited(_loadLayout(_lockerId!));
    }
  }

  void _snack(String msg) {
    SmartDialog.showToast(msg);
  }

  LockerOpsService get _service => widget.service;

  /// `ô số 4` theo số in trên tủ. `sendBoxId` là mã nội bộ — hiện nó thì khách
  /// ra tủ không tìm thấy ô nào, nên thiếu số ô thì nói chung chung.
  String _resultBoxLabel(Map<String, dynamic> order) {
    final boxNumber = widget.initialBoxNumber ?? order['sendBoxNumber'];
    return boxNumber == null ? context.l10n.boxOfOrder : context.l10n.boxNumberLower(boxNumber);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: AISLShadcnTheme.navySurface,
        body: Column(
          children: [
            BrandHeroHeader(
              art: HeroArt.locker,
              eyebrow: _order == null ? null : context.l10n.commonPaymentEyebrow,
              title: _order == null
                  ? context.l10n.rentTitle
                  : context.l10n.commonOrderCode(_order!['orderCode'] ?? '#${_order!['id']}'),
              subtitle: _order == null ? context.l10n.rentSubtitle : null,
              trailing: _order == null
                  ? null
                  : StatusChip(_order!['status'] as String?),
              onBack: _handleBack,
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Visibility(
                    visible: _order == null,
                    maintainState: true,
                    child: _buildForm(),
                  ),
                  if (_order != null) _buildResult(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  Widget? _buildBottomBar() {
    if (_order == null) {
      return OpsBottomBar(
        child: TourAnchor(
          'rent-bottom',
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _priceCard(),
            const SizedBox(height: 16),
            OpsPrimaryButton(
              label: context.l10n.rentNow,
              icon: LucideIcons.lockKeyhole,
              loading: _loading,
              onPressed: (_availableCounts?[_cellType] == 0) ? null : _create,
            ),
          ],
          ),
        ),
      );
    }

    final payment = _payment;
    final order = _order!;
    final awaitingDrop = lockerOrderPhase(order) == LockerOrderPhase.awaitingDrop;
    final unpaid = _isUnpaid(order);
    final payFirst = awaitingDrop && unpaid && businessConfig.requirePaymentBeforeDrop;

    if (payFirst && payment != null) {
      return SepayPaymentActions(
        controller: payment,
        isPinned: true,
      );
    }

    return null;
  }

  Widget _buildForm() {
    if (_loadingLockers) {
      return AppLoadingIndicator(
        fullScreen: true,
        message: context.l10n.rentLoadingInfo,
      );
    }
    final config = businessConfig;
    // Không dùng ListView: ô mã giảm giá, điểm thưởng giữ lựa chọn trong state của mình,
    // cuộn khuất mà bị tháo ra là mất và tự load lại.
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        OpsBanner(
          text: context.l10n.rentIntro,
          icon: LucideIcons.lockKeyhole,
        ),
        if (widget.locationName != null) ...[
          const SizedBox(height: 12),
          LocationHint(name: widget.locationName!),
        ],
        const SizedBox(height: 20),
        OpsSectionLabel(context.l10n.commonChooseLocker, icon: LucideIcons.warehouse),
        if (widget.initialLockerId != null)
          TourAnchor('rent-locker', child: _lockedLockerCard())
        else
          TourAnchor(
            'rent-locker',
            child: LockerPickerField(
            lockers: _lockers,
            selectedId: _lockerId,
            onlyActive: true,
            onSelected: (l) {
              final newId = l['id'] as int?;
              setState(() {
                _lockerId = newId;
                _availableCounts = null;
              });
              if (newId != null) _loadLayout(newId);
            },
            ),
          ),
        const SizedBox(height: 20),
        OpsSectionLabel(context.l10n.commonBoxType, icon: LucideIcons.boxes),
        if (widget.initialCellType != null)
          TourAnchor('rent-type', child: _lockedCellTypeCard(_cellType))
        else
          TourAnchor(
            'rent-type',
            child: Row(
            children: [
              _cellCard(
                value: 'STANDARD',
                icon: LucideIcons.box,
                title: context.l10n.groupStandard,
                size: config.cellDimensionsFor('STANDARD'),
                rate: rentalRateLabel(config, 'STANDARD'),
              ),
              const SizedBox(width: 12),
              _cellCard(
                value: 'XL',
                icon: LucideIcons.luggage,
                title: context.l10n.groupXl,
                size: config.cellDimensionsFor('XL'),
                rate: rentalRateLabel(config, 'XL'),
              ),
            ],
            ),
          ),
        const SizedBox(height: 20),
        OpsSectionLabel(context.l10n.rentDuration, icon: LucideIcons.timer),
        if (_maxDays(config) >= 1) ...[
          TourAnchor('rent-mode', child: _modeToggle()),
          const SizedBox(height: 12),
        ],
        TourAnchor(
          'rent-duration',
          child: _byDay ? _dayPicker(config) : _hourPicker(config),
        ),
        const SizedBox(height: 6),
        Text(
          '${rentalDurationPolicyText(config, _cellType)} '
          '${rentalOvertimePolicyText(config, _cellType)}',
          style: const TextStyle(fontSize: 12, color: opsMutedText, height: 1.4),
        ),
        const SizedBox(height: 16),
        OpsSectionLabel(context.l10n.commonNote, icon: LucideIcons.stickyNote),
        TourAnchor(
          'rent-note',
          child: TextField(
          controller: _noteCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            hint: OptionalText(
              context.l10n.rentOptionalHint,
              style: TextStyle(color: Theme.of(context).hintColor),
            ),
            prefixIcon: const Icon(LucideIcons.pencil, size: 18, color: opsMutedText),
            filled: true,
            fillColor: Colors.white,
            border: _border(opsBorder),
            enabledBorder: _border(opsBorder),
            focusedBorder: _border(opsPrimary, width: 1.6),
          ),
          ),
        ),
        // Admin đặt 0 mã mỗi đơn ⇒ tắt nhập mã.
        if (config.maxVouchersPerOrder > 0) ...[
          const SizedBox(height: 16),
          OpsSectionLabel(context.l10n.commonDiscountCode, icon: LucideIcons.ticket),
          TourAnchor(
            'rent-promo',
            child: PromoCodeField(
            orderTotal: _price,
            lockerId: _lockerId,
            service: _service,
            onChanged: (discount, code) => setState(() {
              _discount = discount;
              _promoCode = code;
            }),
            ),
          ),
        ],
        const SizedBox(height: 16),
        OpsSectionLabel(context.l10n.commonRewardPoints, icon: LucideIcons.sparkles),
        TourAnchor(
          'rent-points',
          child: LoyaltyRedeemToggle(
          orderTotal: _priceAfterVoucher,
          service: _service,
          onChanged: (points, discount) => setState(() {
            _pointsToUse = points;
            _pointsDiscount = discount;
          }),
          ),
        ),
      ].animate(interval: 40.ms).fadeIn(duration: 250.ms).slideY(begin: 0.06),
      ),
    );
  }

  Widget _priceCard() => OpsPriceCard(
    caption: '${typeLabel('RENTAL')} · $_durationLabel',
    total: _netPrice,
    original: _price,
    lines: [
      if (_discount > 0)
        (
          text: context.l10n.rentDiscountValue(fmtPrice(_discount)),
          color: const Color(0xFF86EFAC),
        ),
      if (_pointsDiscount > 0)
        (
          text: context.l10n.rentPointsValue(
            loyaltyPointsDiscountText(_pointsToUse, _pointsDiscount),
          ),
          color: const Color(0xFFFDE68A),
        ),
    ],
  );

  Widget _modeToggle() {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment(
            value: false,
            label: Text(context.l10n.rentByHour),
            icon: Icon(LucideIcons.clock, size: 16),
          ),
          ButtonSegment(
            value: true,
            label: Text(context.l10n.rentByDay),
            icon: Icon(LucideIcons.calendarDays, size: 16),
          ),
        ],
        selected: {_byDay},
        showSelectedIcon: false,
        onSelectionChanged: (v) => _setMode(v.first),
        style: SegmentedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: opsDark,
          selectedBackgroundColor: opsPrimary,
          selectedForegroundColor: Colors.white,
          side: const BorderSide(color: opsBorder),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// Vài giờ: nút chọn nhanh (dưới 1 ngày) + thanh kéo tới 23 giờ.
  Widget _hourPicker(BusinessConfig config) {
    final minHours = config.rentalMinHours;
    final maxHours = _maxHourModeHours(config);
    final quick = config.rentalQuickHours
        .where((h) => h >= minHours && h <= maxHours)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (quick.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [for (final h in quick) _quickChip(h, '${h}h')],
          ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              // min == max thì không có gì để kéo — chỉ hiện số giờ cố định.
              child: maxHours > minHours
                  ? Slider(
                      value: _hours.clamp(
                        minHours.toDouble(),
                        maxHours.toDouble(),
                      ),
                      min: minHours.toDouble(),
                      max: maxHours.toDouble(),
                      divisions: maxHours - minHours,
                      activeColor: opsPrimary,
                      label: '${_hours.round()}h',
                      onChanged: _setHours,
                    )
                  : const SizedBox.shrink(),
            ),
            _durationBadge(context.l10n.hoursValue(_hours.round())),
          ],
        ),
      ],
    );
  }

  /// Theo ngày: nút chọn nhanh + nút −/+ từng ngày. Mỗi ngày = 24 giờ tính
  /// từ lúc bỏ đồ vào ô.
  Widget _dayPicker(BusinessConfig config) {
    final maxDays = _maxDays(config);
    final quick = const [1, 2, 3, 7].where((d) => d <= maxDays).toList();
    final days = _days;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [for (final d in quick) _quickChip(d * 24, context.l10n.daysValue(d))],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.outlined(
              tooltip: context.l10n.rentMinusDay,
              onPressed: days > 1 ? () => _setDays(days - 1) : null,
              icon: const Icon(LucideIcons.minus, size: 18),
            ),
            Expanded(
              child: Center(
                child: Text(
                  context.l10n.rentDaysHours(days, days * 24),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: opsDark,
                  ),
                ),
              ),
            ),
            IconButton.outlined(
              tooltip: context.l10n.rentPlusDay,
              onPressed: days < maxDays ? () => _setDays(days + 1) : null,
              icon: const Icon(LucideIcons.plus, size: 18),
            ),
          ],
        ),
      ],
    );
  }

  Widget _durationBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: opsPrimary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800, color: opsPrimary),
      ),
    );
  }

  Widget _quickChip(int h, String label) => OpsChoiceChip(
    label: label,
    selected: _hours.round() == h,
    onSelected: () => _setHours(h),
  );

  Widget _cellCard({
    required String value,
    required IconData icon,
    required String title,
    required String size,
    required String rate,
  }) {
    final selected = _cellType == value;
    final available = _availableCounts?[value] ?? -1;
    final disabled = available == 0;
    
    return Expanded(
      child: GestureDetector(
        onTap: disabled ? null : () => setState(() => _cellType = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? opsPrimary.withValues(alpha: 0.06) : (disabled ? Colors.grey.shade100 : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? opsPrimary : (disabled ? Colors.grey.shade300 : opsBorder),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: disabled ? Colors.grey.shade400 : (selected ? opsPrimary : opsMutedText), size: 22),
                  const Spacer(),
                  if (selected)
                    const Icon(LucideIcons.circleCheck, color: opsPrimary, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: disabled ? Colors.grey.shade400 : (selected ? opsPrimary : opsDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(size, style: TextStyle(fontSize: 11, color: disabled ? Colors.grey.shade400 : opsMutedText)),
              const SizedBox(height: 2),
              Text(
                rate,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: disabled ? Colors.grey.shade400 : opsDark,
                ),
              ),
              const SizedBox(height: 6),
              if (available == 0)
                Text(context.l10n.commonNoFreeBoxes, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.redAccent))
              else if (available > 0)
                Text(context.l10n.commonFreeBoxes(available), style: const TextStyle(fontSize: 11, color: Colors.green)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lockedLockerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: opsBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: opsPrimary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(LucideIcons.warehouse, color: opsPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.initialLockerName ?? widget.locationName ?? context.l10n.commonSelectedLocker,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: opsDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.locationName != null)
                  Text(
                    widget.locationName!,
                    style: const TextStyle(fontSize: 12, color: opsMutedText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const Icon(LucideIcons.lockKeyhole, size: 18, color: opsMutedText),
        ],
      ),
    );
  }

  Widget _lockedCellTypeCard(String cellType) {
    final isXl = cellType == 'XL';
    final icon = isXl ? LucideIcons.luggage : LucideIcons.box;
    final title = isXl ? context.l10n.groupXl : context.l10n.groupStandard;
    final size = businessConfig.cellDimensionsFor(cellType);
    final rate = rentalRateLabel(businessConfig, cellType);
    
    final available = _availableCounts?[cellType] ?? -1;
    final disabled = available == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: disabled ? Colors.grey.shade100 : opsPrimary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: disabled ? opsBorder : opsPrimary, width: 1.8),
      ),
      child: Row(
        children: [
          Icon(icon, color: disabled ? opsMutedText : opsPrimary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: disabled ? opsMutedText : opsDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(size, style: const TextStyle(fontSize: 11, color: opsMutedText)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        rate,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: disabled ? opsMutedText : opsDark),
                      ),
                    ),
                    if (available >= 0) ...[
                      const SizedBox(width: 8),
                      if (available == 0)
                        Text(context.l10n.commonNoFreeBoxes, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.redAccent))
                      else
                        Text(context.l10n.commonFreeBoxes(available), style: const TextStyle(fontSize: 11, color: Colors.green)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Icon(LucideIcons.lockKeyhole, size: 16, color: opsMutedText),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final order = _order!;
    final status = order['status'] as String?;
    final phase = lockerOrderPhase(order);
    final started = phase == LockerOrderPhase.inLocker;
    final closed = phase == LockerOrderPhase.closed;
    final unpaid = _isUnpaid(order);
    final config = businessConfig;
    final payment = _payment;
    final payFirst =
        phase == LockerOrderPhase.awaitingDrop && unpaid && config.requirePaymentBeforeDrop;

    // Phải trả trước khi lấy mã mở ô ⇒ hiển thị trực tiếp khung VietQR gọn gàng
    if (payFirst && payment != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          if (orderHasDiscounts(order)) ...[
            OpsCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: OrderDiscountRows(order: order),
            ),
            const SizedBox(height: 12),
          ],
          SepayQrSection(controller: payment),
          const SizedBox(height: 12),
          OpsBanner(
            tone: OpsBannerTone.info,
            icon: LucideIcons.badgeAlert,
            text:
                context.l10n.commonScanQrPayHoldRent(config.autoCancelUnpaidMinutes),
          ),
        ],
      );
    }

    final payLabel = context.l10n.ordPayAmount(fmtPrice(orderAmountDue(order)));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TourAnchor(
          'rent-result-card',
          child: OpsCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.commonOrderCode(order['orderCode'] ?? '#${order['id']}'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: opsDark,
                      ),
                    ),
                  ),
                  StatusChip(status),
                ],
              ),
              const Divider(height: 24, color: opsBorder),
              if (order['id'] is int) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: PaymentStatusChip(
                    key: ValueKey(
                      'payment-${order['id']}-${order['paymentStatus']}-${order['paidAt']}',
                    ),
                    orderId: order['id'] as int,
                    service: widget.service,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              // Tiền thật server tính (mã giảm giá + điểm thưởng).
              if (orderHasDiscounts(order)) ...[
                OrderDiscountRows(order: order),
                const SizedBox(height: 14),
              ],
              if (started) ...[
                _ResultHeadline(
                  icon: LucideIcons.lockKeyhole,
                  title: context.l10n.rentRunning,
                  subtitle:
                      context.l10n.rentPinUntil(fmtDateTime(order['pickupDeadline'])),
                ),
                const SizedBox(height: 16),
              ],
              // Lượt thuê đã kết thúc / huỷ / quá hạn: mã không còn mở được ô ⇒ không hiện mã, không hiện hạn.
              if (closed)
                _ResultHeadline(
                  icon: status == 'COMPLETED' ? LucideIcons.circleCheck : LucideIcons.archive,
                  title: switch (status) {
                    'COMPLETED' => context.l10n.rentClosedCompletedTitle,
                    'CANCELED' => context.l10n.rentClosedCanceledTitle,
                    'EXPIRED' => context.l10n.rentClosedExpiredTitle,
                    _ => context.l10n.orderClosedOtherTitle,
                  },
                  subtitle: switch (status) {
                    'COMPLETED' => context.l10n.rentClosedCompletedBody,
                    'CANCELED' => context.l10n.rentClosedCanceledBody,
                    'EXPIRED' => context.l10n.rentClosedExpiredBody,
                    _ => context.l10n.orderClosedOtherBody(statusLabel(status)),
                  },
                )
              else
                AccessCredentials(
                  pin: order['pinCode'] as String?,
                  qrToken: order['qrToken'] as String?,
                  caption: context.l10n.rentPinMultiUse,
                ),
              if (!closed && order['pickupDeadline'] != null) ...[
                const SizedBox(height: 16),
                OpsBanner(
                  tone: OpsBannerTone.info,
                  icon: LucideIcons.clock,
                  text: context.l10n.rentExpiresAt(
                    fmtDateTime(order['pickupDeadline']),
                    fmtRemaining(order['pickupDeadline']),
                    rentalOvertimePolicyText(config, _cellType),
                  ),
                ),
              ],
            ],
          ),
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05),
        const SizedBox(height: 16),
        if (phase == LockerOrderPhase.awaitingDrop) ...[
          if (unpaid && payment != null) ...[
            SepayQrSection(controller: payment),
            const SizedBox(height: 12),
            SepayPaymentActions(controller: payment),
            const SizedBox(height: 12),
          ],
          OpsBanner(
            tone: OpsBannerTone.info,
            icon: LucideIcons.packageOpen,
            title: context.l10n.rentHeldDropOff,
            text: context.l10n.rentEnterPinToOpen(_resultBoxLabel(order)),
          ),
          const SizedBox(height: 12),
          TourAnchor(
            'rent-open-box',
            child: OpsPrimaryButton(
            label: context.l10n.rentOpenToDrop,
            icon: LucideIcons.lockKeyholeOpen,
            color: opsPrimary,
            loading: _loading,
            onPressed: _openBox,
            ),
          ),
        ] else ...[
          if (started && unpaid) ...[
            OpsBanner(
              tone: OpsBannerTone.warning,
              icon: LucideIcons.badgeAlert,
              text:
                  context.l10n.rentExtensionUnpaid,
            ),
            const SizedBox(height: 12),
            TourAnchor(
              'rent-pay-extension',
              child: OpsPrimaryButton(
              label: payLabel,
              icon: LucideIcons.qrCode,
              loading: _loading,
              onPressed: _pay,
              ),
            ),
            const SizedBox(height: 12),
          ],
          TourAnchor(
            'rent-done',
            child: OpsPrimaryButton(
            label: context.l10n.rentDoneSeeOrders,
            icon: LucideIcons.house,
            onPressed: _navigateToOrders,
            ),
          ),
        ],
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _ResultHeadline extends StatelessWidget {
  const _ResultHeadline({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 30, color: opsPrimary),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: opsDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: opsMutedText, height: 1.4),
        ),
      ],
    );
  }
}
