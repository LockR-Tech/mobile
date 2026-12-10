import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/utils/live_order.dart';

void main() {
  group('lockerOrderPhase', () {
    test('INITIALIZED (hoặc chưa có trạng thái) = chờ bỏ hàng', () {
      expect(lockerOrderPhase({'status': 'INITIALIZED'}), LockerOrderPhase.awaitingDrop);
      expect(lockerOrderPhase({}), LockerOrderPhase.awaitingDrop);
    });

    test('STORING = đồ trong ô', () {
      expect(lockerOrderPhase({'status': 'storing'}), LockerOrderPhase.inLocker);
    });

    test('hoàn tất / huỷ / quá hạn = đã kết thúc (không quay về bước bỏ hàng)', () {
      for (final s in ['COMPLETED', 'CANCELED', 'EXPIRED', 'RETURNED']) {
        expect(lockerOrderPhase({'status': s}), LockerOrderPhase.closed, reason: s);
      }
    });
  });

  group('canConfirmSendDrop', () {
    test('chỉ khi đơn chờ bỏ hàng và ô đã mở bằng mã gửi', () {
      expect(canConfirmSendDrop({'status': 'INITIALIZED'}), isFalse);
      expect(
        canConfirmSendDrop({'status': 'INITIALIZED', 'dropOpenedAt': '2026-12-10T23:00:00'}),
        isTrue,
      );
      expect(
        canConfirmSendDrop({'status': 'COMPLETED', 'dropOpenedAt': '2026-12-10T23:00:00'}),
        isFalse,
      );
      expect(
        canConfirmSendDrop({'status': 'STORING', 'dropOpenedAt': '2026-12-10T23:00:00'}),
        isFalse,
      );
    });

    test('admin tắt "chỉ xác nhận sau khi mở ô" ⇒ không cần dropOpenedAt', () {
      expect(canConfirmSendDrop({'status': 'INITIALIZED'}, requiresOpen: false), isTrue);
      expect(canConfirmSendDrop({'status': 'CANCELED'}, requiresOpen: false), isFalse);
    });
  });
}
