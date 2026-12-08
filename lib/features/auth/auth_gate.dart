import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/session_scope.dart';
import '../../core/storage/secure_store.dart';

import 'auth_notifier.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.useFakes,
    required this.secureStore,
  });

  final bool useFakes;
  final SecureStore secureStore;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    if (auth.isInitializing) {
      return const SplashScreen();
    }

    if (!auth.signedIn) {
      return const LoginScreen();
    }

    return SessionScope(useFakes: useFakes, secureStore: secureStore);
  }
}
