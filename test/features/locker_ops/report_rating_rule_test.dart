import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';

/// F3-G29: người báo chỉ đánh giá KTV khi phiếu Hoàn tất (RESOLVED). Phiếu
/// "Không xác nhận" (REJECTED) đã đóng nhưng không hiện phần đánh giá — khớp
/// backend `REPORT_NOT_RESOLVED`.
void main() {
  test('chỉ phiếu Hoàn tất mới được đánh giá', () {
    expect(canRateReport('RESOLVED'), isTrue);
    expect(canRateReport('resolved'), isTrue);
  });

  test('phiếu Không xác nhận đã đóng nhưng không được đánh giá', () {
    expect(isReportClosed('REJECTED'), isTrue);
    expect(canRateReport('REJECTED'), isFalse);
  });

  test('phiếu đang mở hoặc trạng thái khác không được đánh giá', () {
    for (final s in ['OPEN', 'PENDING', 'IN_PROGRESS', 'CLOSED', '', null]) {
      expect(canRateReport(s), isFalse, reason: '$s');
    }
  });
}
