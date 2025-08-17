import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:spring_fall_mobile/features/authentication/data/models/auth_token_model.dart';
import 'package:spring_fall_mobile/features/authentication/data/models/user_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of authentication repository
/// Coordinates between remote and local data sources
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  /// Remote data source for server communication
  final AuthRemoteDataSource remoteDataSource;

  /// Local data source for caching
  final AuthLocalDataSource localDataSource;

  /// Network information utility
  final NetworkInfo networkInfo;

  /// Creates repository with dependency injection
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, AuthToken>> login(
    String email,
    String password,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final AuthTokenModel token = await remoteDataSource.login(email, password);
        await localDataSource.cacheToken(token);
        return Right(token);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, User>> register(
    String name,
    String email,
    String password,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final UserModel user = await remoteDataSource.register(name, email, password);
        await localDataSource.cacheUser(user);
        return Right(user);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.clearCache();

      if (await networkInfo.isConnected) {
        await remoteDataSource.logout();
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      // First try to get from remote source (Supabase current user)
      if (await networkInfo.isConnected) {
        final UserModel user = await remoteDataSource.getCurrentUser();
        await localDataSource.cacheUser(user);
        return Right(user);
      }

      // Fallback to cached user
      final UserModel? cachedUser = await localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser);
      } else {
        return const Left(CacheFailure(message: 'No user found'));
      }
    } on ServerException catch (e) {
      // Try cached user as fallback
      final UserModel? cachedUser = await localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser);
      }
      return Left(ServerFailure(message: e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthToken>> refreshToken() async {
    if (await networkInfo.isConnected) {
      try {
        final AuthTokenModel? cachedToken = await localDataSource.getCachedToken();
        if (cachedToken != null) {
          final AuthTokenModel newToken = await remoteDataSource.refreshToken(
            cachedToken.refreshToken,
          );
          await localDataSource.cacheToken(newToken);
          return Right(newToken);
        } else {
          return const Left(CacheFailure(message: 'No refresh token found'));
        }
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      final AuthTokenModel? cachedToken = await localDataSource.getCachedToken();
      return cachedToken != null && !cachedToken.isExpired;
    } catch (e) {
      return false;
    }
  }
}
