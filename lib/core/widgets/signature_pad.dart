import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Nét ký trên [SignaturePad]; xuất PNG nền trắng để gửi kèm xác nhận (F1-G15).
class SignaturePadController extends ChangeNotifier {
  final List<List<Offset>> _strokes = [];
  Size _size = Size.zero;

  List<List<Offset>> get strokes => List.unmodifiable(_strokes);

  /// Chưa có nét nào đủ dài để coi là chữ ký (chạm một chấm không tính).
  bool get isEmpty => !_strokes.any((stroke) => stroke.length > 2);

  void _start(Offset point) {
    _strokes.add([point]);
    notifyListeners();
  }

  void _extend(Offset point) {
    if (_strokes.isEmpty) return;
    _strokes.last.add(point);
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    notifyListeners();
  }

  /// Ảnh PNG của chữ ký đúng kích thước khung ký; null khi chưa ký.
  Future<Uint8List?> toPng({double pixelRatio = 2}) async {
    if (isEmpty || _size.isEmpty) return null;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    canvas.drawRect(Offset.zero & _size, Paint()..color = Colors.white);
    _SignaturePainter.paintStrokes(canvas, _strokes);
    final image = await recorder.endRecording().toImage(
      (_size.width * pixelRatio).ceil(),
      (_size.height * pixelRatio).ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }
}

/// Khung ký tên bằng ngón tay. Nhận cử chỉ ngay khi chạm để khung cuộn bên ngoài không
/// giành mất nét ký.
class SignaturePad extends StatelessWidget {
  const SignaturePad({
    super.key,
    required this.controller,
    this.height = 180,
    this.enabled = true,
  });

  final SignaturePadController controller;
  final double height;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          controller._size = Size(constraints.maxWidth, height);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: enabled
                    ? {
                        _EagerPanRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              _EagerPanRecognizer
                            >(
                              _EagerPanRecognizer.new,
                              (recognizer) {
                                recognizer
                                  ..onStart = (details) {
                                    controller._start(details.localPosition);
                                  }
                                  ..onUpdate = (details) {
                                    controller._extend(details.localPosition);
                                  };
                              },
                            ),
                      }
                    : const {},
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => CustomPaint(
                    painter: _SignaturePainter(controller.strokes),
                    size: Size(constraints.maxWidth, height),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Kéo thả nhận ngay khi chạm (không chờ vượt ngưỡng), để ScrollView không giành cử chỉ.
class _EagerPanRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'signature pan';
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes);

  final List<List<Offset>> strokes;

  static void paintStrokes(Canvas canvas, List<List<Offset>> strokes) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.3, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => paintStrokes(canvas, strokes);

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
