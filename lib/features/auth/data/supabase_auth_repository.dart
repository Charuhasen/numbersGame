import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/supabase_config.dart';
import '../domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  bool get isAuthenticated => _client.auth.currentSession != null;

  @override
  Stream<bool> get authStateChanges => _client.auth.onAuthStateChange.map(
        (data) => data.session != null,
      );

  // ── Email / Password ─────────────────────────────────────────────────

  @override
  Future<void> signInWithEmail(String email, String password) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signUpWithEmail(String email, String password) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );
    if (response.session == null && response.user?.emailConfirmedAt == null) {
      throw const AuthException(
        'Check your email for a confirmation link.',
      );
    }
  }

  // ── Google OAuth ──────────────────────────────────────────────────────
  // Launches in external Safari instead of SFSafariViewController to
  // avoid the in-app browser failing to redirect back via URL scheme.

  @override
  Future<void> signInWithGoogle() async {
    final codeVerifier = _generateCodeVerifier();
    final codeChallenge = _generateCodeChallenge(codeVerifier);

    // Store PKCE verifier so supabase_flutter's deep link handler
    // can exchange the code for a session on callback.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'supabase.auth.token-code-verifier',
      codeVerifier,
    );

    final url = Uri.parse(
      '${SupabaseConfig.url}/auth/v1/authorize',
    ).replace(queryParameters: {
      'provider': 'google',
      'redirect_to': 'io.supabase.numbersgame://login-callback/',
      'code_challenge': codeChallenge,
      'code_challenge_method': 's256',
    });

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw const AuthException('Could not launch Google sign-in.');
    }
  }

  // ── Apple Sign-In ─────────────────────────────────────────────────────

  @override
  Future<void> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final idToken = credential.identityToken;
    if (idToken == null) {
      throw const AuthException('Apple Sign-In returned no ID token.');
    }

    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
  }

  // ── Sign Out ──────────────────────────────────────────────────────────

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _generateCodeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(values).replaceAll('=', '');
  }

  String _generateCodeChallenge(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier));
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }
}
