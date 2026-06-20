import 'package:flutter/material.dart';

import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';

class LoginPage extends StatefulWidget {
  final Future<String?> Function(String email, String password) onLogin;
  final Future<String?> Function(String email) onResetPassword;
  final VoidCallback onShowRegister;

  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onResetPassword,
    required this.onShowRegister,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sila isi emel dan kata laluan')),
      );
      return;
    }

    final result = await widget.onLogin(email, password);
    if (!mounted) return;

    if (result == 'invalid_credentials') {
      _showDialog(
        title: 'Gagal Log Masuk',
        message: 'Emel atau kata laluan tidak betul. Sila cuba lagi.',
      );
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terdapat masalah. Sila cuba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 48),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.restaurant_menu,
                    color: Colors.white,
                    size: 70,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'DapurLink KUO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aplikasi tempahan dapur pelajar KUO.',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              child: AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Log Masuk Pelajar',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Masuk untuk membuat tempahan dapur.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Emel',
                        prefixIcon: Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Kata Laluan',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _showForgotPasswordDialog,
                        child: const Text('Lupa Kata Laluan?'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(label: 'Log Masuk', onPressed: submit),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: widget.onShowRegister,
                        child: const Text('Belum ada akaun? Daftar di sini'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(
      text: emailController.text.trim(),
    );

    final submittedEmail = await showDialog<String?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Lupa Kata Laluan'),
          content: TextField(
            controller: resetEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Masukkan emel anda',
              hintText: 'you@example.com',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final email = resetEmailController.text.trim();
                Navigator.of(context).pop(email);
              },
              child: const Text('Hantar'),
            ),
          ],
        );
      },
    );

    if (submittedEmail == null) {
      return;
    }

    if (submittedEmail.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sila masukkan email anda.')),
      );
      return;
    }

    final resetResult = await widget.onResetPassword(submittedEmail);
    if (!mounted) return;

    if (resetResult == null) {
      _showDialog(
        title: 'Pautan Tetapan Semula Dihantar',
        message:
            'Pautan tetapan semula kata laluan telah dihantar ke emel anda.',
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(resetResult)));
    }
  }

  Future<void> _showDialog({
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
