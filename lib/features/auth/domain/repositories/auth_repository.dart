import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import '../entities/user_entity.dart';

/// Abstract contract that the data layer must implement.
/// Domain layer stays clean — no Supabase/Firebase imports.
abstract class AuthRepository {
  /// Returns the current authenticated user, or null if unauthenticated.
  UserEntity? get currentUser;

  /// Stream of auth state changes — emits UserEntity or null on sign-in/out.
  Stream<UserEntity?> get authStateChanges;

  /// Sign in with email and password.
  /// Returns [AuthFailure] on error, or null on success.
  Future<AuthFailure?> signInWithEmailPassword({
    required String email,
    required String password,
  });

  /// Create a new account with email and password.
  /// Returns [AuthFailure] on error, or null on success.
  Future<AuthFailure?> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  });

  /// Sign out the current user.
  Future<AuthFailure?> signOut();

  /// Send a password reset email.
  Future<AuthFailure?> sendPasswordResetEmail(String email);
}
