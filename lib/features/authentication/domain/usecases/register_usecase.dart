import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for user registration
/// Handles business logic for creating new user accounts
@lazySingleton
class RegisterUseCase implements UseCase<User, RegisterParams> {
  /// Authentication repository dependency
  final AuthRepository repository;

  /// Creates register use case with dependency injection
  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    return await repository.register(
      params.name,
      params.email,
      params.password,
    );
  }
}

/// Parameters for user registration
/// Contains user information needed for account creation
class RegisterParams extends Equatable {
  /// User's full name
  final String name;

  /// User's email address
  final String email;

  /// User's password
  final String password;

  /// Creates registration parameters with required user information
  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => <Object>[name, email, password];
}
