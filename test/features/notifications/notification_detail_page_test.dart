import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/drone_tech_history.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/notification_model.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/pages/notification_detail_page.dart';

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  testWidgets(
    'NotificationDetailPage renders full untruncated title and long message body',
    (tester) async {
      final longBody = List.generate(
        8,
        (i) => 'Dòng nội dung chi tiết số ${i + 1} của thông báo hệ thống dài.',
      ).join('\n');
      final notification = NotificationModel(
        id: '99',
        title: 'Thông báo quan trọng từ quản trị viên',
        body: longBody,
        isRead: true,
        createdAt: DateTime(2026, 12, 7, 15, 30),
        dataPayload: null,
      );

      await tester.pumpWidget(_wrap(NotificationDetailPage(notification: notification)));
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết thông báo'), findsOneWidget);
      expect(find.text('Thông báo quan trọng từ quản trị viên'), findsOneWidget);
      expect(find.textContaining('Dòng nội dung chi tiết số 8'), findsOneWidget);
    },
  );

  testWidgets(
    'DroneOrderHistoryTab lists active & finished orders, filters by status, and opens detail',
    (tester) async {
      int? openedOrderId;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: DroneOrderHistoryTab(
              myUserId: '99',
              activeOrders: const [
                {
                  'orderId': 501,
                  'orderCode': 'ORD-501',
                  'status': 'IN_PROGRESS',
                  'droneCode': 'LR-DRN-01',
                  'assignedByUserId': 99,
                  'sourceLocker': {'name': 'Tủ A'},
                  'destinationLocker': {'name': 'Tủ B'},
                },
              ],
              load: (page) async => {
                'content': [
                  {
                    'orderId': 401,
                    'orderCode': 'ORD-401',
                    'status': 'COMPLETED',
                    'droneCode': 'LR-DRN-02',
                    'sourceLocker': {'name': 'Tủ FPT'},
                    'destinationLocker': {'name': 'Tủ Vincom'},
                    'completedAt': '2026-12-06T10:00:00Z',
                  },
                  {
                    'orderId': 402,
                    'orderCode': 'ORD-402',
                    'status': 'CANCELED',
                    'droneCode': 'LR-DRN-03',
                    'sourceLocker': {'name': 'Tủ C'},
                    'destinationLocker': {'name': 'Tủ D'},
                    'cancelReason': 'Khách huỷ đơn',
                  },
                ],
                'totalPages': 1,
                'totalElements': 2,
              },
              onOpenOrder: (id) => openedOrderId = id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ORD-501'), findsOneWidget);
      expect(find.text('ORD-401'), findsOneWidget);
      expect(find.text('ORD-402'), findsOneWidget);

      // Lọc theo Hoàn tất
      await tester.tap(find.byKey(const ValueKey('drone-history-filter-COMPLETED')));
      await tester.pumpAndSettle();
      expect(find.text('ORD-401'), findsOneWidget);
      expect(find.text('ORD-501'), findsNothing);
      expect(find.text('ORD-402'), findsNothing);

      // Bấm vào đơn để mở chi tiết
      await tester.tap(find.byKey(const ValueKey('drone-history-order-401')));
      await tester.pumpAndSettle();
      expect(openedOrderId, 401);
    },
  );
}
