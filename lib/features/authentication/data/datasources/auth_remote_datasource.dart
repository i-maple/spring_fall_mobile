import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_token_model.dart';
import '../models/user_model.dart';

/// Abstract interface for remote authentication data operations
abstract class AuthRemoteDataSource {
  /// Authenticates user with email and password
  Future<AuthTokenModel> login(String email, String password);

  /// Registers a new user account
  Future<UserModel> register(String name, String email, String password);

  /// Signs out the current user
  Future<void> logout();

  /// Refreshes the authentication token
  Future<AuthTokenModel> refreshToken(String refreshToken);

  /// Gets the currently authenticated user
  Future<UserModel> getCurrentUser();
}

/// Implementation of remote authentication data source using Supabase
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// Supabase client for authentication operations
  final SupabaseClient supabaseClient;

  /// Creates an instance with dependency injection
  AuthRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<AuthTokenModel> login(String email, String password) async {
    try {
      final AuthResponse response = await supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session == null) {
        throw const ServerException(
          message: 'Login failed: No session created',
        );
      }

      return AuthTokenModel(
        accessToken: response.session!.accessToken,
        refreshToken: response.session!.refreshToken ?? '',
        expiresAt: DateTime.fromMillisecondsSinceEpoch(
          response.session!.expiresAt! * 1000,
        ),
      );
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Login failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    try {
      final AuthResponse response = await supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: <String, dynamic>{'name': name},
      );

      if (response.user == null) {
        throw const ServerException(
          message: 'Registration failed: No user created',
        );
      }

      return UserModel(
        id: response.user!.id,
        name: response.user!.userMetadata?['name'] ?? name,
        email: response.user!.email ?? email,
        avatar: response.user!.userMetadata?['avatar'],
      );
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabaseClient.auth.signOut();
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthTokenModel> refreshToken(String refreshToken) async {
    try {
      final AuthResponse response = await supabaseClient.auth.refreshSession();

      if (response.session == null) {
        throw const ServerException(
          message: 'Token refresh failed: No session',
        );
      }

      return AuthTokenModel(
        accessToken: response.session!.accessToken,
        refreshToken: response.session!.refreshToken ?? refreshToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(
          response.session!.expiresAt! * 1000,
        ),
      );
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Token refresh failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final User? user = supabaseClient.auth.currentUser;

      if (user == null) {
        throw const ServerException(message: 'No current user');
      }

      return UserModel(
        id: user.id,
        name: user.userMetadata?['name'] ?? '',
        email: user.email ?? '',
        avatar: user.userMetadata?['avatar'],
      );
    } catch (e) {
      throw ServerException(
        message: 'Get current user failed: ${e.toString()}',
      );
    }
  }
}
