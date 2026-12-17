import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/receiver_order_card.dart';

import '../../helpers/test_helpers.dart';

/// F2-G20 — thẻ "Hàng chờ nhận": đơn quá hạn đã chuyển về quầy không được hiện "Đã nhận hàng" màu xanh như
/// đơn đã lấy xong.
Future<void> _pumpCard(WidgetTester tester, Map<String, dynamic> json) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: smartDialogBuilder(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: ReceiverOrderCard(
            order: ReceiverOrder.tryParse(json)!,
            onUnlock: () {},
            onDirections: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

const _base = <String, dynamic>{
  'id': 31,
  'orderCode': 'ORD-20261211-4MF29O',
  'type': 'SEND',
  'senderName': 'Huy Firebase',
  'lockerName': 'Tủ Vạn Hạnh Mall',
  'boxNumber': 11,
};

void main() {
  setUp(useBusinessConfig);

  testWidgets('hàng về quầy, phí chưa trả ⇒ "Chưa nhận hàng" + nút trả phí lưu kho', (tester) async {
    await _pumpCard(tester, {
      ..._base,
      'status': 'EXPIRED',
      'storageStage': 'AWAITING_RETRIEVAL',
      'overdue': true,
      'paymentStatus': 'UNPAID',
    });

    expect(find.text('Đã nhận hàng'), findsNothing);
    expect(find.textContaining('Hàng chưa sẵn sàng'), findsNothing);
    expect(find.text('Chưa nhận hàng'), findsOneWidget);
    expect(find.text('Chờ mang về quầy'), findsOneWidget);
    expect(find.text('Thanh toán phí lưu kho'), findsOneWidget);
    expect(find.textContaining('không cần chờ người gửi'), findsOneWidget);
  });

  testWidgets('hàng đã ở quầy, phí đã trả ⇒ nút "Nhận đồ tại quầy"', (tester) async {
    await _pumpCard(tester, {
      ..._base,
      'status': 'EXPIRED',
      'storageStage': 'IN_STORAGE',
      'paymentStatus': 'PAID',
    });

    expect(find.text('Chờ nhận tại quầy'), findsOneWidget);
    expect(find.text('Nhận đồ tại quầy'), findsOneWidget);
    expect(find.text('Đã nhận hàng'), findsNothing);
  });

  testWidgets('đơn đã lấy xong vẫn là "Đã nhận hàng"; đơn huỷ thì không', (tester) async {
    await _pumpCard(tester, {..._base, 'status': 'COMPLETED'});
    expect(find.text('Đã nhận hàng'), findsOneWidget);

    await _pumpCard(tester, {..._base, 'status': 'CANCELED'});
    expect(find.text('Đã nhận hàng'), findsNothing);
    expect(find.text('Đơn đã huỷ'), findsOneWidget);
  });
}
