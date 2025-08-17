import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:spring_fall_mobile/core/di/injection.config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/supabase_config.dart';
import 'core/routing/app_router.dart';
import 'features/authentication/domain/usecases/login_usecase.dart';
import 'features/authentication/domain/usecases/logout_usecase.dart';
import 'features/authentication/domain/usecases/register_usecase.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'shared/theme/app_theme.dart';

final GetIt getIt = GetIt.instance;

/// Main entry point of the application
/// Initializes Supabase, dependency injection, and starts the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with environment configuration
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  await getIt.init();

  runApp(const MyApp());
}

/// Main application widget with routing and state management setup
class MyApp extends StatelessWidget {
  /// Creates the main application widget
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AppRouter appRouter = AppRouter();

    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<AuthBloc>(
          create: (BuildContext context) => AuthBloc(
            loginUseCase: getIt<LoginUseCase>(),
            registerUseCase: getIt<RegisterUseCase>(),
            logoutUseCase: getIt<LogoutUseCase>(),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'SpringFall Mobile',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        routerConfig: appRouter.config(),
      ),
    );
  }
}
