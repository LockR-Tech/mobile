import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/receiver_order.dart';

void main() {
  group('ReceiverOrder', () {
    test('F2-G20: đơn quá hạn đã về quầy chưa phải đã nhận, vẫn "Chờ lấy"', () {
      final stored = ReceiverOrder.tryParse({
        'id': 5,
        'status': 'EXPIRED',
        'storageStage': 'awaiting_retrieval',
        'paymentStatus': 'UNPAID',
      })!;
      expect(stored.isInStorage, isTrue);
      expect(stored.isCompleted, isFalse);
      expect(stored.storageStage, 'AWAITING_RETRIEVAL');
      expect(stored.storageFeeUnpaid, isTrue);
      expect(stored.awaitingPickup, isTrue);
      expect(stored.needsAttention(), isTrue);
      expect(stored.canUnlockWithCode, isFalse);

      final completed = ReceiverOrder.tryParse({'id': 6, 'status': 'COMPLETED'})!;
      expect(completed.isCompleted, isTrue);
      expect(completed.isInStorage, isFalse);
      expect(completed.awaitingPickup, isFalse);
    });

    test('đọc ReceiverOrderResponse; có PIN khi sẵn sàng lấy', () {
      final o = ReceiverOrder.tryParse({
        'id': 12,
        'orderCode': 'ORD-12',
        'type': 'send',
        'status': 'STORING',
        'senderName': 'An',
        'lockerId': 7,
        'lockerCode': 'CAB-TU01',
        'lockerName': 'Tủ thư viện',
        'lockerLatitude': 10.84,
        'lockerLongitude': 106.8,
        'boxId': 701,
        'boxNumber': 3,
        'pickupDeadline': '2026-10-13T08:00:00',
        'readyForPickup': true,
        'pickupPin': '123456',
        'qrToken': 'LLQR.x',
        'overdue': false,
      })!;
      expect(o.type, 'SEND');
      expect(o.isActive, isTrue);
      expect(o.canUnlockWithCode, isTrue);
      expect(o.boxLabel, 'ô số 3');
      expect(o.displayCode, '#ORD-12');
      expect(o.pickupDeadline, isNotNull);
    });

    test('chưa sẵn sàng / thiếu tủ ⇒ không mở được bằng mã', () {
      final notReady = ReceiverOrder.tryParse({
        'id': 1,
        'status': 'INITIALIZED',
        'lockerId': 7,
        'readyForPickup': false,
      })!;
      expect(notReady.isActive, isFalse);
      expect(notReady.canUnlockWithCode, isFalse);

      final noLocker = ReceiverOrder.tryParse({
        'id': 2,
        'status': 'STORING',
        'readyForPickup': true,
        'pickupPin': '111111',
      })!;
      expect(noLocker.canUnlockWithCode, isFalse);
      expect(noLocker.boxLabel, 'ô của đơn');

      final done = ReceiverOrder.tryParse({
        'id': 3,
        'status': 'COMPLETED',
        'lockerId': 7,
        'readyForPickup': true,
        'pickupPin': '111111',
      })!;
      expect(done.isActive, isFalse);
    });

    test('bỏ phần tử không có id, toạ độ NaN coi như không có', () {
      final list = ReceiverOrder.listFrom([
        {'orderCode': 'thiếu id'},
        {'id': '5', 'lockerLatitude': 'NaN', 'lockerLongitude': null},
      ]);
      expect(list, hasLength(1));
      expect(list.single.id, 5);
      expect(list.single.lockerLatitude, isNull);
    });

    test('isNew & needsAttention phân biệt đơn nhận mới vs đơn cũ/hoàn tất/uỷ quyền', () {
      final now = DateTime.utc(2026, 12, 2, 12, 0, 0).toLocal();
      final newActive = ReceiverOrder.tryParse({
        'id': 10,
        'status': 'STORING',
        'readyForPickup': true,
        'createdAt': '2026-12-02T10:00:00Z',
      })!;
      expect(newActive.isNew(now: now), isTrue);
      expect(newActive.needsAttention(now: now), isTrue);

      final oldActive = ReceiverOrder.tryParse({
        'id': 11,
        'status': 'STORING',
        'readyForPickup': true,
        'createdAt': '2026-11-30T10:00:00Z',
      })!;
      expect(oldActive.isNew(now: now), isFalse);
      expect(oldActive.needsAttention(now: now), isTrue);

      final finishedRecent = ReceiverOrder.tryParse({
        'id': 12,
        'status': 'COMPLETED',
        'createdAt': '2026-12-02T10:00:00Z',
      })!;
      expect(finishedRecent.isNew(now: now), isFalse);
      expect(finishedRecent.needsAttention(now: now), isFalse);

      final delegatedRecent = ReceiverOrder.tryParse({
        'id': 13,
        'status': 'STORING',
        'readyForPickup': true,
        'delegated': true,
        'createdAt': '2026-12-02T10:00:00Z',
      })!;
      expect(delegatedRecent.isNew(now: now), isFalse);
      expect(delegatedRecent.needsAttention(now: now), isFalse);
    });
  });
}
