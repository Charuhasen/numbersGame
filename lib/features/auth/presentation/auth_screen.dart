import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final notifier = ref.read(signInProvider.notifier);
    if (_isSignUp) {
      notifier.signUpWithEmail(email, password);
    } else {
      notifier.signInWithEmail(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signInState = ref.watch(signInProvider);
    final isLoading = signInState is AsyncLoading;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen(signInProvider, (_, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_friendlyError(next.error)),
            backgroundColor: colors.error,
          ),
        );
      }
    });

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ── Title & tagline ──────────────────────────────
                      const Spacer(flex: 2),
                      Text(
                        'NUMBERS GAME',
                        style: text.headlineLarge?.copyWith(
                          color: colors.onSurface,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Challenge your mind.',
                        style: text.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(flex: 2),

                      // ── Email field ──────────────────────────────────
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: _isSignUp
                            ? const [AutofillHints.newUsername]
                            : const [AutofillHints.email],
                        enabled: !isLoading,
                        validator: _validateEmail,
                        decoration: InputDecoration(
                          hintText: 'Email',
                          filled: true,
                          fillColor: colors.surfaceContainerHighest,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Password field ───────────────────────────────
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: _isSignUp
                            ? const [AutofillHints.newPassword]
                            : const [AutofillHints.password],
                        enabled: !isLoading,
                        validator: _validatePassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: 'Password',
                          filled: true,
                          fillColor: colors.surfaceContainerHighest,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: colors.onSurfaceVariant,
                              size: 20,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Sign In / Sign Up button ─────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            disabledBackgroundColor: colors.surfaceDim,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.onPrimary,
                                  ),
                                )
                              : Text(
                                  _isSignUp ? 'Sign Up' : 'Sign In',
                                  style: text.labelLarge?.copyWith(
                                    color: colors.onPrimary,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Toggle sign-in / sign-up ─────────────────────
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () =>
                                setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp
                              ? 'Already have an account? Sign In'
                              : "Don't have an account? Sign Up",
                          style: text.bodyLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Divider ──────────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                              child: Divider(color: colors.surfaceDim)),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'or',
                              style: text.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Expanded(
                              child: Divider(color: colors.surfaceDim)),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Apple Sign-In ────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () => ref
                                  .read(signInProvider.notifier)
                                  .signInWithApple(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isDark ? Colors.white : Colors.black,
                            foregroundColor:
                                isDark ? Colors.black : Colors.white,
                            disabledBackgroundColor: isDark
                                ? Colors.white70
                                : Colors.black54,
                            disabledForegroundColor: isDark
                                ? Colors.black54
                                : Colors.white70,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: Icon(Icons.apple, size: 24),
                          label: Text(
                            'Continue with Apple',
                            style: text.labelLarge?.copyWith(
                              color:
                                  isDark ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Google Sign-In ───────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () => ref
                                  .read(signInProvider.notifier)
                                  .signInWithGoogle(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                colors.surfaceContainerHighest,
                            foregroundColor: colors.onSurface,
                            disabledBackgroundColor: colors.surfaceDim,
                            disabledForegroundColor:
                                colors.onSurfaceVariant,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: Text(
                            'G',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                          label: Text(
                            'Continue with Google',
                            style: text.labelLarge?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Validators ───────────────────────────────────────────────────────

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email';
    }
    // Basic email pattern check
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }
    if (_isSignUp && value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // ── Error formatting ─────────────────────────────────────────────────

  String _friendlyError(Object error) {
    final message = error.toString();

    // Strip common prefixes from Supabase AuthException
    final cleaned = message
        .replaceFirst(RegExp(r'^AuthException:\s*'), '')
        .replaceFirst(RegExp(r'^Exception:\s*'), '');

    // Map known Supabase error messages to friendlier text
    if (cleaned.contains('Invalid login credentials')) {
      return 'Incorrect email or password.';
    }
    if (cleaned.contains('Email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (cleaned.contains('User already registered')) {
      return 'An account with this email already exists.';
    }
    if (cleaned.contains('Email rate limit exceeded')) {
      return 'Too many attempts. Please try again later.';
    }
    if (cleaned.contains('network')) {
      return 'No internet connection. Please check and try again.';
    }

    return cleaned;
  }
}
