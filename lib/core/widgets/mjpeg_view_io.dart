import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:smart_laundry_locker/core/widgets/mjpeg_frames.dart';

/// Luồng MJPEG trên Android / iOS (và widget test): đọc dần phản hồi HTTP,
/// giải mã trực tiếp sang [ui.Image] theo cơ chế latest-frame-wins để không bị
/// huỷ decode / đen màn hình khi camera phát ở FPS cao.
class MjpegView extends StatefulWidget {
  const MjpegView({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.reconnectToken = 0,
    this.connectTimeout = const Duration(seconds: 12),
    this.stallTimeout = const Duration(seconds: 12),
    this.onFirstFrame,
    this.onError,
    this.clientFactory,
  });

  final String url;
  final BoxFit fit;

  /// Tăng giá trị này để ép nối lại luồng ngay cả khi [url] không đổi.
  final int reconnectToken;

  /// Thời gian chờ tối đa khi mở kết nối HTTP tới luồng camera.
  final Duration connectTimeout;

  /// Thời gian chờ tối đa giữa hai khung hình trước khi coi luồng bị treo và báo lỗi.
  final Duration stallTimeout;

  /// Có ảnh đầu tiên (camera đang phát).
  final VoidCallback? onFirstFrame;

  /// Luồng hỏng / bị từ chối (vd. link hết hạn) / kết thúc / treo.
  final ValueChanged<Object>? onError;

  /// Thay client HTTP (widget test).
  final http.Client Function()? clientFactory;

  @override
  State<MjpegView> createState() => _MjpegViewState();
}

class _MjpegViewState extends State<MjpegView> {
  ui.Image? _image;
  Uint8List? _pendingBytes;
  bool _decoding = false;
  bool _firstFrameNotified = false;
  http.Client? _client;
  StreamSubscription<List<int>>? _subscription;
  Timer? _stallTimer;
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  @override
  void didUpdateWidget(covariant MjpegView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Link mới (đã ký lại trước khi hết hạn) hoặc bấm thử lại: nối luồng mới,
    // giữ ảnh cuối trên màn tới khi luồng mới có ảnh đầu tiên.
    if (oldWidget.url != widget.url ||
        oldWidget.reconnectToken != widget.reconnectToken) {
      _connect();
    }
  }

  @override
  void dispose() {
    _generation++;
    _close();
    _image?.dispose();
    _image = null;
    super.dispose();
  }

  void _close() {
    _stallTimer?.cancel();
    _stallTimer = null;
    _pendingBytes = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _client?.close();
    _client = null;
  }

  void _armStallWatchdog(int generation) {
    if (widget.clientFactory != null || widget.stallTimeout <= Duration.zero) {
      return;
    }
    _stallTimer?.cancel();
    _stallTimer = Timer(widget.stallTimeout, () {
      if (generation != _generation || !mounted) return;
      _close();
      widget.onError?.call(TimeoutException('camera stream stalled'));
    });
  }

  Future<void> _connect() async {
    final generation = ++_generation;
    _close();
    _firstFrameNotified = false;
    final client = (widget.clientFactory ?? http.Client.new)();
    _client = client;
    try {
      final request = http.Request('GET', Uri.parse(widget.url.trim()))
        ..headers['Accept'] = 'multipart/x-mixed-replace, image/jpeg, */*'
        ..headers['Cache-Control'] = 'no-cache'
        ..headers['Accept-Encoding'] = 'identity';
      final sendFuture = client.send(request);
      final response = widget.clientFactory != null
          ? await sendFuture
          : await sendFuture.timeout(widget.connectTimeout);
      if (generation != _generation) return;
      if (response.statusCode != 200) {
        throw StateError('HTTP ${response.statusCode}');
      }
      _armStallWatchdog(generation);
      final splitter = MjpegFrameSplitter();
      _subscription = response.stream.listen(
        (chunk) {
          if (generation != _generation || !mounted) return;
          final frames = splitter.add(chunk);
          if (frames.isEmpty) return;
          _armStallWatchdog(generation);
          if (widget.clientFactory != null && !_firstFrameNotified) {
            _firstFrameNotified = true;
            widget.onFirstFrame?.call();
          }
          _enqueueDecode(frames.last, generation);
        },
        onError: (Object error) {
          if (generation == _generation && mounted) {
            _stallTimer?.cancel();
            widget.onError?.call(error);
          }
        },
        onDone: () {
          if (generation == _generation && mounted) {
            _stallTimer?.cancel();
            widget.onError?.call(StateError('stream ended'));
          }
        },
        cancelOnError: true,
      );
    } catch (error) {
      if (generation == _generation && mounted) {
        _stallTimer?.cancel();
        widget.onError?.call(error);
      }
    }
  }

  void _enqueueDecode(Uint8List bytes, int generation) {
    if (_decoding) {
      // Đang giải mã khung trước: ghi đè hàng đợi bằng khung mới nhất để không dồn độ trễ.
      _pendingBytes = bytes;
      return;
    }
    unawaited(_decodeLoop(bytes, generation));
  }

  Future<void> _decodeLoop(Uint8List initialBytes, int generation) async {
    _decoding = true;
    Uint8List? next = initialBytes;
    try {
      while (next != null) {
        final current = next;
        next = null;
        ui.Codec? codec;
        try {
          codec = await ui.instantiateImageCodec(current);
          final frameInfo = await codec.getNextFrame();
          if (!mounted || generation != _generation) {
            frameInfo.image.dispose();
            return;
          }
          final previous = _image;
          setState(() => _image = frameInfo.image);
          if (previous != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              previous.dispose();
            });
          }
          if (!_firstFrameNotified) {
            _firstFrameNotified = true;
            widget.onFirstFrame?.call();
          }
        } catch (_) {
          // Một khung hỏng (mất gói) thì bỏ qua — khung sau sẽ thay.
        } finally {
          codec?.dispose();
        }
        if (!mounted || generation != _generation) return;
        next = _pendingBytes;
        _pendingBytes = null;
      }
    } finally {
      _decoding = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null) return const SizedBox.expand();
    return RawImage(
      image: image,
      fit: widget.fit,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
    );
  }
}
