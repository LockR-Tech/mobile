import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Luồng MJPEG trên web: trình duyệt tự giải mã `multipart/x-mixed-replace` trong thẻ `<img>`.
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
  final int reconnectToken;
  final Duration connectTimeout;
  final Duration stallTimeout;
  final VoidCallback? onFirstFrame;
  final ValueChanged<Object>? onError;

  /// Chỉ dùng ở bản Android / iOS; giữ cùng chữ ký.
  final http.Client Function()? clientFactory;

  @override
  State<MjpegView> createState() => _MjpegViewState();
}

class _MjpegViewState extends State<MjpegView> {
  JSObject? _img;

  String get _objectFit => switch (widget.fit) {
    BoxFit.cover => 'cover',
    BoxFit.fill => 'fill',
    _ => 'contain',
  };

  void _reloadSrc() {
    final img = _img;
    if (img == null) return;
    img.setProperty('src'.toJS, ''.toJS);
    Future<void>.microtask(() {
      if (mounted) _img?.setProperty('src'.toJS, widget.url.trim().toJS);
    });
  }

  @override
  void didUpdateWidget(covariant MjpegView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _img?.setProperty('src'.toJS, widget.url.trim().toJS);
    } else if (oldWidget.reconnectToken != widget.reconnectToken) {
      _reloadSrc();
    }
  }

  @override
  void dispose() {
    // Bỏ src để trình duyệt đóng kết nối luồng.
    _img?.setProperty('src'.toJS, ''.toJS);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'img',
      onElementCreated: (Object element) {
        final img = element as JSObject;
        _img = img;
        final style = img.getProperty<JSObject>('style'.toJS);
        style.setProperty('width'.toJS, '100%'.toJS);
        style.setProperty('height'.toJS, '100%'.toJS);
        style.setProperty('objectFit'.toJS, _objectFit.toJS);
        img.setProperty('alt'.toJS, 'Drone camera'.toJS);
        img.setProperty(
          'onload'.toJS,
          ((JSAny _) {
            if (mounted) widget.onFirstFrame?.call();
          }).toJS,
        );
        img.setProperty(
          'onerror'.toJS,
          ((JSAny _) {
            if (mounted) widget.onError?.call(StateError('camera stream failed'));
          }).toJS,
        );
        img.setProperty('src'.toJS, widget.url.trim().toJS);
      },
    );
  }
}
