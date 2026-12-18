import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/locker_maps.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/receiver_status.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/shared/widgets/app_lottie.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

/// Mở ô của một đơn mình là người nhận / người lấy hộ: bảng mở ô thử Bluetooth thật trước
/// (mã theo đơn ghi thẳng cho Pi); hoặc quét tem QR trên tủ rồi gọi
/// `POST /api/iot/unlock-with-code` bằng mã lấy hàng (chỉ báo "đã mở" khi server trả `accepted`).
///
/// Trả `true` khi ô đã mở. Mở qua Bluetooth thì server cập nhật đơn sau khi tủ báo về, nên
/// ~2 s sau còn phát [OrderChangedEvent] để các màn làm mới lần nữa.
Future<bool> openReceiverOrderBox(
  BuildContext context, {
  required LockerOpsService service,
  required ReceiverOrder order,
  BleOpener? bleOpener,
}) async {
  void snack(String msg) => SmartDialog.showToast(msg);

  final lockerId = order.lockerId;
  final pin = order.pickupPin;
  if (!order.canUnlockWithCode || lockerId == null || pin == null) {
    snack(L10n.current.recvNoCodeYet);
    return false;
  }

  final action = await OrderOpenSheet.show(
    context,
    orderId: order.id,
    qrToken: order.qrToken,
    service: service,
    opener: bleOpener,
    lockerName: order.lockerName ?? L10n.current.ordLockrLocker,
    lockerCode: order.lockerCode ?? '',
    lockerId: lockerId,
    boxLabel: order.boxLabel,
    pin: pin,
  );
  if (action == null) return false;
  if (action.method == OrderOpenMethod.bluetooth) {
    snack(L10n.current.recvBoxOpenedPickup(order.boxLabel));
    await OrderBleOpen.refreshAfterOpen(orderId: order.id);
    return true;
  }

  snack(L10n.current.ordSendingOpenCommand(order.boxLabel));
  try {
    final res = await service.unlockWithCode(lockerId, pin);
    final accepted = res['accepted'] == true;
    final msg = res['message']?.toString();
    snack(
      accepted
          ? L10n.current.recvBoxOpenedPickup(order.boxLabel)
          : L10n.current.ordBoxOpenFailed(
              order.boxLabel,
              msg != null && msg.isNotEmpty ? ': $msg' : '',
            ),
    );
    return accepted;
  } catch (e) {
    snack(
      LockerOpsService.isEndpointUnavailable(e)
          ? L10n.current.recvOpenByCodeNotSupported
          : LockerOpsService.errorMessage(e),
    );
    return false;
  }
}

/// Chỉ đường (trong app) tới tủ của đơn bằng toạ độ/địa chỉ server trả về.
void openReceiverOrderDirections(BuildContext context, ReceiverOrder order) {
  final opened = openLockerDirections(
    context,
    latitude: order.lockerLatitude,
    longitude: order.lockerLongitude,
    address: order.lockerAddress,
    title: order.lockerName ?? order.lockerCode,
  );
  if (!opened) SmartDialog.showToast(L10n.current.ordLockerNoLocation);
}

/// Thẻ một đơn phía người nhận: đồng bộ phong cách với _OrderCard của "Đơn của tôi",
/// có minh hoạ 3D Lottie, tinh gọn thông tin và bo góc chuẩn Customer Design System.
class ReceiverOrderCard extends StatelessWidget {
  const ReceiverOrderCard({
    super.key,
    required this.order,
    required this.onUnlock,
    required this.onDirections,
    this.onTap,
    this.tourFirst = false,
    this.incidentBanner,
  });

  /// Thẻ đầu danh sách "Hàng chờ nhận": gắn neo hướng dẫn trên màn hình (F3-G13).
  final bool tourFirst;

  /// Dải phiếu sự cố của đơn (F1-G31: phiếu drone INC-…), nằm cuối thẻ như trên thẻ "Đơn của tôi".
  final Widget? incidentBanner;

  final ReceiverOrder order;
  final VoidCallback onUnlock;
  final VoidCallback onDirections;

  /// Chạm thẻ ⇒ mở chi tiết đơn.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // F2-G20 — đơn quá hạn đã chuyển về quầy (EXPIRED) KHÔNG phải đơn đã nhận: người nhận vẫn phải tới quầy.
    // Trước đây gộp chung với đơn hoàn tất nên hiện nhầm "Đã nhận hàng" màu xanh.
    final inStorage = order.isInStorage;
    final isDone = order.isExpiredOrClosed && !inStorage;
    final overdue = order.overdue && !order.isExpiredOrClosed;
    final isNew = order.isNew();
    final isAwaiting = !isDone && !order.delegated && order.isActive;
    final isDark = context.isDark;
    final status = (order.type == 'DRONE_DELIVERY' &&
            (order.deliveryStage ?? '').isNotEmpty)
        ? order.deliveryStage
        : order.status;
    final sColor = statusColor(status);
    final isDrone = order.type == 'DRONE_DELIVERY';
    final lockerTitle = (order.lockerName ?? '').trim().isNotEmpty
        ? order.lockerName!.trim()
        : ((order.lockerCode ?? '').trim().isNotEmpty
            ? context.l10n.recvLockerWithCode('${order.lockerCode}')
            : L10n.current.ordLockrLocker);
    final cardColor = inStorage
        ? (isDark
            ? Color.alphaBlend(
                receiverStorageColor.withValues(alpha: 0.12),
                context.cardBg,
              )
            : const Color(0xFFFFFBEB))
        : overdue
        ? (isDark
            ? Color.alphaBlend(
                const Color(0xFFDC2626).withValues(alpha: 0.12),
                context.cardBg,
              )
            : const Color(0xFFFFF5F5))
        : isNew
            ? (isDark
                ? Color.alphaBlend(
                    const Color(0xFFF59E0B).withValues(alpha: 0.10),
                    context.cardBg,
                  )
                : const Color(0xFFFFFDF5))
            : isAwaiting
                ? (isDark
                    ? Color.alphaBlend(
                        const Color(0xFF0284C7).withValues(alpha: 0.10),
                        context.cardBg,
                      )
                    : const Color(0xFFF0F9FF))
                : context.cardBg;
    final borderColor = inStorage
        ? (isDark
            ? receiverStorageColor.withValues(alpha: 0.55)
            : const Color(0xFFFCD34D))
        : overdue
        ? const Color(0xFFFCA5A5)
        : isNew
            ? (isDark
                ? const Color(0xFFF59E0B).withValues(alpha: 0.55)
                : const Color(0xFFFDE68A))
            : isAwaiting
                ? (isDark
                    ? const Color(0xFF38BDF8).withValues(alpha: 0.45)
                    : const Color(0xFF7DD3FC))
                : context.borderColor.withValues(alpha: 0.65);
    final borderWidth =
        (overdue || isNew || inStorage) ? 1.4 : (isAwaiting ? 1.2 : 1.0);
    final badgeColor = inStorage
        ? receiverStorageColor
        : order.isCompleted
            ? const Color(0xFF16A34A)
            : isDone
                ? statusColor(status)
                : overdue
                    ? const Color(0xFFDC2626)
                    : sColor;

    return Material(
      color: cardColor,
      elevation: (overdue || isNew) ? 2.0 : ((isAwaiting || inStorage) ? 1.0 : 0.0),
      shadowColor: inStorage
          ? receiverStorageColor.withValues(alpha: 0.16)
          : overdue
          ? const Color(0xFFDC2626).withValues(alpha: 0.18)
          : isNew
              ? const Color(0xFFF59E0B).withValues(alpha: 0.18)
              : isAwaiting
                  ? const Color(0xFF0284C7).withValues(alpha: 0.12)
                  : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.antiAlias,
              children: [
                // 3D Lottie asset in bottom-right corner (compact, elegant, non-obtrusive)
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: IgnorePointer(
                    child: SizedBox(
                      width: isDrone ? 122 : 112,
                      height: isDrone ? 112 : 104,
                      child: AppLottie(
                        isDrone
                            ? AppLottieAssets.airplaneBox
                            : AppLottieAssets.box,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Code + Status Badge Row
                      _tour(
                        'head',
                        Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    order.displayCode,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimary,
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isNew)
                                  const OpsNewBadge(
                                    margin: EdgeInsets.only(left: 6),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              receiverStorageLabel(order) ?? statusLabel(status),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Sender label / Service type + Deadline
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if ((order.senderName ?? '').isNotEmpty) ...[
                            Text(
                              context.l10n.recvSenderColon,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              order.senderName!,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ] else
                            Text(
                              isDrone
                                  ? context.l10n.recvDroneDelivery
                                  : context.l10n.recvIncomingParcel,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          if (order.pickupDeadline != null) ...[
                            Text(
                              '•',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textMuted,
                              ),
                            ),
                            Text(
                              context.l10n.ordPickupDeadlineValue(fmtDateTime(order.pickupDeadline)),
                              style: TextStyle(
                                fontSize: 12,
                                color: overdue
                                    ? const Color(0xFFDC2626)
                                    : context.textMuted,
                                fontWeight: overdue
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Route: Tủ and Ô
                      Padding(
                        padding: const EdgeInsets.only(right: 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _RouteRow(
                              isOrigin: true,
                              text: lockerTitle,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 7.25,
                                top: 2,
                                bottom: 2,
                              ),
                              child: Container(
                                width: 1.5,
                                height: 10,
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            _RouteRow(
                              isOrigin: false,
                              text: order.boxNumber != null
                                  ? context.l10n.boxNumberLabel('${order.boxNumber}')
                                  : context.l10n.recvStorageBox,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (order.delegated)
                        OpsBanner(
                          tone: OpsBannerTone.info,
                          icon: LucideIcons.userCheck,
                          text:
                              context.l10n.recvCodeMovedShort,
                        )
                      else if (order.isActive && (order.pickupPin ?? '').isNotEmpty) ...[
                        Center(
                          child: _tour(
                            'pin',
                            AccessCredentials(
                            pin: order.pickupPin,
                            qrToken: order.qrToken,
                            caption: context.l10n.recvCredCaptionShort,
                            showSuccessAnimation: false,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ] else if (inStorage) ...[
                        OpsBanner(
                          tone: OpsBannerTone.warning,
                          icon: LucideIcons.store,
                          text: order.storageFeeUnpaid
                              ? '${receiverStorageCardText(order)}\n${context.l10n.recvStorageCardFeeUnpaid}'
                              : receiverStorageCardText(order),
                        ),
                        const SizedBox(height: 10),
                      ] else if (!order.isFinished) ...[
                        OpsBanner(
                          tone: OpsBannerTone.info,
                          icon: LucideIcons.hourglass,
                          text:
                              context.l10n.recvNotReady,
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Bottom action row: Status text or PIN preview + Action Button
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (order.isCompleted)
                            Text(
                              context.l10n.recvReceived,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF16A34A),
                              ),
                            )
                          else if (inStorage)
                            Text(
                              context.l10n.recvNotReceivedYet,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: receiverStorageColor,
                              ),
                            )
                          else if (isDone)
                            Text(
                              order.isCancelled
                                  ? context.l10n.recvCancelledShort
                                  : statusLabel(status),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.textMuted,
                              ),
                            )
                          else if (order.delegated)
                            Text(
                              context.l10n.recvDelegated,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.textMuted,
                              ),
                            ),

                          // Action button pill
                          Builder(
                            builder: (ctx) {
                              final String actionLabel;
                              final Color? actionBgColor;
                              final Color actionTextColor;
                              final BorderSide actionBorderSide;

                              if (inStorage) {
                                // Chạm ⇒ chi tiết đơn: trả phí lưu kho, xem quầy và chỉ đường.
                                actionLabel = order.storageFeeUnpaid
                                    ? context.l10n.ordPayStorageFeeShort
                                    : context.l10n.ordPickupAtCounter;
                                actionBgColor =
                                    receiverStorageColor.withValues(alpha: 0.12);
                                actionTextColor = const Color(0xFFB45309);
                                actionBorderSide = const BorderSide(
                                  color: receiverStorageColor,
                                  width: 1.4,
                                );
                              } else if (order.canUnlockWithCode) {
                                actionLabel = context.l10n.recvOpenBoxPickup(order.boxLabel);
                                actionBgColor = const Color(0xFF0284C7)
                                    .withValues(alpha: 0.12);
                                actionTextColor = const Color(0xFF0284C7);
                                actionBorderSide = const BorderSide(
                                  color: Color(0xFF0284C7),
                                  width: 1.4,
                                );
                              } else {
                                actionLabel = context.l10n.commonDetails;
                                actionBgColor = null;
                                actionTextColor = context.textPrimary;
                                actionBorderSide = BorderSide(
                                  color: context.borderColor,
                                  width: 1.5,
                                );
                              }

                              return _tour(
                                'action',
                                GestureDetector(
                                onTap: () {
                                  if (order.canUnlockWithCode) {
                                    onUnlock();
                                  } else if (onTap != null) {
                                    onTap!();
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: actionBgColor,
                                    border: Border.fromBorderSide(
                                      actionBorderSide,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    actionLabel,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: actionTextColor,
                                    ),
                                  ),
                                ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Overdue banner (if any)
            if (overdue)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: const Color(0xFFFEF2F2),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.triangleAlert,
                      size: 13,
                      color: Color(0xFFDC2626),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.l10n.recvOverdueHurry,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Delegated notice banner (if delegated)
            if (order.delegated)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: const Color(0xFFF0F9FF),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.userCheck,
                      size: 13,
                      color: Color(0xFF0284C7),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.l10n.recvCodeTransferred,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0369A1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (incidentBanner != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: incidentBanner,
              ),
          ],
        ),
      ),
    );
  }
}

extension on ReceiverOrderCard {
  /// Neo hướng dẫn chỉ gắn trên thẻ đầu danh sách (mã neo viết rõ để kiểm được bằng grep).
  Widget _tour(String part, Widget child) {
    if (!tourFirst) return child;
    return switch (part) {
      'head' => TourAnchor('recv-card-head', child: child),
      'pin' => TourAnchor('recv-card-pin', child: child),
      _ => TourAnchor('recv-card-action', child: child),
    };
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.isOrigin, required this.text});
  final bool isOrigin;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: isOrigin ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isOrigin ? null : BorderRadius.circular(4),
              border: Border.all(
                color: isOrigin
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF0F172A),
                width: 2,
              ),
            ),
            child: isOrigin
                ? null
                : Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
