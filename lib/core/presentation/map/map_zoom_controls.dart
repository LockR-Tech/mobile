import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Cụm nút phóng to / thu nhỏ (`+` / `-`) và tuỳ chọn phóng to toàn màn hình cho bản đồ FlutterMap.
class MapZoomControls extends StatelessWidget {
  const MapZoomControls({
    required this.controller,
    this.minZoom = 3.0,
    this.maxZoom = 18.5,
    this.zoomStep = 1.0,
    this.buttonSize = 40,
    this.gap = 6,
    this.onExpand,
    this.expanded = false,
    this.keyPrefix = 'map',
    super.key,
  });

  final MapController controller;
  final double minZoom;
  final double maxZoom;
  final double zoomStep;
  final double buttonSize;
  final double gap;
  final VoidCallback? onExpand;
  final bool expanded;
  final String keyPrefix;

  void _zoomBy(double delta) {
    final camera = controller.camera;
    final nextZoom = (camera.zoom + delta).clamp(minZoom, maxZoom).toDouble();
    final rotation = camera.rotation;
    if (rotation != 0) {
      controller.moveAndRotate(camera.center, nextZoom, rotation);
    } else {
      controller.move(camera.center, nextZoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MapOverlayIconButton(
          key: ValueKey('$keyPrefix-zoom-in'),
          icon: LucideIcons.plus,
          tooltip: l10n.rmZoomIn,
          size: buttonSize,
          onPressed: () => _zoomBy(zoomStep),
        ),
        SizedBox(height: gap),
        MapOverlayIconButton(
          key: ValueKey('$keyPrefix-zoom-out'),
          icon: LucideIcons.minus,
          tooltip: l10n.rmZoomOut,
          size: buttonSize,
          onPressed: () => _zoomBy(-zoomStep),
        ),
        if (onExpand != null) ...[
          SizedBox(height: gap),
          MapOverlayIconButton(
            key: ValueKey('$keyPrefix-expand'),
            icon: expanded ? LucideIcons.minimize2 : LucideIcons.maximize2,
            tooltip: l10n.rmFullscreen,
            size: buttonSize,
            onPressed: onExpand!,
          ),
        ],
      ],
    );
  }
}

/// Nút icon nổi trên bản đồ, đồng bộ giao diện với cụm điều khiển bản đồ trong app.
class MapOverlayIconButton extends StatelessWidget {
  const MapOverlayIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 40,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: size * 0.45, color: const Color(0xFF0A2342)),
          ),
        ),
      ),
    );
  }
}
