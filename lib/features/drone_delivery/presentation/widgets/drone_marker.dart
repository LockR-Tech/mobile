import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';

/// Marker drone trên live map: chấm tròn navy + icon drone xoay theo heading.
/// [headingDeg] = 0 là hướng Bắc; xoay theo chiều kim đồng hồ.
///
/// Icon drone đối xứng nên tự nó không chỉ được hướng bay — mũi nhọn ở đầu chấm tròn chỉ hướng.
class DroneMarker extends StatelessWidget {
  final double headingDeg;
  final bool signalLost;

  /// F1-G21 — drone đang bay về trạm sau khi thả hàng: tô cam cho khác chặng đi.
  final bool returning;

  /// F1-G21 — drone đã về và đậu ở trạm: xám, không có mũi chỉ hướng bay.
  final bool parked;

  static const Color returnColor = Color(0xFFD97706);
  static const Color parkedColor = Color(0xFF475569);

  const DroneMarker({
    super.key,
    required this.headingDeg,
    this.signalLost = false,
    this.returning = false,
    this.parked = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = parked
        ? parkedColor
        : signalLost
        ? const Color(0xFF94A3B8) // xám khi mất tín hiệu
        : returning
        ? returnColor
        : AISLShadcnTheme.navyPrimary;
    if (parked) {
      return Container(
        key: const ValueKey('drone-marker-parked'),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(LucideIcons.drone, color: Colors.white, size: 18),
      );
    }
    return Transform.rotate(
      angle: headingDeg * math.pi / 180,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(7),
            child: const Icon(
              LucideIcons.drone,
              color: Colors.white,
              size: 20,
            ),
          ),
          Positioned(
            top: -7,
            child: CustomPaint(
              size: const Size(14, 9),
              painter: _HeadingPainter(color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mũi nhọn viền trắng chỉ hướng bay.
class _HeadingPainter extends CustomPainter {
  const _HeadingPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeadingPainter old) => old.color != color;
}
