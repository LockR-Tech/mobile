import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/routing/notification_deep_link.dart';
import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/notification_model.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/data_sources/notification_remote_data_source.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/repositories/notification_repository.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';

import '../../helpers/test_helpers.dart';

class _FakeNotificationRepository extends NotificationRepository {
  _FakeNotificationRepository()
    : super(NotificationRemoteDataSource(createMockApiClient().apiClient));

  String? lastRequestedRole;
  String? lastUnreadRole;
  String? lastReadAllRole;
  String? lastDeleteAllRole;

  final List<NotificationModel> serverItems = [
    NotificationModel(
      id: '1',
      title: 'Phiếu sự cố mới cần xử lý',
      body: 'Phiếu RPT-81 tại tủ Locker2309 đang chờ KTV nhận.',
      dataPayload: const NotificationDataPayload(
        actionType: 'locker.report.routed',
        referenceId: '81',
        referenceType: 'LOCKER_REPORT',
      ),
      isRead: false,
      createdAt: DateTime(2026, 12, 5, 15, 17),
    ),
    NotificationModel(
      id: '2',
      title: 'Lịch kiểm tra định kỳ tới hạn',
      body: 'Hôm nay là hạn kiểm tra tủ.',
      dataPayload: const NotificationDataPayload(
        actionType: 'locker.schedule.due',
        referenceId: '12',
        referenceType: 'MAINTENANCE_SCHEDULE',
      ),
      isRead: false,
      createdAt: DateTime(2026, 12, 5, 7, 0),
    ),
    NotificationModel(
      id: '3',
      title: 'Thanh toán thành công',
      body: 'Đơn hàng ORD-20261205-S1F4DG đã được thanh toán thành công',
      dataPayload: const NotificationDataPayload(
        actionType: 'PAYMENT_COMPLETED',
        referenceId: '252',
        referenceType: 'ORDER',
      ),
      isRead: false,
      createdAt: DateTime(2026, 12, 5, 9, 2),
    ),
    NotificationModel(
      id: '4',
      title: 'Báo cáo đã được xử lý xong',
      body: 'Báo cáo lỗi tủ Locker2309 của bạn đã được xử lý xong.',
      dataPayload: const NotificationDataPayload(
        actionType: 'locker.report.resolved',
        referenceId: '81',
        referenceType: 'LOCKER_REPORT',
      ),
      isRead: false,
      createdAt: DateTime(2026, 12, 5, 16, 0),
    ),
  ];

  @override
  Future<NotificationListResponse> getNotifications({
    required int page,
    required int limit,
    String? role,
  }) async {
    lastRequestedRole = role;
    return NotificationListResponse(
      items: serverItems,
      meta: NotificationMeta(
        itemCount: serverItems.length,
        totalItems: serverItems.length,
        itemsPerPage: limit,
        totalPages: 1,
        currentPage: page,
      ),
    );
  }

  @override
  Future<int> getUnreadCount({String? role}) async {
    lastUnreadRole = role;
    final appRole = switch (role) {
      'LOCKER_TECHNICIAN' => AppRole.lockerTechnician,
      'DRONE_TECHNICIAN' => AppRole.droneTechnician,
      'CUSTOMER' => AppRole.customer,
      _ => null,
    };
    if (appRole == null) return serverItems.where((n) => !n.isRead).length;
    return serverItems.where((n) => !n.isRead && n.matchesRole(appRole)).length;
  }

  @override
  Future<void> markAllAsRead({String? role}) async {
    lastReadAllRole = role;
  }

  @override
  Future<void> deleteAllNotifications({String? role}) async {
    lastDeleteAllRole = role;
  }
}

void main() {
  setUp(() {
    mockSecureStorage();
    TokenService.authState.value = true;
  });

  tearDown(() {
    TokenService.authState.value = false;
  });

  test('notificationMatchesRole tách riêng thông báo KTV và Customer', () {
    expect(
      notificationMatchesRole(
        type: 'locker.report.routed',
        referenceType: 'LOCKER_REPORT',
        role: AppRole.lockerTechnician,
      ),
      isTrue,
    );
    expect(
      notificationMatchesRole(
        type: 'locker.report.routed',
        referenceType: 'LOCKER_REPORT',
        role: AppRole.customer,
      ),
      isFalse,
    );
    expect(
      notificationMatchesRole(
        type: 'PAYMENT_COMPLETED',
        referenceType: 'ORDER',
        role: AppRole.customer,
      ),
      isTrue,
    );
    expect(
      notificationMatchesRole(
        type: 'PAYMENT_COMPLETED',
        referenceType: 'ORDER',
        role: AppRole.lockerTechnician,
      ),
      isFalse,
    );
    // Báo cáo lỗi tủ đã xử lý xong gửi cho người báo ⇒ thuộc Customer.
    expect(
      notificationMatchesRole(
        type: 'locker.report.resolved',
        referenceType: 'LOCKER_REPORT',
        role: AppRole.customer,
      ),
      isTrue,
    );
    expect(
      notificationMatchesRole(
        type: 'locker.report.resolved',
        referenceType: 'LOCKER_REPORT',
        role: AppRole.lockerTechnician,
      ),
      isFalse,
    );
  });

  test('F1-G22 — thông báo chặng bay về chỉ thuộc KTV drone', () {
    bool sees(AppRole role) => notificationMatchesRole(
      type: 'DRONE_RETURN_FLIGHT',
      referenceType: 'ORDER',
      role: role,
    );
    expect(sees(AppRole.droneTechnician), isTrue);
    expect(sees(AppRole.customer), isFalse);
    expect(sees(AppRole.lockerTechnician), isFalse);
  });

  test('F1-G23 — bản gửi KTV tủ phụ trách trạm về chỉ thuộc KTV tủ', () {
    bool sees(AppRole role) => notificationMatchesRole(
      type: 'DRONE_RETURN_STATION',
      referenceType: 'ORDER',
      role: role,
    );
    expect(sees(AppRole.lockerTechnician), isTrue);
    expect(sees(AppRole.droneTechnician), isFalse);
    expect(sees(AppRole.customer), isFalse);
  });

  test('NotificationProvider tách danh sách, unreadCount và readAll theo UI vai trò', () async {
    final repo = _FakeNotificationRepository();
    final provider = NotificationProvider(repo);

    provider.setActiveRole(AppRole.lockerTechnician, reload: false);
    await provider.loadNotifications(refresh: true);
    expect(repo.lastRequestedRole, 'LOCKER_TECHNICIAN');
    expect(repo.lastUnreadRole, 'LOCKER_TECHNICIAN');
    expect(provider.notifications.map((n) => n.id), ['1', '2']);
    expect(provider.unreadCount, 2);

    await provider.markAllAsRead();
    expect(repo.lastReadAllRole, 'LOCKER_TECHNICIAN');

    provider.setActiveRole(AppRole.customer, reload: false);
    await provider.loadNotifications(refresh: true);
    expect(repo.lastRequestedRole, 'CUSTOMER');
    expect(repo.lastUnreadRole, 'CUSTOMER');
    expect(provider.notifications.map((n) => n.id), ['3', '4']);
    expect(provider.unreadCount, 2);

    provider.dispose();
  });

  test('targetRoleForNotification tự nhận diện đúng UI khi bấm push trên tài khoản 2 role', () {
    const dualRoles = ['CUSTOMER', 'LOCKER_TECHNICIAN'];
    expect(
      targetRoleForNotification(
        type: 'locker.report.routed',
        referenceType: 'LOCKER_REPORT',
        userRoles: dualRoles,
      ),
      AppRole.lockerTechnician,
    );
    expect(
      targetRoleForNotification(
        type: 'locker.schedule.due',
        referenceType: 'MAINTENANCE_SCHEDULE',
        userRoles: dualRoles,
      ),
      AppRole.lockerTechnician,
    );
    expect(
      targetRoleForNotification(
        type: 'ORDER_STATUS_CHANGED',
        referenceType: 'ORDER',
        userRoles: dualRoles,
      ),
      AppRole.customer,
    );
  });

  test('deleteAllNotifications và markAllAsRead luôn gửi kèm role đang mở', () async {
    final repo = _FakeNotificationRepository();
    mockSecureStorage({
      'access_token': makeFakeJwt(
        sub: '9',
        roles: const ['CUSTOMER', 'LOCKER_TECHNICIAN'],
      ),
    });
    ActiveRole.chosenForTest = AppRole.lockerTechnician;
    final provider = NotificationProvider(repo);

    await provider.loadNotifications(refresh: true);
    expect(provider.notifications.map((n) => n.id), ['1', '2']);

    await provider.markAllAsRead();
    expect(repo.lastReadAllRole, 'LOCKER_TECHNICIAN');

    await provider.deleteAllNotifications();
    expect(repo.lastDeleteAllRole, 'LOCKER_TECHNICIAN');
    expect(provider.notifications, isEmpty);

    ActiveRole.chosenForTest = null;
    provider.dispose();
  });
}
