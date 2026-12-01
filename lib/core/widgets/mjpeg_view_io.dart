import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:smart_laundry_locker/core/widgets/mjpeg_frames.dart';

/// Luồng MJPEG trên Android / iOS (và widget test): đọc dần phản hồi HTTP, vẽ ảnh mới nhất.
class MjpegView extends StatefulWidget {
  const MjpegView({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.onFirstFrame,
    this.onError,
    this.clientFactory,
  });

  final String url;
  final BoxFit fit;

  /// Có ảnh đầu tiên (camera đang phát).
  final VoidCallback? onFirstFrame;

  /// Luồng hỏng / bị từ chối (vd. link hết hạn) / kết thúc.
  final ValueChanged<Object>? onError;

  /// Thay client HTTP (widget test).
  final http.Client Function()? clientFactory;

  @override
  State<MjpegView> createState() => _MjpegViewState();
}

class _MjpegViewState extends State<MjpegView> {
  Uint8List? _frame;
  http.Client? _client;
  StreamSubscription<List<int>>? _subscription;
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  @override
  void didUpdateWidget(covariant MjpegView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Link mới (đã ký lại trước khi hết hạn): nối luồng mới, giữ ảnh cũ trên màn tới khi có ảnh mới.
    if (oldWidget.url != widget.url) _connect();
  }

  @override
  void dispose() {
    _generation++;
    _close();
    super.dispose();
  }

  void _close() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _client?.close();
    _client = null;
  }

  Future<void> _connect() async {
    final generation = ++_generation;
    _close();
    final client = (widget.clientFactory ?? http.Client.new)();
    _client = client;
    var gotFrame = false;
    try {
      final response = await client.send(http.Request('GET', Uri.parse(widget.url)));
      if (generation != _generation) return;
      if (response.statusCode != 200) {
        throw StateError('HTTP ${response.statusCode}');
      }
      final splitter = MjpegFrameSplitter();
      _subscription = response.stream.listen(
        (chunk) {
          if (generation != _generation || !mounted) return;
          final frames = splitter.add(chunk);
          if (frames.isEmpty) return;
          setState(() => _frame = frames.last);
          if (!gotFrame) {
            gotFrame = true;
            widget.onFirstFrame?.call();
          }
        },
        onError: (Object error) {
          if (generation == _generation && mounted) widget.onError?.call(error);
        },
        onDone: () {
          if (generation == _generation && mounted) {
            widget.onError?.call(StateError('stream ended'));
          }
        },
        cancelOnError: true,
      );
    } catch (error) {
      if (generation == _generation && mounted) widget.onError?.call(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame;
    if (frame == null) return const SizedBox.expand();
    // gaplessPlayback: giữ ảnh cũ tới khi ảnh mới giải mã xong ⇒ không nháy đen giữa các khung.
    // Một khung hỏng (mất gói) thì bỏ qua — khung sau sẽ thay.
    return Image.memory(
      frame,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
  }
}
