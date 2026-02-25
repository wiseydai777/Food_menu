import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/user_entity.dart';

/// Handles all direct Supabase auth API calls.
/// Translates Supabase types into domain entities and failures.
abstract class AuthRemoteDataSource {
  UserEntity? get currentUser;
  Stream<UserEntity?> get authStateChanges;
  Future<AuthFailure?> signInWithEmailPassword({required String email, required String password});
  Future<AuthFailure?> signUpWithEmailPassword({required String email, required String password, String? displayName});
  Future<AuthFailure?> signOut();
  Future<AuthFailure?> sendPasswordResetEmail(String email);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _supabase;

  AuthRemoteDataSourceImpl(this._supabase);

  // ─────────────────────────────────────────────
  //  Helpers
  // ─────────────────────────────────────────────

  /// Map Supabase [User] → domain [UserEntity]
  UserEntity _mapUser(User user) {
  return UserEntity(
     id: user.id,
    email: user.email ?? '',
    displayName: user.userMetadata?['display_name'] as String?,
    avatarUrl: user.userMetadata?['avatar_url'] as String?,
    createdAt: DateTime.parse(user.createdAt),
  );
}
  /// Translate Supabase [AuthException] → domain [AuthFailure]
  AuthFailure _mapAuthException(AuthException e) {
    final msg = e.message.toLowerCase();

    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid email or password') ||
        msg.contains('wrong password')) {
      return const InvalidCredentialsFailure();
    }
    if (msg.contains('email already registered') ||
        msg.contains('already been registered') ||
        msg.contains('user already registered')) {
      return const EmailAlreadyInUseFailure();
    }
    if (msg.contains('password should be at least') ||
        msg.contains('weak password')) {
      return const WeakPasswordFailure();
    }
    if (msg.contains('session') || msg.contains('token expired')) {
      return const SessionExpiredFailure();
    }

    return ServerFailure(e.message);
  }

  // ─────────────────────────────────────────────
  //  Current User
  // ─────────────────────────────────────────────

  @override
  UserEntity? get currentUser {
    final user = _supabase.auth.currentUser;
    return user != null ? _mapUser(user) : null;
  }

  // ─────────────────────────────────────────────
  //  Auth State Stream
  // ─────────────────────────────────────────────

  @override
  Stream<UserEntity?> get authStateChanges {
    return _supabase.auth.onAuthStateChange.map((data) {
      final user = data.session?.user;
      return user != null ? _mapUser(user) : null;
    });
  }

  // ─────────────────────────────────────────────
  //  Sign In
  // ─────────────────────────────────────────────

  @override
  Future<AuthFailure?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        return const InvalidCredentialsFailure();
      }

      return null; //  Success
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }

  // ─────────────────────────────────────────────
  //  Sign Up
  // ─────────────────────────────────────────────

  @override
  Future<AuthFailure?> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );

      if (response.user == null) {
        return const UnknownFailure('Sign up failed. Please try again.');
      }

      return null; //  Success
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }

  // ─────────────────────────────────────────────
  //  Sign Out
  // ─────────────────────────────────────────────

  @override
  Future<AuthFailure?> signOut() async {
    try {
      await _supabase.auth.signOut();
      return null; //  Success
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }

  // ─────────────────────────────────────────────
  //  Password Reset
  // ─────────────────────────────────────────────

  @override
  Future<AuthFailure?> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email.trim());
      return null; //  Success
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }
}
