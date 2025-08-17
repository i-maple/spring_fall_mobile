import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_token_model.dart';
import '../models/user_model.dart';

/// Abstract interface for local authentication data operations
abstract class AuthLocalDataSource {
  /// Caches authentication token locally
  Future<void> cacheToken(AuthTokenModel token);

  /// Retrieves cached authentication token
  Future<AuthTokenModel?> getCachedToken();

  /// Caches user data locally
  Future<void> cacheUser(UserModel user);

  /// Retrieves cached user data
  Future<UserModel?> getCachedUser();

  /// Clears all cached authentication data
  Future<void> clearCache();
}

/// Implementation of local authentication data source using SharedPreferences
@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  /// SharedPreferences instance for local storage
  final SharedPreferences? sharedPreferences;

  /// Supabase client for session management
  final SupabaseClient? supabaseClient;

  static const String _tokenKey = 'cached_token';
  static const String _userKey = 'cached_user';

  /// Creates an instance with dependency injection
  AuthLocalDataSourceImpl({this.sharedPreferences, this.supabaseClient});

  @override
  Future<void> cacheToken(AuthTokenModel token) async {
    try {
      final SharedPreferences prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final String tokenJson = json.encode(token.toJson());
      await prefs.setString(_tokenKey, tokenJson);
    } catch (e) {
      throw const CacheException(message: 'Failed to cache token');
    }
  }

  @override
  Future<AuthTokenModel?> getCachedToken() async {
    try {
      // First try to get current session from Supabase
      final SupabaseClient client = supabaseClient ?? Supabase.instance.client;
      final Session? session = client.auth.currentSession;

      if (session != null && session.accessToken.isNotEmpty) {
        return AuthTokenModel(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken ?? '',
          expiresAt: DateTime.fromMillisecondsSinceEpoch(
            session.expiresAt! * 1000,
          ),
        );
      }

      // Fallback to SharedPreferences
      final SharedPreferences prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final String? tokenString = prefs.getString(_tokenKey);
      if (tokenString != null) {
        final tokenJson = json.decode(tokenString);
        return AuthTokenModel.fromJson(tokenJson);
      }

      return null;
    } catch (e) {
      throw const CacheException(message: 'Failed to get cached token');
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final SharedPreferences prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final String userJson = json.encode(user.toJson());
      await prefs.setString(_userKey, userJson);
    } catch (e) {
      throw const CacheException(message: 'Failed to cache user');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      // First try to get current user from Supabase
      final SupabaseClient client = supabaseClient ?? Supabase.instance.client;
      final User? user = client.auth.currentUser;

      if (user != null) {
        return UserModel(
          id: user.id,
          name: user.userMetadata?['name'] ?? '',
          email: user.email ?? '',
          avatar: user.userMetadata?['avatar'],
        );
      }

      // Fallback to SharedPreferences
      final SharedPreferences prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final String? userString = prefs.getString(_userKey);
      if (userString != null) {
        final userJson = json.decode(userString);
        return UserModel.fromJson(userJson);
      }

      return null;
    } catch (e) {
      throw const CacheException(message: 'Failed to get cached user');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final SharedPreferences prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    } catch (e) {
      throw const CacheException(message: 'Failed to clear cache');
    }
  }
}
