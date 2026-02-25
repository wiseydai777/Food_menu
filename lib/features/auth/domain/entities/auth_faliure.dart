sealed class AuthFailure {
  final String message;
  const AuthFailure(this.message);
}

/// Wrong email or password
class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
    : super('Invalid email or password. Please try again.');
}

/// Email already in use
class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure()
    : super('This email is already registered. Try logging in instead.');
}

/// Weak password
class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure()
    : super('Password is too weak. Use at least 6 characters.');
}

/// Network/server error
class ServerFailure extends AuthFailure {
  const ServerFailure([String? msg])
    : super(msg ?? 'A server error occurred. Please try again later.');
}

/// User cancelled or session expired
class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure()
    : super('Your session has expired. Please log in again.');
}

/// Unknown error
class UnknownFailure extends AuthFailure {
  const UnknownFailure([String? msg])
    : super(msg ?? 'An unexpected error occurred.');
}
