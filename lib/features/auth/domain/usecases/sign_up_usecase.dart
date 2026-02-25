import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository _repository;

  const SignUpUseCase(this._repository);

  Future<AuthFailure?> call({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _repository.signUpWithEmailPassword(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
}
