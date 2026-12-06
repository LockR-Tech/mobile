import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/notification_model.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:smart_laundry_locker/shared/shared.dart';
import 'package:smart_laundry_locker/shared/widgets/unauthenticated_placeholder.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/notification_deep_link.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

class NotificationListPage extends StatefulWidget {
  const NotificationListPage({super.key});

  @override
  State<NotificationListPage> createState() => _NotificationListPageState();
}

class _NotificationListPageState extends State<NotificationListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    TokenService.authState.addListener(_onAuthStateChanged);
    _scrollController.addListener(_onScroll);
    _onAuthStateChanged();
  }

  void _onAuthStateChanged() {
    if (TokenService.authState.value && mounted) {
      context.read<NotificationProvider>().loadNotifications(refresh: true);
    }
  }

  @override
  void dispose() {
    TokenService.authState.removeListener(_onAuthStateChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      context.read<NotificationProvider>().loadMore();
    }
  }

  Future<void> _handleNotificationTap(NotificationModel notification) async {
    context.read<NotificationProvider>().markAsRead(notification.id);

    final payload = notification.dataPayload;
    // Không có payload (hoặc payload không chỉ tới màn nào) thì trước đây bấm
    // vào thông báo không xảy ra gì cả. Mở sheet nội dung đầy đủ để người dùng
    // ít nhất đọc được thông báo.
    if (payload == null) {
      _showNotificationSheet(notification);
      return;
    }

    // Màn đích theo type + vai trò người dùng (dùng chung với bấm push).
    final location = await resolveNotificationLocation(
      type: payload.actionType,
      referenceId: payload.referenceId,
      referenceType: payload.referenceType,
    );
    if (!mounted) return;
    if (location == null) {
      _showNotificationSheet(notification);
    } else {
      openNotificationLocation(context, location);
    }
  }

  /// Nội dung đầy đủ của thông báo khi không có màn nào để mở.
  void _showNotificationSheet(NotificationModel notification) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171F).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _getIconForType(notification.dataPayload?.actionType),
                      size: 21,
                      color: const Color(0xFF14171F),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      notification.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    notification.body,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                formatDateTimeVn(notification.createdAt),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              if (((notification.dataPayload?.actionType ?? '').toUpperCase().contains('REFUND') ||
                      (notification.dataPayload?.referenceType ?? '').toUpperCase() == 'REFUND' ||
                      (notification.dataPayload?.actionType ?? '').toUpperCase() == 'BANK_ACCOUNT_REQUIRED') &&
                  mounted) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      final refId = int.tryParse(notification.dataPayload?.referenceId ?? '');
                      openNotificationLocation(
                        context,
                        Uri(
                          path: AppRouter.refundRequests,
                          queryParameters: {
                            'tab': '0',
                            if (refId != null && refId > 0) 'orderId': '$refId',
                          },
                        ).toString(),
                      );
                    },
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: Text(context.l10n.nlViewRefunds),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AislBrand.navy,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: TokenService.authState,
      builder: (context, isLoggedIn, child) {
        if (!isLoggedIn) {
          return Scaffold(
            backgroundColor: const Color(0xFFF7FAFC),
            body: Column(
              children: [
                BrandHeroHeader(
                  art: HeroArt.bell,
                  title: context.l10n.commonNotifications,
                  subtitle: context.l10n.nlSubtitle,
                  onBack: () => AppRouter.backOrHome(context),
                ),
                Expanded(
                  child: UnauthenticatedPlaceholder(
                    message: context.l10n.nlLoginRequired,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7FAFC),
          body: BrandHeroScaffold(
            header: (collapse) => BrandHeroHeader(
              art: HeroArt.bell,
              title: context.l10n.commonNotifications,
              subtitle: context.l10n.nlSubtitle,
              onBack: () => AppRouter.backOrHome(context),
              collapseProgress: collapse,
              trailing: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    final showMarkAll = provider.unreadCount > 0 &&
                        provider.notifications.isNotEmpty;
                    final hero = BrandHeroColors.maybeOf(context);
                    return TourAnchor('notif-inbox-actions', child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (provider.notifications.isNotEmpty) ...[
                          BrandCircleIconButton(
                            icon: LucideIcons.trash2,
                            iconSize: 18,
                            onTap: () => _confirmDeleteAll(provider),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (showMarkAll) ...[
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => provider.markAllAsRead(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: hero?.buttonBg ?? Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: hero?.buttonBorder ?? Colors.white.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.checkCheck,
                                    size: 14,
                                    color: hero?.buttonFg ?? Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    context.l10n.nlReadAll,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: hero?.buttonFg ?? Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        BrandCircleIconButton(
                          icon: LucideIcons.refreshCw,
                          onTap: () =>
                              provider.loadNotifications(refresh: true),
                        ),
                      ],
                    ));
                  },
                ),
              ),
            child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.notifications.isEmpty) {
                      return Center(
                        child: AppLoadingIndicator(message: context.l10n.nlLoading),
                      );
                    }

                    if (provider.error != null &&
                        provider.notifications.isEmpty) {
                      return _buildErrorState(provider);
                    }

                    if (provider.notifications.isEmpty) {
                      return TourAnchor('notif-inbox-empty', child: _buildEmptyState());
                    }

                    return RefreshIndicator(
                      onRefresh: () =>
                          provider.loadNotifications(refresh: true),
                      color: AislBrand.navy,
                      child: ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(top: 4),
                        itemCount: provider.notifications.length + 1,
                        separatorBuilder: (context, index) =>
                            Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (context, index) {
                          if (index == provider.notifications.length) {
                            if (provider.error != null &&
                                !provider.isLoadingMore) {
                              return Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Text(
                                      provider.error!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.red.shade400,
                                        fontSize: 13,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: provider.loadMore,
                                      child: Text(context.l10n.commonRetry),
                                    ),
                                  ],
                                ),
                              );
                            }
                            if (provider.isLoadingMore) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (!provider.hasMore &&
                                provider.notifications.isNotEmpty) {
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Center(
                                  child: Text(
                                    context.l10n.nlAllSeen,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox(height: 32);
                          }

                          final notification = provider.notifications[index];
                          final item = _buildDismissibleItem(notification);
                          return index == 0
                              ? TourAnchor('notif-inbox-first', child: item)
                              : item;
                        },
                      ),
                    );
                  },
                ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.bellRing, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            context.l10n.nlEmpty,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.nlEmptyHint,
            style: TextStyle(color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(NotificationProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.serverCrash, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            context.l10n.nlLoadFailed,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              provider.error!,
              style: TextStyle(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => provider.loadNotifications(refresh: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AislBrand.navy,
              foregroundColor: Colors.white,
            ),
            child: Text(context.l10n.commonRetry),
          ),
        ],
      ),
    );
  }

  /// Xoá tất cả thông báo (`DELETE /api/notifications/all`) sau khi xác nhận.
  Future<void> _confirmDeleteAll(NotificationProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.nlDeleteAllQuestion),
        content: Text(
          context.l10n.nlDeleteAllBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.nlDeleteAll, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final error = await provider.deleteAllNotifications();
    if (!mounted) return;
    _showSnack(error ?? context.l10n.nlDeletedAll, isError: error != null);
  }

  void _showSnack(String message, {bool isError = false}) {
    SmartDialog.showToast(message);
  }

  /// Vuốt sang trái để xoá một thông báo (`DELETE /api/notifications/{id}`).
  /// Dòng biến mất ngay; server báo lỗi thì dòng quay lại kèm thông báo lỗi.
  Widget _buildDismissibleItem(NotificationModel notification) {
    return Dismissible(
      key: ValueKey('notification-${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red.shade600,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.trash2, color: Colors.white, size: 20),
            SizedBox(width: 6),
            Text(
              context.l10n.commonDelete,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      onDismissed: (_) async {
        final error = await context
            .read<NotificationProvider>()
            .deleteNotification(notification.id);
        if (!mounted) return;
        if (error != null) _showSnack(error, isError: true);
      },
      child: _buildNotificationItem(notification),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final bool isUnread = !notification.isRead;
    return InkWell(
      onTap: () => _handleNotificationTap(notification),
      child: Container(
        color: isUnread ? const Color(0xFFEFF6FF) : Colors.white,
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUnread
                    ? AislBrand.navy.withValues(alpha: 0.12)
                    : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForType(notification.dataPayload?.actionType),
                color: isUnread ? AislBrand.navy : Colors.grey.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: isUnread
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 15,
                            color: isUnread
                                ? Colors.black87
                                : Colors.grey.shade800,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: const BoxDecoration(
                            color: AislBrand.cyan,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 14,
                      color: isUnread ? Colors.black87 : Colors.grey.shade600,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Giờ cụ thể trước, khoảng cách tương đối sau: "3 giờ trước"
                  // một mình không cho biết thông báo tới lúc nào.
                  Text(
                    '${formatDateTimeVn(notification.createdAt)} · '
                    '${_formatTimeAgo(notification.createdAt)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String? actionType) {
    if (actionType == null) return LucideIcons.bell;
    final normalized = actionType.trim().toUpperCase().replaceAll('.', '_');
    switch (normalized) {
      case 'DRONE_ORDER_CREATED':
        return LucideIcons.drone;
      case 'OPEN_ORDER_DETAIL':
        return LucideIcons.package;
      case 'ORDER_STATUS_CHANGED':
      case 'DRONE_DELIVERY_STATUS_CHANGED':
      case 'DELIVERY_STATUS_CHANGED':
        return LucideIcons.truck; // trạng thái giao hàng (drone)
      case 'OPEN_PROMOTION_TAB':
        return LucideIcons.tag;
      case 'LOCKER_REPORT_ROUTED':
      case 'LOCKER_BOX_FAULT':
        return LucideIcons.alertTriangle;
      case 'LOCKER_REPORT_ASSIGNED':
      case 'DRONE_REPORT_ASSIGNED':
        return LucideIcons.clipboardCheck;
      case 'LOCKER_SCHEDULE_DUE':
      case 'DRONE_SCHEDULE_DUE':
      case 'MAINTENANCE_SCHEDULE':
        return LucideIcons.calendarClock;
      case 'DRONE_PARCEL_RECOVERY_ASSIGNED':
        return LucideIcons.packageSearch;
      case 'LOCKER_REPORT_RATED':
      case 'LOCKER_REPORT_RATING':
        return LucideIcons.star;
      case 'IOT_DEVICE_STATUS_CHANGED':
        return LucideIcons.cpu;
      default:
        return LucideIcons.bell;
    }
  }

  String _formatTimeAgo(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    // Đồng hồ máy chậm hơn server vài giây thì diff âm — vẫn là "vừa xong".
    if (diff.inMinutes < 1) return L10n.current.nlJustNow;
    if (diff.inHours < 1) return L10n.current.nlMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return L10n.current.nlHoursAgo(diff.inHours);
    if (diff.inDays < 30) return L10n.current.nlDaysAgo(diff.inDays);
    return '${time.day}/${time.month}/${time.year}';
  }
}
