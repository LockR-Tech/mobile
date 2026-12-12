import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/shared/widgets/controller_disposer.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// "Đánh giá" trong chi tiết đơn (chỉ cho đơn hoàn tất). Lỗi tải không chặn chi tiết đơn.
class OrderFeedbackSection extends StatefulWidget {
  const OrderFeedbackSection({
    super.key,
    required this.orderId,
    required this.status,
    this.service,
  });

  final int orderId;
  final String status;
  final LockerOpsService? service;

  static bool appliesTo(String status) {
    return status.toUpperCase() == 'COMPLETED';
  }

  @override
  State<OrderFeedbackSection> createState() => _OrderFeedbackSectionState();
}

class _OrderFeedbackSectionState extends State<OrderFeedbackSection> {
  late final LockerOpsService _service = widget.service ?? LockerOpsService();
  Map<String, dynamic>? _rating;
  bool _loading = true;
  bool _unavailable = false;
  String? _error;
  StreamSubscription<AppEvent>? _eventSub;

  bool get _canRate => widget.status.toUpperCase() == 'COMPLETED';

  @override
  void initState() {
    super.initState();
    _load();
    // Admin trả lời đánh giá của đơn này (tin đơn `FEEDBACK_REPLY`), hoặc
    // socket nối lại / app mở lại từ nền ⇒ tải lại ngầm.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted || !_canRate) return;
      final same = event is OrderChangedEvent &&
          event.orderId == '${widget.orderId}';
      if (same || event is RealtimeResyncEvent) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  /// [silent]: làm mới ngầm — không hiện vòng tải, lỗi giữ đánh giá đang hiện.
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    Map<String, dynamic>? rating;
    var unavailable = false;
    String? error;
    if (_canRate) {
      try {
        rating = await _service.orderRating(widget.orderId);
      } catch (e) {
        if (LockerOpsService.isEndpointUnavailable(e)) {
          unavailable = true;
        } else {
          error = LockerOpsService.errorMessage(e);
        }
      }
    }
    if (!mounted) return;
    if (silent && (error != null || unavailable)) return;
    setState(() {
      _rating = rating;
      _unavailable = unavailable;
      _error = error;
      _loading = false;
    });
  }

  void _snack(String msg) {
    if (!mounted) return;
    SmartDialog.showToast(msg);
  }

  Future<void> _rate() async {
    final current = _rating;
    var stars = (current?['rating'] as num?)?.toInt() ?? 5;
    final commentCtrl = TextEditingController(
      text: current?['comment']?.toString() ?? '',
    );
    var sending = false;
    String? error;
    final done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ControllerDisposer(
        controllers: [commentCtrl],
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(context.l10n.fbRateOrder),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '$i sao',
                        onPressed: sending
                            ? null
                            : () => setLocal(() => stars = i),
                        icon: Icon(
                          i <= stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 30,
                        ),
                      ),
                  ],
                ),
                TextField(
                  controller: commentCtrl,
                  enabled: !sending,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hint: OptionalText(
                      context.l10n.fbRateHint,
                      style: TextStyle(color: Theme.of(context).hintColor),
                    ),
                  ),
                ),
                if (error != null)
                  Text(
                    error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFDC2626),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: sending ? null : () => Navigator.pop(ctx, false),
                child: Text(context.l10n.commonCancel),
              ),
              FilledButton(
                onPressed: sending
                    ? null
                    : () async {
                        setLocal(() {
                          sending = true;
                          error = null;
                        });
                        try {
                          await _service.rateOrder(
                            widget.orderId,
                            stars,
                            comment: commentCtrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          setLocal(() {
                            sending = false;
                            error = LockerOpsService.isEndpointUnavailable(e)
                                ? context.l10n.fbRateNotSupported
                                : LockerOpsService.errorMessage(e);
                          });
                        }
                      },
                child: Text(sending ? context.l10n.commonSending : context.l10n.urdSendRating),
              ),
            ],
          ),
        ),
      ),
    );
    if (done == true) {
      _snack(L10n.current.fbThanks);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rating = _rating;
    final stars = (rating?['rating'] as num?)?.toInt() ?? 0;
    final comment = rating?['comment']?.toString().trim();
    final reply = rating?['adminReply']?.toString().trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: opsBorder),
        const SizedBox(height: 12),
        OpsSectionLabel(
          context.l10n.fbRateOrder,
          icon: LucideIcons.messageSquare,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else ...[
          if (_canRate && rating != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: opsSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: opsBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(
                          i <= stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 20,
                          color: const Color(0xFFF59E0B),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: _rate,
                        child: Text(context.l10n.fbEditRating),
                      ),
                    ],
                  ),
                  if (comment != null && comment.isNotEmpty)
                    Text(
                      comment,
                      style: const TextStyle(fontSize: 13, color: opsDark),
                    ),
                  if (reply != null && reply.isNotEmpty)
                    _AdminReply(text: reply, repliedAt: rating['repliedAt']),
                ],
              ),
            )
          else if (_canRate && !_unavailable)
            OpsSheetAction(
              label: context.l10n.fbRateOrder,
              icon: LucideIcons.star,
              onTap: _rate,
            ),
          if (_unavailable)
            Text(
              context.l10n.fbNotSupported,
              style: TextStyle(fontSize: 12, color: opsMutedText),
            )
          else if (_error != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
                TextButton(onPressed: _load, child: Text(context.l10n.commonRetry)),
              ],
            ),
        ],
      ],
    );
  }
}

/// Câu trả lời của Lock.R cho đánh giá (admin gửi ở /admin/feedback) — khách xem lại
/// ngay trong đơn, không chỉ qua thông báo.
class _AdminReply extends StatelessWidget {
  const _AdminReply({required this.text, this.repliedAt});

  final String text;
  final dynamic repliedAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('order-feedback-admin-reply'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.messageSquareReply, size: 15, color: opsPrimary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.l10n.fbAdminReply,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: opsPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13, color: opsDark)),
          if (repliedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              context.l10n.fbRepliedAt(fmtDateTime(repliedAt)),
              style: const TextStyle(fontSize: 11.5, color: opsMutedText),
            ),
          ],
        ],
      ),
    );
  }
}
