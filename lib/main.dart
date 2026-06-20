import 'package:flutter/material.dart';

import 'controllers/auth_controller.dart';
import 'controllers/booking_controller.dart';
import 'controllers/complaint_controller.dart';
import 'controllers/checkout_controller.dart';
import 'core/theme/app_theme.dart';
import 'views/home_page.dart';
import 'views/login_page.dart';
import 'views/reset_password_page.dart';
import 'views/register_page.dart';
import 'services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.init();

  // Test database connection
  await SupabaseService.testConnection();

  runApp(const DapurLinkApp());
}

// Global scaffold messenger key for showing SnackBars from contexts
// that are above MaterialApp (e.g., during auth flows).
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class DapurLinkApp extends StatefulWidget {
  const DapurLinkApp({super.key});

  @override
  State<DapurLinkApp> createState() => _DapurLinkAppState();
}

class _DapurLinkAppState extends State<DapurLinkApp> {
  final AuthController authController = AuthController();
  final BookingController bookingController = BookingController();
  final ComplaintController complaintController = ComplaintController();
  final CheckoutController checkoutController = CheckoutController();
  bool showRegister = false;
  bool showResetPage = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _checkForRecoveryLink();
    // Listen to auth state changes for password recovery events
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        setState(() {
          showResetPage = true;
        });
      }
    });
  }

  void _checkForRecoveryLink() {
    final qp = Uri.base.queryParameters;
    final hasRecovery =
        qp.containsKey('type') && qp['type'] == 'recovery' ||
        qp.containsKey('access_token') ||
        qp.containsKey('refresh_token') ||
        qp.containsKey('code');

    if (hasRecovery) {
      setState(() {
        showResetPage = true;
      });
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      await authController.getCurrentUser();
      setState(() {});
    } catch (_) {
      // ignore errors during startup
    }
  }

  Future<String?> handleLogin(String email, String password) async {
    try {
      final result = await authController.login(email, password);
      if (result == null) {
        setState(() {});
      }
      return result;
    } catch (_) {
      return 'unexpected_error';
    }
  }

  Future<String?> handleResetPassword(String email) async {
    try {
      final redirectTo = kIsWeb
          ? '${Uri.base.origin}/'
          : 'dapurlinkkuo://reset-password';
      return await authController.resetPassword(email, redirectTo: redirectTo);
    } catch (_) {
      return 'Tidak dapat menghantar emel tetapan semula. Sila semak alamat emel anda.';
    }
  }

  Future<String?> handleRegister(
    String name,
    String email,
    String password,
  ) async {
    try {
      final result = await authController.register(name, email, password);

      if (result == null && mounted) {
        setState(() {
          showRegister = false;
        });
      }

      return result;
    } catch (_) {
      return 'Pendaftaran gagal. Sila cuba lagi.';
    }
  }

  Future<void> handleLogout() async {
    await authController.logout();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = authController.currentUser;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DapurLink KUO',
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: showResetPage
          ? ResetPasswordPage(
              authController: authController,
              onLogin: handleLogin,
              onResetPassword: handleResetPassword,
              onShowRegister: () {
                setState(() {
                  showRegister = true;
                });
              },
            )
          : currentUser == null
          ? showRegister
                ? RegisterPage(
                    onRegister: handleRegister,
                    onShowLogin: () {
                      setState(() {
                        showRegister = false;
                      });
                    },
                  )
                : LoginPage(
                    onLogin: handleLogin,
                    onResetPassword: handleResetPassword,
                    onShowRegister: () {
                      setState(() {
                        showRegister = true;
                      });
                    },
                  )
          : HomePage(
              user: currentUser,
              authController: authController,
              bookingController: bookingController,
              complaintController: complaintController,
              checkoutController: checkoutController,
              onLogout: handleLogout,
            ),
    );
  }
}
