import 'package:smart_laundry_locker/core/config/feature_flags.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';

/// Đơn chạy chế độ mô phỏng (DEMO): vị trí drone do server nội suy, không phải
/// GPS thật — mọi nơi hiện vị trí phải ghi rõ "mô phỏng".
bool droneIsSimulated(DroneDeliveryStatus status) =>
    (status.fulfillmentMode ?? '').toUpperCase() == 'DEMO';

/// Có mời khách mở bản đồ theo dõi trực tiếp không: cờ Phase 2 bật, đơn có
/// nguồn vị trí (đơn DEMO hoặc drone thật còn gửi telemetry — server cũ chưa
/// trả `liveTracking` thì chỉ đơn DEMO) và drone đang bay. F1-G22 — từ lúc khởi
/// phóng tới lúc chạm tủ nhận, và cả chặng bay về trạm sau khi thả hàng.
bool droneLiveMapAvailable(DroneDeliveryStatus status) =>
    FeatureFlags.droneLiveMapEnabled &&
    (status.liveTracking ?? droneIsSimulated(status)) &&
    (status.droneReturning ||
        const {
          DroneDeliveryStage.launching,
          DroneDeliveryStage.departed,
          DroneDeliveryStage.enRoute,
          DroneDeliveryStage.approaching,
          DroneDeliveryStage.arrived,
        }.contains(status.stage));

/// Có nghe vị trí trực tiếp (STOMP) cho thẻ hành trình không: có nguồn vị trí và drone đang ở một
/// chặng bay — từ lúc cất cánh tới lúc chạm tủ nhận, và (F1-G21) lúc thả hàng xong bay về trạm.
/// Hết chặng bay thì API chi tiết đã có toạ độ cuối.
bool droneListensLivePosition(DroneDeliveryStatus status) =>
    FeatureFlags.droneLiveMapEnabled &&
    status.orderId != null &&
    (status.liveTracking ?? droneIsSimulated(status)) &&
    (status.droneReturning ||
        const {
          DroneDeliveryStage.launching,
          DroneDeliveryStage.departed,
          DroneDeliveryStage.enRoute,
          DroneDeliveryStage.approaching,
          DroneDeliveryStage.arrived,
        }.contains(status.stage));
