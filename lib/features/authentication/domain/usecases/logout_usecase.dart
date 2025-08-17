import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

/// Use case for user logout
/// Handles business logic for user sign out
@lazySingleton
class LogoutUseCase implements UseCase<void, NoParams> {
  /// Authentication repository dependency
  final AuthRepository repository;

  /// Creates logout use case with dependency injection
  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.logout();
  }
}
