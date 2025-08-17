import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/api_client.dart';
import '../network/cache_manager.dart';
import '../network/network_info.dart';
import 'injection.config.dart';

/// Global instance of GetIt service locator.
final GetIt getIt = GetIt.instance;

/// Configures all dependencies using injectable.
/// Call this after initializing Supabase and before running the app.
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void configureDependencies() => getIt.init();

/// Module for registering external dependencies.
@module
abstract class RegisterModule {
  /// Provides SharedPreferences instance.
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  /// Provides Connectivity instance for network status checking.
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  /// Provides API client for HTTP requests.
  @lazySingleton
  ApiClient get apiClient => ApiClient();

  /// Provides Supabase client instance.
  @lazySingleton
  SupabaseClient get supabaseClient => Supabase.instance.client;
}
