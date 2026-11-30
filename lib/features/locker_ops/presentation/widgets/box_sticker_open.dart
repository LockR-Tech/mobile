import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/domain/locker_box_qr.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_ble_open.dart';

/// Quét tem dán trên ô bằng máy quét ở trang chủ: tìm đơn của khách ở đúng ô đó, hỏi lại rồi mở từ xa — cùng
/// API với "Quét mã QR" trong bảng "Mở ô" của đơn. Quét nhầm ô / không có đơn thì nói rõ, không mở ô nào.
///
/// Trả `true` khi ô đã mở.
Future<bool> openBoxFromSticker(
  BuildContext context,
  LockerBoxQr qr, {
  LockerOpsService? service,
}) async {
  final api = service ?? LockerOpsService();
  final scanned = _boxLabel(qr.boxNumber);

  SmartDialog.showLoading<void>(msg: context.l10n.boxStickerChecking);
  final _Lookup found;
  try {
    found = await _lookup(api, qr);
  } catch (e) {
    SmartDialog.dismiss<void>(status: SmartStatus.loading);
    if (context.mounted) {
      await _notice(
        context,
        context.l10n.qrNotOpened,
        LockerOpsService.errorMessage(e),
      );
    }
    return false;
  }
  SmartDialog.dismiss<void>(status: SmartStatus.loading);
  if (!context.mounted) return false;

  final order = found.match.order;
  if (order == null) {
    final elsewhere = found.match.sameLocker != null;
    await _notice(
      context,
      context.l10n.qrNotOpened,
      elsewhere
          ? context.l10n.boxStickerOtherBox(
              _otherBoxLabel(found.otherBoxNumber),
              scanned,
            )
          : context.l10n.boxStickerNoOrder(scanned, found.lockerName),
      viewOrders: elsewhere,
    );
    return false;
  }
  final pin = order.pin;
  if (pin == null) {
    await _notice(
      context,
      context.l10n.qrNotOpened,
      context.l10n.ordNoBoxPinInfo,
      viewOrders: true,
    );
    return false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final where = ctx.l10n.boxStickerOrderAt(order.code, found.lockerName);
      final note = switch (order.purpose) {
        BoxStickerPurpose.drop => ctx.l10n.boxStickerDropNote,
        BoxStickerPurpose.rentalAccess => ctx.l10n.boxStickerRentalNote,
        BoxStickerPurpose.pickup => ctx.l10n.boxStickerPickupNote,
      };
      return AlertDialog(
        title: Text(ctx.l10n.boxStickerOpenQuestion(scanned)),
        content: Text('$where\n\n$note'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('box-sticker-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.boxStickerOpenAction),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return false;

  SmartDialog.showLoading<void>(msg: context.l10n.qrSendingOpen);
  var ok = false;
  String? reason;
  try {
    final res = order.isReceiver
        ? await api.unlockWithCode(qr.lockerId, pin)
        : await api.unlock(qr.lockerId, qr.boxId, pin);
    ok = res['accepted'] == true;
    reason = res['message']?.toString();
  } catch (e) {
    reason = LockerOpsService.errorMessage(e);
  }
  SmartDialog.dismiss<void>(status: SmartStatus.loading);
  if (ok) await OrderBleOpen.refreshAfterOpen(orderId: order.orderId);
  if (!context.mounted) return ok;

  final String message;
  if (ok) {
    message = order.purpose == BoxStickerPurpose.drop
        ? context.l10n.boxStickerDropNext
        : context.l10n.ordBoxOpened(scanned);
  } else {
    message = reason == null || reason.isEmpty
        ? context.l10n.sendBoxOpenFailed
        : reason;
  }
  await _notice(
    context,
    ok ? context.l10n.boxStickerOpened(scanned) : context.l10n.qrNotOpened,
    message,
    viewOrders: true,
  );
  return ok;
}

class _Lookup {
  const _Lookup(this.match, this.lockerName, this.otherBoxNumber);

  final BoxStickerMatch match;
  final String lockerName;
  final int? otherBoxNumber;
}

Future<_Lookup> _lookup(LockerOpsService api, LockerBoxQr qr) async {
  Object? incomingError;
  final results = await Future.wait([
    api.myOrders(),
    api.incomingOrders(activeOnly: true).catchError((Object e) {
      incomingError = e;
      return const <Map<String, dynamic>>[];
    }),
  ]);
  final match = matchBoxSticker(
    qr,
    myOrders: results[0],
    incoming: ReceiverOrder.listFrom(results[1]),
  );
  // Thiếu danh sách hàng chờ nhận thì chưa đủ căn cứ để nói "không có đơn".
  if (match.order == null && incomingError != null) throw incomingError!;
  final name =
      await _lockerNameOf(api, qr.lockerId) ??
      qr.lockerCode ??
      L10n.current.ordLockrLocker;
  final other = match.order == null ? match.sameLocker : null;
  final otherNumber = other == null
      ? null
      : other.boxNumber ?? await _boxNumberOf(api, qr.lockerId, other.boxId);
  return _Lookup(match, name, otherNumber);
}

String _boxLabel(int? number) => number == null
    ? L10n.current.boxThisLower
    : L10n.current.boxNumberLower(number);

String _otherBoxLabel(int? number) => number == null
    ? L10n.current.boxStickerAnotherBox
    : L10n.current.boxNumberLower(number);

/// Tên tủ chỉ để hiển thị — không tra được thì dùng mã in trên tem.
Future<String?> _lockerNameOf(LockerOpsService api, int lockerId) async {
  try {
    final name = (await api.locker(lockerId))['name']?.toString().trim();
    return name == null || name.isEmpty ? null : name;
  } catch (_) {
    return null;
  }
}

Future<int?> _boxNumberOf(LockerOpsService api, int lockerId, int boxId) async {
  try {
    final cells = (await api.layout(lockerId))['cells'];
    if (cells is! List) return null;
    for (final c in cells.whereType<Map<String, dynamic>>()) {
      final number = c['boxNumber'];
      if (c['id'] == boxId && number is num) return number.toInt();
    }
  } catch (_) {
    // Chỉ để hiển thị số ô — thiếu thì nói "ô khác".
  }
  return null;
}

Future<void> _notice(
  BuildContext context,
  String title,
  String message, {
  bool viewOrders = false,
}) async {
  final goOrders = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        if (viewOrders)
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.boxStickerViewOrders),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l10n.commonGotIt),
        ),
      ],
    ),
  );
  if (goOrders == true && context.mounted) context.go(AppRouter.orders);
}
