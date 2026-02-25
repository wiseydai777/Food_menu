// lib/features/auth/presentation/providers/auth_notifier.dart

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/auth/domain/entities/user_entity.dart';
import 'package:food_menu/features/auth/domain/repositories/auth_repository.dart';
import 'package:food_menu/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:food_menu/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:food_menu/features/auth/domain/usecases/signout_usecase.dart';
import 'auth_state.dart';

// ─────────────────────────────────────────────
//  Auth Notifier (StateNotifier)
// ─────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final SignOutUseCase _signOut;

  late final StreamSubscription<UserEntity?> _authSubscription;

  AuthNotifier({
    required AuthRepository authRepository,
    required SignInUseCase signIn,
    required SignUpUseCase signUp,
    required SignOutUseCase signOut,
  })  : _authRepository = authRepository,
        _signIn = signIn,
        _signUp = signUp,
        _signOut = signOut,
        super(const AuthState.initial()) {
    _init();
  }

  // ─── Initialize: check current session & listen for changes ──────────

  void _init() {
    // Check if user is already logged in (persisted session)
    final currentUser = _authRepository.currentUser;
    if (currentUser != null) {
      state = AuthState.authenticated(currentUser);
    } else {
      state = const AuthState.unauthenticated();
    }

    // Listen to real-time auth state changes from Supabase
    // (handles token refresh, deep-link confirm, external sign-out, etc.)
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        state = AuthState.authenticated(user);
      } else {
        state = const AuthState.unauthenticated();
      }
    });
  }

  // ─────────────────────────────────────────────
  //  Sign In
  // ─────────────────────────────────────────────

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    final failure = await _signIn(email: email, password: password);

    if (failure != null) {
      // Auth failed — stream won't fire, so set state manually
      state = AuthState.unauthenticated(failure: failure);
    }
    // On success, the authStateChanges stream fires and updates state automatically
  }

  // ─────────────────────────────────────────────
  //  Sign Up
  // ─────────────────────────────────────────────

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AuthState.loading();

    final failure = await _signUp(
      email: email,
      password: password,
      displayName: displayName,
    );

    if (failure != null) {
      state = AuthState.unauthenticated(failure: failure);
    }
    // On success, stream handles state update
  }

  // ─────────────────────────────────────────────
  //  Sign Out (Logout)
  // ─────────────────────────────────────────────

  Future<void> signOut() async {
    state = const AuthState.loading();

    final failure = await _signOut();

    if (failure != null) {
      // Even if sign-out fails remotely, clear local state
      state = AuthState.unauthenticated(failure: failure);
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  // ─────────────────────────────────────────────
  //  Password Reset
  // ─────────────────────────────────────────────

  Future<void> sendPasswordResetEmail(String email) async {
    await _authRepository.sendPasswordResetEmail(email);
  }

  // ─────────────────────────────────────────────
  //  Clear Error
  // ─────────────────────────────────────────────

  void clearError() {
    if (state.hasError) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
