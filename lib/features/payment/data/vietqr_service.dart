import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Một app ngân hàng trong danh sách deeplink của VietQR
/// (`GET https://api.vietqr.io/v2/{android|ios}-app-deeplinks`).
class VietQrBankApp {
  const VietQrBankApp({
    required this.appId,
    required this.appName,
    this.appLogo,
    this.deeplink,
    this.autofill = false,
  });

  final String appId;
  final String appName;
  final String? appLogo;
  final String? deeplink;

  /// App tự điền STK, số tiền, nội dung từ link `dl.vietqr.io/pay`.
  final bool autofill;

  static VietQrBankApp? fromJson(Object? json) {
    if (json is! Map) return null;
    final appId = json['appId']?.toString().trim() ?? '';
    if (appId.isEmpty) return null;
    final name = json['appName']?.toString().trim();
    final autofill = json['autofill'];
    return VietQrBankApp(
      appId: appId,
      appName: name == null || name.isEmpty ? appId : name,
      appLogo: json['appLogo']?.toString(),
      deeplink: json['deeplink']?.toString(),
      autofill: autofill == 1 || autofill == true || autofill == '1',
    );
  }
}

/// Trang trả về sau khi chuyển khoản xong (tham số `url` của VietQR).
const String vietQrReturnUrl = 'https://app.locker-drone.tech/';

/// Độ dài tối đa của nội dung chuyển khoản trong link mở app ngân hàng (giới hạn trường nội dung của mã VietQR).
const int bankAppNoteMaxLength = 25;

/// Nội dung chuyển khoản gửi sang app ngân hàng: CHỈ chữ không dấu, số, khoảng trắng và ngắn.
///
/// Casso (chủ `dl.vietqr.io`) chỉ nhận "chữ không dấu, số và khoảng trắng"; nội dung của đơn có gạch ngang
/// (`PAY-85-ORD-20261130-AB12CD`) có thể bị từ chối ⇒ app ngân hàng vẫn mở nhưng trống. Webhook SePay khớp đơn
/// theo `PAY` + số đơn (có hay không có gạch), nên bỏ gạch — và bỏ mã đơn khi quá dài — vẫn khớp đúng đơn.
/// Nội dung không theo mẫu `PAY<số đơn>` chỉ bỏ ký tự đặc biệt, không cắt (cắt là mất mã để khớp).
String bankAppTransferNote(String content) {
  final order = RegExp(r'^\s*PAY[-_\s]?(\d+)(.*)$', caseSensitive: false)
      .firstMatch(content);
  if (order == null) {
    return content
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), ' ')
        .trim();
  }
  final base = 'PAY${order.group(1)}';
  // Phần sau phải mở đầu bằng chữ: số dính ngay sau số đơn sẽ làm webhook đọc sai số đơn.
  final rest = order.group(2)!.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '');
  final full = '$base$rest';
  if (RegExp(r'^[A-Za-z]').hasMatch(rest) && full.length <= bankAppNoteMaxLength) {
    return full;
  }
  return base;
}

/// Link mở app ngân hàng [appId] với tài khoản nhận, số tiền và nội dung đã
/// điền sẵn — khách chỉ cần xác nhận chuyển khoản.
///
/// `https://dl.vietqr.io/pay?app=<appId>&am=<số tiền>&tn=<nội dung>&ba=<stk>@<mã ngân hàng>&bn=<tên TK>&url=<trang trả về>`
///
/// Theo tài liệu VietQR (vietqr.io/deeplink) `url` là BẮT BUỘC: thiếu nó, dl.vietqr.io chuyển thẳng sang
/// `intent://` trống (app ngân hàng mở ra không có gì — lỗi đã gặp 2026-11-07); có `url` thì trang trung
/// gian của VietQR nhận thông tin rồi mới mở app với STK, số tiền, nội dung điền sẵn (app `autofill = 1`).
/// `@` trong `ba` và giá trị `url` giữ nguyên, phần còn lại mã hoá query (dấu cách → `+`).
/// `tn` đi qua [bankAppTransferNote].
String buildVietQrPayDeeplink({
  required String appId,
  required String accountNo,
  required String bankCode,
  required int amount,
  required String transferContent,
  String? accountName,
  String returnUrl = vietQrReturnUrl,
}) {
  String enc(String v) => Uri.encodeQueryComponent(v.trim());
  final name = accountName?.trim();
  final bn = name == null || name.isEmpty ? '' : '&bn=${enc(name)}';
  return 'https://dl.vietqr.io/pay'
      '?app=${enc(appId)}'
      '&am=$amount'
      '&tn=${enc(bankAppTransferNote(transferContent))}'
      '&ba=${enc(accountNo)}@${enc(bankCode.toLowerCase())}'
      '$bn'
      '&url=$returnUrl';
}

/// Gọi API công khai của VietQR (danh sách app ngân hàng, bảng BIN → mã ngân
/// hàng). Dùng Dio riêng, KHÔNG gắn token đăng nhập của Lock.R. Kết quả được
/// nhớ trong phiên chạy app; lỗi thì không nhớ để lần sau thử lại.
class VietQrService {
  VietQrService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  static final VietQrService instance = VietQrService();

  static const String _apiBase = 'https://api.vietqr.io/v2';

  final Dio _dio;
  final Map<String, List<VietQrBankApp>> _appsByPlatform = {};
  Map<String, String>? _binToCode;

  /// BIN NAPAS → mã ngân hàng VietQR (viết thường) của các ngân hàng phổ biến,
  /// dùng khi không gọi được `GET /v2/banks` (mạng lỗi, API đổi). Chỉ là mã
  /// ngân hàng — không chứa tài khoản nào.
  @visibleForTesting
  static const Map<String, String> fallbackBankCodes = {
    '970415': 'icb', // VietinBank
    '970436': 'vcb', // Vietcombank
    '970418': 'bidv', // BIDV
    '970405': 'vba', // Agribank
    '970422': 'mb', // MB Bank
    '970407': 'tcb', // Techcombank
    '970416': 'acb', // ACB
    '970432': 'vpb', // VPBank
    '970423': 'tpb', // TPBank
    '970403': 'stb', // Sacombank
    '970437': 'hdb', // HDBank
    '970441': 'vib', // VIB
    '970443': 'shb', // SHB
    '970448': 'ocb', // OCB
  };

  /// App ngân hàng trong danh sách deeplink của VietQR, theo nền tảng.
  Future<List<VietQrBankApp>> bankApps({required bool ios}) async {
    final platform = ios ? 'ios' : 'android';
    final cached = _appsByPlatform[platform];
    if (cached != null) return cached;

    final response = await _dio.get<dynamic>('$_apiBase/$platform-app-deeplinks');
    final data = response.data;
    final Object? list = data is Map ? (data['apps'] ?? data['data']) : data;
    // Mọi app ngân hàng (không lọc theo `autofill` — cờ đó từng giấu Vietcombank); app tự điền được xếp
    // lên đầu, giữ thứ tự của VietQR trong từng nhóm. App không tự điền thì khách quét mã VietQR đã lưu.
    final all = <VietQrBankApp>[
      if (list is List)
        for (final item in list)
          if (VietQrBankApp.fromJson(item) case final app?) app,
    ];
    final apps = [
      ...all.where((a) => a.autofill),
      ...all.where((a) => !a.autofill),
    ];
    if (apps.isNotEmpty) _appsByPlatform[platform] = apps;
    return apps;
  }

  /// Mã ngân hàng VietQR (viết thường, vd. `mb`) của [bin] để dựng link
  /// `dl.vietqr.io`. Tra `GET /v2/banks` (nhớ lại), lỗi hoặc không thấy thì
  /// dùng [fallbackBankCodes]; vẫn không có ⇒ `null`.
  Future<String?> bankCodeForBin(String bin) async {
    final key = bin.trim();
    var table = _binToCode;
    if (table == null) {
      try {
        table = await _loadBanks(fastFallback: fallbackBankCodes.containsKey(key));
        if (table.isNotEmpty) _binToCode = table;
      } catch (e) {
        debugPrint('VietQR banks lookup failed: $e');
      }
    }
    return table?[key] ?? fallbackBankCodes[key];
  }

  /// Tải sẵn danh sách app + mã BIN từ VietQR ngay khi hiện màn QR để lúc
  /// khách bấm mở app ngân hàng không bị khựng chờ mạng chậm.
  Future<void> warmUp({required bool ios, String? bankBin}) async {
    try {
      final futures = <Future<Object?>>[bankApps(ios: ios)];
      if (bankBin != null && bankBin.trim().isNotEmpty) {
        futures.add(bankCodeForBin(bankBin));
      }
      await Future.wait(futures);
    } catch (_) {
      // Dự phòng đã có fallback cục bộ và lỗi thực tế sẽ hiển thị khi người dùng bấm chọn.
    }
  }

  Future<Map<String, String>> _loadBanks({bool fastFallback = false}) async {
    final response = await _dio.get<dynamic>(
      '$_apiBase/banks',
      options: fastFallback
          ? Options(
              sendTimeout: const Duration(seconds: 3),
              receiveTimeout: const Duration(seconds: 3),
            )
          : null,
    );
    final data = response.data;
    final Object? list = data is Map ? data['data'] : data;
    final table = <String, String>{};
    if (list is List) {
      for (final item in list) {
        if (item is! Map) continue;
        final bin = item['bin']?.toString().trim();
        final code = item['code']?.toString().trim();
        if (bin != null && bin.isNotEmpty && code != null && code.isNotEmpty) {
          table[bin] = code.toLowerCase();
        }
      }
    }
    return table;
  }
}
