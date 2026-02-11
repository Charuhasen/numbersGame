/// Pure Dart auth abstraction. No Flutter or Supabase imports.
abstract class AuthRepository {
  /// Whether a user session currently exists.
  bool get isAuthenticated;

  /// Emits `true` when authenticated, `false` when signed out.
  Stream<bool> get authStateChanges;

  /// Sign in with email and password.
  Future<void> signInWithEmail(String email, String password);

  /// Create a new account with email and password.
  Future<void> signUpWithEmail(String email, String password);

  /// Sign in with Google OAuth.
  Future<void> signInWithGoogle();

  /// Sign in with Apple ID.
  Future<void> signInWithApple();

  /// Sign out the current user.
  Future<void> signOut();
}
