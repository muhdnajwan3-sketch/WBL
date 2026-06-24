// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';
import 'login_page.dart';

class ResetPasswordPage extends StatefulWidget {
  final AuthController authController;
  final Future<String?> Function(String email, String password) onLogin;
  final Future<String?> Function(String email) onResetPassword;
  final VoidCallback onShowRegister;

  const ResetPasswordPage({
    super.key,
    required this.authController,
    required this.onLogin,
    required this.onResetPassword,
    required this.onShowRegister,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final newPwController = TextEditingController();
  final confirmPwController = TextEditingController();
  bool hideNew = true;
  bool hideConfirm = true;
  bool loading = false;
  String? recoveryCode;

  @override
  void initState() {
    super.initState();
    // Detect recovery code from URL
    recoveryCode = Uri.base.queryParameters['code'];
  }

  @override
  void dispose() {
    newPwController.dispose();
    confirmPwController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    final newPw = newPwController.text.trim();
    final confirmPw = confirmPwController.text.trim();

    // Validation: Check if passwords are empty
    if (newPw.isEmpty || confirmPw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sila lengkapkan kedua-dua medan kata laluan.'),
        ),
      );
      return;
    }

    // Validation: Check minimum length
    if (newPw.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kata laluan mesti mengandungi sekurang-kurangnya enam aksara.',
          ),
        ),
      );
      return;
    }

    // Validation: Check password match
    if (newPw != confirmPw) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata laluan tidak sepadan.')),
      );
      return;
    }

    // Check if recovery code is available
    if (recoveryCode == null || recoveryCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pautan tetapan semula tidak sah atau telah tamat tempoh.',
          ),
        ),
      );
      return;
    }

    setState(() => loading = true);

    // Call the new method that handles code exchange + password update
    final result = await widget.authController.updatePasswordWithRecoveryCode(
      recoveryCode!,
      newPw,
    );

    setState(() => loading = false);

    if (result == null) {
      // Success
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Berjaya'),
            content: const Text(
              'Kata laluan berjaya dikemas kini. Sila log masuk semula.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Baik'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Navigate to login page
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => LoginPage(
            onLogin: widget.onLogin,
            onResetPassword: widget.onResetPassword,
            onShowRegister: widget.onShowRegister,
          ),
        ),
        (route) => false,
      );
    } else {
      // Error
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tetapkan semula kata laluan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: AppCard(
          padding: const EdgeInsets.all(22),
          margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Masukkan kata laluan baharu anda untuk meneruskan.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: newPwController,
                obscureText: hideNew,
                enabled: !loading,
                decoration: InputDecoration(
                  labelText: 'Kata laluan baharu',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideNew ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => hideNew = !hideNew),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: confirmPwController,
                obscureText: hideConfirm,
                enabled: !loading,
                decoration: InputDecoration(
                  labelText: 'Sahkan kata laluan',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideConfirm ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => hideConfirm = !hideConfirm),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: loading
                    ? 'Sedang diproses...'
                    : 'Kemas kini kata laluan',
                onPressed: loading ? null : _updatePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
