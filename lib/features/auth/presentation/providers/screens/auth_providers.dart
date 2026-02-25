import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:food_menu/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:food_menu/features/auth/domain/entities/user_entity.dart';
import 'package:food_menu/features/auth/domain/repositories/auth_repository.dart';
import 'package:food_menu/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:food_menu/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:food_menu/features/auth/domain/usecases/signout_usecase.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'auth_notifier.dart';
import 'auth_state.dart';

// ─────────────────────────────────────────────
//  Layer 0: Supabase Client
// ─────────────────────────────────────────────

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// ─────────────────────────────────────────────
//  Layer 1: Data Source
// ─────────────────────────────────────────────

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

// ─────────────────────────────────────────────
//  Layer 2: Repository
// ─────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

// ─────────────────────────────────────────────
//  Layer 3: Use Cases
// ─────────────────────────────────────────────

final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  return SignInUseCase(ref.watch(authRepositoryProvider));
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  return SignUpUseCase(ref.watch(authRepositoryProvider));
});

final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  return SignOutUseCase(ref.watch(authRepositoryProvider));
});

// ─────────────────────────────────────────────
//  Layer 4: Auth State (StateNotifierProvider)
// ─────────────────────────────────────────────

/// 🎯 MAIN PROVIDER — Use this everywhere in your UI
/// Watch this for auth state, call methods on its notifier for actions.
///
/// Usage:
///   final authState = ref.watch(authNotifierProvider);
///   ref.read(authNotifierProvider.notifier).signIn(...);
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) {
    return AuthNotifier(
      authRepository: ref.watch(authRepositoryProvider),
      signIn: ref.watch(signInUseCaseProvider),
      signUp: ref.watch(signUpUseCaseProvider),
      signOut: ref.watch(signOutUseCaseProvider),
    );
  },
);

// ─────────────────────────────────────────────
//  Convenience Derived Providers
// ─────────────────────────────────────────────

/// Quick check if user is logged in
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isAuthenticated;
});

/// Get the current user entity (null if not logged in)
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authNotifierProvider).user;
});

/// Get current user's email (null if not logged in)
final currentUserEmailProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.email;
});
