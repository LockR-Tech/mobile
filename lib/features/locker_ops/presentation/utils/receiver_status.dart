import 'package:flutter/material.dart';

import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/counter_pickup_page.dart';

/// F2-G20 — màu của đơn nhận đã quá hạn và chuyển về quầy: hổ phách, khác xanh lá "Đã nhận hàng"
/// và đỏ "Quá hạn" (hàng còn trong ô).
const Color receiverStorageColor = Color(0xFFD97706);

/// Nhãn trạng thái đơn nhận đang lưu kho theo giai đoạn (`storageStage`); null khi đơn không ở quầy.
String? receiverStorageLabel(ReceiverOrder order) {
  if (!order.isInStorage) return null;
  return switch (CounterPickupStage.parse(order.storageStage)) {
    CounterPickupStage.awaitingRetrieval => L10n.current.recvStorageStageAwaiting,
    CounterPickupStage.inTransit => L10n.current.recvStorageStageInTransit,
    CounterPickupStage.atCounter => L10n.current.recvStorageStageAtCounter,
  };
}

/// Một câu cho thẻ đơn: hàng đang ở đâu trên đường về quầy, người nhận cần làm gì.
String receiverStorageCardText(ReceiverOrder order) =>
    switch (CounterPickupStage.parse(order.storageStage)) {
      CounterPickupStage.awaitingRetrieval => L10n.current.recvStorageCardAwaiting,
      CounterPickupStage.inTransit => L10n.current.recvStorageCardInTransit,
      CounterPickupStage.atCounter => L10n.current.recvStorageCardAtCounter,
    };
