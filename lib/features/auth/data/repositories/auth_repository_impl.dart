import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  const AuthRepositoryImpl(this._remoteDataSource);

  @override
  UserEntity? get currentUser => _remoteDataSource.currentUser;

  @override
  Stream<UserEntity?> get authStateChanges =>
      _remoteDataSource.authStateChanges;

  @override
  Future<AuthFailure?> signInWithEmailPassword({
    required String email,
    required String password,
  }) {
    return _remoteDataSource.signInWithEmailPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthFailure?> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _remoteDataSource.signUpWithEmailPassword(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  @override
  Future<AuthFailure?> signOut() {
    return _remoteDataSource.signOut();
  }

  @override
  Future<AuthFailure?> sendPasswordResetEmail(String email) {
    return _remoteDataSource.sendPasswordResetEmail(email);
  }
}
