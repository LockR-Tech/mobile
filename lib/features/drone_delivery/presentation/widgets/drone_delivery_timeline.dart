import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/utils/app_date_time.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_stage.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_delivery_status.dart';
import 'package:smart_laundry_locker/features/drone_delivery/domain/entities/drone_labels.dart';
import 'package:smart_laundry_locker/features/drone_delivery/presentation/widgets/drone_coordinates_line.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Một mốc phụ hiện dưới một chặng của timeline (vd "Thanh toán" dưới chặng chờ
/// tiếp nhận, "Người nhận lấy hàng" dưới chặng hàng vào ô).
class DroneTimelineDetail {
  const DroneTimelineDetail(this.label, this.at, {this.note});

  final String label;
  final DateTime? at;

  /// Dòng giải thích thêm, vd kênh đã gửi mã cho người nhận.
  final String? note;
}

/// Timeline dọc cho toàn bộ vòng đời giao drone theo order-based contract.
///
/// Mỗi chặng đã đạt hiện giờ đạt ngay trên tiêu đề, thời gian chuyển từ chặng
/// trước, và các mốc phụ của chặng đó — thay cho thẻ "Mốc thời gian" riêng.
class DroneDeliveryTimeline extends StatelessWidget {
  final DroneDeliveryStage stage;

  /// Thời điểm thực tế từng mốc đã đạt (lấy từ nhật ký hành trình). Mốc chưa
  /// tới thì không có trong map và không hiện giờ.
  final Map<DroneDeliveryStage, DateTime> stageTimes;

  /// Mốc phụ theo chặng; mốc chưa có giờ hiện "Chưa diễn ra".
  final Map<DroneDeliveryStage, List<DroneTimelineDetail>> stepDetails;

  /// Mốc "bây giờ" để tính đã ở chặng hiện tại bao lâu; null ⇒ `DateTime.now()`.
  final DateTime? now;

  /// Mốc nhật ký LẦN ĐẦU đạt mỗi chặng có toạ độ — hiện "kiện ở đâu" ngay dưới giờ đạt.
  final Map<DroneDeliveryStage, DroneJourneyEvent> stageLocations;

  /// Các chặng hiện trên timeline. Đơn cũ (người gửi tự mang kiện ra tủ) không có hai
  /// chặng lấy hàng tận nhà — xem [DroneDeliveryStage.timelineFor].
  final List<DroneDeliveryStage> steps;

  /// Người xem có ra tủ lấy hàng không. False (người gửi cho người khác) ⇒ hai mốc
  /// "Drone sắp đến" / "Sẵn sàng nhận hàng" ghi trung tính, không nhắc mã PIN (F1-G22).
  final bool viewerPicksUp;

  const DroneDeliveryTimeline({
    super.key,
    required this.stage,
    this.stageTimes = const {},
    this.stepDetails = const {},
    this.now,
    this.steps = DroneDeliveryStage.timeline,
    this.stageLocations = const {},
    this.viewerPicksUp = true,
  });

  int _order(DroneDeliveryStage step) => steps.indexOf(step);

  /// Chặng cuối cùng đã thực sự đạt trước khi phát sinh sự cố. Không suy diễn
  /// các chặng còn lại là đã hoàn tất chỉ vì đơn chuyển sang DROP_REPORTED.
  int get _lastReachedIndex {
    var reached = -1;
    for (final step in stageTimes.keys) {
      final index = _order(step);
      if (index > reached) reached = index;
    }
    // Báo rơi chỉ có thể phát sinh sau khi drone đã bay. Dữ liệu cũ không có
    // journeyEvents vẫn dừng progress ở chặng bay thay vì tô tới tủ nhận.
    return reached >= 0
        ? reached
        : _order(DroneDeliveryStage.enRoute).clamp(0, steps.length - 1);
  }

  List<DroneDeliveryStage> get _renderedSteps {
    if (!stage.isIncident) return steps;
    final rendered = List<DroneDeliveryStage>.from(steps);
    rendered.insert(_lastReachedIndex + 1, DroneDeliveryStage.dropReported);
    return rendered;
  }

  int get _activeIndex {
    if (stage.isIncident) return _lastReachedIndex + 1;
    if (_order(stage) >= 0) return _order(stage);
    // Đã nhận hàng: mọi mốc đều xong.
    if (stage == DroneDeliveryStage.completed) {
      return steps.length;
    }
    // Huỷ/quá hạn/lỗi: dừng ở mốc xa nhất đã thực sự đạt, không tô xanh các
    // mốc chưa hề xảy ra.
    if ((stage.isFailure || stage.isIncident) && stageTimes.isNotEmpty) {
      var reached = 0;
      for (final step in stageTimes.keys) {
        if (_order(step) > reached) reached = _order(step);
      }
      return reached;
    }
    if (stage.isDelayed) return _order(DroneDeliveryStage.enRoute);
    if (stage.isFailure) return _order(DroneDeliveryStage.readyForPickup);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeIndex;
    final renderedSteps = _renderedSteps;
    final rows = <Widget>[];
    DateTime? previousAt;
    for (int i = 0; i < renderedSteps.length; i++) {
      final state = _stateFor(i, active);
      final step = renderedSteps[i];
      final reachedAt = state == _NodeState.pending ? null : stageTimes[step];
      // Chặng hiện tại còn đang diễn ra: đếm từ lúc vào chặng tới giờ. Chặng cuối
      // (hàng vào ô) là nơi chờ người nhận, không phải một chặng bay.
      final ongoing =
          state == _NodeState.current &&
          reachedAt != null &&
          !stage.isFailure &&
          !stage.isIncident &&
          step != DroneDeliveryStage.readyForPickup;
      rows.add(
        _TimelineRow(
          step: step,
          isFirst: i == 0,
          isLast: i == renderedSteps.length - 1,
          state: state,
          reachedAt: reachedAt,
          sincePrevious: reachedAt != null && previousAt != null
              ? reachedAt.difference(previousAt)
              : null,
          inStageFor: ongoing
              ? (now ?? DateTime.now()).difference(reachedAt)
              : null,
          details: stepDetails[step] ?? const [],
          location: reachedAt == null ? null : stageLocations[step],
          viewerPicksUp: viewerPicksUp,
          // Màu cảnh báo chỉ áp cho mốc active khi delayed/failed.
          overrideColor:
              (i == active &&
                  (stage.isDelayed || stage.isFailure || stage.isIncident))
              ? stage.color
              : null,
        ),
      );
      if (reachedAt != null) previousAt = reachedAt;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  _NodeState _stateFor(int index, int active) {
    if (index < active) return _NodeState.done;
    if (index == active) {
      return stage.isFailure ? _NodeState.failed : _NodeState.current;
    }
    return _NodeState.pending;
  }
}

enum _NodeState { done, current, failed, pending }

class _TimelineRow extends StatelessWidget {
  final DroneDeliveryStage step;
  final bool isFirst;
  final bool isLast;
  final _NodeState state;
  final DateTime? reachedAt;
  final Duration? sincePrevious;
  final Duration? inStageFor;
  final List<DroneTimelineDetail> details;
  final DroneJourneyEvent? location;
  final Color? overrideColor;
  final bool viewerPicksUp;

  const _TimelineRow({
    required this.step,
    required this.isFirst,
    required this.isLast,
    required this.state,
    this.reachedAt,
    this.sincePrevious,
    this.inStageFor,
    this.details = const [],
    this.location,
    this.overrideColor,
    this.viewerPicksUp = true,
  });

  static const Color _navySecondary = Color(0xFF12355B);
  static const Color _green = Color(0xFF16A34A);
  static const Color _red = Color(0xFFDC2626);
  static const Color _gray = Color(0xFFCBD5E1);
  static const Color _timeBlue = Color(0xFF1E5A8A);

  Color get _nodeColor {
    if (overrideColor != null) return overrideColor!;
    switch (state) {
      case _NodeState.done:
        return _green;
      case _NodeState.current:
        return _navySecondary;
      case _NodeState.failed:
        return _red;
      case _NodeState.pending:
        return _gray;
    }
  }

  bool get _isActive =>
      state == _NodeState.current || state == _NodeState.failed;

  @override
  Widget build(BuildContext context) {
    final color = _nodeColor;
    final pending = state == _NodeState.pending;
    final iconData = state == _NodeState.done
        ? Icons.check
        : (state == _NodeState.failed ? Icons.close : step.icon);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cột đường nối + node
          Column(
            children: [
              Expanded(
                child: Container(
                  width: 2,
                  color: isFirst
                      ? Colors.transparent
                      : (pending ? _gray : color),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _isActive ? color : color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  iconData,
                  size: 18,
                  color: _isActive ? Colors.white : color,
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: isLast
                      ? Colors.transparent
                      : (state == _NodeState.done ? color : _gray),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Nội dung mốc: giờ đạt nằm TRÊN tiêu đề để quét dọc timeline là thấy ngay.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (reachedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        formatDateTimeVn(reachedAt),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _timeBlue,
                        ),
                      ),
                    ),
                  if (location != null && location!.hasLocation)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: JourneyLocationLine(
                        latitude: location!.latitude!,
                        longitude: location!.longitude!,
                        source: location!.locationSource,
                      ),
                    ),
                  Text(
                    step.titleFor(forPicker: viewerPicksUp),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: _isActive ? FontWeight.w800 : FontWeight.w600,
                      color: pending ? Colors.grey : const Color(0xFF0A2342),
                    ),
                  ),
                  if (sincePrevious != null || inStageFor != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (sincePrevious != null)
                            _Pill(
                              text:
                                  context.l10n.tlMovedAfter(droneDurationLabel(sincePrevious!)),
                              color: const Color(0xFF475569),
                            ),
                          if (inStageFor != null)
                            _Pill(
                              text:
                                  context.l10n.tlInStageFor(droneDurationLabel(inStageFor!)),
                              color: _navySecondary,
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    step.body(null, forPicker: viewerPicksUp),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                  ),
                  for (final detail in details) _DetailLine(detail: detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.detail});

  final DroneTimelineDetail detail;

  @override
  Widget build(BuildContext context) {
    final at = detail.at;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${detail.label}: ',
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                TextSpan(
                  text: formatDateTimeVn(at, empty: context.l10n.tlNotYet),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: at == null
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 12),
          ),
          if ((detail.note ?? '').isNotEmpty)
            Text(
              detail.note!,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
            ),
        ],
      ),
    );
  }
}
