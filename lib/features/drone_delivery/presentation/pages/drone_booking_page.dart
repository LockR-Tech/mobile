import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/config/business_config_provider.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_booking.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_labels.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_locker_availability.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_route_geometry.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_parcel.dart';
import 'package:smart_laundry_locker/features/drone_delivery/infrastructure/services/locker_availability_socket_service.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/pages/pickup_location_picker_page.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_order_payment.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/business_rules_text.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/loyalty_redeem_toggle.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_form.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_extras.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_payment_sheet.dart';
import 'package:smart_laundry_locker/features/profile/presentation/providers/profile_provider.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';

typedef DroneOrderCreator =
    Future<Map<String, dynamic>> Function(
      DroneBookingRequest request,
      String idempotencyKey,
    );

typedef DroneQuoteLoader =
    Future<DroneQuote> Function({
      required int destinationLockerId,
      required double pickupLatitude,
      required double pickupLongitude,
      required int parcelWeightGrams,
    });

typedef DroneSlotLoader =
    Future<List<Map<String, dynamic>>> Function(int lockerId);

typedef PickupLocationPicker =
    Future<PickupLocation?> Function(
      BuildContext context,
      PickupLocation? current,
    );

Future<PickupLocation?> _pushLocationPicker(
  BuildContext context,
  PickupLocation? current,
) => Navigator.of(context).push<PickupLocation>(
  MaterialPageRoute(builder: (_) => PickupLocationPickerPage(initial: current)),
);

/// Đặt giao hàng bằng drone, lấy hàng tận nhà.
///
/// Người gửi chọn điểm lấy hàng (vị trí hiện tại hoặc ghim/tìm trên bản đồ), nhập liên
/// hệ của mình và của người nhận — tên, số điện thoại, email đều bắt buộc — chọn tủ nhận
/// và khai báo kiện. Hệ thống tự chọn tủ gần người gửi nhất làm nơi drone cất cánh; một
/// kỹ thuật viên drone tới lấy kiện sau khi đơn được thanh toán.
class DroneBookingPage extends StatefulWidget {
  const DroneBookingPage({
    super.key,
    this.initialDestinationLockerId,
    this.preferredBoxId,
    this.initialSender,
    this.destinationLockers,
    this.loadQuote,
    this.loadDroneSlots,
    this.createOrder,
    this.payOrder,
    this.pickLocation = _pushLocationPicker,
    this.onBooked,
    this.showMessage,
    this.service,
    this.availabilityChanges,
    this.slotRefreshInterval = const Duration(seconds: 20),
  });

  /// Tủ khách đang xem khi bấm "giao drone" — chọn sẵn làm tủ nhận.
  final int? initialDestinationLockerId;

  /// Ô DRONE khách đã chạm ở tủ nhận.
  final int? preferredBoxId;

  /// Liên hệ người gửi điền sẵn; null thì lấy từ hồ sơ đang đăng nhập.
  final DroneContact? initialSender;
  final List<Map<String, dynamic>>? destinationLockers;
  final DroneQuoteLoader? loadQuote;
  final DroneSlotLoader? loadDroneSlots;
  final DroneOrderCreator? createOrder;
  final DroneOrderPayer? payOrder;
  final PickupLocationPicker pickLocation;
  final ValueChanged<int>? onBooked;
  final ValueChanged<String>? showMessage;

  /// Client gọi API (tủ, báo giá, tạo đơn, mã giảm giá, điểm thưởng); null thì
  /// dựng mặc định khi cần.
  final LockerOpsService? service;

  /// Mã tủ vừa đổi số ô trống (realtime). Null: nghe socket thật, trừ khi màn được dựng với
  /// danh sách tủ có sẵn (test) — khi đó không nghe gì.
  final Stream<int>? availabilityChanges;

  /// Dự phòng khi socket rớt: tự tải lại ô trống theo chu kỳ này.
  final Duration slotRefreshInterval;

  @override
  State<DroneBookingPage> createState() => _DroneBookingPageState();
}

class _DroneBookingPageState extends State<DroneBookingPage>
    with BusinessConfigStateMixin {
  // Số Việt Nam: 0 hoặc +84/84 rồi 9 chữ số (chữ số đầu khác 0) — khớp
  // CreateDroneDeliveryOrderRequest.PHONE ở order-service.
  static final _phonePattern = RegExp(r'^(?:0|\+?84)[1-9][0-9]{8}$');
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _senderName = TextEditingController();
  final _senderPhone = TextEditingController();
  final _senderEmail = TextEditingController();
  final _receiverName = TextEditingController();
  final _receiverPhone = TextEditingController();
  final _receiverEmail = TextEditingController();
  final _pickupNote = TextEditingController();
  final _description = TextEditingController();
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _value = TextEditingController();

  /// Khoá chống tạo trùng trong một lượt thanh toán; đổi mới khi khách quay lại sửa đơn chưa trả.
  String _idempotencyKey = _newIdempotencyKey();

  static String _newIdempotencyKey() =>
      'drone-${DateTime.now().microsecondsSinceEpoch}';

  PickupLocation? _pickup;
  double? _customerLat;
  double? _customerLng;
  List<Map<String, dynamic>> _destinations = const [];
  final Map<int, int?> _availableDroneSlots = {};
  final Map<int, List<Map<String, dynamic>>> _availableDroneBoxes = {};
  bool _loadingDestinations = true;
  int? _destinationLockerId;
  int? _destinationBoxId;

  /// Ô DRONE mà chính đơn vừa tạo trên màn này đang giữ. Tạo đơn là ô hết trống ⇒ báo
  /// realtime về ngay lúc khách còn ở bảng thanh toán; ô này không phải "người khác giữ".
  ({int lockerId, int boxId})? _ownHeldBox;
  StreamSubscription<int>? _availabilitySub;
  StreamSubscription<AppEvent>? _catalogSub;
  Timer? _slotPoll;
  Timer? _slotDebounce;
  final Set<int> _pendingSlotRefresh = {};
  int? _weightGrams;
  String? _category;
  bool _fragile = false;
  bool _declared = false;
  bool _submitting = false;

  DroneQuote? _quote;
  String? _quoteProblem;
  bool _quoting = false;
  int _quoteRequest = 0;

  /// Mã giảm giá đã áp (theo tủ gửi của báo giá) và điểm thưởng khách bật dùng.
  int _discount = 0;
  String? _promoCode;
  int _pointsToUse = 0;
  int _pointsDiscount = 0;

  LockerOpsService? _ownService;

  /// Đã bấm đặt mà chưa chọn điểm lấy hàng ⇒ tô đỏ thẻ chọn.
  bool _pickupMissing = false;

  /// Vị trí từng phần của form — thiếu ở đâu thì cuộn tới đó.
  final _pickupKey = GlobalKey();
  final _senderKey = GlobalKey();
  final _receiverKey = GlobalKey();
  final _lockerKey = GlobalKey();
  final _categoryKey = GlobalKey();
  final _detailKey = GlobalKey();
  final _declareKey = GlobalKey();

  /// Báo bảng chọn tủ nhận (đang mở, nằm ở route khác) vẽ lại theo dữ liệu mới.
  final _changed = ValueNotifier<int>(0);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _changed.value++;
  }

  /// Dựng lười, chỉ khi thật sự gọi API (trong try) — màn mở độc lập vẫn chạy.
  LockerOpsService get _ops =>
      widget.service ?? (_ownService ??= LockerOpsService());

  /// Phí giao theo báo giá (hoặc bảng giá admin khi chưa có báo giá).
  int get _fee =>
      (_quote?.fee ?? businessConfig.droneDeliveryFeeFor(_selectedWeight))
          .round();

  /// Phí sau mã giảm giá — số tiền dùng để hỏi được dùng bao nhiêu điểm.
  int get _feeAfterVoucher => (_fee - _discount).clamp(0, _fee);

  /// Tạm tính sau mã giảm giá và điểm thưởng.
  int get _netFee =>
      (_feeAfterVoucher - _pointsDiscount).clamp(0, _feeAfterVoucher);

  /// Báo giá mất hoặc đổi tủ gửi ⇒ mã đã áp (kiểm theo tủ gửi cũ) và điểm phải
  /// chọn lại.
  void _resetOffersFor(DroneQuote? next) {
    final previous = _quote;
    if (next != null &&
        previous != null &&
        next.sourceLockerId == previous.sourceLockerId) {
      return;
    }
    _discount = 0;
    _promoCode = null;
    if (next == null) {
      _pointsToUse = 0;
      _pointsDiscount = 0;
    }
  }

  int get _selectedWeight {
    final choices = businessConfig.droneWeightChoices;
    final picked = _weightGrams;
    if (picked != null && choices.contains(picked)) return picked;
    return choices.firstWhere(
      (grams) => grams >= businessConfig.droneDefaultParcelWeightGrams,
      orElse: () => choices.last,
    );
  }

  @override
  void initState() {
    super.initState();
    _destinationLockerId = widget.initialDestinationLockerId;
    _destinationBoxId = widget.preferredBoxId;
    _prefillSender();
    _loadCustomerPosition();
    _loadDestinations();
    _watchAvailability();
  }

  /// Ô trống đổi liên tục (người khác đặt, đơn lấy xong, huỷ…): nghe realtime theo tủ, kèm
  /// tải lại định kỳ phòng khi socket rớt.
  void _watchAvailability() {
    final changes =
        widget.availabilityChanges ??
        (widget.destinationLockers == null
            ? LockerAvailabilitySocketService.instance.watch()
            : null);
    _availabilitySub = changes?.listen(_onLockerAvailabilityChanged);
    if (widget.destinationLockers == null) {
      _catalogSub = AppEventBus.instance.events.listen((event) {
        if (mounted && event is CatalogChangedEvent && event.isLocker) {
          _loadDestinations();
        }
      });
    }
    _slotPoll = Timer.periodic(widget.slotRefreshInterval, (_) {
      // Socket thật đang nối thì báo đổi realtime đã đủ; chỉ tải định kỳ khi socket rớt.
      if (widget.availabilityChanges == null &&
          widget.destinationLockers == null &&
          LockerAvailabilitySocketService.instance.connected) {
        return;
      }
      _refreshDroneSlots();
    });
  }

  /// Gom các báo đổi dồn dập (một đơn đổi nhiều ô) rồi mới tải lại.
  void _onLockerAvailabilityChanged(int lockerId) {
    if (!_destinations.any((locker) => _asInt(locker['id']) == lockerId)) {
      return;
    }
    _pendingSlotRefresh.add(lockerId);
    _slotDebounce?.cancel();
    _slotDebounce = Timer(const Duration(milliseconds: 300), () {
      final ids = Set<int>.of(_pendingSlotRefresh);
      _pendingSlotRefresh.clear();
      _refreshDroneSlots(only: ids);
    });
  }

  /// Người gửi mặc định là chính tài khoản đang đặt; vẫn sửa được (gửi hộ người khác).
  void _prefillSender() {
    var sender = widget.initialSender;
    if (sender == null) {
      try {
        final profile = context.read<ProfileProvider>().profile;
        if (profile != null) {
          sender = DroneContact(
            name: profile.fullName,
            phone: profile.phoneNumber,
            email: profile.email,
          );
        }
      } catch (_) {
        // Không có ProfileProvider (màn mở độc lập): người gửi tự nhập.
      }
    }
    if (sender != null) {
      _senderName.text = sender.name;
      _senderPhone.text = sender.phone;
      _senderEmail.text = sender.email;
    }
  }

  Future<void> _loadCustomerPosition() async {
    if (widget.destinationLockers != null) return;
    try {
      final (pos, _) = await readDevicePosition();
      if (!mounted || pos == null) return;
      setState(() {
        _customerLat = pos.latitude;
        _customerLng = pos.longitude;
        _destinations = sortLockersByCustomerDistance(
          _destinations,
          customerLatitude: _pickup?.latitude ?? _customerLat,
          customerLongitude: _pickup?.longitude ?? _customerLng,
        );
      });
    } catch (_) {}
  }

  Future<void> _loadDestinations() async {
    try {
      final all = widget.destinationLockers ?? await _ops.lockers();
      // Keep every locker returned by the system visible. Ineligible lockers
      // are rendered disabled below with the reason, instead of disappearing
      // from the customer's destination list.
      final destinations = sortLockersByCustomerDistance(
        all.where((locker) => _asInt(locker['id']) != null),
        customerLatitude: _pickup?.latitude ?? _customerLat,
        customerLongitude: _pickup?.longitude ?? _customerLng,
      );
      if (!mounted) return;
      setState(() {
        _destinations = destinations;
        final current = _destinationLockerId;
        if (current == null ||
            !destinations.any((locker) => _asInt(locker['id']) == current)) {
          _destinationLockerId = destinations.length == 1
              ? _asInt(destinations.first['id'])
              : null;
        }
      });
      await _refreshDroneSlots();
      _refreshQuote();
    } catch (_) {
      if (mounted) setState(() => _destinations = const []);
    } finally {
      if (mounted) setState(() => _loadingDestinations = false);
    }
  }

  /// Tải lại ô DRONE trống của các tủ nhận được drone (hoặc chỉ [only]). Ô đang chọn vừa bị
  /// người khác giữ thì bỏ chọn và báo ngay, không để tới lúc bấm đặt mới biết.
  Future<void> _refreshDroneSlots({Set<int>? only}) async {
    final targetLockers = _destinations.where(
      (locker) => widget.loadDroneSlots != null
          ? _canReceiveDrone(locker)
          : locker['landingPad'] == true,
    );
    await Future.wait(
      targetLockers.map((locker) async {
        final id = _asInt(locker['id']);
        if (id == null || (only != null && !only.contains(id))) return;
        try {
          Map<String, dynamic>? fetchedLayout;
          final List<Map<String, dynamic>> boxes;
          if (widget.loadDroneSlots != null) {
            boxes = await widget.loadDroneSlots!(id);
          } else {
            fetchedLayout = await _ops.layout(id);
            boxes = _extractAvailableDroneBoxes(fetchedLayout);
          }
          if (!mounted) return;
          final ownHeld = _ownHeldBox;
          final heldByThisOrder =
              ownHeld != null &&
              ownHeld.lockerId == id &&
              ownHeld.boxId == _destinationBoxId;
          // Ô do chính đơn vừa tạo giữ: giữ nguyên lựa chọn, không báo "người khác giữ".
          final lostBox =
              !heldByThisOrder &&
                  id == _destinationLockerId &&
                  _destinationBoxId != null &&
                  boxes.every((box) => _asInt(box['id']) != _destinationBoxId)
              ? _destinationBoxId
              : null;
          // Lần tải đầu (chưa từng thấy ô) chỉ bỏ chọn lặng lẽ; các lần sau mới là "vừa mất".
          final lostLabel =
              lostBox == null || !_availableDroneBoxes.containsKey(id)
              ? null
              : _boxLabel(id, lostBox);
          setState(() {
            if (fetchedLayout != null) {
              _destinations = [
                for (final item in _destinations)
                  if (_asInt(item['id']) == id)
                    {
                      ...item,
                      if (fetchedLayout['status'] != null)
                        'status': fetchedLayout['status'],
                      if (fetchedLayout['landingPad'] != null)
                        'landingPad': fetchedLayout['landingPad'],
                      if (fetchedLayout['landingPadStatus'] != null)
                        'landingPadStatus': fetchedLayout['landingPadStatus'],
                      if (fetchedLayout.containsKey('online'))
                        'online': fetchedLayout['online'],
                    }
                  else
                    item,
              ];
            }
            _availableDroneBoxes[id] = boxes;
            _availableDroneSlots[id] = boxes.length;
            if (lostBox != null) _destinationBoxId = null;
          });
          if (lostLabel != null) {
            _showMessage(
              context.l10n.dbBoxTaken(lostLabel),
            );
          }
        } catch (_) {
          if (mounted && !_availableDroneSlots.containsKey(id)) {
            setState(() => _availableDroneSlots[id] = null);
          }
        }
      }),
    );
  }

  /// Ô trước khi tải lại — để báo đúng số ô vừa mất.
  String _boxLabel(int lockerId, int boxId) {
    for (final box in _availableDroneBoxes[lockerId] ?? const []) {
      if (_asInt(box['id']) == boxId) {
        return context.l10n.boxNumberLabel(box['boxNumber'] ?? boxId);
      }
    }
    return context.l10n.dbYourBox;
  }

  static List<Map<String, dynamic>> _extractAvailableDroneBoxes(
    Map<String, dynamic> layout,
  ) {
    final cells = layout['cells'];
    return cells is List
        ? cells
              .whereType<Map>()
              .where(
                (cell) =>
                    cell['active'] != false &&
                    '${cell['cellType']}'.toUpperCase() == 'DRONE' &&
                    '${cell['status']}'.toUpperCase() == 'AVAILABLE',
              )
              .map((cell) => Map<String, dynamic>.from(cell))
              .toList(growable: false)
        : <Map<String, dynamic>>[];
  }

  static int? _asInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse('$value');

  static bool _canReceiveDrone(Map<String, dynamic> locker) {
    if (locker['online'] == false ||
        locker['landingPad'] != true ||
        '${locker['status']}'.toUpperCase() != 'ACTIVE' ||
        lockerPausedForNoTechnician(locker) ||
        !_hasCoordinates(locker)) {
      return false;
    }
    final padStatus = locker['landingPadStatus'];
    if (padStatus == null) return true;
    final normalized = '$padStatus'.trim().toUpperCase();
    return normalized.isEmpty || normalized == 'OK';
  }

  /// Drone bay tới toạ độ tủ: tủ chưa nhập vị trí thì server từ chối báo giá, khoá luôn ở đây.
  static bool _hasCoordinates(Map<String, dynamic> locker) =>
      locker['latitude'] is num && locker['longitude'] is num;

  Map<String, dynamic>? get _selectedDestination {
    final id = _destinationLockerId;
    if (id == null) return null;
    for (final locker in _destinations) {
      if (_asInt(locker['id']) == id) return locker;
    }
    return null;
  }

  /// Gợi ý ô nhận: đang tải / tủ không nhận drone (kèm lý do) / hết ô / chọn ô.
  String _destinationBoxHint() {
    final locker = _selectedDestination;
    if (locker != null && !_canReceiveDrone(locker)) {
      return _destinationUnavailableReason(locker);
    }
    final slots = _availableDroneSlots[_destinationLockerId];
    if (slots == null) return context.l10n.dbCheckingBoxes;
    if (slots == 0) return context.l10n.dbNoFreeBoxes;
    return context.l10n.dbChooseBox;
  }

  String _destinationUnavailableReason(Map<String, dynamic> locker) {
    final distKm = lockerDistanceKmFrom(
      locker,
      _pickup?.latitude ?? _customerLat,
      _pickup?.longitude ?? _customerLng,
    );
    final distPrefix =
        distKm != null ? context.l10n.dbDistancePrefix(droneKmLabel(distKm)) : '';
    if (locker['online'] == false) {
      return '$distPrefix${context.l10n.commonDisconnected}';
    }
    final status = '${locker['status']}'.toUpperCase();
    if (status != 'ACTIVE') {
      return '$distPrefix${status == 'MAINTENANCE' ? context.l10n.lockerStatusMaintenance : context.l10n.dbLockerInactive}';
    }
    if (lockerPausedForNoTechnician(locker)) {
      return '$distPrefix${context.l10n.lockerPausedNoTechnician}';
    }
    if (locker['landingPad'] != true) {
      return '$distPrefix${context.l10n.dbNoPad}';
    }
    final padStatus = '${locker['landingPadStatus'] ?? 'OK'}'.trim().toUpperCase();
    if (padStatus.isNotEmpty && padStatus != 'OK') {
      return '$distPrefix${padStatus == 'MAINTENANCE' ? context.l10n.dbPadMaintenance : context.l10n.dbPadFault}';
    }
    if (!_hasCoordinates(locker)) return context.l10n.dbNoCoordinates;
    final slots = _availableDroneSlots[_asInt(locker['id'])];
    if (slots == null) return '$distPrefix${context.l10n.dbCheckingBoxesShort}';
    if (slots == 0) return '$distPrefix${context.l10n.dbOutOfBoxes}';
    return '$distPrefix${context.l10n.dbFreeBoxes(slots)}';
  }

  @override
  void dispose() {
    _availabilitySub?.cancel();
    _catalogSub?.cancel();
    _slotPoll?.cancel();
    _slotDebounce?.cancel();
    _changed.dispose();
    for (final controller in [
      _senderName,
      _senderPhone,
      _senderEmail,
      _receiverName,
      _receiverPhone,
      _receiverEmail,
      _pickupNote,
      _description,
      _length,
      _width,
      _height,
      _value,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _choosePickup() async {
    final picked = await widget.pickLocation(context, _pickup);
    if (picked == null || !mounted) return;
    setState(() {
      _pickup = picked;
      _destinations = sortLockersByCustomerDistance(
        _destinations,
        customerLatitude: picked.latitude,
        customerLongitude: picked.longitude,
      );
    });
    _refreshQuote();
  }

  /// Hỏi server drone sẽ cất cánh ở tủ nào và phí bao nhiêu — cũng là nơi biết sớm điểm
  /// lấy hàng có nằm trong vùng phục vụ không, trước khi người gửi điền hết form.
  Future<void> _refreshQuote() async {
    final pickup = _pickup;
    final destination = _destinationLockerId;
    if (pickup == null || destination == null) {
      setState(() {
        _resetOffersFor(null);
        _quote = null;
        _quoteProblem = null;
      });
      return;
    }
    final request = ++_quoteRequest;
    setState(() {
      _quoting = true;
      _quoteProblem = null;
    });
    try {
      final loader =
          widget.loadQuote ??
          ({
            required destinationLockerId,
            required pickupLatitude,
            required pickupLongitude,
            required parcelWeightGrams,
          }) async => DroneQuote.fromJson(
            await _ops.quoteDroneDelivery(
              destinationLockerId: destinationLockerId,
              pickupLatitude: pickupLatitude,
              pickupLongitude: pickupLongitude,
              parcelWeightGrams: parcelWeightGrams,
            ),
          );
      final quote = await loader(
        destinationLockerId: destination,
        pickupLatitude: pickup.latitude,
        pickupLongitude: pickup.longitude,
        parcelWeightGrams: _selectedWeight,
      );
      if (!mounted || request != _quoteRequest) return;
      setState(() {
        _resetOffersFor(quote);
        _quote = quote;
        _quoting = false;
      });
    } catch (error) {
      if (!mounted || request != _quoteRequest) return;
      setState(() {
        _resetOffersFor(null);
        _quote = null;
        _quoting = false;
        _quoteProblem = LockerOpsService.errorMessage(error);
      });
    }
  }

  void _showMessage(String message) {
    final showMessage = widget.showMessage;
    if (showMessage != null) {
      showMessage(message);
      return;
    }
    SmartDialog.showToast(message);
  }

  /// Báo phần còn thiếu và cuộn tới đúng chỗ đó.
  void _showMissing(String message, GlobalKey section) {
    _showMessage(message);
    final target = section.currentContext;
    if (target == null) return;
    FocusScope.of(context).unfocus();
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  DroneContact? _readContact(
    GlobalKey section,
    String who,
    TextEditingController name,
    TextEditingController phone,
    TextEditingController email,
  ) {
    final cleanName = name.text.trim();
    final cleanPhone = phone.text.replaceAll(' ', '');
    final cleanEmail = email.text.trim();
    if (cleanName.isEmpty) {
      _showMissing(context.l10n.dbEnterName(who), section);
      return null;
    }
    if (!_phonePattern.hasMatch(cleanPhone)) {
      _showMissing(context.l10n.dbInvalidPhone(who), section);
      return null;
    }
    if (!_emailPattern.hasMatch(cleanEmail)) {
      _showMissing(context.l10n.dbInvalidEmail(who), section);
      return null;
    }
    return DroneContact(name: cleanName, phone: cleanPhone, email: cleanEmail);
  }

  /// Đọc và kiểm toàn bộ form theo đúng các quy tắc server áp (`DroneOrderBookingService`).
  DroneBookingRequest? _readRequest() {
    final pickup = _pickup;
    if (pickup == null) {
      setState(() => _pickupMissing = true);
      _showMissing(context.l10n.dbChoosePickup, _pickupKey);
      return null;
    }
    final sender = _readContact(
      _senderKey,
      context.l10n.dbWhoSender,
      _senderName,
      _senderPhone,
      _senderEmail,
    );
    if (sender == null) return null;
    final receiver = _readContact(
      _receiverKey,
      context.l10n.dbWhoReceiver,
      _receiverName,
      _receiverPhone,
      _receiverEmail,
    );
    if (receiver == null) return null;
    final destination = _destinationLockerId;
    if (destination == null) {
      _showMissing(context.l10n.dbChooseReceiverLocker, _lockerKey);
      return null;
    }
    final availableDroneSlots = _availableDroneSlots[destination];
    if (availableDroneSlots == null) {
      _showMissing(context.l10n.dbCheckingReceiverBoxes, _lockerKey);
      return null;
    }
    if (availableDroneSlots == 0) {
      _showMissing(context.l10n.dbReceiverFull, _lockerKey);
      return null;
    }
    final destinationBox = _destinationBoxId;
    if (destinationBox == null ||
        !(_availableDroneBoxes[destination]?.any(
              (box) => _asInt(box['id']) == destinationBox,
            ) ??
            false)) {
      _showMissing(context.l10n.dbChooseReceiverBox, _lockerKey);
      return null;
    }
    final category = _category;
    if (category == null) {
      _showMissing(context.l10n.dbChooseCategory, _categoryKey);
      return null;
    }

    final sizeTexts = [
      _length.text.trim(),
      _width.text.trim(),
      _height.text.trim(),
    ];
    List<int>? size;
    if (sizeTexts.any((text) => text.isNotEmpty)) {
      final parsed = sizeTexts.map(int.tryParse).toList();
      if (parsed.any((value) => value == null || value <= 0)) {
        _showMissing(context.l10n.dbSizeAllOrNone, _detailKey);
        return null;
      }
      size = parsed.cast<int>();
      final bay = businessConfig.droneMaxParcelSizeCm;
      if (!droneParcelFits(size, bay)) {
        _showMissing(
          context.l10n.dbTooLarge(bay[0], bay[1], bay[2]),
          _detailKey,
        );
        return null;
      }
    }
    int? declaredValue;
    final valueText = _value.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (valueText.isNotEmpty) {
      declaredValue = int.tryParse(valueText);
      if (declaredValue == null ||
          declaredValue > businessConfig.droneMaxDeclaredValue) {
        _showMissing(
          context.l10n.dbMaxValue(
            fmtPrice(businessConfig.droneMaxDeclaredValue),
          ),
          _detailKey,
        );
        return null;
      }
    }
    if (!_declared) {
      _showMissing(context.l10n.dbConfirmNoProhibited, _declareKey);
      return null;
    }
    final note = _pickupNote.text.trim();
    final description = _description.text.trim();
    return DroneBookingRequest(
      destinationLockerId: destination,
      // Ô đã chạm chỉ có nghĩa khi tủ nhận vẫn là tủ khách mở form từ đó.
      preferredBoxId: destinationBox,
      pickup: pickup,
      pickupNote: note.isEmpty ? null : note,
      sender: sender,
      receiver: receiver,
      parcelWeightGrams: _selectedWeight,
      description: description.isEmpty ? null : description,
      parcel: DroneParcelDeclaration(
        category: category,
        lengthCm: size?[0],
        widthCm: size?[1],
        heightCm: size?[2],
        declaredValue: declaredValue,
        fragile: _fragile,
        prohibitedItemsDeclared: true,
      ),
      promotionCode: _promoCode,
      pointsToUse: _pointsToUse > 0 ? _pointsToUse : null,
    );
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final request = _readRequest();
    if (request == null) return;
    setState(() => _submitting = true);
    try {
      final create =
          widget.createOrder ??
          (request, key) => _ops.createDroneDeliveryOrder(
            body: request.toJson(),
            idempotencyKey: key,
          );
      final heldLocker = _destinationLockerId;
      final heldBox = _destinationBoxId;
      // Server giữ ô rồi mới trả lời ⇒ báo realtime có thể tới trước cả response.
      // Đánh dấu từ trước khi gọi; tạo đơn hỏng thì bỏ dấu ở catch.
      _ownHeldBox = heldLocker != null && heldBox != null
          ? (lockerId: heldLocker, boxId: heldBox)
          : null;
      final response = await create(request, _idempotencyKey);
      final orderId = _asInt(response['orderId']);
      if (orderId == null) {
        throw StateError('Backend did not return a valid orderId');
      }
      if (!mounted) return;
      // Kỹ thuật viên chỉ được mời tới lấy hàng sau khi đơn đã thanh toán ⇒ mở thanh
      // toán ngay. Nếu khách đóng màn QR / bấm quay lại khi chưa trả tiền ⇒ huỷ đơn
      // tạm để nhả ô và giữ nguyên màn hình đang điền thông tin cho khách sửa tiếp.
      if (orderFullyCovered(response)) {
        widget.onBooked?.call(orderId);
        final notice = loyaltyRedeemSkippedNotice(
          request.pointsToUse ?? 0,
          response,
        );
        _showMessage(
          notice == null
              ? context.l10n.dbPaidByVoucher
              : '$notice ${context.l10n.dbPaidByVoucher}',
        );
        return;
      }

      final outcome = await _payCreatedOrder(orderId, response);
      if (!mounted) return;
      if (outcome == OrderPaymentOutcome.paid) {
        widget.onBooked?.call(orderId);
        final notice = loyaltyRedeemSkippedNotice(
          request.pointsToUse ?? 0,
          response,
        );
        final message = droneOrderPaymentMessage(OrderPaymentOutcome.paid);
        _showMessage(notice == null ? message : '$notice $message');
        return;
      }

      // Chưa thanh toán khi quay lại từ bảng VietQR ⇒ huỷ đơn tạm, làm mới ô &
      // đổi khoá idempotency để khách ở lại màn điền thông tin sửa và đặt lại.
      // Đơn tạm sắp huỷ ⇒ ô không còn là của khách này nữa.
      _ownHeldBox = null;
      try {
        await _ops.cancelOrder(orderId);
        AppEventBus.instance.emit(
          LockerLayoutUpdatedEvent(lockerId: _destinationLockerId?.toString()),
        );
        AppEventBus.instance.emit(OrderChangedEvent(orderId: '$orderId'));
        AppEventBus.instance.emit(LoyaltyUpdatedEvent());
      } catch (_) {}
      _idempotencyKey = _newIdempotencyKey();
      if (_destinationLockerId != null) {
        unawaited(_refreshDroneSlots(only: {_destinationLockerId!}));
      }
      if (mounted) {
        _showMessage(context.l10n.dbBackToEditUnpaid);
      }
    } catch (error) {
      _ownHeldBox = null;
      _showMessage(LockerOpsService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<OrderPaymentOutcome?> _payCreatedOrder(
    int orderId,
    Map<String, dynamic> response,
  ) async {
    final due = orderAmountDue(response);
    try {
      return await (widget.payOrder ?? payDroneOrder)(
        context,
        orderId: orderId,
        // Server là nguồn đúng (`amountDue`/`totalPrice`); server cũ không trả
        // số tiền thì dùng tạm tính trên màn.
        total: due > 0 ? due : (_netFee > 0 ? _netFee : _fee).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------ UI

  bool get _canSubmit =>
      !businessConfig.droneFlightsSuspended &&
      _quoteProblem == null &&
      _quote?.weatherSafe != false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AISLShadcnTheme.navySurface,
      body: BrandHeroScaffold(
        header: (progress) => BrandHeroHeader(
          art: HeroArt.drone,
          title: context.l10n.dbTitle,
          subtitle: context.l10n.dbSubtitle,
          collapseProgress: progress,
        ),
        // Không dùng ListView: ô mã giảm giá, điểm thưởng giữ lựa chọn trong state của mình,
        // cuộn khuất mà bị tháo ra là mất.
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children:
                [
                      _intro(),
                      _pickupSection(),
                      _senderSection(),
                      _receiverSection(),
                      _parcelSection(),
                      _feeSection(),
                      // Mã giảm giá kiểm theo tủ gửi ⇒ chỉ mở khi đã biết drone cất cánh ở đâu.
                      OpsReveal(
                        child: switch (_quote) {
                          final quote? => _offersSection(quote),
                          null => null,
                        },
                      ),
                      _declareSection(),
                    ]
                    .animate(interval: 40.ms)
                    .fadeIn(duration: 250.ms)
                    .slideY(begin: 0.06, curve: Curves.easeOutCubic),
          ),
        ),
      ),
      bottomNavigationBar: OpsBottomBar(
        child: TourAnchor(
          'drone-book-submit',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _priceCard(),
              const SizedBox(height: 16),
              OpsPrimaryButton(
                key: const ValueKey('drone-submit'),
                label: _netFee > 0
                    ? context.l10n.dbCreateAndPay
                    : context.l10n.dbCreateFree,
                icon: LucideIcons.drone,
                loading: _submitting,
                onPressed: _canSubmit ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceCard() => OpsPriceCard(
    caption:
        '${typeLabel('DRONE_DELIVERY')} · ${droneWeightShortLabel(_selectedWeight)}',
    total: _netFee,
    original: _fee,
    totalKey: const ValueKey('drone-net-fee'),
    lines: [
      if (_discount > 0)
        (
          text: _promoCode == null
              ? context.l10n.rentDiscountValue(fmtPrice(_discount))
              : '${context.l10n.rentDiscountValue(fmtPrice(_discount))} ($_promoCode)',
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

  Widget _intro() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OpsBanner(text: context.l10n.dbIntro, icon: LucideIcons.drone),
      OpsReveal(
        child: businessConfig.droneFlightsSuspended
            ? Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OpsBanner(
                  tone: OpsBannerTone.warning,
                  icon: LucideIcons.cloudOff,
                  text: context.l10n.dbSuspended,
                ),
              )
            : null,
      ),
    ],
  );

  Widget _pickupSection() {
    final pickup = _pickup;
    final missing = pickup == null && _pickupMissing;
    return TourAnchor(
      'drone-book-pickup',
      child: _section(_pickupKey, [
        OpsSectionLabel(
          '${context.l10n.dbPickupAt} *',
          icon: LucideIcons.house,
        ),
        TourAnchor(
          'drone-book-pickup-tile',
          child: OpsPickTile(
            key: const ValueKey('drone-pickup-location'),
            icon: pickup == null
                ? LucideIcons.mapPinPlus
                : LucideIcons.mapPinHouse,
            title: pickup?.address ?? context.l10n.dbChoosePickup,
            titleLines: 2,
            subtitle: pickup == null
                ? context.l10n.dbPickupHint
                : context.l10n.dbLatLngTap(
                    pickup.latitude.toStringAsFixed(5),
                    pickup.longitude.toStringAsFixed(5),
                  ),
            accent: missing ? const Color(0xFFDC2626) : opsPrimary,
            borderColor: missing
                ? const Color(0xFFDC2626)
                : pickup == null
                ? opsBorder
                : opsPrimary,
            onTap: _choosePickup,
          ),
        ),
        const SizedBox(height: 10),
        OpsFieldGroup(
          children: [
            OpsField(
              fieldKey: const ValueKey('drone-pickup-note'),
              controller: _pickupNote,
              icon: LucideIcons.pencil,
              label: context.l10n.dbTechInstructions,
              hint: context.l10n.dbTechInstructionsHint,
              maxLines: 2,
            ),
          ],
        ),
      ]),
    );
  }

  Widget _senderSection() => TourAnchor(
    'drone-book-sender',
    child: _section(_senderKey, [
      OpsSectionLabel(context.l10n.recvSender, icon: LucideIcons.userRound),
      OpsFieldGroup(
        children: [
          OpsField(
            fieldKey: const ValueKey('drone-sender-name'),
            controller: _senderName,
            icon: LucideIcons.user,
            label: context.l10n.dbSenderName,
            textInputAction: TextInputAction.next,
          ),
          OpsField(
            fieldKey: const ValueKey('drone-sender-phone'),
            controller: _senderPhone,
            icon: LucideIcons.phone,
            label: context.l10n.dbSenderPhone,
            keyboard: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          OpsField(
            fieldKey: const ValueKey('drone-sender-email'),
            controller: _senderEmail,
            icon: LucideIcons.mail,
            label: context.l10n.dbSenderEmail,
            keyboard: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
        ],
      ),
    ]),
  );

  Widget _receiverSection() {
    final locker = _selectedDestination;
    return TourAnchor(
      'drone-book-receiver',
      child: _section(_receiverKey, [
        OpsSectionLabel(
          context.l10n.ordRecipient,
          icon: LucideIcons.userRoundCheck,
        ),
        OpsFieldGroup(
          children: [
            OpsField(
              fieldKey: const ValueKey('drone-receiver-name'),
              controller: _receiverName,
              icon: LucideIcons.user,
              label: context.l10n.dbReceiverName,
              textInputAction: TextInputAction.next,
            ),
            OpsField(
              fieldKey: const ValueKey('drone-receiver-phone'),
              controller: _receiverPhone,
              icon: LucideIcons.phone,
              label: context.l10n.dbReceiverPhone,
              keyboard: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            OpsField(
              fieldKey: const ValueKey('drone-receiver-email'),
              controller: _receiverEmail,
              icon: LucideIcons.mail,
              label: context.l10n.dbReceiverEmail,
              keyboard: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
        OpsHint(context.l10n.dbEmailInfo),
        const SizedBox(height: 20),
        OpsSectionLabel(
          context.l10n.dbReceiverLockerField,
          key: _lockerKey,
          icon: LucideIcons.warehouse,
        ),
        OpsPickTile(
          key: const ValueKey('drone-destination-locker'),
          icon: LucideIcons.warehouse,
          title: locker != null
              ? _lockerName(locker)
              : _loadingDestinations
              ? context.l10n.dbLoadingLockers
              : _destinations.isEmpty
              ? context.l10n.dbNoLockersInSystem
              : context.l10n.dbChooseReceiverLocker,
          subtitle: locker == null
              ? context.l10n.pickerTapToChange
              : _lockerAddress(locker) ?? context.l10n.pickerTapToChange,
          trailing: LucideIcons.chevronDown,
          borderColor: locker != null && _canReceiveDrone(locker)
              ? opsPrimary
              : opsBorder,
          onTap: _loadingDestinations || _destinations.isEmpty
              ? null
              : _pickDestination,
        ),
        if (locker != null)
          OpsHint(
            _canReceiveDrone(locker)
                ? context.l10n.dbFreeReceiverBoxes(
                    _availableDroneSlots[_destinationLockerId] ??
                        context.l10n.dbChecking,
                  )
                : context.l10n.dbLockerCantReceive(
                    _destinationUnavailableReason(locker).toLowerCase(),
                  ),
            textKey: const ValueKey('drone-destination-availability'),
            color:
                _canReceiveDrone(locker) &&
                    (_availableDroneSlots[_destinationLockerId] ?? 1) > 0
                ? const Color(0xFF15803D)
                : const Color(0xFFDC2626),
          ),
        OpsReveal(
          child: _destinationLockerId == null
              ? null
              : Column(
                  key: const ValueKey('drone-destination-box'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    OpsSectionLabel(
                      context.l10n.dbReceiverBoxField,
                      icon: LucideIcons.drone,
                    ),
                    _boxPicker(),
                  ],
                ),
        ),
      ]),
    );
  }

  /// Các ô drone đang trống của tủ nhận — chạm để chọn.
  Widget _boxPicker() {
    final boxes = [
      for (final box in _availableDroneBoxes[_destinationLockerId] ?? const [])
        if (_asInt(box['id']) != null) box,
    ];
    if (boxes.isEmpty) return OpsHint(_destinationBoxHint());
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final width = (constraints.maxWidth - 2 * gap) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final box in boxes)
              SizedBox(
                width: width,
                child: _BoxCard(
                  key: ValueKey('drone-box-${box['id']}'),
                  label: context.l10n.boxNumberLabel(
                    box['boxNumber'] ?? box['id'],
                  ),
                  selected: _asInt(box['id']) == _destinationBoxId,
                  onTap: () =>
                      setState(() => _destinationBoxId = _asInt(box['id'])),
                ),
              ),
          ],
        );
      },
    );
  }

  static String _lockerName(Map<String, dynamic> locker) =>
      '${locker['name'] ?? locker['code'] ?? L10n.current.lockerHash('${locker['id']}')}';

  static String? _lockerAddress(Map<String, dynamic> locker) {
    final address = '${locker['address'] ?? ''}'.trim();
    return address.isEmpty ? null : address;
  }

  /// Mọi tủ trong hệ thống; tủ chưa nhận được drone hiện mờ kèm lý do. Danh sách vẽ lại khi số ô
  /// trống đổi trong lúc bảng đang mở.
  Future<void> _pickDestination() async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.75,
          ),
          child: ListenableBuilder(
            listenable: _changed,
            builder: (sheet, _) => ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    sheet.l10n.dbChooseReceiverLocker,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: opsDark,
                    ),
                  ),
                ),
                for (final locker in _destinations)
                  _DestinationTile(
                    key: ValueKey('drone-locker-option-${locker['id']}'),
                    name: _lockerName(locker),
                    address: _lockerAddress(locker),
                    reason: _destinationUnavailableReason(locker),
                    enabled:
                        _canReceiveDrone(locker) &&
                        (_availableDroneSlots[_asInt(locker['id'])] ?? 0) > 0,
                    selected: _asInt(locker['id']) == _destinationLockerId,
                    onTap: () => Navigator.pop(sheet, _asInt(locker['id'])),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted || picked == _destinationLockerId) return;
    setState(() {
      _destinationLockerId = picked;
      _destinationBoxId = null;
    });
    _refreshQuote();
  }

  static const _categoryIcons = <String, IconData>{
    'DOCUMENT': LucideIcons.fileText,
    'FOOD': LucideIcons.utensils,
    'CLOTHING': LucideIcons.shirt,
    'ELECTRONICS': LucideIcons.cpu,
    'COSMETICS': LucideIcons.sparkles,
  };

  Widget _parcelSection() => TourAnchor(
    'drone-book-parcel',
    child: _section(null, [
      OpsSectionLabel(
        context.l10n.dbWeightField(
          droneWeightShortLabel(businessConfig.droneMaxPayloadWeightGrams),
        ),
        icon: LucideIcons.weight,
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final grams in businessConfig.droneWeightChoices)
            OpsChoiceChip(
              key: ValueKey('drone-weight-$grams'),
              label: droneWeightShortLabel(grams),
              selected: grams == _selectedWeight,
              onSelected: () {
                setState(() => _weightGrams = grams);
                _refreshQuote();
              },
            ),
        ],
      ),
      OpsHint(
        context.l10n.dbWeightHint(businessConfig.droneWeightToleranceGrams),
      ),
      const SizedBox(height: 20),
      OpsSectionLabel(
        context.l10n.dbCategoryField,
        key: _categoryKey,
        icon: LucideIcons.shapes,
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final entry in droneParcelCategories.entries)
            OpsChoiceChip(
              key: ValueKey('drone-category-${entry.key}'),
              icon: _categoryIcons[entry.key] ?? LucideIcons.package,
              label: entry.value,
              selected: entry.key == _category,
              onSelected: () => setState(() => _category = entry.key),
            ),
        ],
      ),
      const SizedBox(height: 20),
      OpsSectionLabel(
        context.l10n.ordParcel,
        key: _detailKey,
        icon: LucideIcons.package,
      ),
      OpsFieldGroup(
        children: [
          OpsField(
            fieldKey: const ValueKey('drone-description'),
            controller: _description,
            icon: LucideIcons.pencil,
            label: context.l10n.dbDescriptionField,
            maxLines: 2,
          ),
          OpsField(
            fieldKey: const ValueKey('drone-parcel-value'),
            controller: _value,
            icon: LucideIcons.banknote,
            label: context.l10n.dbDeclaredValueField,
            suffix: 'đ',
            keyboard: TextInputType.number,
          ),
        ],
      ),
      OpsHint(
        context.l10n.dbDeclaredValueHint(
          fmtPrice(businessConfig.droneMaxDeclaredValue),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          for (final (index, (key, controller, label)) in [
            ('drone-parcel-length', _length, context.l10n.dbLength),
            ('drone-parcel-width', _width, context.l10n.dbWidth),
            ('drone-parcel-height', _height, context.l10n.dbHeight),
          ].indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(
              child: OpsFieldGroup(
                children: [
                  OpsField(
                    fieldKey: ValueKey(key),
                    controller: controller,
                    label: label,
                    suffix: 'cm',
                    keyboard: TextInputType.number,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      OpsHint(
        context.l10n.dbSizeHint(
          businessConfig.droneMaxParcelSizeCm.join(' × '),
        ),
      ),
      const SizedBox(height: 10),
      _ToggleCard(
        active: _fragile,
        onTap: () => setState(() => _fragile = !_fragile),
        child: Row(
          children: [
            Icon(
              LucideIcons.wine,
              size: 18,
              color: _fragile ? opsPrimary : opsMutedText,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                context.l10n.parcelFragile,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: opsDark,
                ),
              ),
            ),
            Switch(
              key: const ValueKey('drone-parcel-fragile'),
              value: _fragile,
              activeTrackColor: opsPrimary,
              onChanged: (value) => setState(() => _fragile = value),
            ),
          ],
        ),
      ),
    ]),
  );

  Widget _feeSection() => TourAnchor(
    'drone-book-fee',
    child: _section(null, [
      OpsSectionLabel(context.l10n.dbRouteAndFee, icon: LucideIcons.route),
      AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: _QuotePanel(
          quote: _quote,
          quoting: _quoting,
          problem: _quoteProblem,
          ready: _pickup != null && _destinationLockerId != null,
          fee: _fee,
          onRefresh: _quoting ? null : _refreshQuote,
        ),
      ),
      OpsHint(dronePickupPolicyText(businessConfig)),
      if (businessConfig.droneUnpaidCancelMinutes > 0)
        OpsHint(
          context.l10n.dbAutoCancel(businessConfig.droneUnpaidCancelMinutes),
        ),
    ]),
  );

  /// Mã giảm giá (theo tủ gửi) + điểm thưởng; tạm tính sau giảm ở thanh giá đáy màn.
  Widget _offersSection(DroneQuote quote) => TourAnchor(
    'drone-book-offers',
    child: _section(null, [
      OpsSectionLabel(context.l10n.commonOffers, icon: LucideIcons.ticket),
      if (businessConfig.maxVouchersPerOrder > 0) ...[
        PromoCodeField(
          // Đổi tủ gửi ⇒ ô mã làm lại từ đầu (mã cũ kiểm theo tủ cũ).
          key: ValueKey('drone-promo-${quote.sourceLockerId}'),
          orderTotal: _fee,
          lockerId: quote.sourceLockerId,
          service: widget.service,
          onChanged: (discount, code) => setState(() {
            _discount = discount;
            _promoCode = code;
          }),
        ),
        OpsHint(context.l10n.dbLockerCodeOnly(quote.sourceLockerName)),
        const SizedBox(height: 10),
      ],
      LoyaltyRedeemToggle(
        orderTotal: _feeAfterVoucher,
        service: widget.service,
        onChanged: (points, discount) => setState(() {
          _pointsToUse = points;
          _pointsDiscount = discount;
        }),
      ),
    ]),
  );

  Widget _declareSection() => TourAnchor(
    'drone-book-declare',
    child: _section(_declareKey, [
      _ToggleCard(
        active: _declared,
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        onTap: () => setState(() => _declared = !_declared),
        child: Row(
          children: [
            Checkbox(
              key: const ValueKey('drone-prohibited-declaration'),
              value: _declared,
              activeColor: opsPrimary,
              side: const BorderSide(color: opsMutedText, width: 1.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (value) => setState(() => _declared = value ?? false),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                context.l10n.dbNoProhibitedCheckbox,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: opsDark,
                ),
              ),
            ),
          ],
        ),
      ),
    ]),
  );

  Widget _section(Key? key, List<Widget> children) => Padding(
    key: key,
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// Thẻ một ô drone trống — cùng kiểu thẻ "Loại ô" của Thuê tủ.
class _BoxCard extends StatelessWidget {
  const _BoxCard({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF4F8) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? opsPrimary : opsBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.drone,
                  size: 22,
                  color: selected ? opsPrimary : opsMutedText,
                ),
                const Spacer(),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: const Icon(
                    LucideIcons.circleCheck,
                    size: 18,
                    color: opsPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? opsPrimary : opsDark,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Một tủ trong bảng chọn tủ nhận.
class _DestinationTile extends StatelessWidget {
  const _DestinationTile({
    required this.name,
    required this.address,
    required this.reason,
    required this.enabled,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String name;
  final String? address;

  /// Số ô trống, hoặc vì sao chưa nhận được.
  final String reason;
  final bool enabled;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const faded = Color(0xFF94A3B8);
    return ListTile(
      enabled: enabled,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: CircleAvatar(
        backgroundColor: enabled
            ? opsPrimary.withValues(alpha: 0.10)
            : const Color(0xFFF1F5F9),
        child: Icon(
          LucideIcons.drone,
          size: 18,
          color: enabled ? opsPrimary : faded,
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: enabled ? opsDark : faded,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (address != null)
            Text(address!, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            reason,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: enabled
                  ? const Color(0xFF15803D)
                  : const Color(0xFFB91C1C),
            ),
          ),
        ],
      ),
      trailing: selected && enabled
          ? const Icon(LucideIcons.check, color: opsPrimary)
          : null,
      onTap: enabled ? onTap : null,
    );
  }
}

/// Thẻ bật/tắt: chạm cả thẻ, bật thì nền và viền xanh.
class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.active,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(14, 4, 6, 4),
  });

  final bool active;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEFF4F8) : Colors.white,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: active ? opsPrimary : opsBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Tủ gửi hệ thống chọn, quãng đường và phí — hoặc lý do chưa phục vụ được điểm này.
class _QuotePanel extends StatelessWidget {
  const _QuotePanel({
    required this.quote,
    required this.quoting,
    required this.problem,
    required this.ready,
    required this.fee,
    this.onRefresh,
  });

  final DroneQuote? quote;
  final bool quoting;
  final String? problem;
  final bool ready;
  final num fee;

  /// Hỏi lại server (lộ trình, phí, thời tiết) — dự báo 30 phút cũ dần theo thời gian.
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final quote = this.quote;
    if (problem != null) {
      return OpsBanner(
        key: const ValueKey('drone-quote-problem'),
        tone: OpsBannerTone.danger,
        icon: LucideIcons.circleAlert,
        text: problem!,
      );
    }
    if (quote == null) {
      return _card(
        Row(
          children: [
            if (ready && quoting)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: opsPrimary,
                ),
              )
            else
              const Icon(LucideIcons.route, size: 18, color: opsMutedText),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                ready
                    ? context.l10n.dbCalculatingRoute
                    : context.l10n.dbQuoteHint,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: opsMutedText,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _card(
      key: const ValueKey('drone-quote'),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OpsIconTile(LucideIcons.drone),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dbSystemStation(quote.sourceLockerName),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: opsDark,
                      ),
                    ),
                    if (quote.sourceLockerAddress != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          quote.sourceLockerAddress!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: opsMutedText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.dbRouteSummary(
              droneDistanceLabel(quote.pickupDistanceMeters),
              droneDistanceLabel(quote.routeDistanceMeters),
            ),
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: opsDark),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.dbFeeValue(fmtPrice(fee)),
            style: const TextStyle(
              color: Color(0xFF15803D),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _QuoteWeather(quote: quote, onRefresh: onRefresh),
        ],
      ),
    );
  }

  Widget _card(Widget child, {Key? key}) => Container(
    key: key,
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: opsBorder),
    ),
    child: child,
  );
}

/// Thời tiết 30 phút tới (thời gian giao dự kiến của một đơn) trên cả hành trình: nơi gửi →
/// tủ bay → tủ nhận. Mưa, dông, gió mạnh hoặc chưa có dự báo ⇒ không đặt được (server cũng chặn,
/// và kiểm tra lại lúc phóng drone).
class _QuoteWeather extends StatelessWidget {
  const _QuoteWeather({required this.quote, this.onRefresh});

  final DroneQuote quote;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final checkOff = quote.weatherCheckDisabled;
    final safe = quote.weatherSafe;
    final unavailable = quote.weatherStatus == 'UNAVAILABLE';
    final tone = checkOff
        ? const Color(0xFF92400E)
        : safe
        ? const Color(0xFF166534)
        : unavailable
        ? const Color(0xFF475569)
        : const Color(0xFF9F1239);
    final facts = [
      if (quote.weatherCondition != null) quote.weatherCondition!,
      if (quote.weatherTemperatureC != null)
        '${quote.weatherTemperatureC!.toStringAsFixed(0)}°C',
      if (!unavailable) ...[
        context.l10n.dbWind(quote.weatherMaxWindKmh.toStringAsFixed(0)),
        context.l10n.dbGust(quote.weatherMaxGustKmh.toStringAsFixed(0)),
        context.l10n.dbRain(quote.weatherMaxPrecipitationMm.toStringAsFixed(1)),
      ],
    ];
    final footer = [
      if (quote.weatherCheckedAt != null)
        context.l10n.dbUpdatedAt(MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(quote.weatherCheckedAt!.toLocal()))),
      if (quote.weatherProviderLabel != null)
        context.l10n.dbSource('${quote.weatherProviderLabel}'),
    ];
    return Container(
      key: const ValueKey('drone-quote-weather'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
      decoration: BoxDecoration(
        color: checkOff
            ? const Color(0xFFFFFBEB)
            : safe
            ? const Color(0xFFECFDF5)
            : unavailable
            ? const Color(0xFFF1F5F9)
            : const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                checkOff
                    ? LucideIcons.flaskConical
                    : safe
                    ? LucideIcons.cloudSun
                    : unavailable
                    ? LucideIcons.cloudOff
                    : LucideIcons.cloudLightning,
                size: 18,
                color: tone,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  checkOff
                      ? context.l10n.dtWxCheckOff
                      : safe
                      ? context.l10n.dbWeatherOk
                      : unavailable
                      ? context.l10n.dbWeatherUnknown
                      : context.l10n.dbWeatherSuspended,
                  style: TextStyle(fontWeight: FontWeight.w700, color: tone),
                ),
              ),
              IconButton(
                key: const ValueKey('drone-quote-weather-refresh'),
                tooltip: context.l10n.dbWeatherRefresh,
                visualDensity: VisualDensity.compact,
                onPressed: onRefresh,
                icon: const Icon(LucideIcons.refreshCw, size: 18),
              ),
            ],
          ),
          Text(
            context.l10n.dbWeatherWindow(quote.weatherWindowMinutes, quote.sourceLockerName),
            style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
          ),
          if (checkOff)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.l10n.dtWxForecastStatus(
                  quote.weatherStatus == 'SAFE'
                      ? context.l10n.dtWxFlyable
                      : unavailable
                      ? context.l10n.dtWxNoForecast
                      : context.l10n.dtWxUnsafe,
                ),
                key: const ValueKey('drone-quote-weather-check-off'),
                style: TextStyle(fontSize: 12.5, color: tone),
              ),
            ),
          if (facts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                facts.join(' · '),
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          if (!safe)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.l10n.dbWeatherOnlyWhenSafe(quote.weatherMessage),
                style: TextStyle(fontSize: 12, color: tone),
              ),
            ),
          if (footer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                footer.join(' · '),
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ),
        ],
      ),
    );
  }
}
