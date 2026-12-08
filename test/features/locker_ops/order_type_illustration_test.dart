import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

void main() {
  group('isDroneOrderType', () {
    test('chỉ đơn giao drone dùng hình drone', () {
      expect(isDroneOrderType('DRONE_DELIVERY'), isTrue);
      expect(isDroneOrderType('drone_delivery'), isTrue);
    });

    test('đơn Gửi hàng ở tủ thường và đơn thuê tủ dùng hình thùng hàng', () {
      expect(isDroneOrderType('SEND'), isFalse);
      expect(isDroneOrderType('RENTAL'), isFalse);
      expect(isDroneOrderType('STORAGE'), isFalse);
      expect(isDroneOrderType(''), isFalse);
      expect(isDroneOrderType(null), isFalse);
    });
  });
}
