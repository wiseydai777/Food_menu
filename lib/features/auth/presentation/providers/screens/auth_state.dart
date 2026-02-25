import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import 'package:food_menu/features/auth/domain/entities/user_entity.dart';


enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final AuthFailure? failure;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.failure,
  });

  // ─── Named constructors for clarity ───────────

  const AuthState.initial() : this(status: AuthStatus.initial);

  const AuthState.loading()  : this(status: AuthStatus.loading);

  AuthState.authenticated(UserEntity user)
      : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated({AuthFailure? failure})
      : this(status: AuthStatus.unauthenticated, failure: failure);

  // ─── Convenience getters ──────────────────────

  bool get isInitial        => status == AuthStatus.initial;
  bool get isLoading        => status == AuthStatus.loading;
  bool get isAuthenticated  => status == AuthStatus.authenticated;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get hasError         => failure != null;
  String? get errorMessage  => failure?.message;

  // ─── copyWith ─────────────────────────────────

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    AuthFailure? failure,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      failure: failure,
    );
  }

  @override
  String toString() =>
      'AuthState(status: $status, user: ${user?.email}, error: ${failure?.message})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          user == other.user &&
          failure == other.failure;

  @override
  int get hashCode => status.hashCode ^ user.hashCode ^ failure.hashCode;
}
