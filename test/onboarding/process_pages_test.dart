// Trang "Quy trình xử lý" trong app (F3-G24): danh sách theo vai trò, mở sơ đồ, chạm một bước ⇒ nút mở màn hình /
// chạy hướng dẫn (nhóm chạy được trên app) hoặc mở HDSD (nhóm không chạy được).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/onboarding/domain/process_models.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/process_pages.dart';

Map<String, String> _t(String vi, [String? en]) => {'vi': vi, 'en': en ?? vi};

HandlingProcess _process(String id, String role, String title) => HandlingProcess.fromJson({
  'id': id,
  'role': role,
  'version': 1,
  'order': 10,
  'updated': '2026-12-07',
  'sources': ['huong-dan-ktv-tu.md'],
  'title': _t(title),
  'summary': _t('Tóm tắt $title'),
  'start': {'title': _t('Có phiếu mới')},
  'nodes': [
    {
      'id': 'accept',
      'kind': 'step',
      'actor': role,
      'title': _t('Nhận việc'),
      'screens': [
        {'label': _t('Tab Sự cố › Nhận việc'), 'mobile': '/technician-home'},
      ],
      'tour': 'locker-tech-incidents',
    },
    {
      'id': 'real',
      'kind': 'decision',
      'title': _t('Có sự cố thật không?'),
      'branches': [
        {
          'label': _t('KHÔNG'),
          'options': [
            {'title': _t('Không xác nhận sự cố'), 'tour': 'kiosk-report', 'outcome': 'stopped'},
          ],
        },
      ],
      'next': _t('CÓ'),
    },
    {'id': 'done', 'kind': 'end', 'outcome': 'done', 'title': _t('Đã giải quyết')},
  ],
});

void main() {
  final processes = [
    _process('ltech-incident', 'LOCKER_TECHNICIAN', 'Xử lý phiếu sự cố'),
    _process('ltech-offline', 'LOCKER_TECHNICIAN', 'Tủ mất kết nối'),
    _process('customer-open', 'CUSTOMER', 'Không mở được ô'),
  ];

  Future<List<String>> pump(WidgetTester tester, {required List<String> viewer, String? focus}) async {
    final calls = <String>[];
    final actions = ProcessActions(
      openScreen: (r) => calls.add('screen:$r'),
      canRunTour: (g) => g.startsWith('locker-tech-'),
      runTour: (g) => calls.add('tour:$g'),
      openManual: (g) => calls.add('manual:$g'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProcessListPage(processes: processes, viewerRoles: viewer, actions: actions, focus: focus),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('KTV tủ: danh sách của vai trò mình, không có chip vai trò khác', (tester) async {
    await pump(tester, viewer: const ['LOCKER_TECHNICIAN']);
    expect(find.byKey(const ValueKey('process-item-ltech-incident')), findsOneWidget);
    expect(find.byKey(const ValueKey('process-item-ltech-offline')), findsOneWidget);
    expect(find.byKey(const ValueKey('process-item-customer-open')), findsNothing);
  });

  testWidgets('admin: chip vai trò đổi danh sách; tìm không dấu', (tester) async {
    await pump(tester, viewer: const ['ADMIN']);
    expect(find.byKey(const ValueKey('process-role-CUSTOMER')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('process-role-CUSTOMER')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('process-item-customer-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('process-item-ltech-incident')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('process-role-LOCKER_TECHNICIAN')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('process-search')), 'mat ket noi');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('process-item-ltech-offline')), findsOneWidget);
    expect(find.byKey(const ValueKey('process-item-ltech-incident')), findsNothing);
  });

  testWidgets('sơ đồ: số / chữ, "Bạn", chạm bước ⇒ mở màn hình + chạy hướng dẫn', (tester) async {
    final calls = await pump(tester, viewer: const ['LOCKER_TECHNICIAN']);
    await tester.tap(find.byKey(const ValueKey('process-item-ltech-incident')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('process-flow-ltech-incident')), findsOneWidget);
    expect(find.text('Bạn'), findsWidgets);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('CÓ'), findsOneWidget);
    expect(find.byKey(const ValueKey('process-open-screen')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('process-node-accept')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('process-open-screen')));
    await tester.tap(find.byKey(const ValueKey('process-run-tour')));
    expect(calls, ['screen:/technician-home', 'tour:locker-tech-incidents']);
  });

  testWidgets('nhóm không chạy được trên app ⇒ "Xem HDSD"; admin xem quy trình KTV không ghi "Bạn"', (tester) async {
    final calls = await pump(tester, viewer: const ['ADMIN'], focus: 'ltech-incident');
    expect(find.byKey(const ValueKey('process-flow-ltech-incident')), findsOneWidget);
    expect(find.text('Bạn'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('process-option-real-0-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('process-run-tour')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('process-open-manual')));
    expect(calls, ['manual:kiosk-report']);
  });
}
