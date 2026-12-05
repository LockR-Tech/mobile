import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/network/api_client.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/notification_deep_link.dart';
import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/notifications/domain/entities/delivery_notification.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

/// Top-level background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  debugPrint("Handling a background message: ${message.messageId}");
}

class FirebaseMessagingService {
  FirebaseMessagingService._();
  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  /// Push cập nhật chuyến giao drone cho customer. Giữ các type cũ trong thời
  /// gian chuyển contract; type chuẩn mới dùng một event cho mọi stage.
  static const Set<String> droneDeliveryTypes = customerDroneDeliveryTypes;

  static const Set<String> maintenanceDroneTypes = droneDispatchTypes;

  static bool _isDroneDeliveryType(Object? type) =>
      type is String && droneDeliveryTypes.contains(type);

  static bool _isMaintenanceDroneType(Object? type) =>
      type is String && maintenanceDroneTypes.contains(type);

  FirebaseMessaging get _firebaseMessaging => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final StreamController<RemoteMessage> _messageStreamController =
      StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get onMessageReceived =>
      _messageStreamController.stream;

  bool _initialized = false;
  Completer<void>? _initCompleter;
  String? _pendingInitialLocation;

  /// Lưu lại ApiClient (sau khi đăng nhập) để có thể tự đăng ký lại token khi
  /// FCM xoay vòng token (onTokenRefresh) mà không cần truyền lại từ UI.
  ApiClient? _apiClient;

  /// Chờ `init()` (nếu đang chạy) rồi lấy đường dẫn từ thông báo đã mở app lúc
  /// app đang tắt hoàn toàn, dùng một lần rồi xoá để `SplashScreen` không ghi đè.
  Future<String?> consumePendingInitialLocation({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final completer = _initCompleter;
    if (!_initialized && completer == null) {
      final pending = _pendingInitialLocation;
      _pendingInitialLocation = null;
      return pending;
    }
    if (completer != null && !completer.isCompleted) {
      await completer.future.timeout(timeout, onTimeout: () {});
    }
    final pending = _pendingInitialLocation;
    _pendingInitialLocation = null;
    return pending;
  }

  @visibleForTesting
  void setPendingInitialLocationForTest(String? location) {
    _pendingInitialLocation = location;
  }

  Future<void> init() async {
    if (_initialized) return;
    if (_initCompleter != null) return _initCompleter!.future;
    final completer = Completer<void>();
    _initCompleter = completer;

    try {

    // 1. Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: false, // handled below via requestPermission
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Bấm vào banner local (lúc app foreground): parse JSON payload rồi
        // deep-link như khi bấm noti hệ thống.
        debugPrint('Notification tapped: ${response.payload}');
        final raw = response.payload;
        if (raw == null || raw.isEmpty) return;
        try {
          final data = jsonDecode(raw);
          if (data is Map) {
            _handleTapData(Map<String, dynamic>.from(data));
          }
        } catch (e) {
          debugPrint('Cannot parse notification payload: $e');
        }
      },
    );

    // Create Android Notification Channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'aisl_high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // 2. Quyền thông báo xin sau, khi đã đăng nhập vào app
    //    ([updateBackendDeviceToken] → [requestPermission]) — không bật hộp
    //    thoại đè lên splash lúc mở app.

    // iOS: Allow FCM to show banners while app is in foreground
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    // 3. Set the background messaging handler early on, as a named top-level function
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 4. Setup foreground messaging listeners
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 5. Handle any interaction when app is in background or terminated
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // 6. Check if app was opened via a notification when terminated.
    // Store the resolved deep-link so SplashScreen routes there after auth/biometric
    // checks instead of overwriting it with homeForRoles(roles).
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint("Initial message opened app: ${initialMessage.data}");
      final location = await _resolveTapLocation(initialMessage.data);
      _pendingInitialLocation = location ?? AppRouter.notifications;
    }

    // 7. Xử lý token bị xoay vòng (refresh): đăng ký lại token mới lên backend
    //    để thiết bị không bị "mất" khỏi danh sách nhận noti.
    _firebaseMessaging.onTokenRefresh.listen(_onTokenRefresh);

    _initialized = true;
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  bool _permissionRequested = false;

  /// Xin quyền thông báo (Android 13+ và iOS) — một lần mỗi phiên chạy app; đã
  /// cho/đã từ chối thì hệ điều hành không hỏi lại.
  Future<void> requestPermission() async {
    if (kIsWeb || _permissionRequested) return;
    _permissionRequested = true;
    try {
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      debugPrint('User granted permission: ${settings.authorizationStatus}');
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// Get the device FCM token (useful for sending to your backend to register this device)
  Future<String?> getToken() async {
    // Web chỉ dùng Firebase Auth: chưa có service worker/VAPID cho push, gọi
    // getToken sẽ bật hộp xin quyền thông báo rồi lỗi.
    if (kIsWeb) return null;
    try {
      String? token = await _firebaseMessaging.getToken();
      debugPrint("FCM Token: $token");
      return token;
    } catch (e) {
      debugPrint("Error getting FCM token: $e");
      return null;
    }
  }

  /// Sync device token to backend using general API client.
  /// Lưu lại [apiClient] để dùng cho onTokenRefresh về sau.
  Future<void> updateBackendDeviceToken(ApiClient apiClient) async {
    _apiClient = apiClient;
    await requestPermission();
    final token = await getToken();
    if (token != null) {
      await _registerToken(token);
    }
  }

  /// Đổi ngôn ngữ app ⇒ đăng ký lại token để backend gửi push đúng ngôn ngữ
  /// (header `X-App-Language` đi kèm request). Chưa đăng nhập thì bỏ qua.
  Future<void> syncLanguage() async {
    if (_apiClient == null) return;
    final token = await getToken();
    if (token != null) {
      await _registerToken(token);
    }
  }

  /// Khi FCM xoay vòng token: đăng ký lại token mới (nếu đã có ApiClient sau
  /// đăng nhập).
  void _onTokenRefresh(String token) {
    debugPrint("FCM token refreshed");
    if (_apiClient != null) {
      unawaited(_registerToken(token));
    }
  }

  /// Gửi token (kèm deviceType/deviceId ổn định) lên backend để đăng ký nhận
  /// noti cho user hiện tại (backend lấy userId từ JWT).
  Future<void> _registerToken(String token) async {
    final apiClient = _apiClient;
    if (apiClient == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      String? deviceId = prefs.getString('aisl_app_device_id');
      if (deviceId == null) {
        deviceId =
            'DEV-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(99999)}';
        await prefs.setString('aisl_app_device_id', deviceId);
      }

      final String platform = defaultTargetPlatform == TargetPlatform.iOS
          ? 'IOS'
          : 'ANDROID';

      final response = await apiClient.post(
        '/api/notifications/fcm-tokens',
        data: {'token': token, 'deviceType': platform, 'deviceId': deviceId},
      );
      debugPrint(
        "FCM Token successfully registered with backend: ${response.statusCode}",
      );
    } catch (e) {
      debugPrint("Failed to update device token on backend: $e");
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Got a message whilst in the foreground!');
    debugPrint('Message data: ${message.data}');

    if (message.notification != null) {
      debugPrint(
        'Message also contained a notification: ${message.notification}',
      );
    }

    final type = message.data['type']?.toString();
    final delivery = DeliveryNotification.fromData(message.data);

    // Push to stream so listeners (like NotificationProvider) can refresh
    _messageStreamController.add(message);

    // Always show a local notification banner (handles both notification+data
    // messages and pure data-only messages from the backend)
    unawaited(
      _showLocalNotification(message).then((shown) {
        // Đã có banner hệ thống thì không toast trùng (trước đây mỗi noti vừa banner vừa toast, toast
        // chồng lên thông báo của chính thao tác vừa bấm). Chỉ toast khi banner không hiện được
        // (tắt quyền thông báo…), và không toast cho noti giao hàng.
        if (shown ||
            _isDroneDeliveryType(type) ||
            _isMaintenanceDroneType(type) ||
            delivery != null) {
          return;
        }
        final title =
            message.notification?.title ??
            message.data['title'] as String? ??
            L10n.current.notifNew;
        SmartDialog.showToast(title);
      }),
    );
  }

  /// `true` khi banner hệ thống đã hiện.
  Future<bool> _showLocalNotification(RemoteMessage message) async {
    // Với noti giao hàng (data-only), lấy title/body theo status nếu thiếu.
    final delivery = DeliveryNotification.fromData(message.data);

    // Prefer the FCM notification object; fall back to data fields
    // (data-only messages from the backend will not have a notification object)
    final title =
        message.notification?.title ??
        message.data['title'] as String? ??
        delivery?.displayTitle ??
        L10n.current.commonNotifications;
    final body =
        message.notification?.body ??
        message.data['content'] as String? ??
        message.data['body'] as String? ??
        delivery?.displayBody ??
        '';

    if (title.isEmpty && body.isEmpty) return false;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'aisl_high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      final enabled = await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
      if (enabled == false) return false;
      await _localNotificationsPlugin.show(
        id: message.hashCode,
        title: title,
        body: body,
        notificationDetails: platformDetails,
        // Payload dạng JSON để khi bấm vào banner foreground có thể parse lại
        // data (orderId/status...) và deep-link đúng màn.
        payload: jsonEncode(message.data),
      );
      return true;
    } catch (e) {
      debugPrint('Local notification failed: $e');
      return false;
    }
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint("Message opened app: ${message.data}");
    _handleTapData(message.data);
  }

  /// Điều hướng khi người dùng bấm vào noti (background/terminated qua
  /// onMessageOpenedApp/getInitialMessage, hoặc foreground qua local-notif).
  ///
  /// Màn đích theo type + VAI TRÒ người đang đăng nhập (xem
  /// `notification_deep_link.dart`); không có màn riêng ⇒ danh sách Thông báo.
  void _handleTapData(Map<String, dynamic> data) {
    unawaited(_openForTap(data));
  }

  Future<String?> _resolveTapLocation(Map<String, dynamic> data) async {
    final delivery = DeliveryNotification.fromData(data);
    final resolvedRefType =
        data['referenceType']?.toString() ??
        (delivery != null ? 'DELIVERY' : null);
    try {
      final roles = await TokenService.getCurrentRoles();
      final targetRole = targetRoleForNotification(
        type: data['type']?.toString(),
        referenceType: resolvedRefType,
        userRoles: roles,
      );
      if (targetRole != null) {
        if (targetRole != primaryRole(roles)) {
          await ActiveRole.choose(targetRole);
        }
        final ctx = AppRouter.navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          try {
            ctx.read<NotificationProvider>().setActiveRole(targetRole);
          } catch (_) {}
        }
      }
      return await resolveNotificationLocation(
        type: data['type']?.toString(),
        // Noti huỷ nhiệm vụ chỉ mang `referenceId`, không có `orderId`.
        referenceId: (data['referenceId'] ?? data['orderId'])?.toString(),
        // Payload {orderId, status} chỉ do endpoint mốc chặng giao drone gửi
        // (referenceType = DELIVERY).
        referenceType: resolvedRefType,
        orderId: data['orderId']?.toString(),
      );
    } catch (e) {
      debugPrint('Cannot resolve notification route: $e');
      return null;
    }
  }

  Future<void> _openForTap(Map<String, dynamic> data) async {
    final location = await _resolveTapLocation(data);
    final target = location ?? AppRouter.notifications;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = AppRouter.navigatorKey.currentContext;
      if (context == null) {
        _pendingInitialLocation = target;
        return;
      }
      context.go(target);
    });
    // Bảo đảm có frame để callback trên chạy (sau await có thể chưa có frame nào).
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
