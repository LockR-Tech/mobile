import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'dart:async';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:flutter/services.dart';
import 'package:smart_laundry_locker/features/promotions/data/models/promotion_model.dart';
import 'package:smart_laundry_locker/features/promotions/presentation/pages/promotion_detail_page.dart';
import 'package:smart_laundry_locker/features/promotions/presentation/providers/promotion_provider.dart';
import 'package:smart_laundry_locker/features/promotions/presentation/widgets/promotion_scope_tag.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/features/profile/presentation/providers/profile_provider.dart';
import 'package:smart_laundry_locker/features/profile/domain/entities/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Consumer;
import 'package:smart_laundry_locker/features/locker/domain/entities/locker_location.dart';
import 'package:smart_laundry_locker/features/locker/presentation/providers/locker_provider.dart';
import 'package:smart_laundry_locker/features/locker/presentation/providers/locker_providers.dart';
import 'package:smart_laundry_locker/features/stores/presentation/pages/store_lockers_page.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_locker_picker_sheet.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/receiver_order_detail_page.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart'
    show OpsNewBadge, statusLabel, typeLabel, statusColor, fmtDateTime;
import 'package:smart_laundry_locker/features/home/presentation/utils/home_active_order.dart';
import 'package:smart_laundry_locker/shared/widgets/app_lottie.dart';
import 'package:smart_laundry_locker/shared/widgets/home_motion.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/services/platform_info.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/onboarding_controller.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/features/profile/domain/utils/person_name.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  final LockerOpsService _opsService = LockerOpsService();
  static HomeActiveOrderEntry? _cachedActiveOrder;
  HomeActiveOrderEntry? _activeOrder;
  StreamSubscription<AppEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    _activeOrder = _cachedActiveOrder;
    TokenService.authState.addListener(_onAuthChanged);
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      if (event is OrderChangedEvent ||
          event is PaymentCompletedEvent ||
          event is PaymentFailedEvent) {
        debugPrint(
          '[HomePage] Order/payment event received: $event, refreshing active order...',
        );
        _loadActiveOrder();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profile = context.read<ProfileProvider>();
      if (!profile.isLoading) {
        profile.loadProfile();
      }
      ref.read(lockerNotifierProvider).getLocations();
      ref.read(promotionNotifierProvider).load();
      _loadActiveOrder();
      try {
        context.read<NotificationProvider>().setActiveRole(AppRole.customer);
      } catch (_) {}
    });
  }

  void _onAuthChanged() {
    if (!TokenService.authState.value) {
      _cachedActiveOrder = null;
      if (mounted) setState(() => _activeOrder = null);
    }
  }

  @override
  void dispose() {
    TokenService.authState.removeListener(_onAuthChanged);
    _eventSub?.cancel();
    super.dispose();
  }

  /// Đơn đang xử lý gần nhất của khách (gồm cả đơn mình tạo và "Hàng chờ nhận");
  /// không có (hoặc lỗi / chưa đăng nhập) thì ẩn thẻ — không bao giờ hiện đơn mẫu.
  Future<void> _loadActiveOrder() async {
    if (!TokenService.authState.value) {
      _cachedActiveOrder = null;
      if (mounted) setState(() => _activeOrder = null);
      return;
    }
    try {
      final results = await Future.wait<List<Map<String, dynamic>>>([
        _opsService.myOrders(),
        _opsService
            .incomingOrders(activeOnly: true)
            .catchError((_) => <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      final picked = pickHomeActiveOrder(
        myOrders: results[0],
        incomingOrders: results[1],
      );
      if (picked == null) {
        _cachedActiveOrder = null;
        if (mounted) setState(() => _activeOrder = null);
        return;
      }

      final active = picked.data;
      final lockerId = int.tryParse(
        '${active['lockerId'] ?? active['destinationLockerId'] ?? ''}',
      );
      String? lockerName = active['lockerName']?.toString();
      int? boxNumber = int.tryParse('${active['boxNumber'] ?? ''}');

      if (lockerId != null) {
        if (lockerName == null || lockerName.isEmpty) {
          final locations = ref.read(lockerNotifierProvider).state.locations;
          final matched = locations
              .where((loc) => loc.id == '$lockerId')
              .firstOrNull;
          if (matched != null) {
            lockerName = matched.name;
          } else {
            try {
              final info = await _opsService.locker(lockerId);
              lockerName = info['name']?.toString();
            } catch (_) {}
          }
        }

        if (boxNumber == null) {
          final boxId = int.tryParse(
            '${active['sendBoxId'] ?? active['receiveBoxId'] ?? active['boxId'] ?? ''}',
          );
          if (boxId != null) {
            try {
              final layout = await _opsService.layout(lockerId);
              final cells = layout['cells'] as List?;
              if (cells != null) {
                for (final c in cells) {
                  if (int.tryParse('${c['id'] ?? ''}') == boxId) {
                    boxNumber = int.tryParse('${c['boxNumber'] ?? ''}');
                    break;
                  }
                }
              }
            } catch (_) {}
          }
        }
      }

      final resolved = picked.copyWithLocation(
        lockerName: lockerName,
        boxNumber: boxNumber,
      );

      _cachedActiveOrder = resolved;
      if (mounted) {
        setState(() => _activeOrder = resolved);
      }
    } catch (_) {
      // Lỗi mạng trong nền: giữ nguyên đơn cũ nếu đã có, không xoá thẻ làm gián đoạn UI
      if (_cachedActiveOrder == null && mounted) {
        setState(() => _activeOrder = null);
      }
    }
  }

  Future<void> _onRefresh() async {
    final profile = context.read<ProfileProvider>();
    context.read<NotificationProvider>().setActiveRole(AppRole.customer);
    await Future.wait<void>([
      profile.loadProfile(),
      ref.read(lockerNotifierProvider).getLocations(refresh: true),
      ref.read(promotionNotifierProvider).load(),
      _loadActiveOrder(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pageBg,
      body: _buildCustomerBody(context),
    );
  }

  // ---------------------------------------------------------------------------
  // Customer home (RN-style)
  // ---------------------------------------------------------------------------

  Widget _buildCustomerBody(BuildContext context) {
    return RefreshIndicator(
      color: const Color(0xFF0F172A),
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopAppBar(context),
            const SizedBox(height: 12),
            TourAnchor(
              'home-drone-banner',
              child: RepaintBoundary(child: _buildDronePoster(context)),
            ),
            const SizedBox(height: 20),
            TourAnchor(
              'home-quick-actions',
              child: RepaintBoundary(child: _buildQuickActionBadges(context)),
            ),
            if (_activeOrder != null) ...[
              const SizedBox(height: 20),
              TourAnchor(
                'home-active-shipment',
                child: RepaintBoundary(
                  child: _buildActiveShipmentSection(context, _activeOrder!),
                ),
              ),
            ],
            const SizedBox(height: 24),
            _buildPopularLockersSection(context),
            const SizedBox(height: 24),
            _buildPromotionsSection(context),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final name = _resolveDisplayName(profile);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
        child: Row(
          children: [
            // Lock.R Brand Logo & Name
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.box,
                        color: Color(0xFF0F172A),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Lock.R',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: textColor,
              ),
            ),
            const Spacer(),
            // Hướng dẫn trên màn hình (F3-G13): mở lại được bất cứ lúc nào
            TourAnchor(
              'app-guide-button',
              child: Tooltip(
                message: context.l10n.tourHeaderButton,
                child: GestureDetector(
                  onTap: OnboardingController.instance.openGuide,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(LucideIcons.circleHelp, size: 20, color: textColor),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // QR Scanner Button
            TourAnchor(
              'home-scan',
              child: GestureDetector(
                onTap: () => context.push(AppRouter.qrScan),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(LucideIcons.scanLine, size: 20, color: textColor),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Bell Notification with Dot
            Consumer<NotificationProvider>(
              builder: (context, provider, _) {
                final count = provider.unreadCount;
                return TourAnchor(
                  'home-notifications',
                  child: GestureDetector(
                  onTap: () => context.push(AppRouter.notifications),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(LucideIcons.bell, size: 21, color: textColor),
                        if (count > 0)
                          Positioned(
                            top: 9,
                            right: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            // Profile Circular Avatar
            TourAnchor(
              'home-avatar',
              child: GestureDetector(
              onTap: () => context.push(AppRouter.profile),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.15)
                        : const Color(0xFFE2E8F0),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child:
                      (profile?.avatarUrl != null &&
                          profile!.avatarUrl!.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: profile.avatarUrl!,
                          fit: BoxFit.cover,
                          memCacheWidth: 120,
                          memCacheHeight: 120,
                          errorWidget: (_, __, ___) => _avatarFallback(name),
                        )
                      : _avatarFallback(name),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback(String name) {
    return Container(
      color: const Color(0xFFE2E8F0),
      child: Center(
        child: Text(
          AislBrand.initials(name),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  String _resolveDisplayName(UserProfile? profile) {
    if (profile == null) return context.l10n.commonYou;
    final name = profile.fullName.trim();
    if (!isPlaceholderName(name)) {
      return _capitalizeWords(name);
    }
    final email = profile.email.trim();
    if (email.isNotEmpty) {
      return _capitalizeWords(email.split('@').first);
    }
    final phone = profile.phoneNumber.trim();
    if (phone.isNotEmpty) {
      return phone;
    }
    return context.l10n.commonYou;
  }

  String _capitalizeWords(String input) {
    return input
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + (w.length > 1 ? w.substring(1) : ''))
        .join(' ');
  }

  Widget _buildDronePoster(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = homeDronePosterSize(
            availableWidth: constraints.maxWidth,
            screenHeight: screenHeight,
          );
          final dpr = MediaQuery.devicePixelRatioOf(context);
          return Center(
            child: Semantics(
              label: context.l10n.homeSendByDrone,
              button: true,
              child: SizedBox.fromSize(
                size: size,
                child: ShineSweep(
                  borderRadius: BorderRadius.circular(
                    (size.height * 0.13).clamp(18.0, 26.0),
                  ),
                  child: Material(
                    color: const Color(0xFF040B17),
                    borderRadius: BorderRadius.circular(
                      (size.height * 0.13).clamp(18.0, 26.0),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Ink.image(
                      // Giải nén vừa khung trên màn này cho nhẹ bộ nhớ.
                      image: ResizeImage(
                        const AssetImage(
                          'assets/images/poster_drone_delivery.webp',
                        ),
                        height: (size.height * dpr).ceil().clamp(1, 1331),
                      ),
                      fit: BoxFit.contain,
                      child: InkWell(
                        key: const ValueKey('home-drone-entry'),
                        onTap: () => showDroneLockerPicker(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActionBadges(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildQuickBadgeItem(
            context: context,
            icon: LucideIcons.store,
            lottieAsset: AppLottieAssets.cuaHang,
            label: context.l10n.homeDropPoints,
            isPrimary: false,
            textColor: textColor,
            onTap: () => context.push(AppRouter.stores),
          ),
          _buildQuickBadgeItem(
            context: context,
            icon: LucideIcons.box,
            lottieAsset: AppLottieAssets.thueTu,
            label: context.l10n.homeRentLocker,
            isPrimary: false,
            textColor: textColor,
            onTap: () => context.go(AppRouter.lockers),
          ),
          _buildQuickBadgeItem(
            context: context,
            icon: LucideIcons.calendarClock,
            lottieAsset: AppLottieAssets.donTu,
            label: context.l10n.homeLockerOrders,
            isPrimary: false,
            textColor: textColor,
            onTap: () => context.go(AppRouter.orders),
          ),
          TourAnchor(
            'home-utilities',
            child: _buildQuickBadgeItem(
            context: context,
            icon: LucideIcons.ellipsis,
            label: context.l10n.homeUtilities,
            isPrimary: false,
            textColor: textColor,
            onTap: () => _showMoreUtilitiesSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickBadgeItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isPrimary,
    required Color textColor,
    required VoidCallback onTap,
    String? lottieAsset,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isPrimary
        ? const Color(0xFF0F172A)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final iconColor = isPrimary
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF0F172A));

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: lottieAsset != null
                  ? AppLottie(
                      lottieAsset,
                      width: 46,
                      height: 46,
                      fallback: (context) =>
                          Icon(icon, color: iconColor, size: 26),
                    )
                  : Icon(icon, color: iconColor, size: 26),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isPrimary ? FontWeight.w800 : FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  static bool _isDroneOrder(String rawType) =>
      rawType.toUpperCase().contains('DRONE');

  static String _orderTypeLabel(String rawType) =>
      _isDroneOrder(rawType) ? L10n.current.homeDroneDelivery : typeLabel(rawType);

  /// Chặng hiển thị: đơn drone dùng `deliveryStage`, đơn khác dùng `status`.
  static String _displayStatus(Map<String, dynamic> order) {
    final type = '${order['type'] ?? ''}';
    final stage = '${order['deliveryStage'] ?? ''}'.trim();
    if (_isDroneOrder(type) && stage.isNotEmpty) return stage.toUpperCase();
    return '${order['status'] ?? ''}'.toUpperCase();
  }

  Future<void> _openActiveOrder(HomeActiveOrderEntry entry) async {
    final order = entry.data;
    if (entry.isIncoming && entry.receiverOrder != null) {
      await ReceiverOrderDetailPage.open(
        context,
        order: entry.receiverOrder!,
        service: _opsService,
      );
      if (mounted) _loadActiveOrder();
      return;
    }
    final id = order['id'] ?? order['orderId'];
    if (_isDroneOrder('${order['type'] ?? ''}') && id != null) {
      context.push(AppRouter.droneDeliveryTracking, extra: '$id');
      return;
    }
    if (id != null) {
      context.go(
        Uri(
          path: AppRouter.orders,
          queryParameters: {
            'orderId': '$id',
            't': '${DateTime.now().millisecondsSinceEpoch}',
          },
        ).toString(),
        extra: order,
      );
      return;
    }
    context.go(AppRouter.orders);
  }

  Widget _buildActiveShipmentSection(
    BuildContext context,
    HomeActiveOrderEntry entry,
  ) {
    final order = entry.data;
    final isIncoming = entry.isIncoming;
    final receiverOrder = entry.receiverOrder;
    final isNewIncoming = isIncoming && (receiverOrder?.isNew() ?? false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFF1F5F9);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final code = '${order['orderCode'] ?? ''}'.trim();
    final orderCode =
        code.isNotEmpty ? '#$code' : context.l10n.orderHash(order['id'] ?? '');
    final rawType = order['type'] as String? ?? '';
    final boxNum = order['boxNumber'];
    final senderName = (receiverOrder?.senderName ?? '').trim();
    final typeName = isIncoming
        ? L10n.current.recvIncomingParcel
        : _orderTypeLabel(rawType);
    final subtitleParts = <String>[
      typeName,
      if (senderName.isNotEmpty) senderName,
      if (boxNum != null) context.l10n.boxNumberLabel(boxNum),
    ];
    final subtitle = subtitleParts.join(' • ');
    final routeText = (order['lockerName'] as String?)?.trim() ?? '';
    final rawStatus = _displayStatus(order);
    final displayStatus = statusLabel(rawStatus);
    final sColor = statusColor(rawStatus);
    final deadline = order['pickupDeadline'];
    final deadlineStr = deadline != null ? fmtDateTime(deadline) : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề: Đơn đang xử lý + Xem tất cả >
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.homeActiveOrders,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  letterSpacing: -0.3,
                ),
              ),
              TourAnchor(
                'home-active-see-all',
                child: GestureDetector(
                onTap: () => context.go(
                  isIncoming ? '${AppRouter.orders}?tab=incoming' : AppRouter.orders,
                ),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Text(
                      context.l10n.commonSeeAllLower,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: subColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(LucideIcons.chevronRight, size: 14, color: subColor),
                  ],
                ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Shipment Card
          GestureDetector(
            onTap: () => _openActiveOrder(entry),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Top Row: 3D Box Thumb, Title/Info, Status Badge & ETA
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 3D Box Thumb container
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        padding: const EdgeInsets.all(5),
                        child: AppLottie(
                          (rawType.toUpperCase().contains('SEND') ||
                                  rawType.toUpperCase().contains('DRONE') ||
                                  rawType.toUpperCase().contains('DELIVERY') ||
                                  rawType.toUpperCase().contains('PARCEL'))
                              ? AppLottieAssets.airplaneBox
                              : AppLottieAssets.box,
                          fallback: (context) => Icon(
                            (rawType.toUpperCase().contains('SEND') ||
                                    rawType.toUpperCase().contains('DRONE') ||
                                    rawType.toUpperCase().contains(
                                      'DELIVERY',
                                    ) ||
                                    rawType.toUpperCase().contains('PARCEL'))
                                ? LucideIcons.drone
                                : LucideIcons.box,
                            size: 26,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Middle: Order Code, Subtitle, Route
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    orderCode,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isNewIncoming)
                                  const OpsNewBadge(
                                    margin: EdgeInsets.only(left: 6),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: subColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (routeText.isNotEmpty)
                              Text(
                                routeText,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w400,
                                  color: subColor.withValues(alpha: 0.8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Right: Status badge & ETA
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: sColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: sColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  displayStatus,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: sColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Chỉ hiện mốc thời gian thật của đơn (hạn lấy hàng).
                          if (deadlineStr != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.homePickupDeadline,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: subColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              deadlineStr,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Bottom Stepper (4 steps dynamic matching actual order status)
                  _buildShipmentStepper(
                    context,
                    order: order,
                    isIncoming: isIncoming,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShipmentStepper(
    BuildContext context, {
    required Map<String, dynamic> order,
    bool isIncoming = false,
  }) {
    final activeColor = const Color(0xFF10B981);
    final inactiveColor = const Color(0xFFCBD5E1);
    final lineColor = const Color(0xFFE2E8F0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedText = const Color(0xFF94A3B8);

    final rawType = (order['type'] as String? ?? '').toUpperCase();
    final isRental = rawType.contains('RENT') || rawType.contains('STORAGE');
    final isDrone = _isDroneOrder(rawType);

    final List<String> titles;
    final int activeStepCount = computeHomeActiveStepCount(
      order,
      isIncoming: isIncoming,
    );

    // Chỉ mốc tạo đơn có giờ thật; các mốc khác không bịa giờ.
    final createdStr = order['createdAt'] != null
        ? fmtDateTime(order['createdAt'])
        : null;
    final List<String?> times = [createdStr, null, null, null];

    if (isDrone) {
      final stage = '${order['deliveryStage'] ?? ''}'.toUpperCase();
      final dropReported = stage == 'DROP_REPORTED';
      titles = dropReported
          ? [L10n.current.stepCreateOrder, L10n.current.stepFlightTeamAccepted, L10n.current.stepFlying, L10n.current.stepDropReported]
          : [L10n.current.stepCreateOrder, L10n.current.stepFlightTeamAccepted, L10n.current.stepFlying, L10n.current.stepIntoLocker];
    } else if (isRental) {
      titles = [L10n.current.stepCreateOrder, L10n.current.stepDropIntoLocker, L10n.current.stepStoring, L10n.current.commonDone];
    } else {
      titles = [L10n.current.stepCreateOrder, L10n.current.stepInLocker, L10n.current.stepTransit, L10n.current.stepAwaitingPickup];
    }

    final dropReported =
        isDrone &&
        '${order['deliveryStage'] ?? ''}'.toUpperCase() == 'DROP_REPORTED';
    const incidentColor = Color(0xFFEA580C);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final stepWidth = totalWidth / 4;

        return Column(
          children: [
            // Row of Circles connected by Lines
            SizedBox(
              height: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Connecting Lines
                  Positioned(
                    left: stepWidth / 2,
                    right: stepWidth / 2,
                    child: Row(
                      children: [
                        // Line 1-2
                        Expanded(
                          child: Container(
                            height: 2.5,
                            color: activeStepCount >= 2
                                ? activeColor
                                : lineColor,
                          ),
                        ),
                        // Line 2-3
                        Expanded(
                          child: Container(
                            height: 2.5,
                            color: activeStepCount >= 3
                                ? activeColor
                                : lineColor,
                          ),
                        ),
                        // Line 3-4
                        Expanded(
                          child: Container(
                            height: 2.5,
                            color: activeStepCount >= 4
                                ? (dropReported ? incidentColor : activeColor)
                                : lineColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // The 4 Step Circles
                  Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: _buildStepCircle(
                            isActive: activeStepCount >= 1,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            circleBg: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _buildStepCircle(
                            isActive: activeStepCount >= 2,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            circleBg: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _buildStepCircle(
                            isActive: activeStepCount >= 3,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            circleBg: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _buildStepCircle(
                            isActive: activeStepCount >= 4,
                            activeColor: dropReported
                                ? incidentColor
                                : activeColor,
                            inactiveColor: inactiveColor,
                            circleBg: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                            activeIcon: dropReported
                                ? LucideIcons.triangleAlert
                                : LucideIcons.check,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // The Labels and Timestamps
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStepLabel(
                  title: titles[0],
                  time: times[0],
                  isActive: activeStepCount >= 1,
                  textColor: textColor,
                  mutedColor: mutedText,
                ),
                _buildStepLabel(
                  title: titles[1],
                  time: times[1],
                  isActive: activeStepCount >= 2,
                  textColor: textColor,
                  mutedColor: mutedText,
                ),
                _buildStepLabel(
                  title: titles[2],
                  time: times[2],
                  isActive: activeStepCount >= 3,
                  textColor: textColor,
                  mutedColor: mutedText,
                ),
                _buildStepLabel(
                  title: titles[3],
                  time: times[3],
                  isActive: activeStepCount >= 4,
                  textColor: textColor,
                  mutedColor: mutedText,
                  activeTextColor: dropReported ? incidentColor : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepCircle({
    required bool isActive,
    required Color activeColor,
    required Color inactiveColor,
    Color circleBg = Colors.white,
    IconData activeIcon = LucideIcons.check,
  }) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: isActive ? activeColor : circleBg,
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive ? activeColor : inactiveColor,
          width: 2,
        ),
      ),
      child: Center(
        child: isActive
            ? Icon(activeIcon, color: Colors.white, size: 13)
            : null,
      ),
    );
  }

  Widget _buildStepLabel({
    required String title,
    required String? time,
    required bool isActive,
    required Color textColor,
    required Color mutedColor,
    Color? activeTextColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? (activeTextColor ?? textColor) : mutedColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (time != null) ...[
            const SizedBox(height: 2),
            Text(
              time,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9.5,
                color: mutedColor,
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  void _showMoreUtilitiesSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.homeUtilitiesServices,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    TourAnchor('home-util-offers', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.gift,
                      lottieAsset: AppLottieAssets.uuDai,
                      label: context.l10n.commonOffers,
                      color: const Color(0xFFEC4899),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.promotions);
                      },
                    )),
                    TourAnchor('home-util-report', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.triangleAlert,
                      lottieAsset: AppLottieAssets.baoSuCo,
                      label: context.l10n.commonReportIssue,
                      color: const Color(0xFFF59E0B),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.createReport);
                      },
                    )),
                    TourAnchor('home-util-reports', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.clipboardList,
                      lottieAsset: AppLottieAssets.baoCao,
                      label: context.l10n.commonReports,
                      color: const Color(0xFF3B82F6),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.myReports);
                      },
                    )),
                    TourAnchor('home-util-stores', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.store,
                      lottieAsset: AppLottieAssets.cuaHang,
                      label: context.l10n.homeDropPoints,
                      color: const Color(0xFF8B5CF6),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.stores);
                      },
                    )),
                    TourAnchor('home-util-favorites', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.heart,
                      label: context.l10n.commonFavorites,
                      color: const Color(0xFFEF4444),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.favoriteStores);
                      },
                    )),
                    TourAnchor('home-util-drone', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.drone,
                      lottieAsset: AppLottieAssets.airplaneBox,
                      label: context.l10n.homeSendDrone,
                      color: const Color(0xFF6366F1),
                      onTap: () {
                        Navigator.pop(ctx);
                        showDroneLockerPicker(context);
                      },
                    )),
                    TourAnchor('home-util-notifications', child: _buildUtilityItem(
                      ctx,
                      icon: LucideIcons.bell,
                      label: context.l10n.commonNotifications,
                      color: const Color(0xFF06B6D4),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push(AppRouter.notifications);
                      },
                    )),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUtilityItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    String? lottieAsset,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: lottieAsset != null
                    ? AppLottie(
                        lottieAsset,
                        width: 36,
                        height: 36,
                        fallback: (context) =>
                            Icon(icon, color: color, size: 24),
                      )
                    : Icon(icon, color: color, size: 24),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── "Popular Workouts" style: horizontal locker cards ──────────────────────

  Widget _buildPopularLockersSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TourAnchor(
          'home-kiosk-header',
          child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: BrandSectionHeader(
            icon: LucideIcons.store,
            title: context.l10n.homeKioskLocations,
            onSeeAll: () => context.go(AppRouter.lockers),
            highlightColor: const Color(0xFF0F172A),
            highlightRollColor: const Color(0xFF020617),
          ),
          ),
        ),
        const SizedBox(height: 14),
        TourAnchor('home-kiosk-list', child: _buildLockerHorizontalList(context)),
      ],
    );
  }

  Widget _buildLockerHorizontalList(BuildContext context) {
    final LockerProvider lockerProvider = ref.watch(lockerNotifierProvider);
    final LockerState state = lockerProvider.state;

    if (state.isLoading && state.locations.isEmpty) {
      return SizedBox(
        height: 158,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => const ShimmerBox(width: 250, height: 158),
        ),
      );
    }
    if (state.error != null && state.locations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _storeMessage(
          LucideIcons.triangleAlert,
          state.error!,
          const Color(0xFFE53E3E),
        ),
      );
    }
    if (state.locations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _storeMessage(
          LucideIcons.store,
          context.l10n.homeNoLockerLocations,
          const Color(0xFFA0AEC0),
        ),
      );
    }
    // Dãy thẻ tự trôi liên tục; chạm vào thì dừng cho người dùng tự lướt.
    return AutoScrollStrip(
      height: 158,
      itemWidth: 250,
      itemCount: state.locations.length,
      itemBuilder: (_, index) =>
          _buildLockerHorizontalCard(context, state.locations[index]),
    );
  }

  Widget _buildLockerHorizontalCard(
    BuildContext context,
    LockerLocation location,
  ) {
    final colors = _gradientForLocation(location.id);
    final initials = _initialsForName(location.name);
    return PressScale(
      child: GestureDetector(
        onTap: () => Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute(
            // `location.id` là id tủ — mở đúng tủ đó, không coi là id cửa hàng.
            builder: (_) => StoreLockerGridPage.forLocation(location),
          ),
        ),
        child: Container(
          width: 250,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background image or gradient
                (location.imageUrl != null && location.imageUrl!.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: location.imageUrl!,
                        fit: BoxFit.cover,
                        memCacheWidth: 500,
                        memCacheHeight: 320,
                        placeholder: (_, __) =>
                            _lockerCardGradient(colors, initials),
                        errorWidget: (_, __, ___) =>
                            _lockerCardGradient(colors, initials),
                      )
                    : _lockerCardGradient(colors, initials),
                // Dark bottom overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.60),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ),
                // Status badge top-left
                Positioned(
                  top: 12,
                  left: 12,
                  child: BrandStatusBadge(
                    label: location.status == 'MAINTENANCE'
                        ? context.l10n.enumMaintenance
                        : location.status == 'PAUSED'
                        ? context.l10n.lockerPausedNoOrders
                        : (location.status == 'DISCONNECTED'
                              ? context.l10n.commonDisconnected
                              : (location.isActive
                                    ? context.l10n.commonStatusActive
                                    : context.l10n.commonStatusSuspended)),
                    dotColor: location.status == 'MAINTENANCE' ||
                            location.status == 'PAUSED'
                        ? const Color(0xFFF59E0B)
                        : (location.status == 'DISCONNECTED'
                              ? const Color(0xFFEF4444)
                              : (location.isActive
                                    ? AislBrand.statusGreen
                                    : Colors.grey)),
                    textColor: location.status == 'MAINTENANCE' ||
                            location.status == 'PAUSED'
                        ? const Color(0xFFB45309)
                        : (location.status == 'DISCONNECTED'
                              ? const Color(0xFFDC2626)
                              : (location.isActive
                                    ? AislBrand.statusGreenText
                                    : Colors.grey.shade700)),
                  ),
                ),
                // Name + address bottom
                Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        location.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.mapPin,
                            color: Colors.white60,
                            size: 11,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              location.address.isNotEmpty
                                  ? location.address
                                  : context.l10n.commonNoAddress,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lockerCardGradient(List<Color> colors, String initials) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            const Icon(
              LucideIcons.lockKeyhole,
              color: Colors.white38,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ── Ưu đãi đang diễn ra ─────────────────────────────────────────────────────

  Widget _buildPromotionsSection(BuildContext context) {
    final PromotionProvider promoProvider = ref.watch(
      promotionNotifierProvider,
    );
    final promos = promoProvider.promotions;
    final isLoading = promoProvider.isLoading;
    const String lottieAsset = AppLottieAssets.uuDai;

    if (!isLoading && promos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: BrandSectionHeader(
            icon: LucideIcons.zap,
            title: context.l10n.homeOngoingOffers,
            lottieAsset: lottieAsset,
            onSeeAll: () => context.push(AppRouter.promotions),
            highlightColor: const Color(0xFFE11D48),
            highlightRollColor: const Color.fromARGB(255, 230, 121, 152),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: isLoading && promos.isEmpty
              ? _buildPromotionsSkeleton()
              : Column(
                  children: [
                    for (int i = 0; i < promos.take(10).length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, color: context.dividerColor),
                      RepaintBoundary(
                        child: _PromotionCard(
                          promo: promos[i],
                          colors: _gradients[i % _gradients.length],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildPromotionsSkeleton() {
    return Column(
      children: List.generate(
        2,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: const ShimmerBox(height: 200),
        ),
      ),
    );
  }

  Widget _storeMessage(IconData icon, String message, Color color) {
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        children: [
          Icon(icon, size: 44, color: color),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  static const _gradients = [
    [Color(0xFF003D5B), Color(0xFF0077B6)],
    [Color(0xFF0077B6), Color(0xFF00B4D8)],
    [Color(0xFF059669), Color(0xFF10B981)],
    [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
    [Color(0xFFD97706), Color(0xFFF59E0B)],
    [Color(0xFF0F172A), Color(0xFF334155)],
  ];

  List<Color> _gradientForLocation(String id) {
    final hash = id.codeUnits.fold(0, (a, b) => a + b);
    return _gradients[hash % _gradients.length];
  }

  String _initialsForName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    final n = parts.first;
    return n.length >= 2 ? n.substring(0, 2).toUpperCase() : n.toUpperCase();
  }
}

// ── Thẻ ưu đãi — extracted for RepaintBoundary isolation ────────────────

class _PromotionCard extends StatelessWidget {
  final PromotionModel promo;
  final List<Color> colors;

  const _PromotionCard({required this.promo, required this.colors});

  @override
  Widget build(BuildContext context) {
    final String? sub =
        (promo.description != null && promo.description!.isNotEmpty)
        ? promo.description
        : null;

    return GestureDetector(
      onTap: () => Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute(builder: (_) => PromotionDetailPage(promo: promo)),
      ),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left: image 110×110 ──────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 110,
                height: 110,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Ưu đãi không có ảnh ⇒ nền gradient, không gọi mạng.
                    if (promo.effectiveImageUrl.trim().isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: promo.effectiveImageUrl,
                        fit: BoxFit.cover,
                        memCacheWidth: 220,
                        memCacheHeight: 220,
                        placeholder: (_, __) => _gradientBg(),
                        errorWidget: (_, __, ___) => _gradientBg(),
                      )
                    else
                      _gradientBg(),
                    Positioned(
                      bottom: 7,
                      left: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE53E3E),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          promo.discountLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            // ── Right: content ───────────────────────────────────────
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title — 2 lines
                    Text(
                      promo.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: context.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    // Subtitle
                    if (sub != null)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    // Phạm vi: toàn hệ thống hay chỉ một tủ.
                    PromotionScopeTag(
                      label: promo.scopeLabel,
                      lockerScoped: promo.isLockerScoped,
                      fontSize: 10.5,
                    ),
                    // Bottom: expiry + code chip
                    Row(
                      children: [
                        Icon(
                          LucideIcons.clock,
                          size: 12,
                          color: promo.isExpiringSoon
                              ? const Color(0xFFE53E3E)
                              : const Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            promo.expiryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: promo.isExpiringSoon
                                  ? const Color(0xFFE53E3E)
                                  : const Color(0xFF94A3B8),
                              fontWeight: promo.isExpiringSoon
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _copyCode(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AislBrand.navy.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AislBrand.navy.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  promo.code,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: AislBrand.navy,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  LucideIcons.copy,
                                  size: 12,
                                  color: AislBrand.navy,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: promo.code));
    if (PlatformInfo.systemShowsCopyConfirmation) return; // Android 13+ đã tự báo "Đã sao chép".
    SmartDialog.showToast(context.l10n.commonCopiedValue(promo.code));
  }

  Widget _gradientBg() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: const Center(
      child: Icon(LucideIcons.ticket, size: 32, color: Colors.white24),
    ),
  );
}

/// Tỉ lệ ảnh poster drone ở trang chủ (1600×1331).
const double _dronePosterAspect = 1600 / 1331;

/// Khung poster theo từng máy: cao ~24% màn hình (150–240), không cao quá mức vừa khít
/// bề ngang (máy hẹp thì ảnh lấp đầy, không viền). Bề ngang khung tối đa gấp 1,45 bề ngang
/// ảnh nên mọi máy cùng một dáng banner (~1,75:1): điện thoại rộng hết màn, tablet/xoay ngang
/// thì khung gọn ở giữa thay vì một dải tối dài. Phần thừa hai bên tô cùng màu nền tối của poster.
@visibleForTesting
Size homeDronePosterSize({
  required double availableWidth,
  required double screenHeight,
}) {
  final cap = (screenHeight * 0.24).clamp(150.0, 240.0);
  final height = (availableWidth / _dronePosterAspect).clamp(0.0, cap);
  final width = availableWidth.clamp(0.0, height * _dronePosterAspect * 1.45);
  return Size(width, height);
}
