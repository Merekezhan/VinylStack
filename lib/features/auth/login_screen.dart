import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../roulette/vinyl_disc.dart';
import 'auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: VinylDisc(size: 130)),

                    const SizedBox(height: 24),

                    Text(
                      'VinylStack',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Collect. Listen. Remember.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 36),

                    Text('Welcome back', style: theme.textTheme.headlineMedium),

                    const SizedBox(height: 8),

                    const Text('Your music journey awaits.'),

                    const SizedBox(height: 24),

                    _buildEmailField(auth.isBusy),

                    const SizedBox(height: 16),

                    _buildPasswordField(auth.isBusy),

                    if (auth.error != null) ...[
                      const SizedBox(height: 16),

                      Text(
                        auth.error?.message ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: auth.isBusy ? null : _signIn,
                      child: auth.isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign In'),
                    ),

                    const SizedBox(height: 20),

                    _buildDemoCard(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(bool busy) {
    return TextFormField(
      controller: _emailController,
      enabled: !busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email_outlined),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';

        if (email.isEmpty) {
          return 'Enter your email.';
        }

        final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

        if (!pattern.hasMatch(email)) {
          return 'Enter a valid email.';
        }

        return null;
      },
    );
  }

  Widget _buildPasswordField(bool busy) {
    return TextFormField(
      controller: _passwordController,
      enabled: !busy,
      obscureText: _hidePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: 'Show or hide password',
          onPressed: () {
            setState(() {
              _hidePassword = !_hidePassword;
            });
          },
          icon: Icon(
            _hidePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Enter your password.';
        }

        if (value.length < 6) {
          return 'Use at least 6 characters.';
        }

        return null;
      },
    );
  }

  Widget _buildDemoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Demo Account',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 8),

            const Text('demo@vinylstack.com'),
            const Text('vinyl123'),

            TextButton(
              onPressed: context.watch<AuthNotifier>().isBusy
                  ? null
                  : () {
                      _emailController.text = 'demo@vinylstack.com';

                      _passwordController.text = 'vinyl123';
                    },
              child: const Text('Use Demo Account'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    await context.read<AuthNotifier>().signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );
  }
}
