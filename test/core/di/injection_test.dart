import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:spring_fall_mobile/core/di/injection.config.dart';
import 'package:spring_fall_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:spring_fall_mobile/features/authentication/domain/usecases/login_usecase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Dependency Injection Tests', () {
    setUpAll(() async {
      // Initialize Supabase with test config
      await Supabase.initialize(
        url: 'https://test.supabase.co',
        anonKey: 'test-anon-key',
      );

      // Configure dependencies
      await GetIt.instance.init();
    });

    tearDownAll(() async {
      await GetIt.instance.reset();
    });

    test('should register all authentication dependencies', () {
      // Verify that key dependencies are registered
      expect(GetIt.instance.isRegistered<AuthRepository>(), true);
      expect(GetIt.instance.isRegistered<LoginUseCase>(), true);
      expect(GetIt.instance.isRegistered<SupabaseClient>(), true);
    });

    test('should create LoginUseCase with proper dependencies', () {
      final LoginUseCase loginUseCase = GetIt.instance<LoginUseCase>();
      expect(loginUseCase, isNotNull);
      expect(loginUseCase.repository, isNotNull);
    });
  });
}
