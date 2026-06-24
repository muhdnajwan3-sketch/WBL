import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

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
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sila masukkan e-mel dan kata laluan.')),
      );
      return;
    }

    setState(() => isLoading = true);
    final result = await widget.onLogin(email, password);
    if (!mounted) return;
    setState(() => isLoading = false);

    if (result == 'invalid_credentials') {
      _showDialog(
        title: 'Log masuk gagal',
        message: 'E-mel atau kata laluan tidak betul. Sila cuba lagi.',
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
      backgroundColor: AppTheme.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHero(),
              Transform.translate(
                offset: const Offset(0, -34),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.fromLTRB(22, 25, 22, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.darkRed.withValues(alpha: 0.12),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'SELAMAT DATANG KEMBALI',
                        style: TextStyle(
                          color: AppTheme.primaryRed,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Log masuk DapurLink',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontSize: 24, letterSpacing: -0.7),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Gunakan akaun pelajar anda untuk membuat dan mengurus tempahan dapur.',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Alamat e-mel',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'pelajar@kuo.edu.my',
                          prefixIcon: Icon(Icons.mail_outline, size: 20),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Kata laluan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextField(
                        controller: passwordController,
                        obscureText: hidePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!isLoading) submit();
                        },
                        decoration: InputDecoration(
                          hintText: 'Masukkan kata laluan',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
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
                          child: const Text('Lupa kata laluan?'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : submit,
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Log masuk'),
                                    SizedBox(width: 10),
                                    Icon(Icons.arrow_forward, size: 18),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: widget.onShowRegister,
                          child: const Text('Belum ada akaun? Daftar sekarang'),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.diamond,
                            size: 8,
                            color: AppTheme.accentRed,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'Portal khas untuk pelajar KUO',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      height: 385,
      padding: const EdgeInsets.fromLTRB(24, 54, 24, 66),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/kuo-background.png'),
          fit: BoxFit.cover,
          alignment: Alignment(0, 0.15),
          colorFilter: ColorFilter.mode(Color(0xD47F1D1D), BlendMode.srcOver),
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 230,
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/kuo-logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              'PORTAL DAPUR SISWA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tempah dapur dengan\nlebih teratur.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              height: 1.15,
              fontWeight: FontWeight.w600,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Aplikasi tempahan dapur untuk pelajar KUO.',
            style: TextStyle(color: Color(0xFFFDE8E8), fontSize: 12),
          ),
        ],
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
          title: const Text('Lupa kata laluan'),
          content: TextField(
            controller: resetEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Masukkan e-mel anda',
              hintText: 'nama@contoh.com',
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
        const SnackBar(content: Text('Sila masukkan e-mel anda.')),
      );
      return;
    }

    final resetResult = await widget.onResetPassword(submittedEmail);
    if (!mounted) return;

    if (resetResult == null) {
      _showDialog(
        title: 'Pautan tetapan semula telah dihantar',
        message:
            'Pautan tetapan semula kata laluan telah dihantar ke e-mel anda.',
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
              child: const Text('Baik'),
            ),
          ],
        );
      },
    );
  }
}
