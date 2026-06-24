import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dapurlink/views/login_page.dart';

void main() {
  testWidgets('Halaman log masuk dipaparkan semasa aplikasi dibuka', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onLogin: (email, password) async => null,
          onResetPassword: (email) async => null,
          onShowRegister: () {},
        ),
      ),
    );

    expect(find.text('Log masuk DapurLink'), findsOneWidget);
    expect(find.text('Alamat e-mel'), findsOneWidget);
    expect(find.text('Kata laluan'), findsOneWidget);
    expect(find.text('Log masuk'), findsOneWidget);
  });
}
