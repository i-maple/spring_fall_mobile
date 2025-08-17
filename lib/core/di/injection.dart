import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/api_client.dart';
import '../network/network_info.dart';

/// Configures all dependencies using injectable
/// Call this after initializing Supabase and before running the app

@module
abstract class RegisterModule {
  /// Provides SharedPreferences instance
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  /// Provides Connectivity instance for network status checking
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  /// Provides NetworkInfo implementation
  @lazySingleton
  NetworkInfo get networkInfo => NetworkInfoImpl(Connectivity());

  /// Provides API client for HTTP requests
  @lazySingleton
  ApiClient get apiClient => ApiClient();

  /// Provides Supabase client instance
  /// Note: Supabase must be initialized before calling configureDependencies
  @lazySingleton
  SupabaseClient get supabaseClient => Supabase.instance.client;
}
