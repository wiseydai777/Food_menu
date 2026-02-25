import 'package:food_menu/features/auth/domain/entities/auth_faliure.dart';
import '../repositories/auth_repository.dart';

class SignOutUseCase {
  final AuthRepository _repository;

  const SignOutUseCase(this._repository);

  Future<AuthFailure?> call() {
    return _repository.signOut();
  }
}
