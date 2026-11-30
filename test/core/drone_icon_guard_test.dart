import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Drone hiển thị bằng `LucideIcons.drone`, không dùng icon máy bay của Material / Lucide hay emoji
/// máy bay, trực thăng, UFO.
void main() {
  test('không còn icon hay emoji máy bay cho drone', () {
    final plane = RegExp(
      r'Icons\.(flight|airplane|airplanemode|local_airport|connecting_airports)'
      r'|LucideIcons\.(plane|ticketsPlane)'
      r'|✈|🛩|🛫|🛬|🚁|🛸',
      unicode: true,
    );
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') && !file.path.endsWith('.arb')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (plane.hasMatch(lines[i])) {
          found.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(found, isEmpty, reason: 'Dùng LucideIcons.drone thay cho icon máy bay.');
  });
}
