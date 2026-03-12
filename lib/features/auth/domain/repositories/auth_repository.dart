import '../entities/app_user.dart';

abstract class AuthRepository {
  /// Signs in anonymously. Returns the authenticated user.
  Future<AppUser> signInAnonymously();

  /// Returns the current user, or null if not signed in.
  AppUser? getCurrentUser();

  /// Updates the user's display name (username).
  Future<void> updateUsername(String username);

  /// Stream of auth state changes.
  Stream<AppUser?> authStateChanges();
}
