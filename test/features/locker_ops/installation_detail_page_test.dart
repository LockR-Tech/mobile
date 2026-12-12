import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/installation_api.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/pages/installation_detail_page.dart';

import '../../helpers/test_helpers.dart';

class _FakeInstallationApi extends InstallationApi {
  _FakeInstallationApi() : super(dio: createMockDio().dio);

  final List<({String item, String status, String? note})> checkCalls = [];
  bool submitted = false;

  final Map<String, String> _statuses = {
    'MOUNTING': InstallationCheckStatus.passed,
    'NETWORK': InstallationCheckStatus.pending,
    'CONTROLLER': InstallationCheckStatus.pending,
    'HARDWARE_CONFIG': InstallationCheckStatus.pending,
    'BOX_TEST': InstallationCheckStatus.pending,
    'LID': InstallationCheckStatus.pending,
    'KIOSK': InstallationCheckStatus.passed,
    'BLUETOOTH': InstallationCheckStatus.passed,
  };

  final Map<String, String?> _verifiedBy = {
    'MOUNTING': 'TECHNICIAN',
    'KIOSK': 'TECHNICIAN',
    'BLUETOOTH': 'TECHNICIAN',
  };

  Installation _build() {
    final labels = {
      'MOUNTING': 'Lắp đặt cố định & cấp điện',
      'NETWORK': 'Kết nối mạng (bộ điều khiển online)',
      'CONTROLLER': 'Gán bộ điều khiển & cài sơ đồ ô',
      'HARDWARE_CONFIG': 'Áp cấu hình phần cứng',
      'BOX_TEST': 'Mở thử từng ô',
      'LID': 'Thử nắp trượt / bãi đáp',
      'KIOSK': 'Màn hình kiosk hoạt động',
      'BLUETOOTH': 'Mở ô bằng Bluetooth',
    };
    const autoItems = {'NETWORK', 'CONTROLLER', 'HARDWARE_CONFIG', 'BOX_TEST', 'LID'};
    const photoItems = {'MOUNTING', 'KIOSK'};
    const naItems = {'LID', 'BLUETOOTH'};

    final missing = <String>[
      for (final entry in _statuses.entries)
        if (entry.value != InstallationCheckStatus.passed &&
            entry.value != InstallationCheckStatus.notApplicable)
          'bước "${labels[entry.key]}" chưa đạt',
    ];

    return Installation(
      id: 10,
      lockerId: 1,
      lockerCode: 'TU-01',
      lockerName: 'Tủ Demo',
      status: submitted ? InstallationStatus.submitted : InstallationStatus.inProgress,
      readyToSubmit: !submitted && missing.isEmpty,
      missing: missing,
      checks: [
        for (final entry in labels.entries)
          InstallationCheck(
            item: entry.key,
            label: entry.value,
            status: _statuses[entry.key]!,
            auto: autoItems.contains(entry.key),
            photoRequired: photoItems.contains(entry.key),
            notApplicableAllowed: naItems.contains(entry.key),
            verifiedBy: _verifiedBy[entry.key],
            photoCount: photoItems.contains(entry.key) ? 1 : 0,
            boxes: entry.key == 'BOX_TEST'
                ? const [
                    InstallationBoxResult(boxId: 1, boxNumber: 1, status: InstallationCheckStatus.pending),
                    InstallationBoxResult(boxId: 2, boxNumber: 2, status: InstallationCheckStatus.pending),
                  ]
                : const [],
          ),
      ],
      photos: const [
        InstallationPhoto(id: 1, item: 'MOUNTING', url: 'https://example.com/m.jpg'),
        InstallationPhoto(id: 2, item: 'KIOSK', url: 'https://example.com/k.jpg'),
        InstallationPhoto(id: 3, item: null, url: 'https://example.com/s1.jpg'),
        InstallationPhoto(id: 4, item: null, url: 'https://example.com/s2.jpg'),
      ],
    );
  }

  @override
  Future<Installation> detail(int id) async => _build();

  @override
  Future<Installation> updateCheck(int id, String item, String status, {String? note}) async {
    checkCalls.add((item: item, status: status, note: note));
    _statuses[item] = status;
    _verifiedBy[item] = status == InstallationCheckStatus.pending ? null : 'TECHNICIAN';
    return _build();
  }

  @override
  Future<Installation> submit(int id) async {
    submitted = true;
    return _build();
  }
}

void main() {
  setUp(() {
    createMockApiClient();
    mockSecureStorage({
      'access_token': makeFakeJwt(sub: '21', roles: ['LOCKER_TECHNICIAN']),
    });
  });

  testWidgets(
    'KTV mobile bấm xác nhận đạt trực tiếp các mục không cần admin hoặc phần cứng',
    (tester) async {
      final api = _FakeInstallationApi();
      await tester.pumpWidget(
        MaterialApp(
          builder: smartDialogBuilder(),
          navigatorObservers: smartDialogObservers,
          home: InstallationDetailPage(installationId: 10, api: api),
        ),
      );
      await tester.pumpAndSettle();

      // Các mục auto trước đây (NETWORK, CONTROLLER, HARDWARE_CONFIG, BOX_TEST, LID)
      // nay đều có nút Xác nhận đạt trên mobile cho KTV demo.
      expect(find.text(L10n.current.instConfirmPassed), findsNWidgets(5));

      for (final expectedItem in [
        'NETWORK',
        'CONTROLLER',
        'HARDWARE_CONFIG',
        'BOX_TEST',
        'LID',
      ]) {
        final confirmBtn = find.text(L10n.current.instConfirmPassed).first;
        await tester.ensureVisible(confirmBtn);
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();
        expect(api.checkCalls.last.item, expectedItem);
        expect(api.checkCalls.last.status, InstallationCheckStatus.passed);
      }

      expect(find.text(L10n.current.instConfirmPassed), findsNothing);
      expect(find.text(L10n.current.instSubmit), findsOneWidget);

      await tester.tap(find.text(L10n.current.instSubmit));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(L10n.current.instSubmit)));
      await tester.pumpAndSettle();

      expect(api.submitted, isTrue);
    },
  );
}

