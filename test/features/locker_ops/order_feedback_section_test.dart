import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/order_feedback_section.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

import '../../helpers/test_helpers.dart';

class _FakeFeedbackService extends LockerOpsService {
  _FakeFeedbackService(this.rating) : super(dio: createMockDio().dio);

  final Map<String, dynamic>? rating;

  @override
  Future<Map<String, dynamic>?> orderRating(int orderId) async => rating;

  @override
  Future<List<Map<String, dynamic>>> myOrderComplaints() async => const [];
}

Map<String, dynamic> _rating({String? reply, String? repliedAt}) => {
  'id': 10,
  'orderId': 261,
  'rating': 4,
  'comment': 'Ổn, quần áo vẫn được nguyên vẹn',
  'createdAt': '2026-12-07T04:29:09',
  'adminReply': reply,
  'repliedAt': repliedAt,
};

Future<void> _pump(WidgetTester tester, Map<String, dynamic>? rating) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: OrderFeedbackSection(
            orderId: 261,
            status: 'COMPLETED',
            service: _FakeFeedbackService(rating),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // F3-G22: khách xem lại câu trả lời của Lock.R ngay dưới đánh giá trong trang đơn.
  testWidgets('đánh giá đã được trả lời ⇒ hiện khung "Phản hồi từ Lock.R" kèm giờ', (tester) async {
    await _pump(
      tester,
      _rating(reply: 'cảm ơn bạn đã tin tưởng dịch vụ', repliedAt: '2026-12-07T04:34:36'),
    );

    expect(find.text('Ổn, quần áo vẫn được nguyên vẹn'), findsOneWidget);
    expect(find.byKey(const Key('order-feedback-admin-reply')), findsOneWidget);
    expect(find.text('Phản hồi từ Lock.R'), findsOneWidget);
    expect(find.text('cảm ơn bạn đã tin tưởng dịch vụ'), findsOneWidget);
    // Server gửi giờ UTC; app đổi sang giờ máy như mọi mốc giờ khác của đơn.
    expect(find.text('Trả lời lúc ${fmtDateTime('2026-12-07T04:34:36')}'), findsOneWidget);
  });

  testWidgets('chưa trả lời ⇒ không có khung phản hồi', (tester) async {
    await _pump(tester, _rating());

    expect(find.text('Ổn, quần áo vẫn được nguyên vẹn'), findsOneWidget);
    expect(find.byKey(const Key('order-feedback-admin-reply')), findsNothing);
  });

  testWidgets('câu trả lời chỉ có khoảng trắng ⇒ không có khung phản hồi', (tester) async {
    await _pump(tester, _rating(reply: '   ', repliedAt: '2026-12-07T04:34:36'));

    expect(find.byKey(const Key('order-feedback-admin-reply')), findsNothing);
  });
}
