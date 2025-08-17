import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_token.dart';
import '../repositories/auth_repository.dart';

/// Use case for user login authentication
/// Handles business logic for user authentication
@lazySingleton
class LoginUseCase implements UseCase<AuthToken, LoginParams> {
  /// Authentication repository dependency
  final AuthRepository repository;

  /// Creates login use case with dependency injection
  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, AuthToken>> call(LoginParams params) async {
    return await repository.login(params.email, params.password);
  }
}

/// Parameters for login use case
/// Contains user credentials for authentication
class LoginParams extends Equatable {
  /// User's email address
  final String email;

  /// User's password
  final String password;

  /// Creates login parameters with required credentials
  const LoginParams({required this.email, required this.password});

  @override
  List<Object> get props => <Object>[email, password];
}
