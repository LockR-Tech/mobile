import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/drone_return_confirm_dialog.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/station_drone_returns.dart';

/// F1-G23 — KTV tủ phụ trách trạm về thấy drone đang bay về trạm mình và bấm "Drone đã về trạm".
void main() {
  Widget buildApp(Widget child) => MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  const returning = <String, dynamic>{
    'orderId': 21,
    'orderCode': 'ORD-21',
    'droneUnitId': 9,
    'droneCode': 'DRN-01',
    'stationLockerId': 3,
    'stationName': 'Tủ FPT',
    'status': 'RETURNING',
    'startedAt': '2026-12-10T09:00:00',
    'deadlineAt': '2026-12-10T09:30:00',
    'launchedByName': 'Trần KTV Drone',
  };

  testWidgets('không có drone bay về thì không chiếm chỗ', (tester) async {
    await tester.pumpWidget(
      buildApp(
        StationDroneReturnsSection(
          items: const [],
          busyOrderIds: const {},
          onConfirm: (_) {},
        ),
      ),
    );

    expect(find.byKey(const ValueKey('station-drone-returns')), findsNothing);
  });

  testWidgets('mỗi chuyến một thẻ: drone, đơn, trạm, hạn về, KTV đã phóng và nút xác nhận', (tester) async {
    Map<String, dynamic>? tapped;
    await tester.pumpWidget(
      buildApp(
        StationDroneReturnsSection(
          items: const [returning],
          busyOrderIds: const {},
          onConfirm: (item) => tapped = item,
        ),
      ),
    );

    expect(find.text('Drone đang bay về trạm của bạn (1)'), findsOneWidget);
    expect(find.text('Drone DRN-01 · đơn ORD-21'), findsOneWidget);
    expect(find.textContaining('Drone đang bay về Tủ FPT · hạn'), findsOneWidget);
    expect(find.text('KTV drone phóng chuyến: Trần KTV Drone'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('station-drone-return-confirm-21')));
    expect(tapped?['orderId'], 21);
  });

  testWidgets('quá hạn chưa về: báo đỏ, vẫn xác nhận được; đang gửi thì khoá nút', (tester) async {
    await tester.pumpWidget(
      buildApp(
        StationDroneReturnsSection(
          items: [
            {...returning, 'status': 'OVERDUE', 'deadlineAt': null},
          ],
          busyOrderIds: const {21},
          onConfirm: (_) {},
        ),
      ),
    );

    expect(find.text('Drone chưa về Tủ FPT — quá hạn, đã báo sự cố'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('station-drone-return-confirm-21')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('hộp xác nhận bắt buộc nhập pin 0–100 rồi trả pin và ghi chú', (tester) async {
    ({int? battery, String note})? result;
    await tester.pumpWidget(
      buildApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDroneReturnConfirmDialog(
                context,
                overdue: false,
                minPreflightBatteryPercent: 30,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drone-return-submit')));
    await tester.pumpAndSettle();
    // Chưa nhập pin ⇒ hộp vẫn mở, báo lỗi.
    expect(find.byKey(const ValueKey('drone-return-battery')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('drone-return-battery')), '64');
    await tester.tap(find.byKey(const ValueKey('drone-return-submit')));
    await tester.pumpAndSettle();

    expect(result?.battery, 64);
    expect(find.byKey(const ValueKey('drone-return-battery')), findsNothing);
  });

  // F1-G26 — Pi đọc được pin từ Pixhawk: hiện sẵn số, không phải nhập, bấm xác nhận là xong.
  testWidgets('có pin đọc từ drone: hiện sẵn, không nhập, gửi pin null', (tester) async {
    ({int? battery, String note})? result;
    var closed = false;
    await tester.pumpWidget(
      buildApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDroneReturnConfirmDialog(
                context,
                overdue: false,
                minPreflightBatteryPercent: 20,
                liveBatteryPercent: 82,
                liveBatterySource: 'AUTOPILOT',
                liveBatteryAt: DateTime(2026, 12, 11, 15, 22, 27),
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Pin hiện tại: 82%'), findsOneWidget);
    expect(find.text('Đọc từ Pixhawk · lúc 15:22:27'), findsOneWidget);
    expect(find.byKey(const ValueKey('drone-return-battery')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('drone-return-submit')));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(result, isNotNull);
    expect(result!.battery, isNull);
  });

  testWidgets('có pin đọc từ drone nhưng KTV sửa số: gửi số đã nhập', (tester) async {
    ({int? battery, String note})? result;
    await tester.pumpWidget(
      buildApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDroneReturnConfirmDialog(
                context,
                overdue: false,
                minPreflightBatteryPercent: 20,
                liveBatteryPercent: 82,
                liveBatterySource: 'VOLTAGE_ESTIMATE',
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Ước tính theo điện áp pin'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('drone-return-toggle-manual')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('drone-return-battery')), '15');
    await tester.tap(find.byKey(const ValueKey('drone-return-submit')));
    await tester.pumpAndSettle();

    expect(result?.battery, 15);
  });
}
