import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _isSigningUp = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(authServiceProvider);
    final configurationError = ref.watch(configurationErrorProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      appBar: AppBar(
        title: Text(_isSigningUp ? 'Create account' : 'Sign in'),
        backgroundColor: const Color(0xFF0A0C14),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: service == null
                ? _buildUnavailableMessage(configurationError)
                : _buildForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildUnavailableMessage(String? configurationError) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off_rounded, size: 48, color: Color(0xFF9B7BFF)),
        const SizedBox(height: 16),
        const Text(
          'Online accounts are not configured',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          configurationError ??
              'Connect your own Supabase project to sign in. The song catalog remains available offline.',
          style: const TextStyle(color: Color(0xFF969BAA)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isSigningUp) ...[
            TextFormField(
              controller: _usernameController,
              textCapitalization: TextCapitalization.none,
              decoration: const InputDecoration(labelText: 'Username'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a username'
                  : null,
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) {
              final email = value?.trim() ?? '';
              return email.contains('@') ? null : 'Enter a valid email address';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            autofillHints: [
              _isSigningUp ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: const InputDecoration(labelText: 'Password'),
            validator: (value) =>
                (value?.length ?? 0) >= 8 ? null : 'Use at least 8 characters',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isSigningUp ? 'Create account' : 'Sign in'),
          ),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : () => setState(() => _isSigningUp = !_isSigningUp),
            child: Text(
              _isSigningUp
                  ? 'Already have an account? Sign in'
                  : 'New to MiniOke? Create an account',
            ),
          ),
          if (!_isSigningUp)
            TextButton(
              onPressed: _isSubmitting ? null : _showForgotPasswordDialog,
              child: const Text(
                'Forgot password?',
                style: TextStyle(color: Color(0xFF969BAA)),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF141722),
        title: const Text('Reset password'),
        content: TextField(
          controller: resetController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Account email'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, resetController.text.trim()),
            child: const Text('Send reset link'),
          ),
        ],
      ),
    );
    resetController.dispose();

    if (email == null || !email.contains('@') || !mounted) return;
    try {
      await ref.read(authServiceProvider)?.resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent. Check your inbox.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send reset email: $error')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final service = ref.read(authServiceProvider);
    if (service == null) return;

    setState(() => _isSubmitting = true);
    try {
      if (_isSigningUp) {
        final response = await service.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          username: _usernameController.text.trim(),
          displayName: _usernameController.text.trim(),
        );
        if (!mounted) return;
        if (response.session == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Check your email to confirm your account.'),
            ),
          );
          return;
        }
      } else {
        await service.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not ${_isSigningUp ? 'create account' : 'sign in'}: $error',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
