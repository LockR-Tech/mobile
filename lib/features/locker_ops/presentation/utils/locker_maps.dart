import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/presentation/pages/directions_map_page.dart';

/// Mở bản đồ chỉ đường TRONG APP tới một tủ / trạm / cửa hàng (F3-G16).
///
/// TUYỆT ĐỐI không nhảy sang Google Maps hay ứng dụng bản đồ khác: có toạ độ thì vẽ
/// đường ngay, chỉ có địa chỉ thì trang chỉ đường tự tra ra vị trí gần đúng.
///
/// Trả `false` khi không có cả toạ độ lẫn địa chỉ — nơi gọi tự báo lý do.
bool openLockerDirections(
  BuildContext context, {
  double? latitude,
  double? longitude,
  String? address,
  String? title,
}) {
  final hasPoint =
      latitude != null &&
      longitude != null &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;
  final text = address?.trim() ?? '';
  if (!hasPoint && text.isEmpty) return false;

  final name = title?.trim() ?? '';
  Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      builder: (_) => DirectionsMapPage(
        destination: hasPoint ? LatLng(latitude, longitude) : null,
        address: text.isEmpty ? null : text,
        title: name.isNotEmpty
            ? name
            : (text.isNotEmpty ? text : L10n.current.routerDestination),
        subtitle: name.isNotEmpty && text.isNotEmpty ? text : null,
      ),
    ),
  );
  return true;
}
