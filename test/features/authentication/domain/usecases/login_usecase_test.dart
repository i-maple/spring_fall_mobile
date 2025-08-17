import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:spring_fall_mobile/core/error/failures.dart';
import 'package:spring_fall_mobile/features/authentication/domain/entities/auth_token.dart';
import 'package:spring_fall_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:spring_fall_mobile/features/authentication/domain/usecases/login_usecase.dart';

import 'login_usecase_test.mocks.dart';

@GenerateMocks(<Type>[AuthRepository])
void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    useCase = LoginUseCase(mockAuthRepository);
  });

  const String testEmail = 'test@example.com';
  const String testPassword = 'password123';
  final AuthToken testAuthToken = AuthToken(
    accessToken: 'access_token',
    refreshToken: 'refresh_token',
    expiresAt: DateTime.now().add(
      const Duration(days: 1),
    ), // We'll need to handle this properly
  );

  test('should get auth token from the repository', () async {
    // Arrange
    when(
      mockAuthRepository.login(any, any),
    ).thenAnswer((_) async => Right<Failure, AuthToken>(testAuthToken));

    // Act
    final Either<Failure, AuthToken> result = await useCase(
      const LoginParams(email: testEmail, password: testPassword),
    );

    // Assert
    expect(result, Right<Failure, AuthToken>(testAuthToken));
    verify(mockAuthRepository.login(testEmail, testPassword));
    verifyNoMoreInteractions(mockAuthRepository);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const ServerFailure failure = ServerFailure(message: 'Server error');
    when(
      mockAuthRepository.login(any, any),
    ).thenAnswer((_) async => const Left<Failure, AuthToken>(failure));

    // Act
    final Either<Failure, AuthToken> result = await useCase(
      const LoginParams(email: testEmail, password: testPassword),
    );

    // Assert
    expect(result, const Left<Failure, AuthToken>(failure));
    verify(mockAuthRepository.login(testEmail, testPassword));
    verifyNoMoreInteractions(mockAuthRepository);
  });
}
