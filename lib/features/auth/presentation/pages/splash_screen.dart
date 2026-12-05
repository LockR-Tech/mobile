import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/routing/app_router.dart';
import 'package:smart_laundry_locker/core/routing/role_routes.dart';
import 'package:smart_laundry_locker/core/services/biometric_service.dart';
import 'package:smart_laundry_locker/core/services/firebase_messaging_service.dart';
import 'package:smart_laundry_locker/core/services/session_service.dart';
import 'package:smart_laundry_locker/core/config/business_config_service.dart';
import 'package:smart_laundry_locker/core/services/token_service.dart';
import 'package:smart_laundry_locker/features/notifications/presentation/providers/notification_provider.dart';
import 'package:smart_laundry_locker/shared/shared.dart';
import 'package:smart_laundry_locker/shared/widgets/app_lottie.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

const String _kFastDeliveryLottie =
    'assets/animations/fast_shopping_delivery.json';

/// Máy chậm / lỗi tải animation: không giữ người dùng ở splash quá mức này.
const Duration _kSplashAnimationWait = Duration(milliseconds: 2500);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Khóa sinh trắc: hiện nút thử lại khi xác thực thất bại/hủy.
  bool _bioBlocked = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnimation;

  /// Xong khi animation Lottie đã tải và dựng (file 236 KB, phân tích trên
  /// luồng giao diện — máy chậm mất cả giây).
  final Completer<void> _lottieReady = Completer<void>();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // Không mờ dần từ 0: máy chậm thì những khung hình đầu chỉ là màn trắng.
    _scaleAnimation = Tween<double>(
      begin: 0.94,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack));
    _animCtrl.forward();

    _checkAuthAndNavigate();
  }

  void _onLottieLoaded() {
    if (!_lottieReady.isCompleted) _lottieReady.complete();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Đọc token song song với lúc chờ animation.
    final hasTokenFuture = TokenService.hasToken();
    await BusinessConfigService.instance.restore();
    final splashDuration = Duration(
      milliseconds: BusinessConfigService.instance.current.splashDurationMs,
    );
    // Đếm giờ từ khi animation đã hiện, không phải từ initState: trước đây máy
    // chậm còn đang phân tích Lottie thì đã hết 0,9 s và chuyển trang.
    await _lottieReady.future.timeout(_kSplashAnimationWait, onTimeout: () {});
    await Future<void>.delayed(splashDuration);
    if (!mounted) return;

    final hasToken = await hasTokenFuture;
    if (!mounted) return;
    if (hasToken) {
      // App-lock sinh trắc học (bật trong Hồ sơ → Bảo mật).
      if (await BiometricService.isEnabled() &&
          await BiometricService.isSupported()) {
        final ok = await BiometricService.authenticate(
          reason: L10n.current.authBiometricReason,
        );
        if (!mounted) return;
        if (!ok) {
          setState(() => _bioBlocked = true);
          return;
        }
      }
      if (!mounted) return;
      await _goToSignedInLanding();
    } else {
      context.go(AppRouter.onboarding);
    }
  }

  Future<void> _goToSignedInLanding() async {
    final pendingLocation = await FirebaseMessagingService.instance
        .consumePendingInitialLocation();
    if (!mounted) return;
    final roles = await TokenService.getCurrentRoles();
    if (!mounted) return;
    try {
      context.read<NotificationProvider>().setActiveRole(primaryRole(roles));
    } catch (_) {
      // Widget tests without NotificationProvider.
    }
    context.go(pendingLocation ?? homeForRoles(roles));
  }

  Future<void> _retryBiometric() async {
    setState(() => _bioBlocked = false);
    final ok = await BiometricService.authenticate(
      reason: context.l10n.authBiometricReason,
    );
    if (!mounted) return;
    if (ok) {
      await _goToSignedInLanding();
    } else {
      setState(() => _bioBlocked = true);
    }
  }

  Future<void> _signOutInstead() async {
    // Đăng xuất dùng chung: gỡ push + thu hồi refresh token rồi mới xoá token.
    await SessionService.logout();
    if (!mounted) return;
    context.go(AppRouter.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: Colors.white),
        child: SafeArea(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Stack(
              children: [
                // Ambient soft decorative circles for subtle depth on white
                Positioned(
                  top: -50,
                  right: -40,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE0F2FE).withValues(alpha: 0.5),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -60,
                  left: -50,
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF0FDF4).withValues(alpha: 0.6),
                    ),
                  ),
                ),

                // Main Content
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),

                        // ── 1. LOGO Ở TRÊN ──────────────────────────────────────
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF0F172A,
                                ).withValues(alpha: 0.08),
                                blurRadius: 20,
                                spreadRadius: 2,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFF0F172A),
                                  child: const Icon(
                                    LucideIcons.box,
                                    size: 40,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // App Name & Tagline
                        const Text(
                          'LOCK.R',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3.5,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            context.l10n.authSplashTagline,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── 2. LOTTIE ANIMATION PHÓNG TO Ở DƯỚI LOGO ────────────
                        Container(
                          width: 320,
                          height: 320,
                          alignment: Alignment.center,
                          child: AppLottie(
                            _kFastDeliveryLottie,
                            animate: true,
                            repeat: true,
                            fit: BoxFit.contain,
                            onLoaded: _onLottieLoaded,
                            // Thiếu/lỗi file: đừng giữ splash tới hết thời gian chờ.
                            fallback: (_) {
                              _onLottieLoaded();
                              return const SizedBox.shrink();
                            },
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── 3. LOADING INDICATOR HOẶC BIOMETRIC PROMPT ──────────
                        if (!_bioBlocked) ...[
                          SizedBox(
                            width: 140,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: const LinearProgressIndicator(
                                minHeight: 4,
                                backgroundColor: Color(0xFFE2E8F0),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF0077B6),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.l10n.commonLoading,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ] else ...[
                          // Biometric prompt card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  context.l10n.authBiometricRequired,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  onPressed: _retryBiometric,
                                  icon: const Icon(
                                    LucideIcons.fingerprint,
                                    size: 20,
                                  ),
                                  label: Text(
                                    context.l10n.authBiometricButton,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF003D5B),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: _signOutInstead,
                                  child: Text(
                                    context.l10n.authLogoutUsePassword,
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
