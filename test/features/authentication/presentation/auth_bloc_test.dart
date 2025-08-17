import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:spring_fall_mobile/core/error/failures.dart';
import 'package:spring_fall_mobile/features/authentication/domain/entities/auth_token.dart';
import 'package:spring_fall_mobile/features/authentication/domain/entities/user.dart';
import 'package:spring_fall_mobile/features/authentication/domain/usecases/login_usecase.dart';
import 'package:spring_fall_mobile/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:spring_fall_mobile/features/authentication/domain/usecases/register_usecase.dart';
import 'package:spring_fall_mobile/features/authentication/presentation/bloc/auth_bloc.dart';

import 'auth_bloc_test.mocks.dart';

@GenerateMocks(<Type>[LoginUseCase, RegisterUseCase, LogoutUseCase])
void main() {
  late AuthBloc authBloc;
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    authBloc = AuthBloc(
      loginUseCase: mockLoginUseCase,
      registerUseCase: mockRegisterUseCase,
      logoutUseCase: mockLogoutUseCase,
    );
  });

  tearDown(() {
    authBloc.close();
  });

  test('initial state should be AuthInitial', () {
    expect(authBloc.state, const AuthInitial());
  });

  group('AuthLoginRequested', () {
    final AuthToken testAuthToken = AuthToken(
      accessToken: 'access_token',
      refreshToken: 'refresh_token',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );

    const User testUser = User(
      id: 'user_123',
      email: 'test@example.com',
      name: 'Test User',
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when login succeeds',
      build: () {
        when(
          mockLoginUseCase(any),
        ).thenAnswer((_) async => Right<Failure, AuthToken>(testAuthToken));
        return authBloc;
      },
      act: (AuthBloc bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'test@example.com',
          password: 'password123',
        ),
      ),
      expect: () => <AuthState>[
        const AuthLoading(),
        const AuthAuthenticated(user: testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when login fails',
      build: () {
        when(mockLoginUseCase(any)).thenAnswer(
          (_) async => const Left<Failure, AuthToken>(
            ServerFailure(message: 'Invalid credentials'),
          ),
        );
        return authBloc;
      },
      act: (AuthBloc bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'test@example.com',
          password: 'wrong_password',
        ),
      ),
      expect: () => <AuthState>[
        const AuthLoading(),
        const AuthError(message: 'Invalid credentials'),
      ],
    );
  });

  group('AuthLogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] when logout succeeds',
      build: () {
        when(
          mockLogoutUseCase(any),
        ).thenAnswer((_) async => const Right<Failure, void>(null));
        return authBloc;
      },
      act: (AuthBloc bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => <AuthState>[const AuthLoading(), const AuthUnauthenticated()],
    );
  });
}
