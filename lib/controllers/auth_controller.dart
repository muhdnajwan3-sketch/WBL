import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../services/supabase_service.dart';

class AuthController extends ChangeNotifier {
  AppUser? currentUser;
  bool loading = false;

  Future<String?> login(String email, String password) async {
    loading = true;
    notifyListeners();

    try {
      final response = await SupabaseService.signIn(email, password);

      if (response.user == null) {
        return 'invalid_credentials';
      }

      final profile = await SupabaseService.fetchProfile(email);
      final userFullName = profile.isNotEmpty
          ? profile.first['full_name']?.toString() ?? email
          : email;

      currentUser = AppUser(fullName: userFullName, email: email);
      loading = false;
      notifyListeners();
      return null;
    } catch (e) {
      loading = false;
      notifyListeners();

      debugPrint('✗ Login error: $e');

      if (e is AuthApiException &&
          (e.message.contains('Invalid login credentials') ||
              e.code == 'invalid_credentials')) {
        debugPrint('✗ Invalid credentials');
        return 'invalid_credentials';
      }

      debugPrint('✗ Unexpected login error: $e');
      return 'unexpected_error';
    }
  }

  Future<String?> register(String name, String email, String password) async {
    loading = true;
    notifyListeners();

    try {
      final response = await SupabaseService.signUp(
        email,
        password,
        metadata: {'full_name': name},
      );

      if (response.user == null) {
        return 'Pendaftaran gagal. Sila cuba lagi.';
      }

      // Sign out if Supabase created a session during sign up.
      if (response.session != null ||
          Supabase.instance.client.auth.currentSession != null) {
        await SupabaseService.signOut();
        currentUser = null;
      }

      debugPrint('✓ Register successful: ${response.user?.email}');
      loading = false;
      notifyListeners();
      return null;
    } catch (e) {
      loading = false;
      notifyListeners();

      debugPrint('✗ Register error: $e');

      if (e is AuthApiException) {
        if (e.code == 'user_already_exists') {
          debugPrint('✗ Email already exists');
          return 'E-mel ini telah didaftarkan. Sila log masuk.';
        }
        debugPrint('✗ Auth API error: ${e.message}');
        return 'Pendaftaran gagal. Sila cuba lagi.';
      }

      debugPrint('✗ Unexpected register error: $e');
      return 'Pendaftaran gagal. Sila cuba lagi.';
    }
  }

  Future<void> logout() async {
    loading = true;
    notifyListeners();

    await SupabaseService.signOut();
    currentUser = null;
    loading = false;
    notifyListeners();
  }

  Future<String?> resetPassword(String email, {String? redirectTo}) async {
    try {
      await SupabaseService.resetPasswordForEmail(
        email,
        redirectTo: redirectTo,
      );
      return null;
    } catch (_) {
      return 'E-mel tetapan semula tidak dapat dihantar. Sila semak alamat e-mel anda.';
    }
  }

  Future<String?> updatePassword(String newPassword) async {
    try {
      await SupabaseService.updateUserPassword(newPassword);
      return null;
    } catch (e) {
      return 'Tidak dapat mengemas kini kata laluan. Sila cuba lagi.';
    }
  }

  Future<String?> updatePasswordWithRecoveryCode(
    String recoveryCode,
    String newPassword,
  ) async {
    loading = true;
    notifyListeners();

    try {
      // Step 1: Exchange recovery code for session
      await SupabaseService.exchangeCodeForSession(recoveryCode);

      // Step 2: Update password with the new session
      await SupabaseService.updateUserPassword(newPassword);

      // Step 3: Sign out user
      await SupabaseService.signOut();
      currentUser = null;
      loading = false;
      notifyListeners();

      return null; // Success
    } catch (e) {
      loading = false;
      notifyListeners();

      // Differentiate between exchange code errors and update password errors
      if (e is AuthApiException) {
        if (e.code == 'invalid_code_verifier' ||
            e.message.contains('code') ||
            e.message.contains('recovery')) {
          debugPrint('✗ Recovery code error: $e');
          return 'Pautan tetapan semula tidak sah atau telah tamat tempoh.';
        }
      }

      debugPrint('✗ Update password with recovery code error: $e');
      return 'Tidak dapat mengemas kini kata laluan. Sila cuba lagi.';
    }
  }

  Future<AppUser?> getCurrentUser() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    final email = user.email;
    if (email == null) return null;

    final profile = await SupabaseService.fetchProfile(email);
    final userFullName = profile.isNotEmpty
        ? profile.first['full_name']?.toString() ?? email
        : email;

    currentUser = AppUser(fullName: userFullName, email: email);
    notifyListeners();
    return currentUser;
  }
}
