import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_picker.dart';

void main() {
  final sampleLockers = <Map<String, dynamic>>[
    {
      'id': 1,
      'name': 'Locker2309',
      'address': 'Trường Đại học FPT TP.HCM',
      'status': 'ACTIVE',
      'assignedTechnicianId': 10,
      'assignedTechnicianName': 'Thái Bình',
    },
    {
      'id': 2,
      'name': 'Tủ thật TU01 (7 ô)',
      'address': 'Lô E2a-7, Khu CNC',
      'status': 'ACTIVE',
      'assignedTechnicianId': 20,
      'assignedTechnicianName': 'Minh Tuấn',
    },
    {
      'id': 3,
      'name': 'Tủ ĐH Hutech',
      'address': '475A Điện Biên Phủ',
      'status': 'ACTIVE',
    },
  ];

  Widget buildApp(Widget child) {
    return MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  testWidgets('hiện badge Tủ bạn phụ trách và KTV phụ trách khi bật showTechnicianBadge',
      (tester) async {
    await tester.pumpWidget(
      buildApp(
        LockerPickerField(
          lockers: sampleLockers,
          selectedId: 1,
          myLockerIds: const {1},
          showTechnicianBadge: true,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(LockerPickerField));
    await tester.pumpAndSettle();

    expect(find.text('Tủ bạn phụ trách'), findsOneWidget);
    expect(find.text('KTV phụ trách: Minh Tuấn'), findsOneWidget);
  });

  testWidgets('mặc định không hiện badge KTV ở màn hình khách hàng',
      (tester) async {
    await tester.pumpWidget(
      buildApp(
        LockerPickerField(
          lockers: sampleLockers,
          selectedId: 1,
          myLockerIds: const {1},
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(LockerPickerField));
    await tester.pumpAndSettle();

    expect(find.text('Tủ bạn phụ trách'), findsNothing);
    expect(find.text('KTV phụ trách: Minh Tuấn'), findsNothing);
  });
}
