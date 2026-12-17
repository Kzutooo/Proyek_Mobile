import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_shell_page.dart';
import 'pages/login_page.dart';
import 'state/auth_state.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final isInitialized = context.select<AuthState, bool>(
      (auth) => auth.isInitialized,
    );
    final isAuthenticated = context.select<AuthState, bool>(
      (auth) => auth.isAuthenticated,
    );

    if (!isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Memeriksa sesi pengguna...'),
            ],
          ),
        ),
      );
    }

    if (isAuthenticated) {
      return const HomeShellPage();
    }
    return const LoginPage();
  }
}
