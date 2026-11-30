import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/payment/data/vietqr_service.dart';

import '../../helpers/test_helpers.dart';

({VietQrService service, DioAdapter adapter, List<String> requests}) _service() {
  final dio = Dio();
  final requests = <String>[];
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options.uri.toString());
        handler.next(options);
      },
    ),
  );
  final adapter = DioAdapter(dio: dio);
  return (service: VietQrService(dio: dio), adapter: adapter, requests: requests);
}

void main() {
  group('buildVietQrPayDeeplink', () {
    test('đúng định dạng dl.vietqr.io/pay, mã ngân hàng viết thường', () {
      expect(
        buildVietQrPayDeeplink(
          appId: 'vcb',
          accountNo: '0123456789',
          bankCode: 'MB',
          amount: 20000,
          transferContent: 'LKR81',
        ),
        'https://dl.vietqr.io/pay?app=vcb&am=20000&tn=LKR81&ba=0123456789@mb'
        '&url=https://app.locker-drone.tech/',
      );
    });

    test('kèm tên tài khoản và trang trả về — thiếu url thì VietQR không tự điền (F3-G15)', () {
      final url = buildVietQrPayDeeplink(
        appId: 'mb',
        accountNo: '0123456789',
        bankCode: 'mb',
        amount: 20000,
        transferContent: 'LKR81',
        accountName: 'CONG TY LOCKR',
        returnUrl: 'https://app.locker-drone.tech/',
      );
      expect(url, contains('&bn=CONG+TY+LOCKR'));
      // `@` trong ba và giá trị url giữ nguyên như tài liệu VietQR.
      expect(url, contains('&ba=0123456789@mb'));
      expect(url, endsWith('&url=https://app.locker-drone.tech/'));
      expect(Uri.parse(url).queryParameters['bn'], 'CONG TY LOCKR');
    });

    test('nội dung trong link chỉ còn chữ, số, khoảng trắng', () {
      final url = buildVietQrPayDeeplink(
        appId: 'tcb',
        accountNo: '123',
        bankCode: 'icb',
        amount: 5000,
        transferContent: 'LKR 42&x',
      );
      expect(url, contains('&tn=LKR+42+x&'));
    });

    test('nội dung đơn thật (có gạch ngang) được bỏ gạch trước khi gửi', () {
      final url = buildVietQrPayDeeplink(
        appId: 'mb',
        accountNo: '0123456789',
        bankCode: 'mb',
        amount: 15000,
        transferContent: 'PAY-85-ORD-20261130-AB12CD',
      );
      expect(url, contains('&tn=PAY85ORD20261130AB12CD&'));
    });
  });

  group('bankAppTransferNote', () {
    test('bỏ gạch, giữ mã đơn khi còn vừa 25 ký tự', () {
      expect(
        bankAppTransferNote('PAY-85-ORD-20261130-AB12CD'),
        'PAY85ORD20261130AB12CD',
      );
      // 5 chữ số: đúng 25 ký tự.
      expect(
        bankAppTransferNote('PAY-12345-ORD-20261130-AB12CD'),
        'PAY12345ORD20261130AB12CD',
      );
    });

    test('quá 25 ký tự ⇒ chỉ còn PAY + số đơn (đủ để webhook khớp)', () {
      expect(bankAppTransferNote('PAY-950123-ORD-20261130-AB12CD'), 'PAY950123');
    });

    test('phần sau là số ⇒ bỏ hẳn, không dính vào số đơn', () {
      expect(bankAppTransferNote('PAY-83-1791877232939'), 'PAY83');
      expect(bankAppTransferNote('PAY-83-12'), 'PAY83');
    });

    test('PAY-{id}, chữ thường, dấu cách', () {
      expect(bankAppTransferNote('PAY-85'), 'PAY85');
      expect(bankAppTransferNote('pay 85'), 'PAY85');
    });

    test('mẫu khác ⇒ giữ nội dung, chỉ bỏ ký tự đặc biệt', () {
      expect(bankAppTransferNote('LKR81'), 'LKR81');
      expect(bankAppTransferNote('ORD-20261130-AB12CD'), 'ORD 20261130 AB12CD');
    });

    test('chuỗi gửi đi luôn khớp lại đúng số đơn theo mẫu của webhook SePay', () {
      // Cùng mẫu với PAY_PATTERN của backend SepayService.
      final webhook = RegExp(r'PAY[-_\s]?([0-9]+)', caseSensitive: false);
      for (final id in ['1', '85', '4096', '12345', '950123', '1234567890']) {
        for (final tail in ['', '-ORD-20261130-AB12CD', '-ORD-20261130-1', '-1791877232939']) {
          final note = bankAppTransferNote('PAY-$id$tail');
          expect(webhook.firstMatch(note)!.group(1), id, reason: 'PAY-$id$tail → $note');
          expect(note.length, lessThanOrEqualTo(bankAppNoteMaxLength));
          expect(note, matches(RegExp(r'^[A-Z0-9 ]+$')));
        }
      }
    });
  });

  group('bankCodeForBin', () {
    test('tra GET /v2/banks (bin → code viết thường) và nhớ lại', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/banks',
        (server) => server.reply(200, {
          'code': '00',
          'data': [
            {'bin': '970422', 'code': 'MB', 'shortName': 'MBBank'},
            {'bin': '970999', 'code': 'NEWB', 'shortName': 'Ngân hàng mới'},
          ],
        }),
      );

      expect(await s.service.bankCodeForBin('970422'), 'mb');
      expect(await s.service.bankCodeForBin('970999'), 'newb');
      expect(s.requests.where((u) => u.endsWith('/v2/banks')), hasLength(1));
    });

    test('API lỗi ⇒ dùng bảng mã dự phòng, lần sau thử gọi lại', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/banks',
        (server) => server.reply(500, {'code': '99'}),
      );

      expect(await s.service.bankCodeForBin('970436'), 'vcb');
      expect(await s.service.bankCodeForBin('970422'), 'mb');
      // Lỗi không được nhớ ⇒ mỗi lần tra đều thử API lại.
      expect(s.requests.where((u) => u.endsWith('/v2/banks')), hasLength(2));
    });

    test('API thiếu BIN ⇒ dự phòng; không có ở đâu ⇒ null', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/banks',
        (server) => server.reply(200, {
          'data': [
            {'bin': '970999', 'code': 'NEWB'},
          ],
        }),
      );

      expect(await s.service.bankCodeForBin('970407'), 'tcb');
      expect(await s.service.bankCodeForBin('123456'), isNull);
    });
  });

  group('bankApps', () {
    test('giữ mọi app (kể cả autofill 0), theo nền tảng, nhớ lại', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/android-app-deeplinks',
        (server) => server.reply(200, {
          'apps': [
            {
              'appId': 'vcb',
              'appName': 'Vietcombank',
              'appLogo': 'https://img/vcb.png',
              'deeplink': 'https://dl.vietqr.io/pay?app=vcb',
              'autofill': 1,
            },
            {'appId': 'old', 'appName': 'App cũ', 'autofill': 0},
            {'appId': 'mb', 'appName': 'MB Bank', 'autofill': 1},
          ],
        }),
      );

      final apps = await s.service.bankApps(ios: false);
      // App tự điền lên đầu, giữ thứ tự VietQR trong từng nhóm.
      expect(apps.map((a) => a.appId), ['vcb', 'mb', 'old']);
      expect(apps.first.appLogo, 'https://img/vcb.png');
      await s.service.bankApps(ios: false);
      expect(
        s.requests.where((u) => u.endsWith('/android-app-deeplinks')),
        hasLength(1),
      );
    });

    test('iOS gọi ios-app-deeplinks', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/ios-app-deeplinks',
        (server) => server.reply(200, {
          'apps': [
            {'appId': 'tcb', 'appName': 'Techcombank', 'autofill': 1},
          ],
        }),
      );

      final apps = await s.service.bankApps(ios: true);
      expect(apps.single.appName, 'Techcombank');
    });

    test('warmUp tải sẵn cả app lẫn mã BIN và không ném lỗi khi mạng lỗi', () async {
      final s = _service();
      s.adapter.onGet(
        'https://api.vietqr.io/v2/android-app-deeplinks',
        (server) => server.reply(200, {
          'apps': [
            {'appId': 'mb', 'appName': 'MB Bank', 'autofill': 1},
          ],
        }),
      );
      s.adapter.onGet(
        'https://api.vietqr.io/v2/banks',
        (server) => server.reply(500, {'error': 'down'}),
      );

      await s.service.warmUp(ios: false, bankBin: '970422');

      expect(await s.service.bankApps(ios: false), hasLength(1));
      // Đã cache từ warmUp => không gọi lại android-app-deeplinks nữa.
      expect(
        s.requests.where((u) => u.endsWith('/android-app-deeplinks')),
        hasLength(1),
      );
      // Fallback vẫn trả về 'mb' cho MB Bank khi API /banks lỗi.
      expect(await s.service.bankCodeForBin('970422'), 'mb');
    });
  });
}
