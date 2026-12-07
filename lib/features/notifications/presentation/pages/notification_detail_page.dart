import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/notification_deep_link.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/notification_model.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';

/// Trang chi tiết thông báo đầy đủ cho những thông báo không liên kết tới màn hình cụ thể.
class NotificationDetailPage extends StatelessWidget {
  const NotificationDetailPage({
    super.key,
    required this.notification,
    this.icon,
  });

  final NotificationModel notification;
  final IconData? icon;

  bool get _isRefundRelated {
    final action = (notification.dataPayload?.actionType ?? '').toUpperCase();
    final refType =
        (notification.dataPayload?.referenceType ?? '').toUpperCase();
    return action.contains('REFUND') ||
        refType == 'REFUND' ||
        action == 'BANK_ACCOUNT_REQUIRED';
  }

  String _categoryLabel(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final raw = (notification.dataPayload?.actionType ??
            notification.dataPayload?.referenceType ??
            '')
        .trim()
        .toUpperCase()
        .replaceAll('.', '_');
    if (raw.contains('SCHEDULE')) {
      return isEn ? 'Maintenance Schedule' : 'Lịch bảo trì';
    }
    if (raw.contains('REPORT')) {
      return isEn ? 'Incident Report' : 'Phiếu sự cố';
    }
    if (raw.contains('DRONE')) {
      return isEn ? 'Drone Operations' : 'Vận hành Drone';
    }
    if (raw.contains('ORDER') || raw.contains('DELIVERY')) {
      return isEn ? 'Order Update' : 'Cập nhật đơn hàng';
    }
    if (raw.contains('REFUND') || raw.contains('PAYMENT')) {
      return isEn ? 'Payment & Refund' : 'Thanh toán & Hoàn tiền';
    }
    if (raw.contains('LOYALTY') || raw.contains('PROMOTION')) {
      return isEn ? 'Promotion & Rewards' : 'Ưu đãi & Điểm thưởng';
    }
    return isEn ? 'System Notice' : 'Thông báo hệ thống';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(isEn ? 'Delete notification?' : 'Xoá thông báo?'),
        content: Text(
          isEn
              ? 'This notification will be removed from your inbox.'
              : 'Thông báo này sẽ được xoá khỏi danh sách của bạn.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.l10n.commonDelete,
              style: const TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await context
        .read<NotificationProvider>()
        .deleteNotification(notification.id);
    if (!context.mounted) return;
    if (error != null) {
      SmartDialog.showToast(error);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final refId = notification.dataPayload?.referenceId?.trim();
    final refType = notification.dataPayload?.referenceType?.trim();
    final hasRef = (refId != null && refId.isNotEmpty) ||
        (refType != null && refType.isNotEmpty);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: Column(
        children: [
          BrandHeroHeader(
            art: HeroArt.bell,
            title: isEn ? 'Notification Details' : 'Chi tiết thông báo',
            subtitle: _categoryLabel(context),
            onBack: () => Navigator.of(context).maybePop(),
            trailing: BrandCircleIconButton(
              icon: LucideIcons.trash2,
              iconSize: 18,
              onTap: () => _confirmDelete(context),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Thẻ tiêu đề + phân loại + thời gian
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AislBrand.navy.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                icon ?? LucideIcons.bell,
                                size: 22,
                                color: AislBrand.navy,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: const Color(0xFFBFDBFE),
                                          ),
                                        ),
                                        child: Text(
                                          _categoryLabel(context),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1D4ED8),
                                          ),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            LucideIcons.clock,
                                            size: 13,
                                            color: Colors.grey.shade500,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            formatDateTimeVn(
                                              notification.createdAt,
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SelectableText(
                                    notification.title,
                                    style: const TextStyle(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                        ),
                        Text(
                          isEn ? 'Full message' : 'Nội dung đầy đủ',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          notification.body,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.65,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        if (hasRef) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.info,
                                  size: 15,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    [
                                      if (refType != null &&
                                          refType.isNotEmpty)
                                        refType,
                                      if (refId != null && refId.isNotEmpty)
                                        '#$refId',
                                    ].join(' · '),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (_isRefundRelated) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final parsedId = int.tryParse(
                            notification.dataPayload?.referenceId ?? '',
                          );
                          Navigator.of(context).pop();
                          openNotificationLocation(
                            context,
                            Uri(
                              path: AppRouter.refundRequests,
                              queryParameters: {
                                'tab': '0',
                                if (parsedId != null && parsedId > 0)
                                  'orderId': '$parsedId',
                              },
                            ).toString(),
                          );
                        },
                        icon: const Icon(LucideIcons.rotateCcw, size: 16),
                        label: Text(context.l10n.nlViewRefunds),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AislBrand.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
